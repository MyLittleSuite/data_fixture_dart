import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:example/models/dog.dart';
import 'package:example/models/user.dart';

/// Traits of Generated factories are written by hand, like any other.
extension DogTraits on FixtureFactory<Dog> {
  FixtureFactory<Dog> old() =>
      redefine((dog) => Dog(id: dog.id, name: dog.name, age: 20));
}

extension UserTraits on JsonFixtureFactory<User> {
  JsonFixtureFactory<User> verified() =>
      redefine((user) => user.copyWith(isVerified: true));
}
