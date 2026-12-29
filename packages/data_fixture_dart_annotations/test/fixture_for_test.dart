import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:test/test.dart';

class Dog {}

Map<String, dynamic> dogToJson(Dog dog) => {};

void main() {
  test('FixtureFor is a constant with no constructor and JSON chosen', () {
    const annotation = FixtureFor(Dog);

    expect(annotation.modelType, Dog);
    expect(annotation.constructor, isNull);
    expect(annotation.hasJson, isNull);
    expect(annotation.toJson, isNull);
  });

  test('FixtureFor keeps its toJson function in a constant', () {
    const annotation = FixtureFor(Dog, toJson: dogToJson);

    expect(annotation.toJson, same(dogToJson));
  });
}
