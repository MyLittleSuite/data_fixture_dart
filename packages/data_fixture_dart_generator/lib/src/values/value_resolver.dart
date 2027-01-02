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
  final transform = annotations.transform;
  final type = parameter.type;
  final sourceType = transform?.formalParameters.first.type ?? type;
  final field = _Field(
    model,
    parameter,
    annotations,
    annotations.excludedFrom(sourceType),
  );
  final value = transform == null
      ? _valueOfField(field, type, length)
      : _transformed(field, transform, type, length);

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

/// The parameter of a Model whose value is being resolved.
class _Field {
  const _Field(this.model, this.parameter, this.annotations, this.excluded);

  final Model model;
  final ModelParameter parameter;
  final FakeAnnotations annotations;

  /// The names of the enum constants that `@Fake.except` leaves out.
  final Set<String> excluded;
}

/// The value of [field] when it is not `null`, taken as one of [type]. A
/// collection has [length] elements.
FixtureValue _valueOfField(_Field field, DartType type, int? length) {
  if (isCollection(type)) return _collection(field, type, length);
  if (field.annotations.value == null &&
      type.isDartCoreInt &&
      normalize(field.parameter.name) == 'id') {
    return const FixtureValue('index', usesIndex: true);
  }
  return _single(field, type);
}

/// The value of [field], of [type], that [transform] makes: it applies to each
/// element of a collection when it returns one, and to the whole value
/// otherwise.
FixtureValue _transformed(
  _Field field,
  ExecutableElement transform,
  DartType type,
  int? length,
) {
  final typeSystem = field.model.element.library.typeSystem;
  final returnType = transform.returnType;
  bool fits(DartType target) => typeSystem.isSubtypeOf(returnType, target);

  if (isCollection(type) &&
      fits((type as InterfaceType).typeArguments.single)) {
    return _collection(field, type, length, transform: transform);
  }
  if (!fits(type)) {
    throw InvalidGenerationSourceError(
      'The annotation @Fake.transform of the field "${field.parameter.name}" '
      'of ${field.model.name} returns ${returnType.getDisplayString()}, which '
      'does not fit its type ${type.getDisplayString()}.',
      element: field.parameter.element,
    );
  }

  final sourceType = transform.formalParameters.first.type;
  if (length != null && !isCollection(sourceType)) {
    throw InvalidGenerationSourceError(
      'The annotation @Fake.count of the field "${field.parameter.name}" of '
      '${field.model.name} needs a list or a set, but @Fake.transform takes '
      '${sourceType.getDisplayString()} and returns the whole value.',
      element: field.parameter.element,
    );
  }
  final source = _valueOfField(field, sourceType, length);
  // A source that can be `null` can end a recursion.
  final cut = sourceType.nullabilitySuffix == NullabilitySuffix.question
      ? 'null'
      : source.whenCut;
  final function = functionRef(transform);
  return source.wrap(
    '$function(${source.code})',
    functions: [transform],
    whenCut: cut == null ? null : '$function($cut)',
  );
}

/// The value of [field], or of one of its elements, of a [type] that is not a
/// collection.
FixtureValue _single(_Field field, DartType type) {
  if (field.annotations.value != null) {
    return annotatedValue(
      field.model,
      field.annotations,
      type,
      excluded: field.excluded,
    );
  }
  if (type.isDartCoreMap) return const FixtureValue('{}');
  return _inferred(field, type);
}

/// The value of a list or a set of [type], with [length] elements, each made by
/// [transform] when there is one.
FixtureValue _collection(
  _Field field,
  DartType type,
  int? length, {
  ExecutableElement? transform,
}) {
  final empty = type.isDartCoreSet ? '{}' : '[]';
  // With no element there is no value to find.
  if (length == 0) return FixtureValue(empty, whenCut: empty);

  // The annotation that chooses a value applies to each element, at any depth.
  final elementType = transform == null
      ? (type as InterfaceType).typeArguments.single
      : transform.formalParameters.first.type;
  final element = isCollection(elementType)
      ? _collection(field, elementType, null)
      : _single(field, elementType);

  final functions = [?transform];
  final function = transform == null ? null : functionRef(transform);
  // The Model whose Factory makes each element: none when an annotation chooses
  // them. An inner collection is not a Model, though its elements may be.
  final nestedModel = isCollection(elementType)
      ? null
      : element.nestedModels.firstOrNull;
  String batch(Object count) {
    if (nestedModel == null) {
      final code = function == null
          ? element.code
          : '$function(${element.code})';
      return 'List.generate($count, (_) => $code)';
    }
    final models = '${factoryAccess(nestedModel.name!)}.makeMany($count)';
    return function == null
        ? models
        : '[for (final source in $models) $function(source)]';
  }

  if (!type.isDartCoreSet) {
    return element.wrap(
      batch(length ?? _defaultLength),
      functions: functions,
      whenCut: empty,
    );
  }

  final choices = element.choices;
  // A function may give any value of what it returns, whatever its source.
  final results = transform == null ? null : _valueCount(transform.returnType);
  final limit = choices == null
      ? results
      : min(choices.length, results ?? choices.length);
  if (limit != null && length != null && length > limit) {
    throw InvalidGenerationSourceError(
      'Cannot fill the set of the field "${field.parameter.name}" of '
      '${field.model.name} with $length elements: there are only '
      '$limit different values.',
      element: field.parameter.element,
    );
  }
  final count = length ?? min(_defaultLength, limit ?? _defaultLength);
  if (choices != null && transform == null) {
    return element.wrap(
      '{...faker.pickMany(${choices.code}, count: $count)}',
      usesFaker: true,
      whenCut: empty,
    );
  }
  return element.wrap(
    '$setOfName($count, (missing) => ${batch('missing')})',
    usesSetOf: true,
    functions: functions,
    whenCut: empty,
  );
}

/// How many values [type] has, or `null` when they are not few.
int? _valueCount(DartType type) {
  final element = type.element;
  final count = type.isDartCoreBool
      ? booleanChoices.length
      : element is EnumElement
      ? element.constants.length
      : null;
  if (count == null) return null;
  return type.nullabilitySuffix == NullabilitySuffix.question
      ? count + 1
      : count;
}

/// The value inferred for [field], or for one of its elements, of type [type].
FixtureValue _inferred(_Field field, DartType type) {
  final parameter = field.parameter;
  final model = field.model;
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
      final choices = enumChoices(
        element,
        of: 'the field "${parameter.name}" of ${model.name}',
        excluded: field.excluded,
      );
      return FixtureValue(
        'faker.pick(${choices.code})',
        usesFaker: true,
        imports: [element],
        choices: choices,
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

  final transform = field.annotations.transform;
  final declared = transform?.formalParameters.first.type ?? parameter.type;
  final what = transform == null
      ? 'its type ${declared.getDisplayString()}'
      : 'the source type ${declared.getDisplayString()} of its @Fake.transform';
  throw InvalidGenerationSourceError(
    'Cannot generate a value for the field "${parameter.name}" of '
    '${model.name}: $what is not supported, $reason.'
    '${declared.nullabilitySuffix == NullabilitySuffix.question ? ''
              ' Use @Fake.oneOf([null]) to leave it null.' : ''}',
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
