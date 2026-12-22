import 'dart:math';

import 'package:dart_faker/locales/it_it.dart';
import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

import 'models/company.dart';
import 'models/person.dart';

void main() {
  // Three levels: a company, its employees and their dogs.
  Map<String, dynamic> graph(int seed) {
    final company = CompanyFixture.factory().using(Faker(seed: seed)).make();
    return CompanyFixture.factory().makeJsonObjectFromSingle(company);
  }

  test('the same Seed gives the same graph, Nested factories included', () {
    expect(graph(42), equals(graph(42)));
    expect(graph(42), isNot(equals(graph(43))));
  });

  test('the same Seed gives the same JSON', () {
    List<Map<String, dynamic>> json() =>
        CompanyFixture.factory().using(Faker(seed: 42)).makeJsonArray(2);

    expect(json(), equals(json()));
  });

  test('a Nested factory uses the Faker of its Root factory', () {
    final faker = Faker(seed: 42);
    final fakers = <Faker>[];
    final leaf = _Factory((inherited, _) => fakers..add(inherited));
    final middle = _Factory((_, __) => leaf.make());

    _Factory((_, __) => middle.make()).using(faker).make();

    expect(fakers, [same(faker)]);
  });

  test('a Nested factory in a JSON definition inherits the Faker too', () {
    final faker = Faker(seed: 42);
    final fakers = <Faker>[];
    final nested = _Factory((inherited, _) => fakers..add(inherited));
    final root = _JsonFactory(() => nested.make()).using(faker);

    root.makeJsonObject();
    root.makeJsonObjectFromSingle(0);

    expect(fakers, [same(faker), same(faker)]);
  });

  test('a Nested factory with its own Faker keeps it', () {
    final root = Faker(seed: 1);
    final own = Faker(seed: 2);
    final fakers = <Faker>[];
    final leaf = _Factory((faker, _) => fakers..add(faker));
    final withOwn = _Factory((faker, _) {
      fakers.add(faker);
      return leaf.make();
    }).using(own);

    _Factory((_, __) {
      withOwn.make();
      return leaf.make();
    }).using(root).make();

    expect(fakers, [same(own), same(own), same(root)]);
  });

  test('a Nested factory has its own Index', () {
    final children = _Factory((_, index) => index);
    final parents = _Factory((_, index) => [index, ...children.makeMany(2)]);

    expect(parents.makeMany(3), [
      [0, 0, 1],
      [1, 0, 1],
      [2, 0, 1],
    ]);
  });

  test('unique values do not repeat across factories and calls', () {
    // There are only twelve month names, so any repetition would show.
    final months = _Factory((faker, _) => faker.unique.date.monthName());
    final years = _Factory((faker, _) => [
          faker.unique.date.monthName(),
          ...months.makeMany(2),
        ]);

    final values = [
      ...years.make(),
      ...years.make(),
      ...years.make(),
      ...years.make(),
    ];

    expect(values.toSet(), hasLength(12));
    expect(years.make, throwsA(isA<UniqueExhaustedException>()));
  });

  test('a Redefinition shares the Faker of its Factory', () {
    final months = _Factory((faker, _) => faker.unique.date.monthName());
    final shouted = months.redefine((month, [_ = 0]) => month.toUpperCase());

    final values = [
      ...months.makeMany(6),
      ...shouted.makeMany(6).map((month) => month.toLowerCase()),
    ];

    expect(values.map((month) => month.toLowerCase()).toSet(), hasLength(12));
  });

  test('a Redefinition of a Factory with a chosen Faker draws from it', () {
    String value() => _Factory((faker, _) => faker.person.fullName())
        .using(Faker(seed: 42))
        .redefine((name, [_ = 0]) => name)
        .make();

    expect(value(), equals(value()));
  });

  test('two Root factories do not share a Faker', () {
    final fakers = <Faker>[];
    final first = _Factory((faker, _) => fakers..add(faker));
    final second = _Factory((faker, _) => fakers..add(faker));

    first.make();
    second.make();
    first.make();

    expect(fakers[0], isNot(same(fakers[1])));
    expect(fakers[0], same(fakers[2]));
  });

  test('a builder that throws does not leave its Faker behind', () {
    final failed = Faker(seed: 1);
    final failing = _Factory<int>((_, __) => throw StateError('broken'));
    expect(failing.using(failed).make, throwsStateError);

    final next = _Factory((faker, _) => faker).make();

    expect(next, isNot(same(failed)));
  });

  test('the Root Faker is back after a Nested builder throws', () {
    final root = Faker(seed: 1);
    final failing = _Factory<int>((_, __) => throw StateError('broken'))
        .using(Faker(seed: 2));
    final leaf = _Factory((faker, _) => faker);

    final after = _Factory((_, __) {
      expect(failing.make, throwsStateError);
      return leaf.make();
    }).using(root).make();

    expect(after, same(root));
  });

  test('a locale is chosen with using', () {
    final person =
        PersonFixture.factory().using(Faker(seed: 42, locale: itIt)).make();
    final expected = Faker(seed: 42, locale: itIt);

    // The builder of a person draws the first name first.
    expect(person.firstName, expected.person.firstName());
  });

  test('a Faker with a custom Random, which has no Seed, works', () {
    final faker = Faker(random: Random(1));

    final company = CompanyFixture.factory().using(faker).make();

    expect(faker.seed, isNull);
    expect(company.employees, hasLength(5));
  });
}

class _Factory<T> extends FixtureFactory<T> {
  _Factory(this._builder);

  final T Function(Faker faker, int index) _builder;

  @override
  FixtureDefinition<T> definition() => define.indexed(_builder);
}

class _JsonFactory extends JsonFixtureFactory<int> {
  _JsonFactory(this._onJson);

  final void Function() _onJson;

  @override
  FixtureDefinition<int> definition() => define((_) => 0);

  @override
  JsonFixtureDefinition<int> jsonDefinition() => defineJson((value, [_ = 0]) {
        _onJson();
        return {'value': value};
      });
}
