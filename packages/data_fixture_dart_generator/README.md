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

A name is recognised when the whole of it, or its last words, are a known one, possibly in the plural: `userEmail` and `emails` hold email addresses, `billingCity` a city. `name`, `title` and `address` count only as the whole name, so `fileName` and `ipAddress` are just strings. Letters are not compared: `county` is not a country.

## Complete Fixtures

- Lists and sets have 3 elements. `@Fake.count(5)` changes that, and an annotation such as `@Fake.city()` chooses each element.
- Maps are empty.
- Enums get a random constant.
- Nullable fields are filled. `@Fake.nullable(probability: 0.3)` makes one `null` now and then, the same way for the same Seed.
- A field of a type with no value, such as `Uri`, is an error that names it, also when it is nullable: `@Fake.oneOf([null])` leaves it `null`.

A set has exactly the asked number of elements, so duplicates are drawn again. When its type has only a few values (`bool`, an enum, `@Fake.oneOf`), it takes them all if they are fewer than 3, and asking `@Fake.count` for more is an error. For any other type with too few values, such as `@Fake.integer(min: 1, max: 2)`, building the Fixture throws a `StateError`.

## Recursive Models

While a Model is being built, the fields that lead back to it end the recursion: a nullable one is `null` and a list or a set is empty, also through other Models. This holds from whichever Factory you start. A cycle with no such field is an error that names its Models.

## Set fields with having

`having` sets the fields that matter to one test. The others keep their generated values, and the Model needs no `copyWith`:

```dart
final rex = DogFixture.factory().having(name: 'Rex', age: 20).make();
final unborn = DogFixture.factory().having(born: null).makeJson();
```

It has a typed parameter for each parameter of the constructor, keeps the JSON of a JSON Factory, and can be chained and used in Traits:

```dart
extension DogTraits on FixtureFactory<Dog> {
  FixtureFactory<Dog> old() => having(age: 20);
}
```

`having` rebuilds the Model from its fields. When a constructor parameter has no readable field with the same name and type, the Model gets no `having`: the build warns about it and still writes the Factory.

## Maintenance

The Fake annotations of `data_fixture_dart_annotations` are written from the API of `dart_faker`. After updating it, run this here and commit the result; CI fails when they are out of date:

```sh
dart run tool/generate_fake_annotations.dart
```
