/// Asks for a Generated factory of the Model [modelType].
///
/// Put it on any top-level declaration of a file in the test folder:
///
/// ```dart
/// @FixtureFor(Dog)
/// @FixtureFor(Owner, constructor: 'registered')
/// void fixtures() {}
/// ```
class FixtureFor {
  /// The Model.
  final Type modelType;

  /// The constructor that builds the Model, the unnamed one when not given.
  final String? constructor;

  /// Whether the Factory has JSON. When not given, it has JSON if [toJson] is
  /// given or the Model has a `toJson` method. It cannot be `false` when
  /// [toJson] is given.
  final bool? hasJson;

  /// The function that turns the Model into its JSON, called instead of the
  /// `toJson` method of the Model.
  ///
  /// It is a public top-level function, or a public static method, that takes
  /// the Model as its only required argument and returns a
  /// `Map<String, dynamic>`:
  ///
  /// ```dart
  /// @FixtureFor(Book, toJson: bookToJson)
  /// void fixtures() {}
  /// ```
  final Function? toJson;

  const FixtureFor(
    this.modelType, {
    this.constructor,
    this.hasJson,
    this.toJson,
  });
}
