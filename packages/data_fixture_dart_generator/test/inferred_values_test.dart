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
      'String id': 'faker.identifier.uuid()',
      'String displayName': 'faker.person.fullName()',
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

  group('a name matches', () {
    const email = 'faker.internet.email()';
    const word = 'faker.lorem.word()';
    const phone = 'faker.phone.number()';
    const address = 'faker.location.address()';
    const uuid = 'faker.identifier.uuid()';
    const cases = {
      'the last words of a longer name': {
        'String userId': uuid,
        'String userID': uuid,
        'String userDisplayName': 'faker.person.fullName()',
        'String userEmail': email,
        'String contact_email': email,
        'String contactEmailAddress': email,
        'String billingCity': 'faker.location.city()',
        'String homePhoneNumber': phone,
        'String workPhone': phone,
        'String imageUrl': 'faker.internet.url()',
        'String profileURL': 'faker.internet.url()',
        'String ownerFirstName': 'faker.person.firstName()',
        'String authorFullName': 'faker.person.fullName()',
        'String birthCountry': 'faker.location.country()',
        'String billingCountryCode': 'faker.location.countryCode()',
        'String shippingZipCode': 'faker.location.postalCode()',
        'String parentCompany': 'faker.company.name()',
        'String currentJobTitle': 'faker.person.jobTitle()',
        'String customerHomeAddress': address,
        'String billingAddress': address,
        'String shippingAddress': address,
        'String streetAddress': address,
        'double unitPrice': 'faker.commerce.price()',
        'double startLatitude': 'faker.location.latitude()',
        'DateTime ownerBirthDate': 'faker.date.birthdate()',
      },
      'the plural of a known one': {
        'List<String> ids': uuid,
        'List<String> userIds': uuid,
        'List<String> emails': email,
        'List<String> workAddresses': word,
        'List<String> addresses': address,
        'List<String> backupEmails': email,
      },
      'nothing when only a generic word, or a part of one, is known': {
        'String fileName': word,
        'String productName': word,
        'String pageTitle': word,
        'String currencyCode': word,
        'String ipAddress': word,
        'String macAddress': word,
        'String uid': word,
        'String paid': word,
        'String county': word,
        'String prince': word,
        'String velocity': word,
        'String useremail': word,
        'String emailToken': word,
        'int userEmail': 'faker.integer(min: 0, max: 99)',
        'String unitPrice': word,
      },
    };

    for (final MapEntry(key: group, value: expected) in cases.entries) {
      test(group, () async {
        final fields = expected.keys.map((field) => field.split(' ')).toList();

        final build = await _build('''
class Model {
  ${fields.map((field) => 'final ${field[0]} ${field[1]};').join('\n')}

  Model({${fields.map((field) => 'required this.${field[1]}').join(', ')}});
}
''');

        expect({
          for (final [type, name] in fields)
            '$type $name': _argument(build, name).replaceFirstMapped(
              RegExp(r'^List\.generate\(3, \(_\) => (.*)\)$'),
              (match) => match[1]!,
            ),
        }, expected);
      });
    }
  });

  test('an int id takes the Index, not a UUID', () async {
    final build = await _build('''
class Model {
  final int id;

  Model(this.id);
}
''');

    expect(build.generated, contains('Model(index)'));
  });

  test('String ids differ between Fixtures and repeat with the Seed', () async {
    final build = await _build('''
class Model {
  final String id;

  Model({required this.id});
}
''');

    final printed = await build.run('''
  List<String> ids() => [
    for (final model
        in ModelFixture.factory().using(Faker(seed: 1)).makeMany(1000))
      model.id,
  ];
  print(ids().toSet().length);
  print(ids().join() == ids().join());
''');

    expect(printed, '1000\ntrue');
  });

  test('a name never makes an id of the elements', () async {
    final build = await _build('''
class Model {
  final List<int> id;

  Model(this.id);
}
''');

    expect(build.generated, isNot(contains('index')));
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
      'Shape',
      'Closed',
      'Box<int>',
      'Uri?',
      'List<Uri>',
      '_Private',
      'Hidden',
    ]) {
      test('when its type is $type', () async {
        final build = await _build('''
enum _Private { one }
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
