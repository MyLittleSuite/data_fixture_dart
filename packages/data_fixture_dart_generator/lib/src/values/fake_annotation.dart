import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:source_gen/source_gen.dart';

import '../imports.dart';
import '../model.dart';
import 'fixture_value.dart';

const _fake = TypeChecker.typeNamed(
  Fake,
  inPackage: 'data_fixture_dart_annotations',
);

/// What the Fake annotations of a field ask for.
class FakeAnnotations {
  FakeAnnotations._(this._parameter, this._field, Set<DartObject> annotations)
    : value = _single(_parameter, _field, annotations, _givesValue),
      _count = _single(
        _parameter,
        _field,
        annotations,
        (annotation) => !annotation.getField('length')!.isNull,
      ),
      _nullable = _single(
        _parameter,
        _field,
        annotations,
        (annotation) => !annotation.getField('probability')!.isNull,
      ),
      _except = _single(
        _parameter,
        _field,
        annotations,
        (annotation) => !annotation.getField('excluded')!.isNull,
      ),
      _transform = _single(
        _parameter,
        _field,
        annotations,
        (annotation) => !annotation.getField('function')!.isNull,
      );

  final ModelParameter _parameter;

  /// The field, as errors name it.
  final String _field;

  /// The annotation that says which value the field, or each of its elements,
  /// takes.
  final DartObject? value;

  final DartObject? _count;

  final DartObject? _nullable;

  final DartObject? _except;

  final DartObject? _transform;

  /// The function of `@Fake.transform`, or `null` when not given.
  ///
  /// Throws an [InvalidGenerationSourceError] when generated code cannot call
  /// it with one argument.
  ExecutableElement? get transform {
    final annotation = _transform;
    if (annotation == null) return null;

    final function = annotation.getField('function')!.toFunctionValue()!;
    final owner = function is MethodElement ? function.enclosingElement : null;
    final name = function is ConstructorElement
        ? function.displayName
        : owner == null
        ? function.name!
        : '${owner.displayName}.${function.name}';
    if (function is ConstructorElement) {
      fail(
        annotation,
        'cannot use $name, which is a constructor. Pass a public function that '
        'calls it.',
      );
    }
    if (function.isPrivate ||
        owner != null && (owner.name == null || owner.isPrivate)) {
      fail(annotation, 'cannot call $name, which is private.');
    }
    if (function.typeParameters.isNotEmpty) {
      fail(annotation, 'cannot use $name, which is generic.');
    }
    final parameters = function.formalParameters;
    final positional = parameters.where((parameter) => parameter.isPositional);
    if (positional.isEmpty ||
        positional.skip(1).any((parameter) => parameter.isRequired) ||
        parameters.any((parameter) => parameter.isRequiredNamed)) {
      fail(annotation, 'needs a function with one required parameter.');
    }
    return function;
  }

  /// The enum of `@Fake.nameOf`, or `null` when not given.
  ///
  /// Throws an [InvalidGenerationSourceError] when it is not a public enum.
  EnumElement? get nameOfEnum {
    final annotation = value;
    final type = annotation?.getField('enumType')!.toTypeValue();
    if (type == null) return null;

    final element = type.element;
    if (element is! EnumElement) {
      fail(annotation!, 'needs an enum, not ${type.getDisplayString()}.');
    }
    if (element.isPrivate) {
      fail(annotation!, 'cannot use ${element.name}, which is private.');
    }
    return element;
  }

  /// The names of the constants that `@Fake.except` leaves out, for a field
  /// whose value is made from one of [sourceType].
  ///
  /// Throws an [InvalidGenerationSourceError] when no constant of an enum is
  /// generated for the field, or when one of them is of another type.
  Set<String> excludedFrom(DartType sourceType) {
    final nameOf = nameOfEnum;
    final annotation = _except;
    if (annotation == null) return const {};

    final given = value;
    if (given != null && !given.getField('values')!.isNull) {
      fail(
        annotation,
        'cannot be combined with @Fake.oneOf, which lists its constants.',
      );
    }
    var type = sourceType;
    while (isCollection(type)) {
      type = (type as InterfaceType).typeArguments.single;
    }
    final source = nameOf ?? (given == null ? type.element : null);
    if (source is! EnumElement) {
      fail(annotation, 'has no enum to leave constants out of.');
    }

    return {
      for (final constant in annotation.getField('excluded')!.toListValue()!)
        if (constant.type!.element case final EnumElement element)
          if (element == source)
            element.constants[_enumIndex(constant)].name!
          else
            fail(
              annotation,
              'has the constant '
              '${element.name}.${element.constants[_enumIndex(constant)].name}, '
              'which is not a constant of ${source.name}.',
            ),
    };
  }

