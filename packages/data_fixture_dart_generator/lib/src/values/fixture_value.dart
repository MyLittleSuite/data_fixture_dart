import 'package:analyzer/dart/element/element.dart';

/// The expression that fills one constructor parameter in a Definition.
class FixtureValue {
  const FixtureValue(
    this.code, {
    this.usesFaker = false,
    this.usesIndex = false,
    this.usesDartFaker = false,
    this.imports = const [],
    this.nestedModels = const [],
  });

  /// An expression that draws from the Faker.
  const FixtureValue.fake(String code) : this(code, usesFaker: true);

  final String code;

  /// Whether [code] refers to `faker`.
  final bool usesFaker;

  /// Whether [code] refers to `index`.
  final bool usesIndex;

  /// Whether [code] refers to `dart_faker`, imported with that prefix.
  final bool usesDartFaker;

  /// The declarations that [code] names, which the Factory must import.
  final List<Element> imports;

  /// The Models that need a Factory because of this field.
  final List<ClassElement> nestedModels;
}
