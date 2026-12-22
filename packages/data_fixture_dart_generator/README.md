# data_fixture_dart_generator

Generates [data_fixture_dart](https://pub.dev/packages/data_fixture_dart) Factories from your Models. It requires Dart 3.13.

## Setup

```yaml
dependencies:
  data_fixture_dart_annotations: ^4.0.0-dev.1

dev_dependencies:
  data_fixture_dart: ^4.0.0-dev.1
  data_fixture_dart_generator: ^4.0.0-dev.1
  build_runner: ^2.17.2
```

## Use

List the Models in a file of the test folder:

```dart
// test/fixtures.dart
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:my_app/models/dog.dart';

@FixtureFor(Dog)
void fixtures() {}
```

Run `dart run build_runner build`, then use the Factories of `test/fixtures.fixture.dart`:

```dart
final dog = DogFixture.factory().make();
final dogs = DogFixture.factory().using(Faker(seed: 42)).makeMany(3);
```

- Values are inferred from the names and types of the constructor parameters, and an `int id` takes the Index.
- The Models nested in a listed one get their Factory too.
- A Model with `toJson` gets a JSON Factory, unless `@FixtureFor(Dog, hasJson: false)` says otherwise.
- `@FixtureFor(Dog, constructor: 'puppy')` chooses the constructor.
- A [Fake annotation](https://pub.dev/packages/data_fixture_dart_annotations) on a field, or on a constructor parameter, wins over the Inferred value. One whose value does not fit the type of the field is an error.
- Traits are written by hand, in an extension on `FixtureFactory<Dog>` or `JsonFixtureFactory<Dog>`.

For now, lists, sets and maps are empty and nullable fields without an annotation are `null`. A field of a type with no value, such as an enum, is an error that names it.

## Maintenance

The Fake annotations of `data_fixture_dart_annotations` are written from the API of `dart_faker`. After updating it, run this here and commit the result; CI fails when they are out of date:

```sh
dart run tool/generate_fake_annotations.dart
```
