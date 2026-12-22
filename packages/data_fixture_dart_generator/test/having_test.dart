import 'package:test/test.dart';

import 'support/build.dart';

const _dog = '''
class Dog {
  final int id;
  final String name;
  final int age;
  final DateTime? born;

  Dog({required this.id, required this.name, required this.age, this.born});

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'age': age, 'born': born?.year};
}
''';

Future<Build> _dogs() => Build.of({
  'lib/dog.dart': _dog,
  'test/fixtures.dart': fixtures(['dog.dart'], ['@FixtureFor(Dog)']),
});

void main() {
  test(
    'having sets the passed fields and keeps the generated others',
    () async {
      final build = await _dogs();

      final output = await build.run('''
  final plain = DogFixture.factory().using(Faker(seed: 1)).make();
  final rex = DogFixture.factory().using(Faker(seed: 1)).having(name: 'Rex').make();
  print('\${rex.name} \${rex.id == plain.id} \${rex.age == plain.age}');
''');

      expect(output, 'Rex true true');
    },
  );

  test('null sets a nullable field to null', () async {
    final build = await _dogs();

    final output = await build.run('''
  final born = DogFixture.factory().having(born: DateTime(2020));
  print(born.make().born?.year);
  print(born.having(born: null).make().born);
''');

    expect(output, '2020\nnull');
  });

  test('it does not compile with null on a non-nullable field', () async {
    final build = await _dogs();

    final errors = await build.compileErrors(
      '  DogFixture.factory().having(name: null);',
    );

    expect(errors, contains("'Null' can't be assigned"));
  });

  test('it does not compile with a value of another type', () async {
    final build = await _dogs();

    final errors = await build.compileErrors(
      "  DogFixture.factory().having(age: 'old');",
    );

    expect(errors, contains("'String' can't be assigned"));
  });

  test(
    'it keeps JSON, which shows the change, and chains with Traits',
    () async {
      final build = await Build.of({
        'lib/dog.dart': _dog,
        'test/traits.dart': '''
import 'package:data_fixture_dart/data_fixture_dart.dart';

import 'package:a/dog.dart';

import 'fixtures.fixture.dart';

extension DogTraits on FixtureFactory<Dog> {
  FixtureFactory<Dog> old() => having(age: 20);
}

extension JsonDogTraits on JsonFixtureFactory<Dog> {
  JsonFixtureFactory<Dog> puppy() => having(age: 1);
  JsonFixtureFactory<Dog> withoutBorn() =>
      redefineJson((json) => json..remove('born'));
}
''',
        'test/fixtures.dart': fixtures(['dog.dart'], ['@FixtureFor(Dog)']),
      });

      final output = await build.run(
        '''
  final dogs = DogFixture.factory()
      .withoutBorn()
      .having(name: 'Rex')
      .puppy()
      .having(age: 2);
  final (dog, json) = dogs.makeWithJson();
  print('\${dog.name} \${dog.age} \${json['name']} \${json['age']}');
  print(json.containsKey('born'));
  print(DogFixture.factory().old().make().age);
  print(dogs.old().make().age);
  print(DogFixture.factory().having(name: 'Fido').puppy().makeJson()['age']);
''',
        imports: ['test/traits.dart'],
      );

      expect(output, 'Rex 2 Rex 2\nfalse\n20\n20\n1');
    },
  );

  test(
    'a hand-written JSON Factory of a Model without JSON keeps it',
    () async {
      final build = await Build.of({
        'lib/tag.dart': '''
class Tag {
  final String label;

  Tag(this.label);
}
''',
        'lib/factory.dart': '''
import 'package:data_fixture_dart/data_fixture_dart.dart';

import 'tag.dart';

class TagJsonFactory extends JsonFixtureFactory<Tag> {
  @override
  FixtureDefinition<Tag> definition() => define((_) => Tag('a'));

  @override
  JsonFixtureDefinition<Tag> jsonDefinition() =>
      defineJson((tag) => {'label': tag.label});
}
''',
        'test/fixtures.dart': fixtures(['tag.dart'], ['@FixtureFor(Tag)']),
      });

      final output = await build.run(
        '''
  print(TagJsonFactory().having(label: 'b').makeJson());
  print(TagFixture.factory().having(label: 'c').make().label);
''',
        imports: ['factory.dart'],
      );

      expect(output, '{label: b}\nc');
    },
  );

  test('parameters of any type and name can be set', () async {
    final build = await Build.of({
      'lib/kind.dart': '''
export 'dart:typed_data';

class Extra {}

enum Flag { on, off }

typedef Scores = Map<Flag, int>;

abstract class Named {
  String get inherited;
}
''',
      'lib/odd.dart': '''
import 'dart:typed_data';

import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'kind.dart';

class Base implements Named {
  Base(this.inherited);

  @override
  final String inherited;
}

class Odd extends Base {
  final int make;
  final String redefine;
  final String model;
  final List<String> using;
  final Set<int> definition;
  final Map<String, Extra> extras;
  final Scores scores;
  @Fake.oneOf([null])
  final Uint8List? bytes;
  @Fake.oneOf([null])
  final (int, {String label})? record;
  @Fake.oneOf([null])
  final void Function(Flag flag, {required int times})? callback;
  @Fake.oneOf([null])
  final Object? anything;

  Odd(
    this.make,
    String inherited, {
    required this.redefine,
    required this.model,
    required this.using,
    required this.definition,
    required this.extras,
    required this.scores,
    this.bytes,
    this.record,
    this.callback,
    this.anything,
  }) : super(inherited);
}
''',
      'test/fixtures.dart': fixtures(['odd.dart'], ['@FixtureFor(Odd)']),
    });
    expect(build.warnings, isEmpty);

    final output = await build.run(
      '''
  final odd = OddFixture.factory().having(
    make: 7,
    inherited: 'i',
    redefine: 'r',
    model: 'm',
    using: ['u'],
    definition: {1},
    extras: {'e': Extra()},
    scores: {Flag.on: 1},
    bytes: Uint8List(2),
    record: (1, label: 'l'),
    callback: (flag, {required times}) {},
    anything: const Object(),
  ).having().make();
  print([odd.make, odd.inherited, odd.redefine, odd.model, odd.using,
      odd.definition, odd.extras.keys, odd.scores, odd.bytes, odd.record,
      odd.callback != null, odd.anything != null].join(' '));
''',
      imports: ['kind.dart'],
    );

    expect(output, startsWith('7 i r m [u] {1} (e) {Flag.on: 1} [0, 0]'));
    expect(output, endsWith('true true'));
  });

  test('a parameter with no readable field leaves having out', () async {
    final build = await Build.of({
      'lib/secret.dart': '''
class Secret {
  final String _code;

  Secret({required String code}) : _code = code;
}

class Vault {
  final int size;
  final Secret secret;

  Vault({required String size, required this.secret})
      : size = size.length;
}
''',
      'test/fixtures.dart': fixtures(['secret.dart'], ['@FixtureFor(Vault)']),
    });

    expect(
      build.warnings,
      allOf(
        contains('Secret gets no `having`'),
        contains('"code"'),
        contains('Vault gets no `having`'),
        contains('"size"'),
      ),
    );
    expect(build.generated, isNot(contains('having')));
    await build.run('''
  VaultFixture.factory().make();
  SecretFixture.factory().make();
''');
  });

  test(
    'a Model without having does not take that of the Model it extends',
    () async {
      final build = await Build.of({
        'lib/model.dart': '''
class Dog {
  final String name;

  Dog({required this.name});

  Map<String, dynamic> toJson() => {'name': name};
}

class Puppy extends Dog {
  Puppy({required String nick}) : super(name: nick);
}

sealed class Animal {}

class Cat extends Animal {
  final String name;

  Cat({required this.name});
}

class Kitten extends Cat {
  Kitten({required String nick}) : super(name: nick);
}
''',
        'test/fixtures.dart': fixtures(
          ['model.dart'],
          [
            '@FixtureFor(Dog)',
            '@FixtureFor(Puppy)',
            '@FixtureFor(Animal)',
            '@FixtureFor(Kitten)',
          ],
        ),
      });
      expect(
        build.warnings,
        allOf(
          contains('Puppy gets no `having`'),
          contains('Kitten gets no `having`'),
        ),
      );

      for (final call in [
        "PuppyFixture.factory().having(name: 'x')",
        "PuppyFixture.factory().redefine((puppy) => puppy).having(name: 'x')",
        "KittenFixture.factory().having(name: 'x')",
      ]) {
        final errors = await build.compileErrors('  $call;');

        expect(errors, contains("'having' isn't a function"), reason: call);
      }
      final output = await build.run(
        "  print(DogFixture.factory().having(name: 'Rex').make().name);",
      );

      expect(output, 'Rex');
    },
  );

  test('nor that of a Model it extends from another file', () async {
    final build = await Build.of({
      'lib/dog.dart': _dog,
      'lib/puppy.dart': '''
import 'dog.dart';

class Puppy extends Dog {
  Puppy({required String nick}) : super(id: 0, name: nick, age: 0);
}
''',
      // Stands for the generated file that lists Dog.
      'test/other.dart': '''
import 'package:a/dog.dart';
import 'package:data_fixture_dart/data_fixture_dart.dart';

extension OtherHaving on FixtureFactory<Dog> {
  void having({String? name}) {}
}
''',
      'test/fixtures.dart': fixtures(['puppy.dart'], ['@FixtureFor(Puppy)']),
    });

    final errors = await build.compileErrors(
      "  PuppyFixture.factory().having(name: 'x');",
      imports: ['test/other.dart'],
    );

    expect(errors, contains("'having' isn't a function"));
  });
}
