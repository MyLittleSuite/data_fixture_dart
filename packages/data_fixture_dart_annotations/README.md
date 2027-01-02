# data_fixture_dart_annotations

Annotations to generate [data_fixture_dart](https://pub.dev/packages/data_fixture_dart) Factories from your Models.

Add this package to `dependencies`, and `data_fixture_dart` and `data_fixture_dart_generator` to `dev_dependencies`:

```yaml
dependencies:
  data_fixture_dart_annotations: ^4.0.0

dev_dependencies:
  data_fixture_dart: ^4.0.0
  data_fixture_dart_generator: ^4.0.0
  build_runner: ^2.17.2
```

Then list your Models in a file of the test folder. The
[documentation](https://docs.page/MyLittleSuite/data_fixture_dart/generator/annotations) lists every annotation.

```dart
// test/fixtures.dart
@FixtureFor(Dog)
void fixtures() {}
```

## Fake annotations

When the value that the generator infers from the name and type of a field is not
good enough, annotate the field, or the constructor parameter:

```dart
class User {
  @Fake.email(unique: true)
  final String contact;

  @Fake.integer(min: 18, max: 99)
  final int age;

  @Fake.oneOf(['admin', 'user'])
  final String role;

  User({required this.contact, required this.age, required this.role});
}
```

On a list or a set the annotation chooses each element. `@Fake.count(5)` sets how
many there are instead of 3, and `@Fake.nullable(probability: 0.3)` makes a
nullable field sometimes `null`. Both combine with the annotation that chooses
the value.

For enums and derived values:

```dart
enum DeckType { fibonacci, classic, @Fake.never() unknown } // unknown is never generated

class Session {
  @Fake.nameOf(DeckType)
  final String deck; // 'fibonacci' or 'classic'

  @Fake.except([SessionStatus.closed])
  final SessionStatus status;

  @Fake.transform(userCode) // String userCode(int id) => 'user-$id';
  final String id;

  Session({required this.deck, required this.status, required this.id});
}
```

Except for `oneOf`, `count`, `nullable`, `never`, `except`, `nameOf` and `transform`, each annotation is named after a `dart_faker` method and takes its parameters,
with the module first when the name alone would be ambiguous (`Fake.companyName`,
`Fake.colorName`). The annotations are constants, so they bring no test code
into your app.

See [data_fixture_dart_generator](https://pub.dev/packages/data_fixture_dart_generator) to generate the Factories.
