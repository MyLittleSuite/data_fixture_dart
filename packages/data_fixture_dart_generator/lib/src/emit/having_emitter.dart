import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';

import '../imports.dart';
import '../model.dart';

/// The `having` of the Generated factory of [model], which sets the fields
/// that one test cares about.
///
/// `having` rebuilds the Model from its fields. When that is not possible, a
/// warning says why and nothing is written.
String emitHaving(Model model, Imports imports) {
  final types = <String>[];
  for (final parameter in model.parameters) {
    if (!_hasField(model, parameter)) {
      return _skip(
        model,
        'the constructor parameter "${parameter.name}" has no readable field '
        'of the same name and type',
      );
    }
    final type = _typeCode(parameter.type, imports);
    if (type == null) {
      return _skip(
        model,
        'generated code cannot name the type of the constructor parameter '
        '"${parameter.name}"',
      );
    }
    types.add(type);
  }

  final name = model.name;
  final type = model.type;
  final having = '${name}Having';
  final implementation = '_\$${name}Having';
  final omitted = '_\$${name}Omitted';
  final parameters = model.parameters;

  String named(Iterable<String> declarations) =>
      declarations.isEmpty ? '' : '{${declarations.join(', ')},}';

  final declared = named([
    for (final (position, parameter) in parameters.indexed)
      '${types[position]} ${parameter.name}',
  ]);
  // A private default value tells an omitted parameter from `null`.
  final implemented = named([
    for (final parameter in parameters)
      'Object? ${parameter.name} = const $omitted()',
  ]);

  final arguments = [
    for (final (position, parameter) in parameters.indexed)
      '${parameter.isNamed ? '${parameter.name}: ' : ''}'
          '${parameter.name} is $omitted '
          '? _\$model.${parameter.name} '
          ': ${parameter.name}${_cast(parameter.type, types[position])},',
  ].join('\n');

  final omittedClass = parameters.isEmpty
      ? ''
      : '''
class $omitted {
  const $omitted();
}
''';

  final extensions =
      [
            ('${name}FixtureHaving', 'FixtureFactory<$type>'),
            // Also for a Model without JSON: a hand-written JSON Factory may have it.
            ('${name}JsonFixtureHaving', 'JsonFixtureFactory<$type>'),
          ]
          .map((extension) {
            final (extensionName, factory) = extension;
            return '''
extension $extensionName on $factory {
  /// A Factory whose Models have the passed values in these fields.
  $having<$factory> get having => $implementation(redefine.call);
}
''';
          })
          .join('\n');

  return '''
/// The type of `having` on the Factories of [$name].
abstract class $having<F extends FixtureFactory<$type>> {
  F call($declared);
}

class $implementation<F extends FixtureFactory<$type>> implements $having<F> {
  $implementation(this._redefine);

  final F Function($type Function($type model) change) _redefine;

  @override
  F call($implemented) =>
      _redefine((_\$model) => ${model.constructorCall}($arguments));
}

$omittedClass
$extensions''';
}

/// Writes nothing for `having`, and warns about the [reason].
String _skip(Model model, String reason) {
  log.warning('${model.name} gets no `having`: $reason.');
  return '';
}

/// Whether the value of [parameter] can be read back from a built Model.
bool _hasField(Model model, ModelParameter parameter) {
  final element = model.element;
  final name = parameter.name;
  if (name.startsWith('_')) return false;

  final getter = element.thisType.lookUpGetter(name, element.library);
  return getter != null &&
      !getter.isStatic &&
      element.library.typeSystem.isAssignableTo(
        getter.returnType,
        parameter.type,
      );
}

/// The cast that gives a passed value the type written as [type].
String _cast(DartType type, String code) {
  final takesAnything =
      type is DynamicType ||
      type.isDartCoreObject &&
          type.nullabilitySuffix == NullabilitySuffix.question;
  return takesAnything ? '' : ' as $code';
}

/// [type] as generated code writes it, importing what it names, or `null` when
/// it cannot be named from another library.
String? _typeCode(DartType type, Imports imports) {
  final suffix = type.nullabilitySuffix == NullabilitySuffix.question
      ? '?'
      : '';

  /// The name of [element], followed by its [arguments].
  String? named(Element element, List<DartType> arguments) {
    if (element.isPrivate) return null;
    final codes = [
      for (final argument in arguments) _typeCode(argument, imports),
    ];
    if (codes.contains(null)) return null;
    imports.add(element);
    final generics = codes.isEmpty ? '' : '<${codes.join(', ')}>';
    return '${typeRef(element)}$generics$suffix';
  }

  final alias = type.alias;
  if (alias != null && !alias.element.isPrivate) {
    return named(alias.element, alias.typeArguments);
  }

  return switch (type) {
    DynamicType() => 'dynamic',
    VoidType() => 'void',
    NeverType() => 'Never$suffix',
    InterfaceType() => named(type.element, type.typeArguments),
    RecordType() => _recordCode(type, imports, suffix),
    FunctionType() => _functionCode(type, imports, suffix),
    _ => null,
  };
}

String? _recordCode(RecordType type, Imports imports, String suffix) {
  final positional = [
    for (final field in type.positionalFields) _typeCode(field.type, imports),
  ];
  final named = [
    for (final field in type.namedFields)
      (_typeCode(field.type, imports), field.name),
  ];
  if (positional.contains(null) || named.any((field) => field.$1 == null)) {
    return null;
  }

  final fields = [
    ...positional,
    if (named.isNotEmpty)
      '{${named.map((field) => '${field.$1} ${field.$2}').join(', ')}}',
  ].join(', ');
  // A record with one positional field needs its comma.
  final comma = positional.length == 1 && named.isEmpty ? ',' : '';
  return '($fields$comma)$suffix';
}

String? _functionCode(FunctionType type, Imports imports, String suffix) {
  if (type.typeParameters.isNotEmpty) return null;

  final required = <String>[];
  final optional = <String>[];
  final named = <String>[];
  for (final parameter in type.formalParameters) {
    final code = _typeCode(parameter.type, imports);
    if (code == null) return null;
    if (parameter.isNamed) {
      final modifier = parameter.isRequired ? 'required ' : '';
      named.add('$modifier$code ${parameter.name}');
    } else {
      (parameter.isRequiredPositional ? required : optional).add(code);
    }
  }
  final returnType = _typeCode(type.returnType, imports);
  if (returnType == null) return null;

  final parameters = [
    ...required,
    if (optional.isNotEmpty) '[${optional.join(', ')}]',
    if (named.isNotEmpty) '{${named.join(', ')}}',
  ].join(', ');
  return '$returnType Function($parameters)$suffix';
}
