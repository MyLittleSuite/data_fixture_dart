# data_fixture_dart_annotations

Annotations to generate [data_fixture_dart](https://pub.dev/packages/data_fixture_dart) Factories from your Models.

Add this package to `dependencies`, and `data_fixture_dart` and `data_fixture_dart_generator` to `dev_dependencies`:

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

Each annotation is named after a `dart_faker` method and takes its parameters,
with the module first when the name alone would be ambiguous (`Fake.companyName`,
`Fake.colorName`). The annotations are constants, so they bring no test code
into your app.

See [data_fixture_dart_generator](https://pub.dev/packages/data_fixture_dart_generator) to generate the Factories.
