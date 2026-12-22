// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// FixtureGenerator
// **************************************************************************

// ignore_for_file: type=lint

import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:example/models/dog.dart';
import 'package:example/models/owner.dart';
import 'package:example/models/user.dart';

class _$OwnerFixtureFactory extends JsonFixtureFactory<Owner> {
  @override
  FixtureDefinition<Owner> definition() => define.indexed(
    (faker, index) => Owner(
      id: index,
      user: UserFixture.factory().make(),
      dog: DogFixture.factory().make(),
      puppies: DogFixture.factory().makeMany(3),
      birthday: faker.date.birthdate(),
      nickname: faker.lorem.word(),
    ),
  );

  @override
  JsonFixtureDefinition<Owner> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension OwnerFixture on Owner {
  static JsonFixtureFactory<Owner> factory() => _$OwnerFixtureFactory();
}

/// The type of `having` on the Factories of [Owner].
abstract class OwnerHaving<F extends FixtureFactory<Owner>> {
  F call({
    int id,
    User user,
    Dog dog,
    List<Dog> puppies,
    DateTime birthday,
    String? nickname,
  });
}

class _$OwnerHaving<F extends FixtureFactory<Owner>> implements OwnerHaving<F> {
  _$OwnerHaving(this._redefine);

  final F Function(Owner Function(Owner model) change) _redefine;

  @override
  F call({
    Object? id = const _$OwnerOmitted(),
    Object? user = const _$OwnerOmitted(),
    Object? dog = const _$OwnerOmitted(),
    Object? puppies = const _$OwnerOmitted(),
    Object? birthday = const _$OwnerOmitted(),
    Object? nickname = const _$OwnerOmitted(),
  }) => _redefine(
    (_$model) => Owner(
      id: id is _$OwnerOmitted ? _$model.id : id as int,
      user: user is _$OwnerOmitted ? _$model.user : user as User,
      dog: dog is _$OwnerOmitted ? _$model.dog : dog as Dog,
      puppies: puppies is _$OwnerOmitted
          ? _$model.puppies
          : puppies as List<Dog>,
      birthday: birthday is _$OwnerOmitted
          ? _$model.birthday
          : birthday as DateTime,
      nickname: nickname is _$OwnerOmitted
          ? _$model.nickname
          : nickname as String?,
    ),
  );
}

class _$OwnerOmitted {
  const _$OwnerOmitted();
}

extension OwnerFixtureHaving on FixtureFactory<Owner> {
  /// A Factory whose Models have the passed values in these fields.
  OwnerHaving<FixtureFactory<Owner>> get having => _$OwnerHaving(redefine.call);
}

extension OwnerJsonFixtureHaving on JsonFixtureFactory<Owner> {
  /// A Factory whose Models have the passed values in these fields.
  OwnerHaving<JsonFixtureFactory<Owner>> get having =>
      _$OwnerHaving(redefine.call);
}

class _$UserFixtureFactory extends JsonFixtureFactory<User> {
  @override
  FixtureDefinition<User> definition() => define.indexed(
    (faker, index) => User(
      id: index,
      name: faker.person.fullName(),
      email: faker.unique.internet.email(),
      isVerified: faker.boolean(),
    ),
  );

  @override
  JsonFixtureDefinition<User> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension UserFixture on User {
  static JsonFixtureFactory<User> factory() => _$UserFixtureFactory();
}

/// The type of `having` on the Factories of [User].
abstract class UserHaving<F extends FixtureFactory<User>> {
  F call({int id, String name, String email, bool isVerified});
}

class _$UserHaving<F extends FixtureFactory<User>> implements UserHaving<F> {
  _$UserHaving(this._redefine);

  final F Function(User Function(User model) change) _redefine;

  @override
  F call({
    Object? id = const _$UserOmitted(),
    Object? name = const _$UserOmitted(),
    Object? email = const _$UserOmitted(),
    Object? isVerified = const _$UserOmitted(),
  }) => _redefine(
    (_$model) => User(
      id: id is _$UserOmitted ? _$model.id : id as int,
      name: name is _$UserOmitted ? _$model.name : name as String,
      email: email is _$UserOmitted ? _$model.email : email as String,
      isVerified: isVerified is _$UserOmitted
          ? _$model.isVerified
          : isVerified as bool,
    ),
  );
}

class _$UserOmitted {
  const _$UserOmitted();
}

extension UserFixtureHaving on FixtureFactory<User> {
  /// A Factory whose Models have the passed values in these fields.
  UserHaving<FixtureFactory<User>> get having => _$UserHaving(redefine.call);
}

extension UserJsonFixtureHaving on JsonFixtureFactory<User> {
  /// A Factory whose Models have the passed values in these fields.
  UserHaving<JsonFixtureFactory<User>> get having =>
      _$UserHaving(redefine.call);
}

class _$DogFixtureFactory extends FixtureFactory<Dog> {
  @override
  FixtureDefinition<Dog> definition() => define.indexed(
    (faker, index) => Dog(
      id: index,
      name: faker.animal.petName(),
      age: faker.integer(min: 1, max: 15),
    ),
  );
}

extension DogFixture on Dog {
  static FixtureFactory<Dog> factory() => _$DogFixtureFactory();
}

/// The type of `having` on the Factories of [Dog].
abstract class DogHaving<F extends FixtureFactory<Dog>> {
  F call({int id, String name, int age});
}

class _$DogHaving<F extends FixtureFactory<Dog>> implements DogHaving<F> {
  _$DogHaving(this._redefine);

  final F Function(Dog Function(Dog model) change) _redefine;

  @override
  F call({
    Object? id = const _$DogOmitted(),
    Object? name = const _$DogOmitted(),
    Object? age = const _$DogOmitted(),
  }) => _redefine(
    (_$model) => Dog(
      id: id is _$DogOmitted ? _$model.id : id as int,
      name: name is _$DogOmitted ? _$model.name : name as String,
      age: age is _$DogOmitted ? _$model.age : age as int,
    ),
  );
}

class _$DogOmitted {
  const _$DogOmitted();
}

extension DogFixtureHaving on FixtureFactory<Dog> {
  /// A Factory whose Models have the passed values in these fields.
  DogHaving<FixtureFactory<Dog>> get having => _$DogHaving(redefine.call);
}

extension DogJsonFixtureHaving on JsonFixtureFactory<Dog> {
  /// A Factory whose Models have the passed values in these fields.
  DogHaving<JsonFixtureFactory<Dog>> get having => _$DogHaving(redefine.call);
}
