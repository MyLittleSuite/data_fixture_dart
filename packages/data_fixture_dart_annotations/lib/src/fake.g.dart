// GENERATED CODE - DO NOT MODIFY BY HAND
// Written by data_fixture_dart_generator/tool/generate_fake_annotations.dart
// from the API of dart_faker.

/// The `Casing` of `dart_faker`, for a [Fake] annotation.
enum FakeCasing {
  lower,
  upper,
  mixed,
}

/// The `HashAlgorithm` of `dart_faker`, for a [Fake] annotation.
enum FakeHashAlgorithm {
  md5,
  sha1,
  sha256,
  sha512,
}

/// The `Quantity` of `dart_faker`, for a [Fake] annotation.
enum FakeQuantity {
  length,
  area,
  volume,
  weight,
  speed,
  temperature,
  time,
  data,
}

/// The `Sex` of `dart_faker`, for a [Fake] annotation.
enum FakeSex {
  female,
  male,
}

/// Says which fake value a field of a Model takes, when the Inferred value is
/// not good enough.
///
/// Put it on the field, or on the constructor parameter:
///
/// ```dart
/// class User {
///   @Fake.email(unique: true)
///   final String contact;
///
///   User(this.contact);
/// }
/// ```
///
/// On a list or a set, the annotation gives the value of each element.
/// [Fake.count] sets how many there are, and [Fake.nullable] makes a nullable
/// field sometimes `null`: both combine with the one that gives the value.
///
/// [Fake.never] goes on an enum constant, and [Fake.except] on a field: they
/// leave constants out. [Fake.nameOf] gives the name of a constant, and
/// [Fake.transform] passes the value through a function.
///
/// Except [Fake.oneOf], [Fake.count], [Fake.nullable], [Fake.never],
/// [Fake.except], [Fake.nameOf] and [Fake.transform], each annotation is named
/// after the `dart_faker` method that gives the value, with the module first
/// when the name alone would be ambiguous, as in `Fake.companyName`. Its
/// parameters are those of the method. With `unique: true`, the value comes
/// from `faker.unique` and does not repeat.
class Fake {
  /// The `dart_faker` method, such as `internet.email`.
  final String? method;

  /// The type that [method] returns.
  final String? returnType;

  /// The arguments of [method], as a record with its positional and named
  /// parameters. An argument that was not given is `null`.
  final Record arguments;

  /// Whether the value does not repeat.
  final bool unique;

  /// The names of the parameters that the unique form of [method] takes too.
  final List<String> uniqueParameters;

  /// The constants of [Fake.oneOf].
  final List<Object?>? values;

  /// The number of elements of [Fake.count].
  final int? length;

  /// The probability of [Fake.nullable].
  final double? probability;

  /// Whether this is [Fake.never].
  final bool isNever;

  /// The constants of [Fake.except].
  final List<Enum>? excluded;

  /// The enum of [Fake.nameOf].
  final Type? enumType;

  /// The function of [Fake.transform].
  final Function? function;

  /// One of [values], which are constants of the type of the field.
  const Fake.oneOf(List<Object?> this.values)
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// The list or set has [length] elements, instead of 3.
  const Fake.count(int this.length)
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// The nullable field is `null` with the given [probability], between 0 and
  /// 1. Without this annotation it is never `null`.
  const Fake.nullable({required double this.probability})
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// On an enum constant: the generator never picks it, in any field. A value
  /// chosen by hand, with [Fake.oneOf] or `having`, may still be it.
  const Fake.never()
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = true,
        excluded = null,
        enumType = null,
        function = null;

  /// The generator does not pick the constants of [excluded] for this field,
  /// besides those marked with [Fake.never].
  const Fake.except(List<Enum> this.excluded)
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        enumType = null,
        function = null;

  /// The Dart name, such as `red` for `Colour.red`, of a constant of the enum
  /// [enumType].
  const Fake.nameOf(Type this.enumType)
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        function = null;

  /// [function] applied to a value of the type of its first parameter, which is
  /// generated as for a field of that type with the same name. It is a public
  /// top-level function or static method, not generic, with one required
  /// parameter.
  const Fake.transform(Function this.function)
      : method = null,
        returnType = null,
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null;

