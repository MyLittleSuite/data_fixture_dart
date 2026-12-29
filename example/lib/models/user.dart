import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String name,
    @JsonKey(name: 'email_address')
    @Fake.email(unique: true)
    required String email,
    required bool isVerified,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