  /// The number of elements of `@Fake.count`, or `null` when not given.
  ///
  /// Throws an [InvalidGenerationSourceError] when the field cannot have it.
  int? get length {
    final annotation = _count;
    if (annotation == null) return null;

    final type = _parameter.type;
    if (!isCollection(type)) {
      fail(
        annotation,
        'needs a list or a set, not ${type.getDisplayString()}.',
      );
    }
    final length = annotation.getField('length')!.toIntValue()!;
    if (length < 0) fail(annotation, 'cannot be negative.');
    return length;
  }

  /// The probability of `@Fake.nullable`, or `null` when not given.
  ///
  /// Throws an [InvalidGenerationSourceError] when the field cannot have it.
  double? get nullProbability {
    final annotation = _nullable;
    if (annotation == null) return null;

    final type = _parameter.type;
    if (type is! DynamicType &&
        type.nullabilitySuffix != NullabilitySuffix.question) {
      fail(
        annotation,
        'needs a nullable field, not ${type.getDisplayString()}.',
      );
    }
    final probability = annotation.getField('probability')!.toDoubleValue()!;
    if (!(probability >= 0 && probability <= 1)) {
      fail(annotation, 'needs a probability between 0 and 1.');
    }
    return probability;
  }

  /// Throws the error of an [annotation] that does not fit the field.
  Never fail(DartObject annotation, String reason) =>
      throw InvalidGenerationSourceError(
        'The annotation @Fake.'
        '${annotation.constructorInvocation!.constructor.name} of $_field '
        '$reason',
        element: _parameter.element,
      );
}

/// The only annotation of [annotations] that passes [test], or `null`.
DartObject? _single(
  ModelParameter parameter,
  String field,
  Set<DartObject> annotations,
  bool Function(DartObject annotation) test,
) {
  final matching = annotations.where(test).toList();
  if (matching.length > 1) {
    throw InvalidGenerationSourceError(
      'There are two Fake annotations of the same kind on $field. Keep one.',
      element: parameter.element,
    );
  }
  return matching.firstOrNull;
}

/// The Fake annotations of [parameter] of [model].
FakeAnnotations readAnnotations(Model model, ModelParameter parameter) {
  final found = {
    for (final element in [
      parameter.element,
      ...parameter.counterparts,
    ].expand((element) => _annotatedElements(model, element)))
      ..._fake.annotationsOf(element),
  };
  final annotations = FakeAnnotations._(
    parameter,
    'the field "${parameter.name}" of ${model.name}',
    found,
  );
  for (final annotation in found.where(_isNever)) {
    annotations.fail(annotation, 'can only be put on an enum constant.');
  }
  return annotations;
}

bool _isNever(DartObject annotation) =>
    annotation.getField('isNever')!.toBoolValue()!;

/// Throws an [InvalidGenerationSourceError] when [element], which is not an
/// enum constant, has `@Fake.never`.
void rejectNever(Element element) {
  if (_fake.annotationsOf(element).any(_isNever)) {
    throw InvalidGenerationSourceError(
      'The annotation @Fake.never of ${element.name} can only be put on an enum '
      'constant.',
      element: element,
    );
  }
}

/// The constants of [element] that the generator picks: all but those marked
/// with `@Fake.never` and those [excluded] by name.
///
/// Throws an [InvalidGenerationSourceError] when there is none left for [of].
Choices enumChoices(
  EnumElement element, {
  required String of,
  Set<String> excluded = const {},
}) {
  rejectNever(element);
  final constants = element.constants;
  final allowed = [
    for (final constant in constants)
      if (!excluded.contains(constant.name) &&
          !_fake.annotationsOf(constant).any(_isNever))
        constant,
  ];
  final type = typeRef(element);
  if (allowed.length == constants.length) {
    return Choices('$type.values', constants.length);
  }

  if (allowed.isEmpty) {
    throw InvalidGenerationSourceError(
      'Every constant of ${element.name} is excluded, so there is none for $of.',
      element: element,
    );
  }
  // A private constant cannot be written by name in the Factory.
  final written = [
    for (final constant in allowed)
      constant.isPrivate
          ? '$type.values[${constants.indexOf(constant)}]'
          : '$type.${constant.name}',
  ];
  return Choices('[${written.join(', ')}]', written.length);
}

