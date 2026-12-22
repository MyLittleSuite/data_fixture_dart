import 'similarity.dart';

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

/// How close a field name must be to a known one.
const double _threshold = 0.85;

/// The value of the known name closest to [fieldName] among those of [type], or
/// `null` when none is close.
String? inferFromName(String type, String fieldName) {
  final values = _valuesByTypeAndName[type];
  if (values == null) return null;

  final name = normalize(fieldName);
  String? best;
  var bestScore = _threshold;
  for (final MapEntry(key: known, value: code) in values.entries) {
    final score = jaroWinkler(name, known);
    if (score > bestScore || (best == null && score == bestScore)) {
      bestScore = score;
      best = code;
    }
  }
  return best;
}
