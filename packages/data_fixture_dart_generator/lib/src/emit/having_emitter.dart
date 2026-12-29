import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';

import '../imports.dart';
import '../model.dart';
import '../model_reader.dart';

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
  ];
  // Kept as it is in the Model.
  final discriminator = model.discriminator;
  if (discriminator != null && _hasField(model, discriminator)) {
    final kept = discriminator.name;
    arguments.add('$kept: _\$model.$kept,');
  }

  final omittedClass = parameters.isEmpty
      ? ''
      : '''
class $omitted {
  const $omitted();
}
''';

  final extensions = _havingExtensions(
    model,
    (factory) =>
        '  /// A Factory whose Models have the passed values in these fields.\n'
        '  $having<$factory> get having => $implementation(redefine.call);',
  );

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
      _redefine((_\$model) => ${model.constructorCall}(${arguments.join('\n')}));
}

$omittedClass
$extensions''';
}

/// What a Factory of [model] has instead of `having`, when the Model extends or
/// implements one whose Factory can have it.
///
/// A Factory of a subtype is also one of its supertype, so the `having` of the
/// latter would apply to it, and fail when building. This one takes its place,
/// and calling it does not compile.
String emitNoHaving(Declaration model) {
  final inherits = model.element.allSupertypes.any(
    (type) => switch (type.element) {
      final ClassElement element => mayHaveHaving(element),
      _ => false,
    },
  );
  if (!inherits) return '';

  final name = model.name;
  final none = '_\$${name}HasNoHaving';
  final extensions = _havingExtensions(
    model,
    (_) =>
        '  /// $name has no `having`: this hides that of the types it extends.\n'
        '  $none get having => const $none();',
  );

  return '''
class $none {
  const $none();
}

$extensions''';
}

/// The extensions that give a `having` to the Factories of [model], whose
/// declaration [member] writes for the type of each Factory.
String _havingExtensions(
  Declaration model,
  String Function(String factory) member,
) =>
    [
          ('${model.name}FixtureHaving', 'FixtureFactory<${model.type}>'),
          // Also for a Model without JSON: a hand-written JSON Factory may have it.
          (
            '${model.name}FixtureHavingJson',
            'JsonFixtureFactory<${model.type}>',
          ),
        ]
        .map((extension) {
          final (name, factory) = extension;
          return '''
extension $name on $factory {
${member(factory)}
}
''';
        })
        .join('\n');

/// Leaves `having` out, and warns about the [reason].
String _skip(Model model, String reason) {
  log.warning('${model.name} gets no `having`: $reason.');
  return emitNoHaving(model);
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