  /// A `String` from `faker.hacker.abbreviation()`.
  ///
  /// Returns a technical abbreviation, for example `SQL`.
  const Fake.abbreviation({
    this.unique = false,
  })  : method = 'hacker.abbreviation',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.accountName()`.
  ///
  /// Returns the name of a bank account, for example `Personal Checking`.
  const Fake.accountName({
    this.unique = false,
  })  : method = 'finance.accountName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.accountNumber()`.
  ///
  /// Returns an account number of [length] digits, leading zeros included, for
  /// example `12345678`. The default of eight digits is the UK length. No
  /// reserved range is published, so a value can coincide with a real one.
  ///
  /// Throws an [ArgumentError] when [length] is not between 4 and 17.
  const Fake.accountNumber({
    int? length,
    this.unique = false,
  })  : method = 'finance.accountNumber',
        returnType = 'String',
        arguments = (length: length,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.accountType()`.
  ///
  /// Returns the type of a bank account, for example `Checking`.
  const Fake.accountType({
    this.unique = false,
  })  : method = 'finance.accountType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.address()`.
  ///
  /// Returns a full address in the order and with the separators of the
  /// FakerLocale, for example `221 Maple Avenue, Austin, Texas 78701`.
  ///
  /// Throws an `UnsupportedError` naming `address` when the FakerLocale does not
  /// define the address format.
  const Fake.address()
      : method = 'location.address',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.adjective()`.
  ///
  /// Returns an adjective, for example `curious`.
  const Fake.adjective({
    this.unique = false,
  })  : method = 'word.adjective',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.adverb()`.
  ///
  /// Returns an adverb, for example `quickly`.
  const Fake.adverb({
    this.unique = false,
  })  : method = 'word.adverb',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.aircraftType()`.
  ///
  /// Returns the name of an aircraft type, for example `Boeing 737-800`.
  const Fake.aircraftType({
    this.unique = false,
  })  : method = 'airline.aircraftType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.airlineIataCode()`.
  ///
  /// Returns the IATA code of an airline, two characters, for example `DL`.
  const Fake.airlineIataCode({
    this.unique = false,
  })  : method = 'airline.airlineIataCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.airlineName()`.
  ///
  /// Returns the name of an airline, for example `Delta Air Lines`.
  const Fake.airlineName({
    this.unique = false,
  })  : method = 'airline.airlineName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.airportIataCode()`.
  ///
  /// Returns the IATA code of an airport, three letters, for example `CDG`.
  const Fake.airportIataCode({
    this.unique = false,
  })  : method = 'airline.airportIataCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.airportName()`.
  ///
  /// Returns the name of an airport, for example `Charles de Gaulle
  /// International Airport`.
  const Fake.airportName({
    this.unique = false,
  })  : method = 'airline.airportName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.music.albumTitle()`.
  ///
  /// Returns an invented album title, for example `Garden in Gold`.
  const Fake.albumTitle({
    this.unique = false,
  })  : method = 'music.albumTitle',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.alphabeticString()`.
  ///
  /// Returns a string of [length] letters, in the case set by [casing].
  const Fake.alphabeticString({
    int? length,
    FakeCasing? casing,
  })  : method = 'alphabeticString',
        returnType = 'String',
        arguments = (
          length: length,
          casing: casing,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.alphanumericString()`.
  ///
  /// Returns a string of [length] letters and digits, letters in the case set
  /// by [casing].
  const Fake.alphanumericString({
    int? length,
    FakeCasing? casing,
  })  : method = 'alphanumericString',
        returnType = 'String',
        arguments = (
          length: length,
          casing: casing,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.amount()`.
  ///
  /// Returns a decimal amount between [min] and [max], both inclusive, with
  /// exactly [decimals] digits after the decimal point, for example `123.45`.
  ///
  /// Throws an [ArgumentError] when [min] is greater than [max], a bound is not
  /// finite, [decimals] is not between 0 and 10, or the range holds more than
  /// 2^53 steps of the given precision.
  const Fake.amount({
    double? min,
    double? max,
    int? decimals,
  })  : method = 'finance.amount',
        returnType = 'String',
        arguments = (
          min: min,
          max: max,
          decimals: decimals,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.type()`.
  ///
  /// Returns an animal type, for example `dog` or `polar bear`.
  const Fake.animalType({
    this.unique = false,
  })  : method = 'animal.type',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.apiKey()`.
  ///
  /// Returns an API key, `dfk_test_` followed by 32 letters and digits, for
  /// example `dfk_test_Qm3Zx0pLa9Rt...`. The key is for test fixtures and
  /// cannot authenticate against a real service.
  const Fake.apiKey({
    this.unique = false,
  })  : method = 'identifier.apiKey',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.software.appName()`.
  ///
  /// Returns an application name made of two words, for example `Brisk
  /// Harbor`. The words are invented, so the name avoids real products.
  const Fake.appName({
    this.unique = false,
  })  : method = 'software.appName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.image.avatarUrl()`.
  ///
  /// Returns the URL of an avatar image of [size] pixels square, with a random
  /// identifier, for example `https://example.com/avatars/3fa9c2d1e0b47a65-128.png`.
  ///
  /// Throws an [ArgumentError] when [size] is not positive.
  const Fake.avatarUrl({
    int? size,
    String? host,
  })  : method = 'image.avatarUrl',
        returnType = 'String',
        arguments = (
          size: size,
          host: host,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.bic()`.
  ///
  /// Returns a BIC (ISO 9362), eight or eleven characters, for example
  /// `ABCDGB0A`.
  const Fake.bic({
    String? countryCode,
  })  : method = 'finance.bic',
        returnType = 'String',
        arguments = (countryCode: countryCode,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.bicycleType()`.
  ///
  /// Returns the type of a bicycle, for example `Mountain bike`.
  const Fake.bicycleType({
    this.unique = false,
  })  : method = 'vehicle.bicycleType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.binaryString()`.
  ///
  /// Returns a string of [length] binary digits, 0 or 1.
  const Fake.binaryString({
    int? length,
  })  : method = 'binaryString',
        returnType = 'String',
        arguments = (length: length,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.bio()`.
  ///
  /// Returns a short bio: one sentence that names a job and a hobby, for
  /// example `Works as Senior Brand Officer and spends free time on Chess.`
  const Fake.bio({
    this.unique = false,
  })  : method = 'person.bio',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.bird()`.
  ///
  /// Returns a bird species, for example `American Robin`.
  const Fake.bird({
    this.unique = false,
  })  : method = 'animal.bird',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `DateTime` from `faker.date.birthdate()`.
  ///
  /// Returns the birthdate of a person whose age on the Reference date is
  /// between [minAge] and [maxAge] years, both inclusive, for example
  /// `1990-05-03 00:00:00.000Z`. The result is a day, at midnight UTC.
  ///
  /// Throws an [ArgumentError] when [minAge] is negative, or when [maxAge] is
  /// less than [minAge].
  const Fake.birthdate({
    int? minAge,
    int? maxAge,
  })  : method = 'date.birthdate',
        returnType = 'DateTime',
        arguments = (
          minAge: minAge,
          maxAge: maxAge,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.bitcoinAddress()`.
  ///
  /// Returns a Bitcoin address. Legacy addresses (the default) start with `1`
  /// and carry a Base58Check checksum. With [segwit] true the address is a
  /// native SegWit one that starts with `bc1q` and carries a Bech32 checksum
  /// (BIP-173). With [valid] false the checksum is wrong.
  const Fake.bitcoinAddress({
    bool? segwit,
    bool? valid,
    this.unique = false,
  })  : method = 'finance.bitcoinAddress',
        returnType = 'String',
        arguments = (
          segwit: segwit,
          valid: valid,
        ),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.medical.bloodType()`.
  ///
  /// Returns an ABO and Rh blood type, for example `AB+`.
  const Fake.bloodType({
    this.unique = false,
  })  : method = 'medical.bloodType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.book.genre()`.
  ///
  /// Returns a book genre, for example `Mystery`.
  const Fake.bookGenre({
    this.unique = false,
  })  : method = 'book.genre',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `bool` from `faker.boolean()`.
  ///
  /// Returns true or false with equal probability.
  const Fake.boolean()
      : method = 'boolean',
        returnType = 'bool',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.git.branchName()`.
  ///
  /// Returns a branch name made of a prefix, a verb and an object, for example
  /// `feature/add-login-form`.
  const Fake.branchName({
    this.unique = false,
  })  : method = 'git.branchName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.buildingNumber()`.
  ///
  /// Returns a building number, for example `221`. Numbers run from 1 to 9999.
  const Fake.buildingNumber()
      : method = 'location.buildingNumber',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.buzzword()`.
  ///
  /// Returns a buzzword, a word used in business writing, for example
  /// `Synergistic`.
  const Fake.buzzword({
    this.unique = false,
  })  : method = 'company.buzzword',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.cat()`.
  ///
  /// Returns a cat breed, for example `Siamese`.
  const Fake.cat({
    this.unique = false,
  })  : method = 'animal.cat',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.catchPhrase()`.
  ///
  /// Returns a catch phrase: an adjective, a descriptor and a noun of the
  /// FakerLocale, with the first letter in upper case, for example
  /// `Multi-tiered client-server neural-net`.
  const Fake.catchPhrase({
    this.unique = false,
  })  : method = 'company.catchPhrase',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.city()`.
  ///
  /// Returns the name of a city or town, for example `Austin`. In `it_IT` it is
  /// an Italian comune.
  const Fake.city({
    this.unique = false,
  })  : method = 'location.city',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.cmyk()`.
  ///
  /// Returns a CMYK color as whole percentages, for example
  /// `cmyk(10%, 20%, 30%, 0%)`. Each component is between 0% and 100%.
  const Fake.cmyk()
      : method = 'color.cmyk',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.database.collation()`.
  ///
  /// Returns a collation name, for example `utf8mb4_unicode_ci`.
  const Fake.collation({
    this.unique = false,
  })  : method = 'database.collation',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.name()`.
  ///
  /// Returns a human-readable color name, for example `Teal` or `Mint green`.
  const Fake.colorName({
    this.unique = false,
  })  : method = 'color.name',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.database.columnName()`.
  ///
  /// Returns a column name in lower snake case, for example `created_at`.
  const Fake.columnName({
    this.unique = false,
  })  : method = 'database.columnName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.database.columnType()`.
  ///
  /// Returns an SQL column type, for example `VARCHAR(255)`.
  const Fake.columnType({
    this.unique = false,
  })  : method = 'database.columnType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.department()`.
  ///
  /// Returns the name of a department of a shop, for example `Electronics`.
  const Fake.commerceDepartment({
    this.unique = false,
  })  : method = 'commerce.department',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.git.commitEntry()`.
  ///
  /// Returns a commit as `git log` prints it: the commit hash, the author with
  /// an email on the reserved `example.com` domain, the date, and the message
  /// indented by four spaces. The date is at most three years before the
  /// Reference date, in UTC.
  const Fake.commitEntry()
      : method = 'git.commitEntry',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.git.commitHash()`.
  ///
  /// Returns a commit hash: 40 lower case hexadecimal digits, or the 7 digits
  /// of an abbreviated hash when [abbreviated] is true.
  const Fake.commitHash({
    bool? abbreviated,
  })  : method = 'git.commitHash',
        returnType = 'String',
        arguments = (abbreviated: abbreviated,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.git.commitMessage()`.
  ///
  /// Returns a commit message in the Conventional Commits form, for example
  /// `fix(auth): handle expired session`. The scope is present in most messages.
  const Fake.commitMessage()
      : method = 'git.commitMessage',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.department()`.
  ///
  /// Returns the name of a department of an organisation, for example
  /// `Human Resources`.
  const Fake.companyDepartment({
    this.unique = false,
  })  : method = 'company.department',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.name()`.
  ///
  /// Returns a company name: a last name followed by a company suffix of the
  /// FakerLocale, written in the order of the FakerLocale, for example `Lovelace Inc`.
  const Fake.companyName({
    this.unique = false,
  })  : method = 'company.name',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.suffix()`.
  ///
  /// Returns a company suffix of the FakerLocale, for example `Inc` in English
  /// (United States) or `S.r.l.` in Italian (Italy).
  const Fake.companySuffix({
    this.unique = false,
  })  : method = 'company.suffix',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.taxId()`.
  ///
  /// Returns a company tax ID in the format of the FakerLocale, for example the
  /// partita IVA in Italy, the SIRET in France, the CIF in Spain, the CNPJ in
  /// Brazil or the EIN in the United States.
  ///
  /// Throws an [UnsupportedError] naming `company_tax_id` and the FakerLocale when
  /// the FakerLocale does not define it.
  const Fake.companyTaxId({
    bool? valid,
    this.unique = false,
  })  : method = 'company.taxId',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.medical.condition()`.
  ///
  /// Returns the name of a generic body-system category of disorder, for
  /// example `Respiratory disorder`. It names a category, not a diagnosis.
  const Fake.condition({
    this.unique = false,
  })  : method = 'medical.condition',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.conjunction()`.
  ///
  /// Returns a conjunction, for example `because`.
  const Fake.conjunction({
    this.unique = false,
  })  : method = 'word.conjunction',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.space.constellation()`.
  ///
  /// Returns the name of one of the 88 constellations, for example `Orion`.
  const Fake.constellation({
    this.unique = false,
  })  : method = 'space.constellation',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.country()`.
  ///
  /// Returns the name of a country, for example `United States`.
  const Fake.country({
    this.unique = false,
  })  : method = 'location.country',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.countryCode()`.
  ///
  /// Returns an ISO 3166-1 alpha-2 country code, for example `US`.
  const Fake.countryCode({
    this.unique = false,
  })  : method = 'location.countryCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hardware.cpu()`.
  ///
  /// Returns a generic CPU descriptor: architecture, core count and clock
  /// speed, for example `x86-64 8-core 3.2 GHz`.
  const Fake.cpu({
    this.unique = false,
  })  : method = 'hardware.cpu',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.creditCardCvv()`.
  ///
  /// Returns the security code (CVV) of a card: three digits, or four for
  /// American Express. Without [issuer] it has three digits.
  ///
  /// Throws an [ArgumentError] when [issuer] names no known network.
  const Fake.creditCardCvv({
    String? issuer,
  })  : method = 'finance.creditCardCvv',
        returnType = 'String',
        arguments = (issuer: issuer,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.creditCardExpiry()`.
  ///
  /// Returns a card expiry date as `MM/YY`, between one and five years after
  /// the Reference date, for example `03/27`.
  const Fake.creditCardExpiry()
      : method = 'finance.creditCardExpiry',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.creditCardIssuer()`.
  ///
  /// Returns the name of a card network, for example `Visa`. Pass it to
  /// [creditCardNumber] or [creditCardCvv] to get a card of that network.
  const Fake.creditCardIssuer()
      : method = 'finance.creditCardIssuer',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.creditCardNumber()`.
  ///
  /// Returns a payment card number of [issuer] (a name from
  /// [creditCardIssuer], matched without case): one of the test card numbers
  /// that payment processors publish, which never belong to a real account and
  /// pass the Luhn check. Without [issuer] a network is drawn at random.
  ///
  /// Throws an [ArgumentError] when [issuer] names no known network.
  const Fake.creditCardNumber({
    String? issuer,
    bool? valid,
    this.unique = false,
  })  : method = 'finance.creditCardNumber',
        returnType = 'String',
        arguments = (
          issuer: issuer,
          valid: valid,
        ),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.cronExpression()`.
  ///
  /// Returns a five-field POSIX cron expression, for example `*/15 9-17 * * 1-5`.
  const Fake.cronExpression()
      : method = 'system.cronExpression',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.currencyCode()`.
  ///
  /// Returns an ISO 4217 currency code, for example `EUR`.
  const Fake.currencyCode({
    this.unique = false,
  })  : method = 'finance.currencyCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.currencyName()`.
  ///
  /// Returns the name of a currency, for example `Euro`.
  const Fake.currencyName({
    this.unique = false,
  })  : method = 'finance.currencyName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.currencyNumericCode()`.
  ///
  /// Returns the ISO 4217 numeric code of a currency, three digits, for example
  /// `978`.
  const Fake.currencyNumericCode({
    this.unique = false,
  })  : method = 'finance.currencyNumericCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.currencySymbol()`.
  ///
  /// Returns the symbol of a currency, for example `€`. Currencies without a
  /// symbol return their code.
  const Fake.currencySymbol()
      : method = 'finance.currencySymbol',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.image.dataUri()`.
  ///
  /// Returns the SVG placeholder of [width] by [height] pixels as a data URI,
  /// for example `data:image/svg+xml;base64,PHN2Zy...`, which an image
  /// widget or an `<img>` tag can show without a network request.
  ///
  /// Throws an [ArgumentError] when [width] or [height] is not positive.
  const Fake.dataUri({
    int? width,
    int? height,
  })  : method = 'image.dataUri',
        returnType = 'String',
        arguments = (
          width: width,
          height: height,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `double` from `faker.decimal()`.
  ///
  /// Returns a decimal number between [min] and [max], both inclusive.
  ///
  /// Throws an [ArgumentError] when [min] is greater than [max], when a bound
  /// is not finite, when [precision] is negative, or when no value with that
  /// precision lies between the bounds.
  const Fake.decimal({
    double? min,
    double? max,
    int? precision,
  })  : method = 'decimal',
        returnType = 'double',
        arguments = (
          min: min,
          max: max,
          precision: precision,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.education.degree()`.
  ///
  /// Returns the name of an academic or vocational degree, for example
  /// `Bachelor of Science`.
  const Fake.degree({
    this.unique = false,
  })  : method = 'education.degree',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.direction()`.
  ///
  /// Returns a direction, for example `Northeast`.
  const Fake.direction({
    this.unique = false,
  })  : method = 'location.direction',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.directoryPath()`.
  ///
  /// Returns an absolute POSIX directory path of one to three segments, for
  /// example `/srv/exports/reports`.
  const Fake.directoryPath()
      : method = 'system.directoryPath',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.dish()`.
  ///
  /// Returns the name of a dish, for example `Pizza margherita`.
  const Fake.dish({
    this.unique = false,
  })  : method = 'food.dish',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hardware.display()`.
  ///
  /// Returns a generic display descriptor: resolution, panel technology and
  /// refresh rate, for example `2560x1440 IPS 144 Hz`.
  const Fake.display({
    this.unique = false,
  })  : method = 'hardware.display',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.displayName()`.
  ///
  /// Returns a display name: a first name and the initial of a last name, for
  /// example `Ada L.`.
  const Fake.displayName()
      : method = 'internet.displayName',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.displayP3()`.
  ///
  /// Returns a color in the Display P3 space of the `color()` function, for
  /// example `color(display-p3 0.2 0.76 0.4)`: an sRGB color expressed in the
  /// wider gamut, with channels from 0 to 1.
  const Fake.displayP3()
      : method = 'color.displayP3',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.dog()`.
  ///
  /// Returns a dog breed, for example `Border collie`.
  const Fake.dog({
    this.unique = false,
  })  : method = 'animal.dog',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.domain()`.
  ///
  /// Returns a domain name, for example `example.org`.
  const Fake.domain({
    bool? realistic,
  })  : method = 'internet.domain',
        returnType = 'String',
        arguments = (realistic: realistic,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.domainSuffix()`.
  ///
  /// Returns a top-level domain without the dot, for example `test`.
  const Fake.domainSuffix({
    bool? realistic,
  })  : method = 'internet.domainSuffix',
        returnType = 'String',
        arguments = (realistic: realistic,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.drink()`.
  ///
  /// Returns the name of a drink, for example `Espresso`.
  const Fake.drink({
    this.unique = false,
  })  : method = 'food.drink',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.drivingLicenceNumber()`.
  ///
  /// Returns a driving licence number in the format of the FakerLocale. The
  /// `valid` argument works as in [taxId].
  ///
  /// Throws an [UnsupportedError] naming `driving_licence_number` and the
  /// FakerLocale when the FakerLocale does not define it.
  const Fake.drivingLicenceNumber({
    bool? valid,
    this.unique = false,
  })  : method = 'person.drivingLicenceNumber',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `Duration` from `faker.date.duration()`.
  ///
  /// Returns a duration between [min] and [max], both inclusive, counted in
  /// whole seconds. The default is any duration up to one day.
  ///
  /// Throws an [ArgumentError] when [min] is negative or greater than [max].
  const Fake.duration({
    Duration? min,
    Duration? max,
  })  : method = 'date.duration',
        returnType = 'Duration',
        arguments = (
          min: min,
          max: max,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.ean13()`.
  ///
  /// Returns an EAN-13, thirteen digits, for example `2104567890128`. The
  /// number starts with 2, the GS1 restricted circulation range, and the last
  /// digit is the GS1 mod 10 check digit. With [valid] false the check digit
  /// is wrong.
  const Fake.ean13({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.ean13',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.ean8()`.
  ///
  /// Returns an EAN-8, eight digits, starting with 2 as [ean13] does. With
  /// [valid] false the check digit is wrong.
  const Fake.ean8({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.ean8',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.email()`.
  ///
  /// Returns an email address, for example `ada.lovelace42@example.com`.
  const Fake.email({
    bool? realistic,
    this.unique = false,
  })  : method = 'internet.email',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.emoji.animal()`.
  ///
  /// Returns an animal face, for example 🐱.
  const Fake.emojiAnimal({
    this.unique = false,
  })  : method = 'emoji.animal',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.emoji.food()`.
  ///
  /// Returns a food, for example 🍕.
  const Fake.emojiFood({
    this.unique = false,
  })  : method = 'emoji.food',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.database.engine()`.
  ///
  /// Returns the name of a database engine, for example `PostgreSQL`.
  const Fake.engine({
    this.unique = false,
  })  : method = 'database.engine',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.ethereumAddress()`.
  ///
  /// Returns an Ethereum address, `0x` and forty hexadecimal digits, with the
  /// upper and lower case letters of the EIP-55 checksum. With [valid] false
  /// the case of one letter is wrong. The address is random and is not checked
  /// against the chain.
  const Fake.ethereumAddress({
    bool? valid,
    this.unique = false,
  })  : method = 'finance.ethereumAddress',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.fileExtension()`.
  ///
  /// Returns a file extension without the dot, for example `pdf`.
  const Fake.fileExtension({
    this.unique = false,
  })  : method = 'system.fileExtension',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.fileName()`.
  ///
  /// Returns a file name made of a base name and an extension, for example
  /// `invoice.pdf`.
  const Fake.fileName({
    this.unique = false,
  })  : method = 'system.fileName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.filePath()`.
  ///
  /// Returns an absolute POSIX file path: a directory path and a file name,
  /// for example `/var/cache/notes.txt`.
  const Fake.filePath()
      : method = 'system.filePath',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.firstName()`.
  ///
  /// Returns a first name, for example `Ada`.
  const Fake.firstName({
    FakeSex? sex,
    bool? weighted,
    this.unique = false,
  })  : method = 'person.firstName',
        returnType = 'String',
        arguments = (
          sex: sex,
          weighted: weighted,
        ),
        uniqueParameters = const ['sex'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.fish()`.
  ///
  /// Returns a fish species, for example `Atlantic cod`.
  const Fake.fish({
    this.unique = false,
  })  : method = 'animal.fish',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.flightNumber()`.
  ///
  /// Returns a flight number: an IATA airline code followed by one to four
  /// digits, for example `DL1234`. The code is drawn on its own, so it need
  /// not be the code of an airline returned by another call.
  const Fake.flightNumber()
      : method = 'airline.flightNumber',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.book.format()`.
  ///
  /// Returns a book format, for example `Paperback`.
  const Fake.format({
    this.unique = false,
  })  : method = 'book.format',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.fruit()`.
  ///
  /// Returns the name of a fruit, for example `Mango`.
  const Fake.fruit({
    this.unique = false,
  })  : method = 'food.fruit',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.fuel()`.
  ///
  /// Returns a fuel or energy source, for example `Diesel`.
  const Fake.fuel({
    this.unique = false,
  })  : method = 'vehicle.fuel',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.fullName()`.
  ///
  /// Returns a first name and a last name in the order and with the
  /// separators of the FakerLocale, for example `Ada Lovelace`.
  const Fake.fullName({
    FakeSex? sex,
    bool? weighted,
    this.unique = false,
  })  : method = 'person.fullName',
        returnType = 'String',
        arguments = (
          sex: sex,
          weighted: weighted,
        ),
        uniqueParameters = const ['sex'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `DateTime` from `faker.date.future()`.
  ///
  /// Returns a date and time between the Reference date and [years] years
  /// after it.
  ///
  /// Throws an [ArgumentError] when [years] is not at least 1.
  const Fake.future({
    int? years,
  })  : method = 'date.future',
        returnType = 'DateTime',
        arguments = (years: years,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.gender()`.
  ///
  /// Returns a gender identity, for example `Non-binary`. It is independent of
  /// [sex].
  const Fake.gender({
    this.unique = false,
  })  : method = 'person.gender',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hacker.noun()`.
  ///
  /// Returns a technical noun, for example `firewall`.
  const Fake.hackerNoun({
    this.unique = false,
  })  : method = 'hacker.noun',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hacker.verb()`.
  ///
  /// Returns a technical verb in its base form, for example `back up`.
  const Fake.hackerVerb({
    this.unique = false,
  })  : method = 'hacker.verb',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.hash()`.
  ///
  /// Returns a hash of the length of [algorithm], as lower-case hexadecimal
  /// digits. The default is SHA-256. The digest is random, not the hash of an
  /// input.
  const Fake.hash({
    FakeHashAlgorithm? algorithm,
    this.unique = false,
  })  : method = 'identifier.hash',
        returnType = 'String',
        arguments = (algorithm: algorithm,),
        uniqueParameters = const ['algorithm'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.hex()`.
  ///
  /// Returns a hex color with six lower case digits, for example `#1a2b3c`.
  const Fake.hex()
      : method = 'color.hex',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hexString()`.
  ///
  /// Returns a string of [length] hexadecimal digits.
  const Fake.hexString({
    int? length,
    FakeCasing? casing,
  })  : method = 'hexString',
        returnType = 'String',
        arguments = (
          length: length,
          casing: casing,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.hobby()`.
  ///
  /// Returns a hobby, for example `Chess`.
  const Fake.hobby({
    this.unique = false,
  })  : method = 'person.hobby',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.hsl()`.
  ///
  /// Returns an HSL color in CSS notation, for example `hsl(210, 40%, 55%)`.
  /// The hue is between 0 and 359 degrees, and the saturation and lightness
  /// are whole percentages.
  const Fake.hsl()
      : method = 'color.hsl',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.hsla()`.
  ///
  /// Returns an HSL color with an alpha channel in CSS notation, for example
  /// `hsla(210, 40%, 55%, 0.50)`.
  const Fake.hsla()
      : method = 'color.hsla',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.httpMethod()`.
  ///
  /// Returns an HTTP request method, such as `GET`.
  const Fake.httpMethod()
      : method = 'internet.httpMethod',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `int` from `faker.internet.httpStatusCode()`.
  ///
  /// Returns a common HTTP status code, such as 404.
  const Fake.httpStatusCode()
      : method = 'internet.httpStatusCode',
        returnType = 'int',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.hwb()`.
  ///
  /// Returns an HWB color in CSS Color Level 4 notation, for example
  /// `hwb(210 20% 10%)`. The hue is between 0 and 359 degrees, and the
  /// whiteness and blackness are whole percentages.
  const Fake.hwb()
      : method = 'color.hwb',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.iban()`.
  ///
  /// Returns an IBAN, for example `GB82WEST12345698765432`.
  ///
  /// Throws an [ArgumentError] when [countryCode] is not an IBAN country, and an
  /// [UnsupportedError] when the FakerLocale defines no IBAN country and none is
  /// given.
  const Fake.iban({
    String? countryCode,
    bool? valid,
    this.unique = false,
  })  : method = 'finance.iban',
        returnType = 'String',
        arguments = (
          countryCode: countryCode,
          valid: valid,
        ),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.imei()`.
  ///
  /// Returns an IMEI, fifteen digits, for example `001234567890127`.
  const Fake.imei({
    bool? valid,
    this.unique = false,
  })  : method = 'finance.imei',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.industry()`.
  ///
  /// Returns the name of a business sector, for example `Software`.
  const Fake.industry({
    this.unique = false,
  })  : method = 'company.industry',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.ingredient()`.
  ///
  /// Returns the name of an ingredient, for example `Parmesan cheese`.
  const Fake.ingredient({
    this.unique = false,
  })  : method = 'food.ingredient',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.insect()`.
  ///
  /// Returns an insect species, for example `Honey bee`.
  const Fake.insect({
    this.unique = false,
  })  : method = 'animal.insect',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.education.institution()`.
  ///
  /// Returns an invented institution name, for example `Halvern College`.
  /// The name belongs to no real institution.
  const Fake.institution({
    this.unique = false,
  })  : method = 'education.institution',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.music.instrument()`.
  ///
  /// Returns an instrument, for example `Acoustic guitar`.
  const Fake.instrument({
    this.unique = false,
  })  : method = 'music.instrument',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `int` from `faker.integer()`.
  ///
  /// Returns an integer between [min] and [max], both inclusive.
  const Fake.integer({
    required int min,
    required int max,
  })  : method = 'integer',
        returnType = 'int',
        arguments = (
          min: min,
          max: max,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.interjection()`.
  ///
  /// Returns an interjection, for example `oops`.
  const Fake.interjection({
    this.unique = false,
  })  : method = 'word.interjection',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.slug()`.
  ///
  /// Returns a slug, the lower-case words of a name joined by a hyphen, for
  /// example `ada-lovelace`.
  const Fake.internetSlug()
      : method = 'internet.slug',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.ipv4()`.
  ///
  /// Returns an IPv4 address, for example `192.0.2.17`.
  const Fake.ipv4({
    bool? realistic,
    this.unique = false,
  })  : method = 'internet.ipv4',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.ipv6()`.
  ///
  /// Returns an IPv6 address in full form, for example
  /// `2001:0db8:4f2a:0007:9c1e:0b33:52d8:e4a1`.
  const Fake.ipv6({
    bool? realistic,
    this.unique = false,
  })  : method = 'internet.ipv6',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.isbn10()`.
  ///
  /// Returns an ISBN-10 without hyphens, for example `030640615X`, with its
  /// check digit (ISO 2108): weights 10 to 2 modulo 11, `X` for 10. With
  /// [valid] false the check digit is wrong.
  const Fake.isbn10({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.isbn10',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.isbn13()`.
  ///
  /// Returns an ISBN-13 without hyphens, with the 978 or 979 prefix and the
  /// GS1 check digit. With [valid] false the check digit is wrong.
  const Fake.isbn13({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.isbn13',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.issn()`.
  ///
  /// Returns an ISSN in the printed form `NNNN-NNNC`, for example `0317-8471`,
  /// with its check digit (ISO 3297): weights 8 to 2 modulo 11, `X` for 10.
  /// With [valid] false the check digit is wrong.
  const Fake.issn({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.issn',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.jobArea()`.
  ///
  /// Returns the area of a job title, for example `Brand`.
  const Fake.jobArea({
    this.unique = false,
  })  : method = 'person.jobArea',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.jobDescriptor()`.
  ///
  /// Returns the descriptor that starts a job title, for example `Senior`.
  const Fake.jobDescriptor({
    this.unique = false,
  })  : method = 'person.jobDescriptor',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.jobTitle()`.
  ///
  /// Returns a job title made of a descriptor, an area and a type, for example
  /// `Senior Brand Officer`.
  const Fake.jobTitle({
    this.unique = false,
  })  : method = 'person.jobTitle',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.jobType()`.
  ///
  /// Returns the type of a job title, for example `Officer`.
  const Fake.jobType({
    this.unique = false,
  })  : method = 'person.jobType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.jwt()`.
  ///
  /// Returns a JSON Web Token with three base64url parts, for example a
  /// header, a payload with a numeric subject and the Reference date as issue
  /// time, and a random signature.
  const Fake.jwt()
      : method = 'internet.jwt',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.lab()`.
  ///
  /// Returns a Lab color in CSS Color Level 4 notation, for example
  /// `lab(52.23% 40.12 59.91)`, in the D50 white point CSS uses. The color is an
  /// sRGB color converted, so it is always inside the sRGB gamut.
  const Fake.lab()
      : method = 'color.lab',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.languageCode()`.
  ///
  /// Returns an ISO 639-1 language code, for example `en`.
  const Fake.languageCode({
    this.unique = false,
  })  : method = 'location.languageCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.lastName()`.
  ///
  /// Returns a last name, for example `Lovelace`.
  const Fake.lastName({
    bool? weighted,
    this.unique = false,
  })  : method = 'person.lastName',
        returnType = 'String',
        arguments = (weighted: weighted,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `double` from `faker.location.latitude()`.
  ///
  /// Returns a latitude between [min] and [max], both inclusive, rounded to
  /// four decimal places, for example `30.2672`.
  const Fake.latitude({
    double? min,
    double? max,
  })  : method = 'location.latitude',
        returnType = 'double',
        arguments = (
          min: min,
          max: max,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.lch()`.
  ///
  /// Returns an LCH color in CSS Color Level 4 notation, for example
  /// `lch(52.23% 72.1 56.2)`: the lightness, the chroma and the hue in degrees
  /// of the same color as [lab].
  const Fake.lch()
      : method = 'color.lch',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.software.licence()`.
  ///
  /// Returns a software licence by its SPDX identifier, for example `MIT` or
  /// `Apache-2.0`.
  const Fake.licence({
    this.unique = false,
  })  : method = 'software.licence',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.lines()`.
  ///
  /// Returns [count] sentences, one per line, separated by line feeds.
  ///
  /// Throws an [ArgumentError] when [count] is negative.
  const Fake.lines({
    int? count,
  })  : method = 'lorem.lines',
        returnType = 'String',
        arguments = (count: count,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.localeCode()`.
  ///
  /// Returns a locale code made of a language code and a country code, for
  /// example `en_US`.
  const Fake.localeCode({
    this.unique = false,
  })  : method = 'location.localeCode',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `double` from `faker.location.longitude()`.
  ///
  /// Returns a longitude between [min] and [max], both inclusive, rounded to
  /// four decimal places, for example `-97.7431`.
  const Fake.longitude({
    double? min,
    double? max,
  })  : method = 'location.longitude',
        returnType = 'double',
        arguments = (
          min: min,
          max: max,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.slug()`.
  ///
  /// Returns [wordCount] lower case lorem words joined by hyphens, for example
  /// `lorem-ipsum-dolor`, for URL paths and identifiers.
  ///
  /// Throws an [ArgumentError] when [wordCount] is negative.
  const Fake.loremSlug({
    int? wordCount,
  })  : method = 'lorem.slug',
        returnType = 'String',
        arguments = (wordCount: wordCount,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.word()`.
  ///
  /// Returns one lorem word, for example `ipsum`.
  const Fake.loremWord({
    this.unique = false,
  })  : method = 'lorem.word',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.macAddress()`.
  ///
  /// Returns a MAC address with lower-case hex octets, for example
  /// `02:5a:1c:9e:3f:07`.
  const Fake.macAddress({
    bool? realistic,
    this.unique = false,
  })  : method = 'internet.macAddress',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.manufacturer()`.
  ///
  /// Returns the name of a car manufacturer, for example `Volkswagen`.
  const Fake.manufacturer({
    this.unique = false,
  })  : method = 'vehicle.manufacturer',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.measurement.measure()`.
  ///
  /// Returns a value and a unit of [quantity] joined by a space, for example
  /// `412.07 km`.
  const Fake.measure({
    FakeQuantity? quantity,
  })  : method = 'measurement.measure',
        returnType = 'String',
        arguments = (quantity: quantity,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.meat()`.
  ///
  /// Returns the name of a meat, for example `Lamb`.
  const Fake.meat({
    this.unique = false,
  })  : method = 'food.meat',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hardware.memory()`.
  ///
  /// Returns a generic memory descriptor: capacity and technology, for example
  /// `16 GB DDR5`.
  const Fake.memory({
    this.unique = false,
  })  : method = 'hardware.memory',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.measurement.metricPrefix()`.
  ///
  /// Returns the name of a metric prefix in the FakerLocale of the Faker, for
  /// example `kilo` in English or `chilo` in Italian.
  const Fake.metricPrefix({
    this.unique = false,
  })  : method = 'measurement.metricPrefix',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.measurement.metricPrefixSymbol()`.
  ///
  /// Returns the symbol of a metric prefix, for example `k` for kilo.
  const Fake.metricPrefixSymbol()
      : method = 'measurement.metricPrefixSymbol',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.middleName()`.
  ///
  /// Returns a middle name, for example `Marie`.
  const Fake.middleName({
    FakeSex? sex,
    bool? weighted,
    this.unique = false,
  })  : method = 'person.middleName',
        returnType = 'String',
        arguments = (
          sex: sex,
          weighted: weighted,
        ),
        uniqueParameters = const ['sex'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.mimeType()`.
  ///
  /// Returns a MIME type, for example `application/pdf`.
  const Fake.mimeType({
    this.unique = false,
  })  : method = 'system.mimeType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.model()`.
  ///
  /// Returns a model name made of a generic word and a number, for example
  /// `Comet 42`. The words are not trademarks, so the name is a placeholder
  /// and not a real car model.
  const Fake.model()
      : method = 'vehicle.model',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.date.monthName()`.
  ///
  /// Returns the name of a month, in the FakerLocale of the Faker, for example
  /// `January`.
  const Fake.monthName({
    this.unique = false,
  })  : method = 'date.monthName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.space.moon()`.
  ///
  /// Returns the name of a moon of a planet, for example `Titan`. The Moon of
  /// the Earth is included as `Moon`.
  const Fake.moon({
    this.unique = false,
  })  : method = 'space.moon',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.music.genre()`.
  ///
  /// Returns a music genre, for example `Jazz`.
  const Fake.musicGenre({
    this.unique = false,
  })  : method = 'music.genre',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.nanoid()`.
  ///
  /// Returns a nanoid of [length] characters (21 by default) from letters,
  /// digits, `_` and `-`, for example `V1StGXR8_Z5jdHi6B-myT`.
  ///
  /// Throws an [ArgumentError] when [length] is less than 1.
  const Fake.nanoid({
    int? length,
    this.unique = false,
  })  : method = 'identifier.nanoid',
        returnType = 'String',
        arguments = (length: length,),
        uniqueParameters = const ['length'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.nationalId()`.
  ///
  /// Returns a national ID of a person in the format of the FakerLocale, for example
  /// the NIR in France, the DNI in Spain or the SSN in the United States.
  const Fake.nationalId({
    bool? valid,
    this.unique = false,
  })  : method = 'person.nationalId',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.emoji.nature()`.
  ///
  /// Returns an element of nature, for example 🌈.
  const Fake.nature({
    this.unique = false,
  })  : method = 'emoji.nature',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.networkInterface()`.
  ///
  /// Returns a network interface name, for example `eth0`.
  const Fake.networkInterface({
    this.unique = false,
  })  : method = 'system.networkInterface',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.phone.number()`.
  ///
  /// Returns a phone number in the format of the FakerLocale, with the country
  /// code, for example `+1 (212) 555-0123` in English (United States).
  ///
  /// Throws an [UnsupportedError] naming the format and the FakerLocale when the
  /// FakerLocale does not define it.
  const Fake.number({
    bool? realistic,
    this.unique = false,
  })  : method = 'phone.number',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.numberPlate()`.
  ///
  /// Returns a number plate in the format of the FakerLocale, for example
  /// `AB 123 CD` in Italy.
  const Fake.numberPlate({
    this.unique = false,
  })  : method = 'vehicle.numberPlate',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.numericString()`.
  ///
  /// Returns a string of [length] decimal digits, leading zeros included.
  const Fake.numericString({
    int? length,
  })  : method = 'numericString',
        returnType = 'String',
        arguments = (length: length,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.database.objectId()`.
  ///
  /// Returns a 24-character hexadecimal object id in the layout of a MongoDB
  /// ObjectId: an 8-digit timestamp, then random digits.
  const Fake.objectId()
      : method = 'database.objectId',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.octalString()`.
  ///
  /// Returns a string of [length] octal digits, 0 to 7.
  const Fake.octalString({
    int? length,
  })  : method = 'octalString',
        returnType = 'String',
        arguments = (length: length,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.oklab()`.
  ///
  /// Returns an Oklab color in CSS Color Level 4 notation, for example
  /// `oklab(62.8% 0.2249 0.1258)`.
  const Fake.oklab()
      : method = 'color.oklab',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.oklch()`.
  ///
  /// Returns an Oklch color in CSS Color Level 4 notation, for example
  /// `oklch(62.8% 0.2577 29.23)`: the polar form of [oklab].
  const Fake.oklch()
      : method = 'color.oklch',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.operatingSystem()`.
  ///
  /// Returns an operating system name, for example `Ubuntu`.
  const Fake.operatingSystem({
    this.unique = false,
  })  : method = 'system.operatingSystem',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.paragraph()`.
  ///
  /// Returns a paragraph of [sentenceCount] sentences, for example a body text
  /// of a fixture.
  ///
  /// Throws an [ArgumentError] when [sentenceCount] is negative.
  const Fake.paragraph({
    int? sentenceCount,
  })  : method = 'lorem.paragraph',
        returnType = 'String',
        arguments = (sentenceCount: sentenceCount,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.paragraphs()`.
  ///
  /// Returns [count] paragraphs separated by a blank line.
  ///
  /// Throws an [ArgumentError] when [count] is negative.
  const Fake.paragraphs({
    int? count,
  })  : method = 'lorem.paragraphs',
        returnType = 'String',
        arguments = (count: count,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.passportNumber()`.
  ///
  /// Returns a passport number in the format of the FakerLocale, for example
  /// `AA1234567` in Italy. The `valid` argument works as in [taxId].
  ///
  /// Throws an [UnsupportedError] naming `passport_number` and the FakerLocale when
  /// the FakerLocale does not define it.
  const Fake.passportNumber({
    bool? valid,
    this.unique = false,
  })  : method = 'person.passportNumber',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.password()`.
  ///
  /// Returns a password of [length] characters, drawn from upper and lower
  /// case letters, digits and common symbols.
  ///
  /// Throws an [ArgumentError] when [length] is less than 1.
  const Fake.password({
    int? length,
  })  : method = 'internet.password',
        returnType = 'String',
        arguments = (length: length,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `DateTime` from `faker.date.past()`.
  ///
  /// Returns a date and time between [years] years before the Reference date
  /// and the Reference date, for example `2024-06-03 14:21:07.000Z`.
  ///
  /// Throws an [ArgumentError] when [years] is not at least 1.
  const Fake.past({
    int? years,
  })  : method = 'date.past',
        returnType = 'DateTime',
        arguments = (years: years,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.pattern()`.
  ///
  /// Returns [format] with its symbols expanded: each `#` becomes a digit and
  /// each `?` becomes a lower case letter. A backslash keeps the next character
  /// as it is, so `\#` is a literal `#`.
  ///
  /// Throws an [ArgumentError] when [format] ends with a backslash.
  const Fake.pattern(String format)
      : method = 'pattern',
        returnType = 'String',
        arguments = (format,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.suffix()`.
  ///
  /// Returns a suffix placed after a name, for example `Jr.`.
  const Fake.personSuffix({
    this.unique = false,
  })  : method = 'person.suffix',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.taxId()`.
  ///
  /// Returns a tax ID of a person in the format of the FakerLocale, for example the
  /// codice fiscale in Italy, the NIF (a DNI or an NIE) in Spain, the CPF in
  /// Brazil or the SSN-shaped tax ID in the United States.
  ///
  /// Throws an [UnsupportedError] naming `tax_id` and the FakerLocale when the
  /// FakerLocale does not define it.
  const Fake.personTaxId({
    bool? valid,
    this.unique = false,
  })  : method = 'person.taxId',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.personality()`.
  ///
  /// Returns a personality trait: a Big Five trait name, such as `Openness`,
  /// or a Myers-Briggs type code, such as `INFJ`.
  const Fake.personality({
    this.unique = false,
  })  : method = 'person.personality',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.animal.petName()`.
  ///
  /// Returns a pet name, for example `Milo`.
  const Fake.petName({
    this.unique = false,
  })  : method = 'animal.petName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hacker.phrase()`.
  ///
  /// Returns a sentence of technical jargon, for example
  /// `We need to compress the wireless SQL bus!`.
  const Fake.phrase()
      : method = 'hacker.phrase',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.pin()`.
  ///
  /// Returns a PIN of [length] digits, from 4 to 12 as ISO 9564-1 allows, for
  /// example `4821`.
  ///
  /// Throws an [ArgumentError] when [length] is not between 4 and 12.
  const Fake.pin({
    int? length,
  })  : method = 'finance.pin',
        returnType = 'String',
        arguments = (length: length,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.image.placeholderUrl()`.
  ///
  /// Returns the URL of a placeholder image of [width] by [height] pixels, for
  /// example `https://example.com/images/640x480.png`.
  ///
  /// Throws an [ArgumentError] when [width] or [height] is not positive.
  const Fake.placeholderUrl({
    int? width,
    int? height,
    String? host,
  })  : method = 'image.placeholderUrl',
        returnType = 'String',
        arguments = (
          width: width,
          height: height,
          host: host,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.space.planet()`.
  ///
  /// Returns the name of a planet of the Solar System, for example `Mars`.
  const Fake.planet({
    this.unique = false,
  })  : method = 'space.planet',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `int` from `faker.internet.port()`.
  ///
  /// Returns a TCP or UDP port between 1 and 65535.
  const Fake.port()
      : method = 'internet.port',
        returnType = 'int',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.postalCode()`.
  ///
  /// Returns a postal code in the format of the FakerLocale, for example `78701`.
  const Fake.postalCode()
      : method = 'location.postalCode',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.prefix()`.
  ///
  /// Returns a prefix, a title placed before a name, for example `Dr.`.
  const Fake.prefix({
    FakeSex? sex,
    this.unique = false,
  })  : method = 'person.prefix',
        returnType = 'String',
        arguments = (sex: sex,),
        uniqueParameters = const ['sex'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.preposition()`.
  ///
  /// Returns a preposition, for example `between`.
  const Fake.preposition({
    this.unique = false,
  })  : method = 'word.preposition',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `double` from `faker.commerce.price()`.
  ///
  /// Returns a price between [min] and [max], both inclusive, with two decimal
  /// places, for example `12.34`.
  ///
  /// Throws an [ArgumentError] when a bound is not finite or is beyond
  /// 1000000000000, when [min] is greater than [max], when the range holds more
  /// than 2^53 prices, or when no price with two decimal places lies between
  /// the bounds.
  const Fake.price({
    double? min,
    double? max,
    this.unique = false,
  })  : method = 'commerce.price',
        returnType = 'double',
        arguments = (
          min: min,
          max: max,
        ),
        uniqueParameters = const ['min', 'max'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.productAdjective()`.
  ///
  /// Returns a product adjective of the FakerLocale, for example `Gorgeous`.
  const Fake.productAdjective({
    this.unique = false,
  })  : method = 'commerce.productAdjective',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.productDescription()`.
  ///
  /// Returns a product description: a sentence of the FakerLocale about a product,
  /// its material and its adjective, for example `Ergonomic Table made with
  /// Steel for all-day comfort.`.
  const Fake.productDescription({
    this.unique = false,
  })  : method = 'commerce.productDescription',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.productMaterial()`.
  ///
  /// Returns a product material of the FakerLocale, for example `Granite`.
  const Fake.productMaterial({
    this.unique = false,
  })  : method = 'commerce.productMaterial',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.productName()`.
  ///
  /// Returns a product name: an adjective, a material and a product of the
  /// FakerLocale, in the order of the FakerLocale, for example `Gorgeous Granite Table`.
  const Fake.productName({
    this.unique = false,
  })  : method = 'commerce.productName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.software.programmingLanguage()`.
  ///
  /// Returns the name of a programming language, for example `Ada`.
  const Fake.programmingLanguage({
    this.unique = false,
  })  : method = 'software.programmingLanguage',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.book.publisher()`.
  ///
  /// Returns an invented publisher name, for example `Oakwyn Press`.
  const Fake.publisher({
    this.unique = false,
  })  : method = 'book.publisher',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.quote.quote()`.
  ///
  /// Returns a quotation, its author and its work with the year of first
  /// publication, for example
  /// `Remember that time is money. — Benjamin Franklin, Advice to a Young Tradesman (1748)`.
  const Fake.quote({
    this.unique = false,
  })  : method = 'quote.quote',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `DateTime` from `faker.date.recent()`.
  ///
  /// Returns a date and time between [days] days before the Reference date and
  /// the Reference date.
  ///
  /// Throws an [ArgumentError] when [days] is not at least 1.
  const Fake.recent({
    int? days,
  })  : method = 'date.recent',
        returnType = 'DateTime',
        arguments = (days: days,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.recordLocator()`.
  ///
  /// Returns a record locator (booking reference) of six characters, capital
  /// letters and digits, for example `K7MQ3P`. It is random, so it is not a
  /// booking of a real traveller.
  const Fake.recordLocator()
      : method = 'airline.recordLocator',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.regex()`.
  ///
  /// Returns text that matches [pattern], a regular expression.
  const Fake.regex(String pattern)
      : method = 'regex',
        returnType = 'String',
        arguments = (pattern,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.registrationNumber()`.
  ///
  /// Returns a company registration number in the format of the FakerLocale: the
  /// SIREN in France, which is the number of the company in the trade register.
  /// The `valid` argument works as in [taxId].
  ///
  /// Throws an [UnsupportedError] naming `company_registration_number` and the
  /// FakerLocale when the FakerLocale does not define it.
  const Fake.registrationNumber({
    bool? valid,
    this.unique = false,
  })  : method = 'company.registrationNumber',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.rgb()`.
  ///
  /// Returns an RGB color in CSS notation, for example `rgb(12, 200, 99)`.
  /// Each component is between 0 and 255.
  const Fake.rgb()
      : method = 'color.rgb',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.rgba()`.
  ///
  /// Returns an RGB color with an alpha channel in CSS notation, for example
  /// `rgba(12, 200, 99, 0.50)`. The alpha value is between 0.00 and 1.00.
  const Fake.rgba()
      : method = 'color.rgba',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.routingNumber()`.
  ///
  /// Returns a nine-digit US routing number (ABA), for example `021000021`.
  const Fake.routingNumber({
    bool? valid,
    this.unique = false,
  })  : method = 'finance.routingNumber',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.education.schoolType()`.
  ///
  /// Returns the name of a type of school, for example `Primary school`.
  const Fake.schoolType({
    this.unique = false,
  })  : method = 'education.schoolType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.airline.seat()`.
  ///
  /// Returns a seat of an aircraft, a row and a letter, for example `12C`.
  const Fake.seat()
      : method = 'airline.seat',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.secondaryAddress()`.
  ///
  /// Returns a secondary address, such as a flat or a suite, for example
  /// `Apt. 42`.
  const Fake.secondaryAddress()
      : method = 'location.secondaryAddress',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.system.semanticVersion()`.
  ///
  /// Returns a semantic version of the form `major.minor.patch`, for example
  /// `3.1.4`, valid by the grammar of https://semver.org.
  const Fake.semanticVersion({
    bool? prerelease,
    bool? build,
  })  : method = 'system.semanticVersion',
        returnType = 'String',
        arguments = (
          prerelease: prerelease,
          build: build,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.sentence()`.
  ///
  /// Returns a sentence of lorem words, for example
  /// `Lorem ipsum dolor sit amet.`.
  const Fake.sentence({
    int? wordCount,
  })  : method = 'lorem.sentence',
        returnType = 'String',
        arguments = (wordCount: wordCount,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.sentences()`.
  ///
  /// Returns [count] sentences separated by spaces.
  ///
  /// Throws an [ArgumentError] when [count] is negative.
  const Fake.sentences({
    int? count,
  })  : method = 'lorem.sentences',
        returnType = 'String',
        arguments = (count: count,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.commerce.sku()`.
  ///
  /// Returns a SKU code: two capital letters, a dash and six digits, for
  /// example `QZ-482913`. It is not checked against any real product catalogue.
  const Fake.sku({
    this.unique = false,
  })  : method = 'commerce.sku',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.emoji.smiley()`.
  ///
  /// Returns a smiling face, for example 😊.
  const Fake.smiley({
    this.unique = false,
  })  : method = 'emoji.smiley',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.music.songTitle()`.
  ///
  /// Returns an invented song title, for example `Lantern of Salt`.
  const Fake.songTitle({
    this.unique = false,
  })  : method = 'music.songTitle',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `DateTime` from `faker.date.soon()`.
  ///
  /// Returns a date and time between the Reference date and [days] days after
  /// it.
  ///
  /// Throws an [ArgumentError] when [days] is not at least 1.
  const Fake.soon({
    int? days,
  })  : method = 'date.soon',
        returnType = 'DateTime',
        arguments = (days: days,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.sortCode()`.
  ///
  /// Returns a UK sort code, six digits in pairs, for example `20-00-00`. Sort
  /// codes have no check digit, and no reserved range is published, so a value
  /// can coincide with a real one.
  const Fake.sortCode()
      : method = 'finance.sortCode',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.medical.specialty()`.
  ///
  /// Returns the name of a medical specialty, for example `Cardiology`.
  const Fake.specialty({
    this.unique = false,
  })  : method = 'medical.specialty',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.spice()`.
  ///
  /// Returns the name of a spice or herb, for example `Cumin`.
  const Fake.spice({
    this.unique = false,
  })  : method = 'food.spice',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.sports.sport()`.
  ///
  /// Returns the name of a sport, for example `Basketball`.
  const Fake.sport({
    this.unique = false,
  })  : method = 'sports.sport',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.color.srgb()`.
  ///
  /// Returns an sRGB color in the `color()` function of CSS Color Level 4, for
  /// example `color(srgb 0.0471 0.7843 0.3882)`, with channels from 0 to 1.
  const Fake.srgb()
      : method = 'color.srgb',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.space.star()`.
  ///
  /// Returns the name of a named star, for example `Sirius`.
  const Fake.star({
    this.unique = false,
  })  : method = 'space.star',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.state()`.
  ///
  /// Returns the name of a state or province, for example `Texas`. In `it_IT`
  /// it is an Italian province.
  const Fake.state({
    this.unique = false,
  })  : method = 'location.state',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.hardware.storage()`.
  ///
  /// Returns a generic storage descriptor: capacity and technology, for
  /// example `512 GB NVMe SSD`.
  const Fake.storage({
    this.unique = false,
  })  : method = 'hardware.storage',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.street()`.
  ///
  /// Returns a street name, for example `Maple Avenue`. The FakerLocale decides
  /// its form: in `it_IT` a street type comes first, as in `Via Roma`.
  ///
  /// Throws an `UnsupportedError` naming `street` when the FakerLocale does not
  /// define the street format.
  const Fake.street({
    this.unique = false,
  })  : method = 'location.street',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.streetAddress()`.
  ///
  /// Returns a street and a building number in the order of the FakerLocale, for
  /// example `221 Maple Avenue`.
  ///
  /// Throws an `UnsupportedError` naming `street_address` when the FakerLocale does
  /// not define that format.
  const Fake.streetAddress()
      : method = 'location.streetAddress',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.education.subject()`.
  ///
  /// Returns the name of an academic subject, for example `Mathematics`.
  const Fake.subject({
    this.unique = false,
  })  : method = 'education.subject',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.image.svgPlaceholder()`.
  ///
  /// Returns an SVG placeholder of [width] by [height] pixels: a flat
  /// background in a random color with its size written in the middle.
  ///
  /// Throws an [ArgumentError] when [width] or [height] is not positive.
  const Fake.svgPlaceholder({
    int? width,
    int? height,
  })  : method = 'image.svgPlaceholder',
        returnType = 'String',
        arguments = (
          width: width,
          height: height,
        ),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.sports.team()`.
  ///
  /// Returns a generic team name, for example `Crimson Falcons`.
  const Fake.team({
    this.unique = false,
  })  : method = 'sports.team',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.location.timezone()`.
  ///
  /// Returns an IANA time zone name, for example `America/Chicago`.
  const Fake.timezone({
    this.unique = false,
  })  : method = 'location.timezone',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.book.title()`.
  ///
  /// Returns an invented book title, for example `Atlas of Glass`.
  const Fake.title({
    this.unique = false,
  })  : method = 'book.title',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.token()`.
  ///
  /// Returns a generic token of [length] letters and digits (32 by default).
  ///
  /// Throws an [ArgumentError] when [length] is less than 1.
  const Fake.token({
    int? length,
    this.unique = false,
  })  : method = 'identifier.token',
        returnType = 'String',
        arguments = (length: length,),
        uniqueParameters = const ['length'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.finance.transactionType()`.
  ///
  /// Returns the type of a transaction, for example `payment`.
  const Fake.transactionType({
    this.unique = false,
  })  : method = 'finance.transactionType',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.ulid()`.
  ///
  /// Returns a ULID: 26 characters of Crockford base32, sortable by time, for
  /// example `01JFG2K8Z4W9X3Q6N0V7H5T2RC`. The first ten characters encode the
  /// Reference date.
  const Fake.ulid({
    this.unique = false,
  })  : method = 'identifier.ulid',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.measurement.unit()`.
  ///
  /// Returns the symbol of a unit of [quantity], for example `km` for
  /// [Quantity.length] or `°C` for [Quantity.temperature].
  const Fake.unit({
    FakeQuantity? quantity,
    this.unique = false,
  })  : method = 'measurement.unit',
        returnType = 'String',
        arguments = (quantity: quantity,),
        uniqueParameters = const ['quantity'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.upcA()`.
  ///
  /// Returns a UPC-A, twelve digits, with the number system digit 2 (the
  /// restricted circulation range) and the GS1 check digit. With [valid] false
  /// the check digit is wrong.
  const Fake.upcA({
    bool? valid,
    this.unique = false,
  })  : method = 'identifier.upcA',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.url()`.
  ///
  /// Returns a URL over HTTPS, for example `https://example.com/ada-lovelace`.
  const Fake.url({
    bool? realistic,
    this.unique = false,
  })  : method = 'internet.url',
        returnType = 'String',
        arguments = (realistic: realistic,),
        uniqueParameters = const ['realistic'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.userAgent()`.
  ///
  /// Returns a browser user agent string of a current Chrome release, for
  /// example `Mozilla/5.0 (X11; Linux x86_64) ... Chrome/121.0.0.0 ...`.
  const Fake.userAgent()
      : method = 'internet.userAgent',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.internet.username()`.
  ///
  /// Returns a username, for example `ada_lovelace42`, built like the local
  /// part of [email].
  const Fake.username({
    this.unique = false,
  })  : method = 'internet.username',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.identifier.uuid()`.
  ///
  /// Returns a UUID in the 8-4-4-4-12 layout, lower case, for example
  /// `3fa9c2d1-0e4b-4a65-9c1f-6b2e8d7a0f31`.
  ///
  /// Throws an [ArgumentError] for any other version.
  const Fake.uuid({
    int? version,
    this.unique = false,
  })  : method = 'identifier.uuid',
        returnType = 'String',
        arguments = (version: version,),
        uniqueParameters = const ['version'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `double` from `faker.measurement.value()`.
  ///
  /// Returns a value of [quantity] with two decimal places, for example
  /// `412.07`. Each quantity has its own range: from 0 to 1000 for length, area
  /// and weight, from -40 to 50 for temperature, and from 0 to 1024 for data.
  const Fake.value({
    FakeQuantity? quantity,
  })  : method = 'measurement.value',
        returnType = 'double',
        arguments = (quantity: quantity,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.company.vatId()`.
  ///
  /// Returns a VAT ID in the format of the FakerLocale, for example `IT` followed by
  /// a partita IVA in Italy, or `FR`, a two-digit key and a SIREN in France.
  /// The `valid` argument works as in [taxId].
  ///
  /// Throws an [UnsupportedError] naming `vat_id` and the FakerLocale when the
  /// FakerLocale does not define it; the United States and Brazil define none.
  const Fake.vatId({
    bool? valid,
    this.unique = false,
  })  : method = 'company.vatId',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const ['valid'],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.food.vegetable()`.
  ///
  /// Returns the name of a vegetable, for example `Artichoke`.
  const Fake.vegetable({
    this.unique = false,
  })  : method = 'food.vegetable',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.color()`.
  ///
  /// Returns the name of a vehicle color, for example `Champagne`.
  const Fake.vehicleColor({
    this.unique = false,
  })  : method = 'vehicle.color',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.type()`.
  ///
  /// Returns a vehicle type, for example `Hatchback`.
  const Fake.vehicleType({
    this.unique = false,
  })  : method = 'vehicle.type',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.software.versionString()`.
  ///
  /// Returns a version string, for example `2.4`, `2.4.1` or `v2.4.1`.
  const Fake.versionString()
      : method = 'software.versionString',
        returnType = 'String',
        arguments = (),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.vehicle.vin()`.
  ///
  /// Returns a vehicle identification number of 17 characters, for example
  /// `1HGBH41JXMN109186`.
  const Fake.vin({
    bool? valid,
    this.unique = false,
  })  : method = 'vehicle.vin',
        returnType = 'String',
        arguments = (valid: valid,),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.date.weekdayName()`.
  ///
  /// Returns the name of a day of the week, in the FakerLocale of the Faker, for
  /// example `Monday`.
  const Fake.weekdayName({
    this.unique = false,
  })  : method = 'date.weekdayName',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.noun()`.
  ///
  /// Returns a noun, for example `river`.
  const Fake.wordNoun({
    this.unique = false,
  })  : method = 'word.noun',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.word.verb()`.
  ///
  /// Returns a verb in its base form, for example `travel`.
  const Fake.wordVerb({
    this.unique = false,
  })  : method = 'word.verb',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.lorem.words()`.
  ///
  /// Returns [count] lorem words separated by spaces, for example
  /// `lorem ipsum dolor` for a count of 3.
  ///
  /// Throws an [ArgumentError] when [count] is negative.
  const Fake.words({
    int? count,
  })  : method = 'lorem.words',
        returnType = 'String',
        arguments = (count: count,),
        unique = false,
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;

  /// A `String` from `faker.person.zodiacSign()`.
  ///
  /// Returns a western zodiac sign, for example `Leo`.
  const Fake.zodiacSign({
    this.unique = false,
  })  : method = 'person.zodiacSign',
        returnType = 'String',
        arguments = (),
        uniqueParameters = const [],
        values = null,
        length = null,
        probability = null,
        isNever = false,
        excluded = null,
        enumType = null,
        function = null;
}
