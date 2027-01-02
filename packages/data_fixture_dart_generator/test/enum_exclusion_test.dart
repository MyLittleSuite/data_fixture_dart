import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

const _enums = '''
enum Deck { fibonacci, classic, @Fake.never() unknown }

enum Status { open, voting, closed }
''';

Future<Build> _build(String model) => Build.of({
  'lib/model.dart': '$_annotations\n$_enums\n$model',
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
});

Future<String> _errors(String field) async => (await _build('''
class Model {
  $field;

  Model(this.value);
}
''')).errors;

void main() {
  test('a never constant is not generated', () async {
    final build = await _build('''
class Model {
  final Deck deck;
  final Deck? maybe;
  final List<Deck> list;
  final Set<Deck> set;
  final List<List<Deck>> nested;

  Model(this.deck, this.maybe, this.list, this.set, this.nested);
}
''');

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(100);
  final seen = {
    for (final model in models) ...[
      model.deck,
      model.maybe!,
      ...model.list,
      ...model.set,
      ...model.nested.expand((decks) => decks),
    ],
  };
  print(seen.map((deck) => deck.name).toList()..sort());
  print(models.map((model) => model.set.length).toSet());
''');

    expect(output, '[classic, fibonacci]\n{2}');
  });

  test('oneOf and having may use a never constant', () async {
    final build = await _build('''
class Model {
  @Fake.oneOf([Deck.unknown])
  final Deck deck;
  final Deck other;

  Model(this.deck, this.other);
}
''');

    final output = await build.run(
      '''
  final model = ModelFixture.factory().having(other: Deck.unknown).make();
  print('\${model.deck.name} \${model.other.name}');
''',
      imports: ['model.dart'],
    );

    expect(output, 'unknown unknown');
  });

  test('except leaves out constants, in addition to never', () async {
    final build = await _build('''
class Model {
  @Fake.except([Status.closed])
  final Status status;

  @Fake.except([Deck.classic])
  final Set<Deck> decks;

  @Fake.count(2)
  @Fake.except([Status.open])
  final List<Status>? statuses;

  Model(this.status, this.decks, this.statuses);
}
''');

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(100);
  print(models.map((m) => m.status.name).toSet().toList()..sort());
  print(models.expand((m) => m.decks).map((d) => d.name).toSet());
  print(models.expand((m) => m.statuses!).map((s) => s.name).toSet().toList()..sort());
''');

    expect(output, '[open, voting]\n{fibonacci}\n[closed, voting]');
  });

  test('except reads enums of other libraries and super parameters', () async {
    final build = await Build.of({
      'lib/status.dart': 'enum Status { open, closed }',
      'lib/base.dart':
          '''
$_annotations
import 'status.dart';

class Base {
  @Fake.except([Status.closed])
  final Status status;

  Base(this.status);
}
''',
      'lib/model.dart': '''
import 'base.dart';

class Model extends Base {
  Model(super.status);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  print(ModelFixture.factory().makeMany(50).map((m) => m.status.name).toSet());
''');

    expect(output, '{open}');
  });

  test('a sealed Factory never picks a never constant', () async {
    final build = await Build.of({
      'lib/model.dart':
          '''
$_annotations

sealed class Model {}

enum Fixed implements Model { one, @Fake.never() two }
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  print(ModelFixture.factory().makeMany(50).toSet());
''');

    expect(output, '{Fixed.one}');
  });

  test('a permitted private constant is still generated', () async {
    final build = await Build.of({
      'lib/model.dart':
          '''
$_annotations

// Named as a class of the core, so the Factory imports it with a prefix.
enum Define { _valid, open, @Fake.never() unknown }

class Model {
  final Define status;
  final Set<Define> statuses;

  @Fake.nameOf(Define)
  final String name;

  Model(this.status, this.statuses, this.name);
}

sealed class Parent {}

enum Fixed implements Parent { _one, @Fake.never() two }
''',
      'test/fixtures.dart': fixtures(
        ['model.dart'],
        ['@FixtureFor(Model)', '@FixtureFor(Parent)'],
      ),
    });

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(100);
  print(models.map((m) => m.status.name).toSet().toList()..sort());
  print(models.map((m) => m.statuses.length).toSet());
  print(models.map((m) => m.name).toSet().toList()..sort());
  print(ParentFixture.factory().makeMany(5).toSet());
''');

    expect(output, '[_valid, open]\n{2}\n[_valid, open]\n{Fixed._one}');
  });

  test('excluding every constant is an error', () async {
    expect(
      await _errors(
        '@Fake.except([Deck.fibonacci, Deck.classic]) final Deck value',
      ),
      contains(
        'Every constant of Deck is excluded, so there is none for the field '
        '"value" of Model.',
      ),
    );

    final sealed = await Build.of({
      'lib/model.dart':
          '''
$_annotations

sealed class Model {}

enum Fixed implements Model { @Fake.never() one }
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    expect(
      sealed.errors,
      contains(
        'Every constant of Fixed is excluded, so there is none for Model.',
      ),
    );
  });

  test('except with a value of another type is an error', () async {
    expect(
      await _errors('@Fake.except([Status.open]) final Deck value'),
      contains(
        'The annotation @Fake.except of the field "value" of Model has the '
        'constant Status.open, which is not a constant of Deck.',
      ),
    );
  });

  test('except with oneOf is an error', () async {
    expect(
      await _errors(
        '@Fake.except([Deck.classic]) @Fake.oneOf([Deck.classic]) '
        'final Deck value',
      ),
      contains('cannot be combined with @Fake.oneOf'),
    );
  });

  test('except where no enum is generated is an error', () async {
    for (final field in ['String value', 'int value', 'Map<Deck, int> value']) {
      expect(
        await _errors('@Fake.except([Deck.classic]) final $field'),
        contains('has no enum to leave constants out of'),
        reason: field,
      );
    }
  });

  test('never elsewhere than on an enum constant is an error', () async {
    const message = 'can only be put on an enum constant';

    expect(await _errors('@Fake.never() final Deck value'), contains(message));

    for (final declaration in [
      '@Fake.never() class Model {}',
      'class Model { final Colour colour; Model(this.colour); }\n'
          '@Fake.never() enum Colour { red }',
    ]) {
      expect(
        (await _build(declaration)).errors,
        contains(message),
        reason: declaration,
      );
    }
  });
}
