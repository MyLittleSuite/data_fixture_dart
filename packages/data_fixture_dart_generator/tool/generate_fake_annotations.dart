/// Writes `Fake`, the Fake annotations of `data_fixture_dart_annotations`, from
/// the API of the `dart_faker` version that this package resolves.
///
/// Run it from the folder of `data_fixture_dart_generator`:
///
/// ```sh
/// dart run tool/generate_fake_annotations.dart
/// ```
///
/// There is an annotation for every method of `Faker` and of its modules that
/// gives a value of one of [_valueTypes]. A parameter is kept when an
/// annotation can write it: a number, a `bool`, a `String`, a `Duration` or an
/// enum of `dart_faker`. A method with a required parameter of another type is
/// left out.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:dart_style/dart_style.dart';
import 'package:pub_semver/pub_semver.dart';

const _output = '../data_fixture_dart_annotations/lib/src/fake.g.dart';

/// The types of value that an annotation can give. Other ones, such as the
/// enums of `dart_faker`, cannot be the type of a field of a Model.
const _valueTypes = {'bool', 'DateTime', 'double', 'Duration', 'int', 'String'};

/// The types of parameter that are written as they are.
const _parameterTypes = {'bool', 'double', 'Duration', 'int', 'String'};

/// The members of `Faker` that are not values.
const _ignoredGetters = {
  'context',
  'locale',
  'referenceDate',
  'seed',
  'unique',
};

/// The names of `Fake` itself, which no annotation can take.
const _reserved = {
  'oneOf',
  'count',
  'nullable',
  'never',
  'except',
  'nameOf',
  'transform',
};

/// What every annotation sets, unless it says otherwise.
const _defaults = {
  'method': 'null',
  'returnType': 'null',
  'arguments': '()',
  'unique': 'false',
  'uniqueParameters': 'const []',
  'values': 'null',
  'length': 'null',
  'probability': 'null',
  'isNever': 'false',
  'excluded': 'null',
  'enumType': 'null',
  'function': 'null',
};

/// The initializer list of a constructor whose initializing formals are
/// [formals], and that gives [values] to some of the other fields: the rest
/// take their [_defaults].
String _initializers(
  Set<String> formals, [
  Map<String, String> values = const {},
]) => {..._defaults, ...values}.entries
    .where((entry) => !formals.contains(entry.key))
    .map((entry) => '${entry.key} = ${entry.value}')
    .join(',\n        ');

Future<void> main() async {
  final context = AnalysisContextCollection(
    includedPaths: [Directory.current.absolute.path],
  ).contexts.single;
  final result = await context.currentSession.getLibraryByUri(
    'package:dart_faker/dart_faker.dart',
  );
  final library = (result as LibraryElementResult).element;
  final faker = library.exportNamespace.get2('Faker') as ClassElement;

  final enums = <String, EnumElement>{};
  final annotations = _annotations(faker, enums);
  final source = _write(annotations, enums);

  final formatter = DartFormatter(languageVersion: Version(3, 0, 0));
  File(_output).writeAsStringSync(formatter.format(source));
  stdout.writeln('${annotations.length} annotations written to $_output');
}

/// One method of `dart_faker`, seen as an annotation.
class _Annotation {
  _Annotation(this.module, this.method, this.parameters, this.unique);

  /// The getter of `Faker` that has [method], or `null` for `Faker` itself.
  final String? module;

  final MethodElement method;

  final List<FormalParameterElement> parameters;

  /// The names of the parameters of the unique form, or `null` when there is
  /// none.
  final Set<String>? unique;

  late String name;

  String get path => [?module, method.name].join('.');

  String get returnType => method.returnType.getDisplayString();
}

