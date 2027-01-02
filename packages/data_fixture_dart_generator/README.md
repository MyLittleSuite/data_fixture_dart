# data_fixture_dart_generator

Generates [data_fixture_dart](https://pub.dev/packages/data_fixture_dart) Factories from your Models. It requires Dart 3.13.
The documentation is on [docs.page](https://docs.page/MyLittleSuite/data_fixture_dart/generator/setup).

## Setup

```yaml
dependencies:
  data_fixture_dart_annotations: ^4.0.0

dev_dependencies:
  data_fixture_dart: ^4.0.0
  data_fixture_dart_generator: ^4.0.0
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
- A Model with `toJson` gets a JSON Factory, unless `@FixtureFor(Dog, hasJson: false)` says otherwise. Its keys are those of `toJson`, so `@JsonKey(name:)` and `fieldRename` need no extra setup.
- `@FixtureFor(Book, toJson: bookToJson)` makes the JSON with your function: a public top-level function or static method that takes the Model and returns a `Map<String, dynamic>`. It wins over the `toJson` of the Model. A `toJson` of an extension is not seen, so wrap it in such a function.
- A `toJson` that cannot be used, such as a static one, leaves the JSON out with a warning.
- `@FixtureFor(Dog, constructor: 'puppy')` chooses the constructor.
- A [Fake annotation](https://pub.dev/packages/data_fixture_dart_annotations) on a field, on a constructor parameter, or on a getter that reads it, wins over the Inferred value. One whose value does not fit the type of the field is an error.
- Traits are written by hand, in an extension on `FixtureFactory<Dog>` or `JsonFixtureFactory<Dog>`.

A name is recognised when the whole of it, or its last words, are a known one, possibly in the plural: `userEmail` and `emails` hold email addresses, `billingCity` a city. `name`, `title` and `address` count only as the whole name, so `fileName` and `ipAddress` are just strings. Letters are not compared: `county` is not a country.

## Complete Fixtures

- Lists and sets have 3 elements. `@Fake.count(5)` changes that, and an annotation such as `@Fake.city()` chooses each element.
- Maps are empty.
- Enums get a random constant. `@Fake.never()` on a constant keeps it out of every generated value, and `@Fake.except([...])` leaves constants out of one field.
- `@Fake.nameOf(DeckType)` fills a `String` with the name of a constant, and `@Fake.transform(function)` passes the generated value of the function's parameter type through it.
- Nullable fields are filled. `@Fake.nullable(probability: 0.3)` makes one `null` now and then, the same way for the same Seed.
- A field of a type with no value, such as `Uri`, is an error that names it, also when it is nullable: `@Fake.oneOf([null])` leaves it `null`.

A set has exactly the asked number of elements, so duplicates are drawn again. When its type has only a few values (`bool`, an enum, `@Fake.oneOf`), it takes them all if they are fewer than 3, and asking `@Fake.count` for more is an error. For any other type with too few values, such as `@Fake.integer(min: 1, max: 2)`, building the Fixture throws a `StateError`.

## Recursive Models

While a Model is being built, the fields that lead back to it end the recursion: a nullable one is `null` and a list or a set is empty, also through other Models. This holds from whichever Factory you start. A cycle with no such field is an error that names its Models.

A sealed Model ends through its subtypes. While one is being built, its Factory picks only among the subtypes that end soonest, so `Add(Expr, Expr)` gets two `Literal`s. It is an error when no subtype can end, and when a subtype can never be created, such as one that needs itself.

## Sealed, Freezed and primary-constructor Models

`final` Models and Models with a primary constructor need nothing special. Annotations go on the constructor parameters.

A `sealed` Model gets a Factory that picks one of its subtypes with the Faker, and each subtype gets its own. Sealed hierarchies can be nested, and a subtype listed with `@FixtureFor` keeps its options:

```dart
PaymentFixture.factory().make(); // a Cash, a Card or a Transfer
CardFixture.factory().make();
```

- The Factory of a sealed Model has no `having`: its fields are those of the subtype. Use the `having` of the subtype's Factory.
- It is a JSON Factory when it can give JSON for every subtype: through the `toJson` of the sealed type, or through the Factory of each subtype. `hasJson: false` turns it off.
- With `toJson:`, the function makes the JSON of the whole sealed type, private cases of a union included. The Factory of a public subtype does not use it.
- A sealed Model with no concrete subtype is an error that names it.
- A subtype that generated code cannot create, such as a private or generic class, is never picked, and the build warns about it. If the sealed type has no `toJson` of its own, the Factory then has no JSON.
- `constructor:` does not apply to a sealed Model.

In a Freezed union, a public case such as `= Circle` is a subtype like any other. A private one such as `= _Square` is built by its redirecting constructor, and its Factory, of the sealed type and without `having`, is named after that constructor:

```dart
@freezed
sealed class Shape with _$Shape {
  const factory Shape.circle(int radius) = Circle;
  const factory Shape.square(int side) = _Square;
}

CircleFixture.factory().having(radius: 2).make();
ShapeFixture.square().make();
ShapeFixture.factory().make(); // either
```

An unnamed one is reached with `ShapeFixture.unnamed()`. A Freezed class declared `sealed` that is not a union, with one private case, is a Model like any other.

## Types with the same name

When two libraries of a generated file declare the same name, they are imported with a prefix. Two Models with the same name are an error, since their Factories would clash.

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

`having` rebuilds the Model from its fields. When a constructor parameter has no readable field with the same name and type, the Model gets no `having`: the build warns about it and still writes the Factory. Such a Model does not take the `having` of one it extends: calling it does not compile.

## Maintenance

The Fake annotations of `data_fixture_dart_annotations` are written from the API of `dart_faker`. After updating it, run this here and commit the result; CI fails when they are out of date:

```sh
dart run tool/generate_fake_annotations.dart
```
