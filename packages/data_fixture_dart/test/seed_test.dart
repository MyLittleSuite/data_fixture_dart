import 'dart:async';
import 'dart:io';

import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

import 'models/company.dart';
import 'models/dog.dart';

void main() {
  final seeds = <(Type, int)>[];

  setUp(
      () => FixtureFactory.onSeed = (model, seed) => seeds.add((model, seed)));
  tearDown(() {
    FixtureFactory.onSeed = null;
    seeds.clear();
  });

  test('the observer runs when a Root factory creates its Faker', () {
    final factory = DogFixture.factory();
    expect(seeds, isEmpty);

    factory.make();
    factory.make();
    factory.makeMany(3);

    expect(seeds.map((seen) => seen.$1), [Dog]);
  });

  test('each Root factory reports its own Model type and Seed', () {
    DogFixture.factory().make();
    CompanyFixture.factory().make();

    // The people and dogs of the company are built by Nested factories.
    expect(seeds.map((seen) => seen.$1), [Dog, Company]);
    expect(seeds.first.$2, isNot(seeds.last.$2));
  });

  test('a Nested factory in a JSON definition is not reported', () {
    CompanyFixture.factory().makeSingleWithJsonObject();
    CompanyFixture.factory().makeJsonArray(2);

    expect(seeds.map((seen) => seen.$1), [Company, Company]);
  });

  test('a Faker passed to using is not reported', () {
    DogFixture.factory().using(Faker(seed: 42)).makeJsonObject();
    CompanyFixture.factory().using(Faker(seed: 42)).make();

    expect(seeds, isEmpty);
  });

  test('a Redefinition of a Factory that has a Faker is not reported', () {
    final factory = DogFixture.factory()..make();

    factory.redefine((dog) => dog).make();
    factory.old().makeJsonObject();

    expect(seeds, hasLength(1));
  });

  test('a Factory derived through chained Traits is not reported again', () {
    final factory = DogFixture.factory()..make();

    final derived = factory.old().named('Rex');
    derived.make();
    derived.makeManyWithJsonArray(2);

    expect(seeds, hasLength(1));
  });

  test('the reported Seed, passed to using, gives the same values', () {
    Map<String, dynamic> json(Company company) =>
        CompanyFixture.factory().makeJsonObjectFromSingle(company);

    final factory = CompanyFixture.factory();
    final first = factory.make();
    final second = factory.make();
    final seed = seeds.first.$2;

    final replay = CompanyFixture.factory().using(Faker(seed: seed));

    expect(json(replay.make()), json(first));
    expect(json(replay.make()), json(second));
  });

  test('an observer that uses the same Factory is not called again', () {
    final factory = DogFixture.factory();
    var calls = 0;
    FixtureFactory.onSeed = (_, __) {
      calls++;
      factory.make();
    };

    factory.make();

    expect(calls, 1);
  });

  test('with no observer set, nothing is printed', () {
    FixtureFactory.onSeed = null;
    final printed = <String>[];

    runZoned(
      () => CompanyFixture.factory().makeSingleWithJsonObject(),
      zoneSpecification: ZoneSpecification(
        print: (_, __, ___, line) => printed.add(line),
      ),
    );

    expect(printed, isEmpty);
  });

  test('with the documented setup, only a failed test shows its Seed',
      () async {
    // Running the file directly works with every Dart VM executable.
    final run = await Process.run(
      Platform.resolvedExecutable,
      ['--enable-asserts', 'test/seed_setup/replay_example.dart'],
    );
    final output = '${run.stdout}';
    final seed = RegExp(r'Dog: seed (\d+)').allMatches(output).toList();
    expect(run.exitCode, isNot(0), reason: output);
    expect(seed, hasLength(1), reason: output);

    final dog = DogFixture.factory()
        .using(Faker(seed: int.parse(seed.single.group(1)!)))
        .make();
    expect(output, contains('${dog.name}, ${dog.age}'));
  });
}
