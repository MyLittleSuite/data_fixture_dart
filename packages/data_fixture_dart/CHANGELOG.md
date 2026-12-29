## 4.0.0

A breaking release. 3.x builders that declare `[int index = 0]` still compile, but the direct forms throw an `ArgumentError` for them: use `indexed`. See the [migration guide](https://docs.page/MyLittleSuite/data_fixture_dart/migration).

* Replaced `faker` with `dart_faker`: one Seed reproduces a whole object graph, and `FixtureFactory.onSeed` reports it.
* `redefine` returns a Factory, so Traits are extensions that can be chained.
* Method names follow one rule: `make`, `makeMany`, `makeJson`, `makeManyJson`, `makeWithJson`, `makeManyWithJson`, `makeJsonFrom`, `makeManyJsonFrom`.
* The Index is passed only to the `indexed` builders, and the Model and its JSON share it.
* Added `redefineJson` to change the JSON alone.
* Added `redefine.sequence`, which gives each Fixture the next value of a list and starts over at the end.
* Added `using(faker)`, which gives a Factory that draws from that Faker. Nested factories inherit the Faker of the Root factory.
* Removed `FixtureTuple`, `growableList` and the `faker` parameter of `define` and `redefine`.
* Requires Dart 3.0.

## 3.0.0

* Exposed index for makeMany.
* Add option to pass custom Faker instance to `define` and/or `redefine` as an optional parameter.

## 2.2.0
* Remove Flutter as a direct dependency. The package can now be used also in a Dart project.
* Update unit tests to work with pure Dart
* Update Github workflow to work with pure Dart.
* Remove some redundant importing in json_fixture_factory.dart
* Update publish.sh to work with pure Dart.
* Remove any `fvm` references from the README.md

## 2.1.0
* Refactor typedef builders.
* Now FixtureDefinition and JsonFixtureDefinitionBuilder are abstract types.

## 2.0.0
Migration to null safety (Flutter 2.0.0)

## 1.0.0
Hello world!
