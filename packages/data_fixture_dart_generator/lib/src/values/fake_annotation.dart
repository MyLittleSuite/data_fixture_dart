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

/// The value that the Fake annotation of [parameter] of [model] asks for, or
/// `null` when it has none.
///
/// Throws an [InvalidGenerationSourceError] when the annotation does not fit
/// the type of the field.
FixtureValue? annotatedValue(Model model, ModelParameter parameter) {
  final annotations = {
    for (final element in [
      parameter.element,
      ...parameter.counterparts,
    ].expand((element) => _annotatedElements(model, element)))
      for (final annotation in _fake.annotationsOf(element))
        if (_givesValue(annotation)) annotation,
  };
  if (annotations.isEmpty) return null;

  final field = 'the field "${parameter.name}" of ${model.name}';
  if (annotations.length > 1) {
    throw InvalidGenerationSourceError(
      'There are two Fake annotations on $field. Keep one.',
      element: parameter.element,
    );
  }

  final annotation = annotations.single;
  final name = '@Fake.${annotation.constructorInvocation!.constructor.name}';
  Never fail(String reason) => throw InvalidGenerationSourceError(
    'The annotation $name of $field $reason',
    element: parameter.element,
  );

  return annotation.getField('method')!.isNull
      ? _oneOf(model, parameter.type, annotation, fail)
      : _method(parameter.type, annotation, fail);
}

/// Whether [annotation] says which value a field takes.
bool _givesValue(DartObject annotation) =>
    !annotation.getField('method')!.isNull ||
    !annotation.getField('values')!.isNull;

/// Where the annotations of [parameter] can be: on the parameter, on its field
/// and, for a `super` parameter, on the parameter it passes its value to.
Iterable<Element> _annotatedElements(
  Model model,
  FormalParameterElement parameter,
) sync* {
  yield parameter;
  if (parameter is SuperFormalParameterElement) {
    final target = parameter.superConstructorParameter;
    if (target != null) yield* _annotatedElements(model, target);
  }

  final field = parameter is FieldFormalParameterElement
      ? parameter.field
      : model.element.thisType
            .lookUpGetter(parameter.name!, model.element.library)
            ?.variable;
  if (field != null) yield field;
}

FixtureValue _method(
  DartType type,
  DartObject annotation,
  Never Function(String reason) fail,
) {
  final method = annotation.getField('method')!.toStringValue()!;
  final returnType = annotation.getField('returnType')!.toStringValue()!;
  if (!_accepts(type, returnType)) {
    fail(
      'gives a $returnType, which does not fit its type '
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
  );
}

FixtureValue _oneOf(
  Model model,
  DartType type,
  DartObject annotation,
  Never Function(String reason) fail,
) {
  final values = annotation.getField('values')!.toListValue()!;
  if (values.isEmpty) fail('needs at least one constant.');

  final typeSystem = model.element.library.typeSystem;
  final imports = <Element>[];
  final constants = <String>[];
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
        'has the constant $code, which does not fit its type '
        '${type.getDisplayString()}.',
      );
    }
    constants.add(written);
  }

  return FixtureValue(
    'faker.pick([${constants.join(', ')}])',
    usesFaker: true,
    imports: imports,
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
