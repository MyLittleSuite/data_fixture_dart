import 'dart:math';

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:source_gen/source_gen.dart';

import '../emit/helpers_emitter.dart';
import '../imports.dart';
import '../model.dart';
import '../model_reader.dart';
import 'fake_annotation.dart';
import 'fixture_value.dart';
import 'inferred_names.dart';

export 'fixture_value.dart';

/// How many elements a list or a set has, unless `@Fake.count` says otherwise.
const _defaultLength = 3;

/// The value of [parameter] of [model]: the one its Fake annotations ask for,
/// or one inferred from its name and type.
///
/// Throws an [InvalidGenerationSourceError] that names the field when its type
/// is not supported, or when an annotation does not fit it.
FixtureValue resolveValue(Model model, ModelParameter parameter) {
  final annotations = readAnnotations(model, parameter);
  final length = annotations.length;
  final nullProbability = annotations.nullProbability;
  final type = parameter.type;
  final value = _valueOfField(model, parameter, annotations, type, length);

  if (type.nullabilitySuffix != NullabilitySuffix.question &&
      nullProbability == null) {
    return value;
  }
  return value.wrap(
    nullProbability == null
        ? value.code
        : 'faker.maybe(() => ${value.code}, '
              'probability: 1 - $nullProbability)',
    usesFaker: nullProbability != null,
    whenCut: 'null',
  );
}

/// The value of [parameter] of [model] when it is not `null`. A collection has
/// [length] elements.
FixtureValue _valueOfField(
  Model model,
  ModelParameter parameter,
  FakeAnnotations annotations,
  DartType type,
  int? length,
) {
  if (isCollection(type)) {
    return _collection(model, parameter, annotations, type, length);
  }
  if (annotations.value == null &&
      type.isDartCoreInt &&
      normalize(parameter.name) == 'id') {
    return const FixtureValue('index', usesIndex: true);
  }
  return _single(model, parameter, annotations, type);
}

/// The value of [parameter] of [model], or of one of its elements, of a [type]
/// that is not a collection.
FixtureValue _single(
  Model model,
  ModelParameter parameter,
  FakeAnnotations annotations,
  DartType type,
) {
  if (annotations.value != null) {
    return annotatedValue(model, annotations, type);
  }
  if (type.isDartCoreMap) return const FixtureValue('{}');
  return _inferred(model, parameter, type);
}

/// The value of a list or a set of [type], with [length] elements.
FixtureValue _collection(
  Model model,
  ModelParameter parameter,
  FakeAnnotations annotations,
  DartType type,
  int? length,
) {
  final empty = type.isDartCoreSet ? '{}' : '[]';
  // With no element there is no value to find.
  if (length == 0) return FixtureValue(empty, whenCut: empty);

  // The annotation that chooses a value applies to each element, at any depth.
  final elementType = (type as InterfaceType).typeArguments.single;
  final element = isCollection(elementType)
      ? _collection(model, parameter, annotations, elementType, null)
      : _single(model, parameter, annotations, elementType);

  final nestedModel = _factoryModel(elementType);
  String batch(Object count) => nestedModel != null
      ? '${factoryAccess(nestedModel.name!)}.makeMany($count)'
      : 'List.generate($count, (_) => ${element.code})';

  if (!type.isDartCoreSet) {
    return element.wrap(batch(length ?? _defaultLength), whenCut: empty);
  }

  final choices = element.choices;
  if (choices != null) {
    if (length != null && length > choices.length) {
      throw InvalidGenerationSourceError(
        'Cannot fill the set of the field "${parameter.name}" of '
        '${model.name} with $length elements: there are only '
        '${choices.length} different values.',
        element: parameter.element,
      );
    }
    final count = length ?? min(_defaultLength, choices.length);
    return element.wrap(
      '{...faker.pickMany(${choices.code}, count: $count)}',
      usesFaker: true,
      whenCut: empty,
    );
  }
  return element.wrap(
    '$setOfName(${length ?? _defaultLength}, (missing) => ${batch('missing')})',
    usesSetOf: true,
    whenCut: empty,
  );
}

/// The value inferred for [parameter] of [model], or for one of its elements,
/// of type [type].
FixtureValue _inferred(Model model, ModelParameter parameter, DartType type) {
  final simpleType = _simpleTypeName(type);
  if (simpleType != null) {
    return FixtureValue.fake(
      inferFromName(simpleType, parameter.name) ?? _valueOfType[simpleType]!,
      choices: simpleType == 'bool' ? booleanChoices : null,
    );
  }

  final String reason;
  final element = type.element;
  if (element is EnumElement) {
    if (!element.isPrivate) {
      return FixtureValue(
        'faker.pick(${typeRef(element)}.values)',
        usesFaker: true,
        imports: [element],
        choices: Choices(
          '${typeRef(element)}.values',
          element.constants.length,
        ),
      );
    }
    reason = '${element.name} is private';
  } else if (element is ClassElement) {
    final notConstructible = whyNotConstructible(element);
    if (notConstructible == null) {
      return FixtureValue(
        '${factoryAccess(element.name!)}.make()',
        nestedModels: [element],
      );
    }
    reason = notConstructible;
  } else {
    reason = 'there is no value for it';
  }

  throw InvalidGenerationSourceError(
    'Cannot generate a value for the field "${parameter.name}" of '
    '${model.name}: its type ${parameter.type.getDisplayString()} is not '
    'supported, $reason.'
    '${parameter.type.nullabilitySuffix == NullabilitySuffix.question ? ''
              ' Use @Fake.oneOf([null]) to leave it null.' : ''}',
    element: parameter.element,
  );
}

/// The Model that [type] is, when it is one.
ClassElement? _factoryModel(DartType type) {
  final element = type.element;
  return element is ClassElement &&
          _simpleTypeName(type) == null &&
          !isCollection(type) &&
          !type.isDartCoreMap &&
          whyNotConstructible(element) == null
      ? element
      : null;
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