/// Whether a field of [type] is filled with elements.
bool isCollection(DartType type) =>
    type.isDartCoreList || type.isDartCoreIterable || type.isDartCoreSet;

/// The value that the annotation of [annotations] asks for, for a field, an
/// element or the argument of a function, of type [type].
///
/// Throws an [InvalidGenerationSourceError] when it does not fit [type].
FixtureValue annotatedValue(
  Model model,
  FakeAnnotations annotations,
  DartType type, {
  required Set<String> excluded,
}) {
  final annotation = annotations.value!;
  Never fail(String reason) => annotations.fail(annotation, reason);
  final its = annotations.transform == null ? 'its type' : 'the source type';

  final enumType = annotations.nameOfEnum;
  if (enumType != null) {
    if (!_accepts(type, 'String')) {
      fail(
        'gives a String, which does not fit $its ${type.getDisplayString()}.',
      );
    }
    return _nameOf(enumType, annotations._field, excluded);
  }
  return annotation.getField('method')!.isNull
      ? _oneOf(model, type, its, annotation, fail)
      : _method(type, its, annotation, fail);
}

/// The Dart name of a constant of [element].
FixtureValue _nameOf(EnumElement element, String field, Set<String> excluded) {
  final constants = enumChoices(element, of: field, excluded: excluded);
  // An enum may have a member of its own that hides `EnumName.name`.
  final type = element.thisType;
  final hasOwn =
      type.lookUpGetter('name', element.library) != null ||
      type.lookUpSetter('name', element.library) != null ||
      type.lookUpMethod('name', element.library) != null;
  String nameOf(String constant) =>
      hasOwn ? 'EnumName($constant).name' : '$constant.name';

  return FixtureValue(
    nameOf('faker.pick(${constants.code})'),
    usesFaker: true,
    imports: [element],
    choices: Choices(
      '${constants.code}.map((value) => ${nameOf('value')}).toList()',
      constants.length,
    ),
  );
}

/// Whether [annotation] says which value a field takes.
bool _givesValue(DartObject annotation) =>
    !annotation.getField('method')!.isNull ||
    !annotation.getField('values')!.isNull ||
    !annotation.getField('enumType')!.isNull;

/// Where the annotations of [parameter] can be: on the parameter, on its field
/// or the getter that reads it and, for a `super` parameter, on the parameter
/// it passes its value to.
Iterable<Element> _annotatedElements(
  Model model,
  FormalParameterElement parameter,
) sync* {
  yield parameter;
  if (parameter is SuperFormalParameterElement) {
    final target = parameter.superConstructorParameter;
    if (target != null) yield* _annotatedElements(model, target);
  }

  if (parameter case FieldFormalParameterElement(:final field?)) yield field;

  // A parameter named `_code` is read through `code`.
  final name = parameter.name!;
  for (final getterName in {name, name.replaceFirst(RegExp('^_'), '')}) {
    final getter = model.element.thisType.lookUpGetter(
      getterName,
      model.element.library,
    );
    if (getter != null) yield* [getter, getter.variable];
  }
}

FixtureValue _method(
  DartType type,
  String its,
  DartObject annotation,
  Never Function(String reason) fail,
) {
  final method = annotation.getField('method')!.toStringValue()!;
  final returnType = annotation.getField('returnType')!.toStringValue()!;
  if (!_accepts(type, returnType)) {
    fail(
      'gives a $returnType, which does not fit $its '
      '${type.getDisplayString()}.',
    );
  }

  final unique = annotation.getField('unique')!.toBoolValue()!;
  final uniqueParameters = {
    for (final name in annotation.getField('uniqueParameters')!.toListValue()!)
      name.toStringValue()!,
  };
  final record = annotation.getField('arguments')!.toRecordValue()!;
  var usesDartFaker = false;
  String write(DartObject argument) {
    final element = argument.type!.element;
    if (element is EnumElement) {
      // The annotations package mirrors the enums of dart_faker.
      usesDartFaker = true;
      final constant = element.constants[_enumIndex(argument)].name;
      return 'dart_faker.${element.name!.substring('Fake'.length)}.$constant';
    }
    return _literal(argument)!;
  }

  final arguments = [
    for (final argument in record.positional) write(argument),
    for (final MapEntry(key: name, value: argument) in record.named.entries)
      if (!argument.isNull)
        if (unique && !uniqueParameters.contains(name))
          fail(
            'cannot have both "$name" and unique: true, since the unique form '
            'of $method has no "$name".',
          )
        else
          '$name: ${write(argument)}',
  ];

  return FixtureValue(
    'faker.${unique ? 'unique.' : ''}$method(${arguments.join(', ')})',
    usesFaker: true,
    usesDartFaker: usesDartFaker,
    choices: returnType == 'bool' ? booleanChoices : null,
  );
}

