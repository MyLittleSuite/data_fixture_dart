// The documented setup, in a test file with one test that passes and one that
// fails. It is not named `_test.dart`, so `dart test` does not collect it:
// `seed_test.dart` runs it and reads its output.
import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

import '../models/dog.dart';

void main() {
  setUp(() {
    FixtureFactory.onSeed =
        (model, seed) => printOnFailure('$model: seed $seed');
  });

  test('passes', () {
    DogFixture.factory().make();
  });

  test('fails', () {
    final dog = DogFixture.factory().make();
    fail('${dog.name}, ${dog.age}');
  });
}
