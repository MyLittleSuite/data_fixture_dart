import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

import 'models/dog.dart';

void main() {
  test('the Model and its JSON have the same Index', () {
    final results = _PositionFactory().makeManyWithJson(3);

    expect(results.map((result) => result.$1), [0, 1, 2]);
    expect(results.map((result) => result.$2), [
      {'model': 0, 'index': 0},
      {'model': 1, 'index': 1},
      {'model': 2, 'index': 2},
    ]);
    expect(_PositionFactory().makeManyJson(3), [
      {'model': 0, 'index': 0},
      {'model': 1, 'index': 1},
      {'model': 2, 'index': 2},
    ]);
  });

  test('makeWithJson returns the record of a Model and its JSON', () {
    final (Dog dog, Map<String, dynamic> json) =
        DogFixture.factory().makeWithJson();

    expect(json, {'id': dog.id, 'name': dog.name, 'age': dog.age});
  });

  test('equal Models in a list have different Indexes', () {
    final results = _PositionFactory().makeManyJsonFrom([7, 7, 7]);

    expect(results.map((json) => json['index']), [0, 1, 2]);
  });

  test('redefineJson changes only the JSON', () {
    final dogs = DogFixture.factory()
        .redefineJson((json) => json..remove('name'))
        .redefineJson((json) => json..['age'] = 'old');

    final (dog, json) = dogs.makeWithJson();

    expect(dog.name, isNotEmpty);
    expect(dog.age, isA<int>());
    expect(json, {'id': 0, 'age': 'old'});
    expect(dogs.make().name, isNotEmpty);
  });

  test('redefineJson.indexed receives the Index', () {
    final positions = _PositionFactory().redefineJson.indexed(
          (json, index) => json..['changed'] = index,
        );

    expect(positions.makeManyJson(2).map((json) => json['changed']), [0, 1]);
    expect(
      positions.makeManyJsonFrom([7, 7]).map((json) => json['changed']),
      [0, 1],
    );
  });

  test('redefineJson changes apply in the order they are chained', () {
    final names = _ConstantFactory()
        .redefineJson((json) => json..['name'] = '${json['name']}a')
        .redefineJson((json) => json..['name'] = '${json['name']}b');

    expect(names.makeJson()['name'], 'Rexab');
  });

  test('redefineJson leaves its Factory unchanged', () {
    final dogs = DogFixture.factory();

    dogs.redefineJson((json) => json..remove('name'));

    expect(dogs.makeJson(), contains('name'));
  });

  test('redefineJson may change the map of a constant JSON definition', () {
    final names = _ConstantFactory().redefineJson((json) => json..['age'] = 1);

    expect(names.makeJson(), {'name': 'Rex', 'age': 1});
    expect(names.makeJson(), {'name': 'Rex', 'age': 1});
  });

  test('redefine and redefineJson both apply, in either order', () {
    final dogs = DogFixture.factory();
    final jsonFirst = dogs.redefineJson((json) => json..remove('name')).old();
    final modelFirst = dogs.old().redefineJson((json) => json..remove('name'));

    for (final factory in [jsonFirst, modelFirst]) {
      final (dog, json) = factory.makeWithJson();

      expect(dog.age, 20);
      expect(json, {'id': 0, 'age': 20});
    }
  });

  test('JSON of an existing Model reflects redefineJson and not redefine', () {
    final dog = Dog(id: 3, name: 'Rex', age: 1);
    final dogs =
        DogFixture.factory().old().redefineJson((json) => json..remove('name'));

    expect(dogs.makeJsonFrom(dog), {'id': 3, 'age': 1});
    expect(dogs.makeManyJsonFrom([dog]), [
      {'id': 3, 'age': 1},
    ]);
  });

  test('a Factory changed only in its JSON shares the Faker of its source', () {
    // There are only twelve month names, so any repetition would show.
    final months = _Months();
    final changed = months.redefineJson((json) => json);

    final values = [...months.makeMany(6), ...changed.makeMany(6)];

    expect(values.toSet(), hasLength(12));
  });
}

/// Its Model is its Index.
class _PositionFactory extends JsonFixtureFactory<int> {
  @override
  FixtureDefinition<int> definition() => define.indexed((_, index) => index);

  @override
  JsonFixtureDefinition<int> jsonDefinition() =>
      defineJson.indexed((model, index) => {'model': model, 'index': index});
}

class _ConstantFactory extends JsonFixtureFactory<String> {
  @override
  FixtureDefinition<String> definition() => define((_) => 'Rex');

  @override
  JsonFixtureDefinition<String> jsonDefinition() =>
      defineJson((_) => const <String, String>{'name': 'Rex'});
}

class _Months extends JsonFixtureFactory<String> {
  @override
  FixtureDefinition<String> definition() =>
      define((faker) => faker.unique.date.monthName());

  @override
  JsonFixtureDefinition<String> jsonDefinition() =>
      defineJson((month) => {'month': month});
}
