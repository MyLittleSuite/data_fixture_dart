import 'package:test/test.dart';

import 'support/build.dart';

const _dog = '''
class Dog {
  final String name;
  final int age;

  Dog(this.name, [this.age = 1]);

  Dog.puppy({required this.name}) : age = 0;

  factory Dog.old(String name) => Dog(name, 20);
}
''';

Future<Build> _build(List<String> annotations, {String model = _dog}) =>
    Build.of({
      'lib/dog.dart': model,
      'test/fixtures.dart': fixtures(['dog.dart'], annotations),
    });

void main() {
  for (final (constructor, ages) in [
    ('', 'true'),
    (", constructor: 'puppy'", '0'),
    (", constructor: 'old'", '20'),
  ]) {
    test('@FixtureFor(Dog$constructor) builds with that constructor', () async {
      final build = await _build(['@FixtureFor(Dog$constructor)']);

      final output = await build.run('''
  final dog = DogFixture.factory().make();
  print(${ages == 'true' ? 'dog.age >= 0' : 'dog.age'});
''');

      expect(output, ages);
    });
  }

  test('a hand-written Trait works on a Generated factory', () async {
    final build = await Build.of({
      'lib/dog.dart': _dog,
      'lib/traits.dart': '''
import 'package:data_fixture_dart/data_fixture_dart.dart';

import 'dog.dart';

extension DogTraits on FixtureFactory<Dog> {
  FixtureFactory<Dog> named(String name) =>
      redefine((dog) => Dog(name, dog.age));
}
''',
      'test/fixtures.dart': fixtures(['dog.dart'], ['@FixtureFor(Dog)']),
    });

    final output = await build.run(
      "  print(DogFixture.factory().named('Rex').make().name);",
      imports: ['traits.dart'],
    );

    expect(output, 'Rex');
  });

  test('a Model of the test folder is imported by relative path', () async {
    final build = await Build.of({
      'test/models/cat.dart': '''
class Cat {
  final String name;

  Cat(this.name);
}
''',
      'test/fixtures.dart': '''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'models/cat.dart';

@FixtureFor(Cat)
void fixtures() {}
''',
    });

    expect(build.generated, contains("import 'models/cat.dart';"));
    await build.run('  CatFixture.factory().make();');
  });

  for (final (annotations, model, message) in [
    (['@FixtureFor(Dog)', '@FixtureFor(Dog)'], _dog, 'listed twice'),
    (
      ["@FixtureFor(Dog, constructor: 'missing')"],
      _dog,
      'no public constructor "missing"',
    ),
    (
      ['@FixtureFor(Dog)'],
      'class Dog { Dog.a(); Dog.b(); }',
      'no unnamed constructor',
    ),
    (['@FixtureFor(Dog)'], 'abstract class Dog {}', 'Dog is abstract'),
    (['@FixtureFor(Dog)'], 'enum Dog { rex }', 'needs a class'),
  ]) {
    test('is an error: $message', () async {
      final build = await _build(annotations, model: model);

      expect(build.errors, contains(message));
    });
  }
}
