# data_fixture_dart

**Describe a Model once. Get as many realistic test objects as you need.**

[![Pipeline](https://github.com/MyLittleSuite/data_fixture_dart/actions/workflows/default.yml/badge.svg?branch=main)](https://github.com/MyLittleSuite/data_fixture_dart/actions/workflows/default.yml?query=branch%3Amain)
[![data_fixture_dart on pub.dev](https://img.shields.io/pub/v/data_fixture_dart?label=data_fixture_dart&logo=dart)](https://pub.dev/packages/data_fixture_dart)
[![Pub points](https://img.shields.io/pub/points/data_fixture_dart)](https://pub.dev/packages/data_fixture_dart/score)
[![Documentation](https://img.shields.io/badge/docs-docs.page-0175C2)](https://docs.page/MyLittleSuite/data_fixture_dart)
[![MIT license](https://img.shields.io/badge/license-MIT-2ea44f)](https://github.com/MyLittleSuite/data_fixture_dart/blob/main/LICENSE)

[🚀 Getting started](https://docs.page/MyLittleSuite/data_fixture_dart/getting-started) · [📚 Documentation](https://docs.page/MyLittleSuite/data_fixture_dart) · [🧪 Example](https://github.com/MyLittleSuite/data_fixture_dart/tree/main/example) · [🧳 Migrating from 3.x](https://docs.page/MyLittleSuite/data_fixture_dart/migration) · [📝 Changelog](https://github.com/MyLittleSuite/data_fixture_dart/blob/main/packages/data_fixture_dart/CHANGELOG.md)

> [!NOTE]
> This README describes 4.0, whose packages are at `4.0.0-dev.1` in the repository. Until pub.dev lists a stable 4.0.0, `dart pub add` gets 3.0.0.

## 💡 Why this library?

You want to test one rule: orders over 100 have free shipping. First, though, you have to build an order.

```dart
// 😩 Which of these values matters to the test?
final order = Order(
  id: 1,
  customer: User(id: 1, name: 'test', email: 'test@test.com', age: 30),
  status: OrderStatus.pending,
  total: 120,
);
```

Every test repeats those lines. When `User` gets a new required field, every test breaks. And with `'test'` everywhere, no test ever sees a value that looks real.

**data_fixture_dart** moves that work to one place, a Factory. A test then says only what it is about:

```dart
// 😌 Only the total matters.
final order = OrderFixture.factory().having(total: 120).make();
```

- 🎯 **Readable tests**: what you see is what matters, the rest is filled in.
- 🔧 **One place to change**: a new field is handled in the Factory, not in every test.
- 🎲 **Realistic values**: names, emails and cities come from [dart_faker](https://pub.dev/packages/dart_faker).
- 🔁 **Repeatable**: the same Seed gives the same values, so you can replay a failed test.
- 📦 **JSON included**: the same Factory gives the Model and the JSON your API would send.

## ✨ From Model to Fixture

Take two Models of your app. Values are inferred from names and types; an annotation decides when that is not enough.

```dart
// lib/models.dart
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

enum OrderStatus { pending, shipped, delivered }

class User {
  final int id;
  final String name;
  final String email;
  @Fake.integer(min: 18, max: 99)
  final int age;

  User({required this.id, required this.name, required this.email, required this.age});

  User.fromJson(Map<String, dynamic> json)
    : this(id: json['id'], name: json['name'], email: json['email'], age: json['age']);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'age': age};
}

class Order {
  final int id;
  final User customer;
  final OrderStatus status;
  @Fake.decimal(min: 1, max: 500)
  final double total;

  Order({required this.id, required this.customer, required this.status, required this.total});
}
```

List the ones you want in a file of the test folder. `User` needs no line of its own, because `Order` holds one.

```dart
// test/fixtures.dart
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:my_app/models.dart';

@FixtureFor(Order)
void fixtures() {}
```

Run `dart run build_runner build`, import `fixtures.fixture.dart` in your tests, and ask:

```dart
OrderFixture.factory().make(); // one order, with its customer
OrderFixture.factory().makeMany(20); // twenty orders, with ids from 0 to 19
UserFixture.factory().makeJson(); // {id: 0, name: ..., email: ..., age: ...}
```

## 🚀 Try it

```yaml
dependencies:
  data_fixture_dart_annotations: ^4.0.0-dev.1

dev_dependencies:
  data_fixture_dart: ^4.0.0-dev.1
  data_fixture_dart_generator: ^4.0.0-dev.1
  build_runner: ^2.17.2
```

The annotations are constants, so no test code ends up in your app. The generator needs Dart 3.13 or later. Prefer no code generation? [Write the Factory by hand](#-without-code-generation): it needs only `data_fixture_dart`, and Dart 3.0.

## 🧪 Recipes

### 🎭 Name the cases you test often

A Trait is a named change to a Factory. Traits can be chained.

```dart
extension OrderTraits on FixtureFactory<Order> {
  FixtureFactory<Order> delivered() => having(status: OrderStatus.delivered);

  FixtureFactory<Order> expensive() => having(total: 499);
}
```

```dart
final orders = OrderFixture.factory().delivered().expensive().makeMany(3);
```

### 🔌 Test a parser against its JSON

`makeWithJson` gives a Model together with its JSON, so the two hold the same values.

```dart
final (user, json) = UserFixture.factory().makeWithJson();

expect(User.fromJson(json).email, user.email);
```

### 💥 Simulate a broken API response

`redefineJson` changes only the JSON, so you can remove a key or change its type.

```dart
final json = UserFixture.factory()
    .redefineJson((json) => json..remove('email'))
    .makeJson();

expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
```

### 🚦 Cover every state in one list

`sequence` gives each Fixture the next value, and starts over at the end.

```dart
final orders = OrderFixture.factory()
    .redefine.sequence(
      OrderStatus.values,
      (order, status) => Order(
        id: order.id,
        customer: order.customer,
        status: status,
        total: order.total,
      ),
    )
    .makeMany(6); // pending, shipped, delivered, pending, shipped, delivered
```

### 🔁 Replay a failed test

Print the Seed when a test fails:

```dart
setUp(() {
  FixtureFactory.onSeed = (model, seed) => printOnFailure('$model: seed $seed');
});
```

Then use it to get the same order again, customer included:

```dart
OrderFixture.factory().using(Faker(seed: 42)).make();
```

## 🪶 Without code generation

A Factory is a small class. Write it yourself when you want full control over the values:

```dart
import 'package:data_fixture_dart/data_fixture_dart.dart';

class Dog {
  final int id;
  final String name;
  final int age;

  Dog({required this.id, required this.name, required this.age});
}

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
```

When you do not need the JSON, extend `FixtureFactory` and leave out `jsonDefinition`.

## 🧰 What else can I do?

| I want to… | Start here |
| --- | --- |
| 🎲 Choose the values of a field | [Annotations](https://docs.page/MyLittleSuite/data_fixture_dart/generator/annotations) · [Inferred values](https://docs.page/MyLittleSuite/data_fixture_dart/generator/inferred-values) |
| 🎯 Set only the fields that matter to a test | [having](https://docs.page/MyLittleSuite/data_fixture_dart/generator/having) |
| 🎭 Reuse and combine special cases | [Traits](https://docs.page/MyLittleSuite/data_fixture_dart/guides/traits) |
| 🔑 Keep the keys of `@JsonKey`, or use my own `toJson` function | [JSON](https://docs.page/MyLittleSuite/data_fixture_dart/guides/json) |
| 🧊 Use Freezed, sealed or recursive Models | [Special Models](https://docs.page/MyLittleSuite/data_fixture_dart/generator/models) |
| 🌍 Get unique values, or values of another language | [Seeds and uniqueness](https://docs.page/MyLittleSuite/data_fixture_dart/guides/seeds-and-uniqueness) |
| 📖 Look up a signature | [API](https://docs.page/MyLittleSuite/data_fixture_dart/reference) |

## 🧭 Around the repository

| Package | What it contains | Add it to | Dart |
| --- | --- | --- | --- |
| [data_fixture_dart](https://github.com/MyLittleSuite/data_fixture_dart/tree/main/packages/data_fixture_dart) | The Factories your tests use | `dev_dependencies` | 3.0 or later |
| [data_fixture_dart_annotations](https://github.com/MyLittleSuite/data_fixture_dart/tree/main/packages/data_fixture_dart_annotations) | The annotations for your Models | `dependencies` | 3.0 or later |
| [data_fixture_dart_generator](https://github.com/MyLittleSuite/data_fixture_dart/tree/main/packages/data_fixture_dart_generator) | The builder that writes the Factories | `dev_dependencies` | 3.13 or later |
| [example](https://github.com/MyLittleSuite/data_fixture_dart/tree/main/example) | Models, generated Factories and tests that you can run | | 3.13 or later |

## 💬 Get involved

Did a Factory surprise you? [Open an issue](https://github.com/MyLittleSuite/data_fixture_dart/issues/new) with the Model, its Factory or annotations, and the Fixture you expected. Pull requests are welcome too. Each package has its own directory, and its tests run from there:

```sh
cd packages/data_fixture_dart
dart pub get
dart test
```

Made by [MyLittleSuite](https://github.com/MyLittleSuite) · [MIT license](https://github.com/MyLittleSuite/data_fixture_dart/blob/main/LICENSE)
