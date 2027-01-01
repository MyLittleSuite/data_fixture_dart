import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:test/test.dart';

enum Status { open, closed }

String code(Status status) => status.name;

void main() {
  test('never marks a constant', () {
    expect(const Fake.never().isNever, isTrue);
    expect(const Fake.oneOf([1]).isNever, isFalse);
  });

  test('except, nameOf and transform keep what they are given', () {
    expect(const Fake.except([Status.closed]).excluded, [Status.closed]);
    expect(const Fake.nameOf(Status).enumType, Status);
    expect(const Fake.transform(code).function, code);
  });
}
