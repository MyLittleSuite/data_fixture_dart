# data_fixture_dart

![data_fixture_dart_ci](https://github.com/MyLittleSuite/data_fixture_dart/workflows/Dart%20CI/badge.svg)
[![Pub](https://img.shields.io/pub/v/data_fixture_dart.svg)](https://pub.dev/packages/data_fixture_dart)
[![Docs](https://img.shields.io/badge/Docs-docs.page-4f46e5)](https://docs.page/MyLittleSuite/data_fixture_dart)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](https://opensource.org/licenses/MIT)
[![contributions welcome](https://img.shields.io/badge/contributions-welcome-brightgreen.svg?style=flat)](https://github.com/dwyl/esta/issues)

Create data models easily, with no headache.

> This README describes 4.0, whose packages are at `4.0.0-dev.1` in the repository. Until pub.dev lists a stable 4.0.0, `dart pub add` gets 3.0.0.

The full documentation is on [docs.page](https://docs.page/MyLittleSuite/data_fixture_dart).

## Which package to add

| Package | Add it to | Dart |
| --- | --- | --- |
| `data_fixture_dart` | `dev_dependencies` | 3.0 or later |
| `data_fixture_dart_annotations` | `dependencies` | 3.0 or later |
| `data_fixture_dart_generator` | `dev_dependencies` | 3.13 or later |

This package is enough to write Factories by hand. Add the other two to
[generate them](https://docs.page/MyLittleSuite/data_fixture_dart/generator/setup).

## Usage

A Factory gives the Definition of a Model, built from fake values of
[dart_faker](https://pub.dev/packages/dart_faker). For the JSON, it extends
`JsonFixtureFactory`.

```dart
import 'package:data_fixture_dart/data_fixture_dart.dart';

extension DogFixture on Dog {
  static JsonFixtureFactory<Dog> factory() => _DogFixtureFactory();
}

class _DogFixtureFactory extends JsonFixtureFactory<Dog> {
  @override
  FixtureDefinition<Dog> definition() => define.indexed(
        (faker, index) => Dog(
          id: index,
          name: faker.person.firstName(),
          age: faker.integer(min: 1, max: 15),
        ),
      );

  @override
  JsonFixtureDefinition<Dog> jsonDefinition() => defineJson(
        (dog) => {'id': dog.id, 'name': dog.name, 'age': dog.age},
      );
}

// Traits can be chained.
extension DogTraits on JsonFixtureFactory<Dog> {
  JsonFixtureFactory<Dog> old() =>
      redefine((dog) => Dog(id: dog.id, name: dog.name, age: 20));

  JsonFixtureFactory<Dog> withoutName() =>
      redefineJson((json) => json..remove('name'));
}
```

```dart
DogFixture.factory().make(); // one dog
DogFixture.factory().old().makeMany(3); // three old dogs
DogFixture.factory().old().withoutName().makeJson();
DogFixture.factory().using(Faker(seed: 42)).make(); // the same dog every time
```

## Documentation

- [Getting started](https://docs.page/MyLittleSuite/data_fixture_dart/getting-started)
- [Migrating from 3.x](https://docs.page/MyLittleSuite/data_fixture_dart/migration)
- [Traits](https://docs.page/MyLittleSuite/data_fixture_dart/guides/traits), [JSON](https://docs.page/MyLittleSuite/data_fixture_dart/guides/json), [Seeds and uniqueness](https://docs.page/MyLittleSuite/data_fixture_dart/guides/seeds-and-uniqueness)
- [API](https://docs.page/MyLittleSuite/data_fixture_dart/reference)

## Contributing

data_fixture_dart is an open source project, so feel free to contribute.
You can open an issue for problems or suggestions, and you can propose your own fixes by opening a pull request with the changes.

## Testing

Run these commands from the root of the repository:

```shell
cd packages/data_fixture_dart
dart pub get
dart test
```
