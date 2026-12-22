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
      puppies: [],
      birthday: faker.date.birthdate(),
      nickname: null,
    ),
  );

  @override
  JsonFixtureDefinition<Owner> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension OwnerFixture on Owner {
  static JsonFixtureFactory<Owner> factory() => _$OwnerFixtureFactory();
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
