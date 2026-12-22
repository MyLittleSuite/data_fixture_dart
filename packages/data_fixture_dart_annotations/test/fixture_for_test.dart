import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:test/test.dart';

class Dog {}

void main() {
  test('FixtureFor is a constant with no constructor and JSON chosen', () {
    const annotation = FixtureFor(Dog);

    expect(annotation.modelType, Dog);
    expect(annotation.constructor, isNull);
    expect(annotation.hasJson, isNull);
  });
}
