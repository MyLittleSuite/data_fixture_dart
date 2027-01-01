import 'package:analyzer/dart/element/element.dart';

/// Every value of a type that has only a few, such as an enum.
class Choices {
  const Choices(this.code, this.length);

  /// A list of the values, each one once.
  final String code;

  /// How many they are.
  final int length;
}

const booleanChoices = Choices('[true, false]', 2);

/// The expression that fills one constructor parameter in a Definition.
class FixtureValue {
  const FixtureValue(
    this.code, {
    this.usesFaker = false,
    this.usesIndex = false,
    this.usesDartFaker = false,
    this.usesSetOf = false,
    this.imports = const [],
    this.functions = const [],
    this.nestedModels = const [],
    this.whenCut,
    this.choices,
  });

  /// An expression that draws from the Faker.
  const FixtureValue.fake(String code, {Choices? choices})
    : this(code, usesFaker: true, choices: choices);

  final String code;

  /// Whether [code] refers to `faker`.
  final bool usesFaker;

  /// Whether [code] refers to `index`.
  final bool usesIndex;

  /// Whether [code] refers to `dart_faker`, imported with that prefix.
  final bool usesDartFaker;

  /// Whether [code] calls the helper that fills a set.
  final bool usesSetOf;

  /// The declarations that [code] names, which the Factory must import.
  final List<Element> imports;

  /// The functions that [code] calls, which the Factory must import.
  final List<ExecutableElement> functions;

  /// The Models that need a Factory because of this field.
  final List<ClassElement> nestedModels;

  /// The expression that replaces [code] to end a recursion, or `null` when the
  /// Models of the field are always needed.
  final String? whenCut;

  /// The values that [code] draws from, when they are few.
  final Choices? choices;

  /// A value made of this one, written as [code].
  FixtureValue wrap(
    String code, {
    bool usesFaker = false,
    bool usesSetOf = false,
    List<ExecutableElement> functions = const [],
    String? whenCut,
  }) => FixtureValue(
    code,
    usesFaker: this.usesFaker || usesFaker,
    usesIndex: usesIndex,
    usesDartFaker: usesDartFaker,
    usesSetOf: this.usesSetOf || usesSetOf,
    imports: imports,
    functions: [...this.functions, ...functions],
    nestedModels: nestedModels,
    whenCut: whenCut ?? this.whenCut,
  );
}
