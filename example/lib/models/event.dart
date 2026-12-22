import 'package:freezed_annotation/freezed_annotation.dart';

part 'event.freezed.dart';
part 'event.g.dart';

/// A Freezed union whose JSON names the case under its own key.
@Freezed(unionKey: 'kind')
sealed class Event with _$Event {
  const factory Event.click({required int x, required int y}) = Click;

  const factory Event.scroll({required int offset}) = _Scroll;

  /// A case with no field.
  const factory Event.close() = Close;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);
}
