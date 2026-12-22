import 'dog.dart';
import 'user.dart';

class Owner {
  final int id;
  final User user;
  final Dog dog;
  final List<Dog> puppies;
  final DateTime birthday;
  final String? nickname;

  Owner({
    required this.id,
    required this.user,
    required this.dog,
    required this.puppies,
    required this.birthday,
    this.nickname,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user.toJson(),
    'birthday': birthday.toIso8601String(),
  };
}
