import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shape.freezed.dart';
part 'shape.g.dart';

/// A Freezed union, with a public and a private subtype.
@freezed
sealed class Shape with _$Shape {
  const factory Shape.circle({
    required int id,
    @Fake.integer(min: 1, max: 9) required int radius,
  }) = Circle;

  const factory Shape.square({
    required int id,
    @Fake.integer(min: 1, max: 9) required int side,
  }) = _Square;

  factory Shape.fromJson(Map<String, dynamic> json) => _$ShapeFromJson(json);
}
