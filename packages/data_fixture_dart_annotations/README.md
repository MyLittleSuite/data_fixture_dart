# data_fixture_dart_annotations

Annotations to generate [data_fixture_dart](https://pub.dev/packages/data_fixture_dart) Factories from your Models.

Add this package to `dependencies`, and `data_fixture_dart` and `data_fixture_dart_generator` to `dev_dependencies`:

```dart
// test/fixtures.dart
@FixtureFor(Dog)
void fixtures() {}
```

See [data_fixture_dart_generator](https://pub.dev/packages/data_fixture_dart_generator) to generate the Factories.
