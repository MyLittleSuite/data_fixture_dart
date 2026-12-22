import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

import 'models/dog.dart';

void main() {
  test('chained Traits all apply', () {
    final dog = DogFixture.factory().old().named('Rex').make();

    expect(dog.age, 20);
    expect(dog.name, 'Rex');
  });

  test('Redefinitions apply in the order they are chained', () {
    final names = _NameFactory();

    expect(names.append('a').append('b').make(), 'ab');
    expect(names.append('b').append('a').make(), 'ba');
  });

  test('a Redefinition leaves its Factory unchanged', () {
    final names = _NameFactory();
    final appended = names.append('a');

    appended.append('b');
    appended.using(Faker(seed: 1));

    expect(names.make(), '');
    expect(appended.make(), 'a');
  });

  test('a derived Factory shares the Faker of its source', () {
    // There are only twelve month names, so any repetition would show.
    final months = _Months();
    final shouted = months.redefine((month) => month.toUpperCase());
    final indexed = shouted.redefine.indexed((month, _) => month);
    final inTurn = indexed.redefine.sequence([''], (month, _) => month);

    final values = [
      ...months.makeMany(3),
      ...shouted.makeMany(3),
      ...indexed.makeMany(3),
      ...inTurn.makeMany(3),
    ];

    expect(values.map((month) => month.toLowerCase()).toSet(), hasLength(12));
    expect(months.make, throwsA(isA<UniqueExhaustedException>()));
  });

  test('redefine.indexed receives the Index of the definition', () {
    final dogs = DogFixture.factory().redefine.indexed(
          (dog, index) => Dog(id: dog.id, name: '$index', age: dog.age),
        );

    for (final dog in dogs.makeMany(3)) {
      expect(dog.name, '${dog.id}');
    }
  });

  test('redefine.sequence gives values in turn and starts over', () {
    final names = _NameFactory()
        .redefine
        .sequence(['a', 'b'], (name, value) => '$name$value');

    expect(names.makeMany(5), ['a', 'b', 'a', 'b', 'a']);
  });

  test('redefine.sequence does not follow later changes to its list', () {
    final values = ['a'];
    final names = _NameFactory().redefine.sequence(values, (_, value) => value);

    values.clear();

    expect(names.make(), 'a');
  });

  test('redefine.sequence rejects an empty list', () {
    expect(
      () => _NameFactory().redefine.sequence(<String>[], (name, _) => name),
      throwsArgumentError,
    );
    expect(
      () => DogFixture.factory().redefine.sequence(<int>[], (dog, _) => dog),
      throwsArgumentError,
    );
  });

  test('every form of redefine keeps JSON', () {
    final dogs = DogFixture.factory()
        .old()
        .redefine
        .indexed((dog, _) => dog)
        .redefine
        .sequence(
      ['Rex', 'Fido'],
      (dog, name) => Dog(id: dog.id, name: name, age: dog.age),
    ).using(Faker(seed: 42));

    final results = dogs.makeManyWithJsonArray(2);

    expect(results.map((e) => e.json['name']), ['Rex', 'Fido']);
    expect(results.map((e) => e.json['age']), [20, 20]);
  });
}

class _NameFactory extends FixtureFactory<String> {
  @override
  FixtureDefinition<String> definition() => define((_) => '');
}

class _Months extends FixtureFactory<String> {
  @override
  FixtureDefinition<String> definition() =>
      define((faker) => faker.unique.date.monthName());
}

extension on FixtureFactory<String> {
  FixtureFactory<String> append(String suffix) =>
      redefine((name) => '$name$suffix');
}
