/// The `dart_faker` values chosen by name, for each type of field.
///
/// The names are normalized: lowercase, with no underscore.
const Map<String, Map<String, String>> _valuesByTypeAndName = {
  'String': {
    'id': 'faker.identifier.uuid()',
    'displayname': 'faker.person.fullName()',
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
    'homeaddress': 'faker.location.address()',
    'billingaddress': 'faker.location.address()',
    'shippingaddress': 'faker.location.address()',
    'streetaddress': 'faker.location.address()',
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

/// Known names that say too little at the end of a longer one: a `fileName` is
/// not the name of a person, nor an `ipAddress` a place. They match only alone.
const _onlyAlone = {'name', 'title', 'address'};

/// The words of a field name: `homeURL_2` has `home`, `URL` and `2`.
final _word = RegExp('[A-Z]+(?![a-z])|[A-Z]?[a-z]+|[0-9]+');

/// The value of [fieldName] among those of [type], or `null` when it says
/// nothing known.
///
/// The whole name is a known one, or else its last words are, the longest first:
/// `billingCity` is a city and `homePhoneNumber` a phone number. A known name
/// can be in the plural. Names that are generic at the end of another, such as
/// `name`, match only alone.
///
/// Names are never compared by their letters: `county` is not a country.
String? inferFromName(String type, String fieldName) {
  final values = _valuesByTypeAndName[type];
  if (values == null) return null;

  final whole = _valueOf(values, normalize(fieldName));
  if (whole != null) return whole;

  final words = [for (final match in _word.allMatches(fieldName)) match[0]!];
  for (var start = 1; start < words.length; start++) {
    final ending = normalize(words.sublist(start).join());
    final value = _valueOf(values, ending, alone: false);
    if (value != null) return value;
  }
  return null;
}

/// The value of the known [name], or of the one it is the plural of. Unless
/// [name] is the whole name of the field, the generic ones do not count.
String? _valueOf(Map<String, String> values, String name, {bool alone = true}) {
  for (final (ending, length) in const [('', 0), ('s', 1), ('es', 2)]) {
    if (!name.endsWith(ending)) continue;
    final known = name.substring(0, name.length - length);
    if (!alone && _onlyAlone.contains(known)) continue;
    final value = values[known];
    if (value != null) return value;
  }
  return null;
}