List<_Annotation> _annotations(
  ClassElement faker,
  Map<String, EnumElement> enums,
) {
  final unique = _getter(faker, 'unique')!;
  final annotations = <_Annotation>[];

  void addAll(String? module, InterfaceElement element) {
    final uniqueModule = module == null ? null : _getter(unique, module);
    for (final method in element.methods) {
      if (method.isPrivate || method.isStatic) continue;
      if (method.typeParameters.isNotEmpty) continue;
      if (!_valueTypes.contains(method.returnType.getDisplayString())) continue;

      final parameters = <FormalParameterElement>[];
      var isCallable = true;
      for (final parameter in method.formalParameters) {
        if (_parameterType(parameter.type, enums) != null) {
          parameters.add(parameter);
        } else if (parameter.isRequired) {
          isCallable = false;
        }
      }
      if (!isCallable) continue;

      final uniqueMethod = uniqueModule?.getMethod(method.name!);
      annotations.add(
        _Annotation(
          module,
          method,
          parameters,
          uniqueMethod == null || uniqueMethod.returnType != method.returnType
              ? null
              : {for (final p in uniqueMethod.formalParameters) p.name!},
        ),
      );
    }
  }

  addAll(null, faker);
  for (final getter in faker.getters) {
    if (getter.isPrivate || _ignoredGetters.contains(getter.name)) continue;
    final element = getter.returnType.element;
    if (element is InterfaceElement) addAll(getter.name, element);
  }

  // A method name that says too little alone is prefixed with its module: one
  // that several modules share, as in `companyName` and `colorName`, or that is
  // the name of a module, as `emojiAnimal`.
  final count = <String, int>{};
  for (final annotation in annotations) {
    final method = annotation.method.name!;
    count[method] = (count[method] ?? 0) + 1;
  }
  final modules = {for (final annotation in annotations) annotation.module};
  final names = <String>{..._reserved};
  for (final annotation in annotations) {
    final method = annotation.method.name!;
    final module = annotation.module;
    final isAmbiguous =
        count[method]! > 1 || (method != module && modules.contains(method));
    annotation.name = module == null || !isAmbiguous
        ? method
        : '$module${_capitalized(method)}';
    if (!names.add(annotation.name)) {
      throw StateError('Two annotations are named ${annotation.name}.');
    }
  }

  return annotations..sort((a, b) => a.name.compareTo(b.name));
}

InterfaceElement? _getter(InterfaceElement element, String name) =>
    element.getGetter(name)?.returnType.element as InterfaceElement?;

/// The type of a parameter of an annotation for a parameter of type [type], or
/// `null` when an annotation cannot write it.
String? _parameterType(DartType type, Map<String, EnumElement> enums) {
  final element = type.element;
  final name = element?.name;
  if (element is EnumElement && !element.library.uri.isScheme('dart')) {
    enums[name!] = element;
    return 'Fake$name';
  }
  return _parameterTypes.contains(name) ? name : null;
}

String _write(List<_Annotation> annotations, Map<String, EnumElement> enums) {
  final source = StringBuffer('''
// GENERATED CODE - DO NOT MODIFY BY HAND
// Written by data_fixture_dart_generator/tool/generate_fake_annotations.dart
// from the API of dart_faker.

''');

  for (final name in enums.keys.toList()..sort()) {
    final element = enums[name]!;
    source
      ..writeln('/// The `$name` of `dart_faker`, for a [Fake] annotation.')
      ..writeln('enum Fake$name {')
      ..writeln(element.constants.map((c) => c.name).join(', '))
      ..writeln(',}')
      ..writeln();
  }

  source.write('''
/// Says which fake value a field of a Model takes, when the Inferred value is
/// not good enough.
///
/// Put it on the field, or on the constructor parameter:
///
/// ```dart
/// class User {
///   @Fake.email(unique: true)
///   final String contact;
///
///   User(this.contact);
/// }
/// ```
///
/// On a list or a set, the annotation gives the value of each element.
/// [Fake.count] sets how many there are, and [Fake.nullable] makes a nullable
/// field sometimes `null`: both combine with the one that gives the value.
///
/// [Fake.never] goes on an enum constant, and [Fake.except] on a field: they
/// leave constants out. [Fake.nameOf] gives the name of a constant, and
/// [Fake.transform] passes the value through a function.
///
/// Except [Fake.oneOf], [Fake.count], [Fake.nullable], [Fake.never],
/// [Fake.except], [Fake.nameOf] and [Fake.transform], each annotation is named
/// after the `dart_faker` method that gives the value, with the module first
/// when the name alone would be ambiguous, as in `Fake.companyName`. Its
/// parameters are those of the method. With `unique: true`, the value comes
/// from `faker.unique` and does not repeat.
class Fake {
  /// The `dart_faker` method, such as `internet.email`.
  final String? method;

  /// The type that [method] returns.
  final String? returnType;

  /// The arguments of [method], as a record with its positional and named
  /// parameters. An argument that was not given is `null`.
  final Record arguments;

  /// Whether the value does not repeat.
  final bool unique;

  /// The names of the parameters that the unique form of [method] takes too.
  final List<String> uniqueParameters;

  /// The constants of [Fake.oneOf].
  final List<Object?>? values;

  /// The number of elements of [Fake.count].
  final int? length;

  /// The probability of [Fake.nullable].
  final double? probability;

  /// Whether this is [Fake.never].
  final bool isNever;

  /// The constants of [Fake.except].
  final List<Enum>? excluded;

  /// The enum of [Fake.nameOf].
  final Type? enumType;

  /// The function of [Fake.transform].
  final Function? function;

  /// One of [values], which are constants of the type of the field.
  const Fake.oneOf(List<Object?> this.values)
      : ${_initializers({'values'})};

  /// The list or set has [length] elements, instead of 3.
  const Fake.count(int this.length)
      : ${_initializers({'length'})};

  /// The nullable field is `null` with the given [probability], between 0 and
  /// 1. Without this annotation it is never `null`.
  const Fake.nullable({required double this.probability})
      : ${_initializers({'probability'})};

  /// On an enum constant: the generator never picks it, in any field. A value
  /// chosen by hand, with [Fake.oneOf] or `having`, may still be it.
  const Fake.never()
      : ${_initializers(const {}, {'isNever': 'true'})};

  /// The generator does not pick the constants of [excluded] for this field,
  /// besides those marked with [Fake.never].
  const Fake.except(List<Enum> this.excluded)
      : ${_initializers({'excluded'})};

  /// The Dart name, such as `red` for `Colour.red`, of a constant of the enum
  /// [enumType].
  const Fake.nameOf(Type this.enumType)
      : ${_initializers({'enumType'})};

  /// [function] applied to a value of the type of its first parameter, which is
  /// generated as for a field of that type with the same name. It is a public
  /// top-level function or static method, not generic, with one required
  /// parameter.
  const Fake.transform(Function this.function)
      : ${_initializers({'function'})};
''');

  for (final annotation in annotations) {
    source
      ..writeln()
      ..write(_constructor(annotation, enums));
  }
  source.writeln('}');
  return source.toString();
}

