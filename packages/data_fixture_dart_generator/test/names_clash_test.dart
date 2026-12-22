import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:data_fixture_dart_generator/src/imports.dart';
import 'package:test/test.dart';

import 'support/build.dart';

const _names = [
  // Names of the core.
  'Define', 'Redefine', 'DefineJson', 'RedefineJson', 'JsonRedefine',
  'FixtureDefinitionBuilder', 'FakerLocale', 'UniqueExhaustedException',
  'FixtureFactory', 'Faker',
  // Names of dart:core that generated code writes.
  'Type', 'Set', 'List', 'Map', 'Object', 'StateError', 'DateTime', 'Duration',
  // Type parameters of generated code.
  'T', 'E', 'F',
];

void main() {
  test('every name exported by the core is a known one', () async {
    final exported = await resolveSource(
      "export 'package:data_fixture_dart/data_fixture_dart.dart';",
      (resolver) async => (await resolver.libraryFor(
        AssetId('_resolve_source', 'lib/_resolve_source.dart'),
      )).exportNamespace.definedNames2.keys.toSet(),
      readAllSourcesFromFilesystem: true,
    );

    expect(coreNames, exported);
  });

  test('Models may have the names that generated code writes', () async {
    final build = await Build.of({
      'lib/names.dart': [
        for (final name in _names)
          'class $name { final int id; $name(this.id); }',
      ].join('\n'),
      // Declares names that no Model of it has.
      'lib/node.dart': '''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

const override = 0;

class Iterable {}

class Node {
  final String name;
  final int? size;
  final Node? next;
  final Set<String> tags;
  @Fake.oneOf([Duration(days: 1)])
  final List<Duration> waits;

  Node({
    required this.name,
    required this.tags,
    required this.waits,
    this.size,
    this.next,
  });

  Map<String, dynamic> toJson() => {'name': name};
}
''',
      'test/fixtures.dart':
          '''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:a/names.dart' as names;
import 'package:a/node.dart' as node;

@FixtureFor(node.Node)
${_names.map((name) => '@FixtureFor(names.$name)').join('\n')}
void fixtures() {}
''',
    });

    final output = await build.run('''
  final node = NodeFixture.factory().having(name: 'n').make();
  print('\${node.name} \${node.tags.length} \${node.next?.next}');
${_names.map((name) => '  ${name}Fixture.factory().having(id: 1).make();').join('\n')}
''');

    expect(output, 'n 3 null');
  });

  test('a Model may be named as a declaration of the generated file', () async {
    final build = await Build.of({
      'lib/model.dart': '''
class Dog {
  final DogHaving toy;

  Dog(this.toy);
}

class DogHaving {
  final int id;

  DogHaving(this.id);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Dog)']),
    });

    await build.run('  DogFixture.factory().having().make();');
  });

  test('Models whose generated declarations clash are rejected', () async {
    final build = await Build.of({
      'lib/model.dart': '''
class Dog {
  final int id;

  Dog(this.id);
}

class DogFixture {
  final int id;

  DogFixture(this.id);
}
''',
      'test/fixtures.dart': fixtures(
        ['model.dart'],
        ['@FixtureFor(Dog)', '@FixtureFor(DogFixture)'],
      ),
    });

    expect(build.errors, contains('DogFixtureHaving'));
  });
}
