import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

class Dog {
  final int id;

  @Fake.petName()
  final String name;

  @Fake.integer(min: 1, max: 15)
  final int age;

  Dog({required this.id, required this.name, required this.age});
}