String _constructor(_Annotation annotation, Map<String, EnumElement> enums) {
  final positional = <String>[];
  final named = <String>[];
  final fields = <String>[];
  for (final parameter in annotation.parameters) {
    final type = _parameterType(parameter.type, enums)!;
    final name = parameter.name!;
    if (!parameter.isNamed) {
      positional.add('$type $name');
      fields.add(name);
    } else {
      named.add(
        parameter.isRequiredNamed ? 'required $type $name' : '$type? $name',
      );
      fields.add('$name: $name');
    }
  }
  if (annotation.unique != null) named.add('this.unique = false');

  final signature = [
    ...positional,
    if (named.isNotEmpty) '{${named.join(', ')},}',
  ].join(', ');
  // A record with a single positional field needs a trailing comma.
  final record = fields.isEmpty ? '()' : '(${fields.join(', ')},)';
  final uniqueParameters = [
    for (final parameter in annotation.parameters)
      if (annotation.unique?.contains(parameter.name) ?? false)
        "'${parameter.name}'",
  ];

  final initializers = _initializers(
    {if (annotation.unique != null) 'unique'},
    {
      'method': "'${annotation.path}'",
      'returnType': "'${annotation.returnType}'",
      'arguments': record,
      'uniqueParameters': 'const [${uniqueParameters.join(', ')}]',
    },
  );

  return '${_documentation(annotation)}'
      '  const Fake.${annotation.name}($signature)\n'
      '      : $initializers;\n';
}

/// What the method returns, taken from its documentation in `dart_faker`, and
/// when it throws: some values do not exist in every locale.
String _documentation(_Annotation annotation) {
  final paragraphs = (annotation.method.documentationComment ?? '')
      .split('\n')
      .map((line) => line.trim().replaceFirst(RegExp(r'^/// ?'), ''))
      .join('\n')
      .split('\n\n');
  return [
        'A `${annotation.returnType}` from `faker.${annotation.path}()`.',
        for (final (position, paragraph) in paragraphs.indexed)
          if (paragraph.isNotEmpty &&
              (position == 0 || paragraph.startsWith('Throws')))
            paragraph,
      ]
      .join('\n\n')
      .split('\n')
      .map((line) => line.isEmpty ? '  ///\n' : '  /// $line\n')
      .join();
}

String _capitalized(String text) =>
    '${text[0].toUpperCase()}${text.substring(1)}';
