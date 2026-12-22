import 'package:test/test.dart';

import 'support/build.dart';

Future<Build> _build(String model, {String imports = ''}) => Build.of({
  'lib/model.dart': '$imports\n$model',
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
});

/// The argument that the generated Definition passes for [field].
String _argument(Build build, String field) =>
    RegExp('\\b$field: (.*),\n').firstMatch(build.generated)!.group(1)!;

void main() {
  test('a known name picks the matching value of its type', () async {
    const expected = {
      'String firstName': 'faker.person.firstName()',
      'String middle_name': 'faker.person.middleName()',
      'String lastName': 'faker.person.lastName()',
      'String surname': 'faker.person.lastName()',
      'String name': 'faker.person.fullName()',
      'String fullName': 'faker.person.fullName()',
      'String jobTitle': 'faker.person.jobTitle()',
      'String userName': 'faker.internet.username()',
      'String password': 'faker.internet.password()',
      'String email': 'faker.internet.email()',
      'String url': 'faker.internet.url()',
      'String website': 'faker.internet.url()',
      'String phone': 'faker.phone.number()',
      'String phoneNumber': 'faker.phone.number()',
      'String address': 'faker.location.address()',
      'String street': 'faker.location.street()',
      'String city': 'faker.location.city()',
      'String country': 'faker.location.country()',
      'String countryCode': 'faker.location.countryCode()',
      'String postalCode': 'faker.location.postalCode()',
      'String zipCode': 'faker.location.postalCode()',
      'String company': 'faker.company.name()',
      'String description': 'faker.lorem.sentence()',
      'String title': 'faker.lorem.word()',
      'double latitude': 'faker.location.latitude()',
      'double longitude': 'faker.location.longitude()',
      'double price': 'faker.commerce.price()',
      'DateTime birthday': 'faker.date.birthdate()',
      'DateTime birthDate': 'faker.date.birthdate()',
    };
    final fields = expected.keys.map((field) => field.split(' '));

    final build = await _build('''
class Model {
  ${fields.map((field) => 'final ${field[0]} ${field[1]};').join('\n')}

  Model({${fields.map((field) => 'required this.${field[1]}').join(', ')}});
}
''');

    expect({
      for (final [type, name] in fields) '$type $name': _argument(build, name),
    }, expected);
    // Every one of those calls exists in dart_faker.
    await build.run('  ModelFixture.factory().makeMany(2);');
  });

  test('a name says nothing about a field of another type', () async {
    final build = await _build('''
class Model {
  final int count;
  final int name;
  final bool email;
  final DateTime city;
  final double id;
  final String createdBy;

  Model(this.count, this.name, this.email, this.city, this.id, this.createdBy);
}
''');

    expect(build.generated, contains('faker.integer(min: 0, max: 99)'));
    expect(build.generated, contains('faker.boolean()'));
    expect(build.generated, contains('faker.date.past()'));
    expect(build.generated, contains('faker.decimal()'));
    expect(build.generated, contains('faker.lorem.word()'));
    await build.run('  ModelFixture.factory().make();');
  });

  test('collections and maps are empty and nullable fields are null', () async {
    final build = await _build('''
class Model {
  final List<String> list;
  final Set<int> set;
  final Map<String, int> map;
  final Iterable<bool> iterable;
  final String? nickname;
  final Uri? link;

  Model({
    required this.list,
    required this.set,
    required this.map,
    required this.iterable,
    this.nickname,
    this.link,
  });
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print([model.list, model.set, model.map, model.iterable, model.nickname, model.link]);
''');

    expect(output, '[[], {}, {}, [], null, null]');
  });

  group('is an error that names the field', () {
    for (final type in [
      'Uri',
      'Duration',
      'num',
      'Object',
      'dynamic',
      'void Function()',
      '(int, int)',
      'Kind',
      'Shape',
      'Closed',
      'Box<int>',
      'Hidden',
    ]) {
      test('when its type is $type', () async {
        final build = await _build('''
enum Kind { one }
abstract class Shape {}
sealed class Closed {}
class Box<T> {}
class Hidden {
  Hidden._();
}

class Model {
  final $type broken;

  Model(this.broken);
}
''');

        expect(build.errors, contains('"broken"'));
        expect(build.errors, contains('Model'));
      });
    }
  });
}
