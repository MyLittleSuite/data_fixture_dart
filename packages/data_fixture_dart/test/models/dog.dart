import 'package:data_fixture_dart/data_fixture_dart.dart';

class Dog {
  final int id;
  final String name;
  final int age;

  Dog({
    required this.id,
    required this.name,
    required this.age,
  });
}

extension DogFixture on Dog {
  static JsonFixtureFactory<Dog> factory() => _DogFixtureFactory();
}

class _DogFixtureFactory extends JsonFixtureFactory<Dog> {
  @override
  FixtureDefinition<Dog> definition() => define.indexed(
        (faker, index) => Dog(
          id: index,
          name: faker.person.firstName(),
          age: faker.integer(min: 1, max: 15),
        ),
      );

  @override
  JsonFixtureDefinition<Dog> jsonDefinition() => defineJson(
        (dog, [int index = 0]) => {
          "id": index,
          "name": dog.name,
          "age": dog.age,
        },
      );
}

extension DogTraits on JsonFixtureFactory<Dog> {
  JsonFixtureFactory<Dog> old() =>
      redefine((dog) => Dog(id: dog.id, name: dog.name, age: 20));

  JsonFixtureFactory<Dog> named(String name) =>
      redefine((dog) => Dog(id: dog.id, name: name, age: dog.age));
}
