/// The `dart_faker` values chosen by name, for each type of field.
///
/// The names are normalized: lowercase, with no underscore.
const Map<String, Map<String, String>> _valuesByTypeAndName = {
  'String': {
    'firstname': 'faker.person.firstName()',
    'middlename': 'faker.person.middleName()',
    'lastname': 'faker.person.lastName()',
    'surname': 'faker.person.lastName()',
    'name': 'faker.person.fullName()',
    'fullname': 'faker.person.fullName()',
    'jobtitle': 'faker.person.jobTitle()',
    'username': 'faker.internet.username()',
    'password': 'faker.internet.password()',
    'email': 'faker.internet.email()',
    'emailaddress': 'faker.internet.email()',
    'url': 'faker.internet.url()',
    'website': 'faker.internet.url()',
    'phone': 'faker.phone.number()',
    'phonenumber': 'faker.phone.number()',
    'address': 'faker.location.address()',
    'street': 'faker.location.street()',
    'city': 'faker.location.city()',
    'country': 'faker.location.country()',
    'countrycode': 'faker.location.countryCode()',
    'postalcode': 'faker.location.postalCode()',
    'zipcode': 'faker.location.postalCode()',
    'company': 'faker.company.name()',
    'description': 'faker.lorem.sentence()',
    'title': 'faker.lorem.word()',
  },
  'double': {
    'latitude': 'faker.location.latitude()',
    'longitude': 'faker.location.longitude()',
    'price': 'faker.commerce.price()',
  },
  'DateTime': {
    'birthday': 'faker.date.birthdate()',
    'birthdate': 'faker.date.birthdate()',
  },
};

/// Normalizes a field name: strips underscores and lowercases.
/// camelCase fields like `firstName` become `firstname`.
String normalize(String name) => name.replaceAll('_', '').toLowerCase();

/// The value of [fieldName] among those of [type], or `null` when it is not a
/// known name, nor the plural of one.
///
/// A name that only looks like a known one says something else: `fileName` is
/// not a middle name, and `county` is not a country.
String? inferFromName(String type, String fieldName) {
  final values = _valuesByTypeAndName[type];
  if (values == null) return null;

  final name = normalize(fieldName);
  return values[name] ??
      (name.endsWith('s')
          ? values[name.substring(0, name.length - 1)]
          : null) ??
      (name.endsWith('es') ? values[name.substring(0, name.length - 2)] : null);
}
