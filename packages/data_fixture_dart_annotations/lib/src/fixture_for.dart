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

  /// Whether the Factory has JSON. When not given, it has JSON if the Model
  /// has a `toJson` method.
  final bool? hasJson;

  const FixtureFor(this.modelType, {this.constructor, this.hasJson});
}
