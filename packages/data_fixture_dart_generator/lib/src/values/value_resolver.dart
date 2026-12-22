import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:source_gen/source_gen.dart';

import '../model.dart';
import '../model_reader.dart';
import 'inferred_names.dart';
import 'similarity.dart';

/// The expression that fills one constructor parameter in a Definition.
class FixtureValue {
  const FixtureValue(
    this.code, {
    this.usesFaker = false,
    this.usesIndex = false,
    this.nestedModels = const [],
  });

  /// An expression that draws from the Faker.
  const FixtureValue.fake(String code) : this(code, usesFaker: true);

  final String code;

  /// Whether [code] refers to `faker`.
  final bool usesFaker;

  /// Whether [code] refers to `index`.
  final bool usesIndex;

  /// The Models that need a Factory because of this field.
  final List<ClassElement> nestedModels;
}

/// The value of [parameter] of [model], inferred from its name and type.
///
/// Throws an [InvalidGenerationSourceError] that names the field when its type
/// is not supported.
FixtureValue resolveValue(Model model, ModelParameter parameter) {
  final type = parameter.type;

  if (type.nullabilitySuffix == NullabilitySuffix.question) {
    return FixtureValue('null', nestedModels: _modelsIn(type));
  }
  if (type.isDartCoreList || type.isDartCoreIterable) {
    return FixtureValue('[]', nestedModels: _elementModels(type));
  }
  if (type.isDartCoreSet) {
    return FixtureValue('{}', nestedModels: _elementModels(type));
  }
  if (type.isDartCoreMap) return const FixtureValue('{}');

  if (type.isDartCoreInt && normalize(parameter.name) == 'id') {
    return const FixtureValue('index', usesIndex: true);
  }

  final simpleType = _simpleTypeName(type);
  if (simpleType != null) {
    return FixtureValue.fake(
      inferFromName(simpleType, parameter.name) ?? _valueOfType[simpleType]!,
    );
  }

  final String reason;
  final element = type.element;
  if (element is ClassElement) {
    final notConstructible = whyNotConstructible(element);
    if (notConstructible == null) {
      return FixtureValue(
        '${element.name}Fixture.factory().make()',
        nestedModels: [element],
      );
    }
    reason = notConstructible;
  } else {
    reason = 'there is no value for it';
  }

  throw InvalidGenerationSourceError(
    'Cannot generate a value for the field "${parameter.name}" of '
    '${model.name}: its type ${type.getDisplayString()} is not supported, '
    '$reason.',
    element: parameter.element,
  );
}

/// The value of a field whose name says nothing.
const _valueOfType = {
  'int': 'faker.integer(min: 0, max: 99)',
  'double': 'faker.decimal()',
  'String': 'faker.lorem.word()',
  'bool': 'faker.boolean()',
  'DateTime': 'faker.date.past()',
};

String? _simpleTypeName(DartType type) {
  if (type.isDartCoreInt) return 'int';
  if (type.isDartCoreDouble) return 'double';
  if (type.isDartCoreString) return 'String';
  if (type.isDartCoreBool) return 'bool';
  final element = type.element;
  if (element?.name == 'DateTime' && element!.library!.isDartCore) {
    return 'DateTime';
  }
  return null;
}

/// [type] itself, when it is a Model.
List<ClassElement> _modelsIn(DartType type) {
  final element = type.element;
  if (type.isDartCoreList || type.isDartCoreIterable || type.isDartCoreSet) {
    return _elementModels(type);
  }
  return element is ClassElement && whyNotConstructible(element) == null
      ? [element]
      : const [];
}

/// The Model that a collection [type] holds.
List<ClassElement> _elementModels(DartType type) =>
    _modelsIn((type as InterfaceType).typeArguments.single);