FixtureValue _oneOf(
  Model model,
  DartType type,
  String its,
  DartObject annotation,
  Never Function(String reason) fail,
) {
  final values = annotation.getField('values')!.toListValue()!;
  if (values.isEmpty) fail('needs at least one constant.');

  final typeSystem = model.element.library.typeSystem;
  final imports = <Element>[];
  final constants = <String>[];
  // Each value once, as a set has it.
  final distinct = <Object, String>{};
  for (final value in values) {
    final valueType = value.type!;
    final element = valueType.element;
    String? code;
    var written = '';
    if (element is EnumElement && !element.isPrivate) {
      final constant = element.constants[_enumIndex(value)];
      if (!constant.isPrivate) {
        code = '${element.name}.${constant.name}';
        written = '${typeRef(element)}.${constant.name}';
        imports.add(element);
      }
    } else {
      code = _literal(value);
      written = code ?? '';
    }
    if (code == null) {
      fail(
        'has a constant of type ${valueType.getDisplayString()}, which cannot '
        'be written in the Factory: use numbers, strings, booleans, durations '
        'or enum constants.',
      );
    }

    final fits = value.isNull
        ? type is DynamicType ||
              type.nullabilitySuffix == NullabilitySuffix.question
        // An integer literal is also a double.
        : typeSystem.isSubtypeOf(valueType, type) ||
              valueType.isDartCoreInt && type.isDartCoreDouble;
    if (!fits) {
      fail(
        'has the constant $code, which does not fit $its '
        '${type.getDisplayString()}.',
      );
    }
    constants.add(written);
    distinct.putIfAbsent(_valueOf(value), () => written);
  }

  final list = '[${constants.join(', ')}]';
  return FixtureValue(
    'faker.pick($list)',
    usesFaker: true,
    imports: imports,
    choices: Choices('[${distinct.values.join(', ')}]', distinct.length),
  );
}

/// Whether a field of type [type] can hold a value of the `dart:core` type
/// named [name].
bool _accepts(DartType type, String name) {
  if (type is DynamicType || type.isDartCoreObject) return true;
  if (type.isDartCoreNum) return name == 'int' || name == 'double';
  final element = type.element;
  return element?.name == name && element!.library!.isDartCore;
}

/// What makes [value] equal to another constant when the Models are built,
/// however the two are written.
Object _valueOf(DartObject value) {
  final number = value.toIntValue() ?? value.toDoubleValue();
  // `1` and `1.0` are equal numbers, though not equal constants.
  if (number != null) return number;

  final microseconds = value.getField('_duration')?.toIntValue();
  return microseconds == null ? value : (Duration, microseconds);
}

int _enumIndex(DartObject value) => value.getField('index')!.toIntValue()!;

/// [value] written in Dart, or `null` when it is not of a type that can be.
String? _literal(DartObject value) {
  if (value.isNull) return 'null';
  final scalar =
      value.toBoolValue() ?? value.toIntValue() ?? value.toDoubleValue();
  if (scalar is double && !scalar.isFinite) {
    return scalar.isNaN
        ? 'double.nan'
        : 'double.${scalar.isNegative ? 'negativeInfinity' : 'infinity'}';
  }
  if (scalar != null) return '$scalar';

  final text = value.toStringValue();
  if (text != null) return _quoted(text);

  final element = value.type!.element;
  if (element?.name == 'Duration' && element!.library!.isDartCore) {
    // Written as it was: its only field is private to the SDK.
    final arguments = value.constructorInvocation!.namedArguments.entries.map(
      (argument) => '${argument.key}: ${_literal(argument.value)}',
    );
    return 'const Duration(${arguments.join(', ')})';
  }
  return null;
}

String _quoted(String text) {
  final escaped = text.replaceAllMapped(RegExp(r"[\\'$\x00-\x1f]"), (match) {
    final character = match[0]!;
    final code = character.codeUnitAt(0);
    return code < 0x20 ? '\\u{${code.toRadixString(16)}}' : '\\$character';
  });
  return "'$escaped'";
}
