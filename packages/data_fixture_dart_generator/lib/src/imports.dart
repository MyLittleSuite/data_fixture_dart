import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'values/fixture_value.dart';

/// Stands for the name of [element] in generated code, until [Imports.resolve]
/// knows whether it needs a prefix.
String typeRef(Element element) =>
    '\x00${element.library!.uri}\x00${element.name}\x00';

/// The top-level declaration through which generated code reaches [function]:
/// itself, or the one that declares it as a static method.
Element _declarationOf(ExecutableElement function) =>
    function is MethodElement ? function.enclosingElement! : function;

/// Stands for [function], a top-level function or a static method, in generated
/// code, as [typeRef] does for a type.
String functionRef(ExecutableElement function) => function is MethodElement
    ? '${typeRef(_declarationOf(function))}.${function.name}'
    : typeRef(function);

final _ref = RegExp('\x00([^\x00]*)\x00([^\x00]*)\x00');

/// The names that the core exports, all of them: a test compares the two.
const coreNames = {
  'Define',
  'DefineJson',
  'Faker',
  'FakerLocale',
  'FixtureDefinition',
  'FixtureDefinitionBuilder',
  'FixtureFactory',
  'JsonFixtureDefinition',
  'JsonFixtureDefinitionBuilder',
  'JsonFixtureFactory',
  'JsonRedefine',
  'Redefine',
  'RedefineJson',
  'UniqueExhaustedException',
};

/// The type parameters that generated declarations have, which would hide a
/// Model of the same name.
const _typeParameters = {'E', 'F', 'T'};

/// The names that generated classes use for their members, parameters and
/// variables: an imported declaration would hide an inherited member, and a
/// parameter or a variable would hide an imported function.
const _memberNames = {
  'define',
  'defineJson',
  'definition',
  'faker',
  'index',
  'jsonDefinition',
  'missing',
  'model',
  'redefine',
  'source',
};

/// The top-level declarations of generated code.
final _declaration = RegExp(
  r'^(?:abstract )?(?:class|extension) ([\w$]+)',
  multiLine: true,
);

/// The imports of a generated file.
///
/// A library is imported with a prefix when a name that generated code writes
/// is declared by more than one of them, or when it declares a name that
/// generated code takes from elsewhere: those of `dart:core` and of the core,
/// and those of its own declarations.
class Imports {
  Imports(this._input, this._dartCore);

  /// The library whose generated file is being written.
  final AssetId _input;

  /// The library `dart:core`.
  final LibraryElement _dartCore;

  /// The libraries to import, by their URI in the analyzer.
  final Map<String, LibraryElement> _libraries = {};

  /// The declarations that generated code names.
  final Set<Element> _named = {};

  /// The libraries that need a prefix because generated code would otherwise
  /// read one of their names as another.
  final Set<String> _hidden = {};

  /// Whether `dart_faker` is imported, with its name as prefix: names such as
  /// `Person` would clash with Models.
  bool _dartFaker = false;

  /// Imports what the code of [value] refers to.
  void addFor(FixtureValue value) {
    value.imports.forEach(add);
    value.functions.forEach(addFunction);
    _dartFaker = _dartFaker || value.usesDartFaker;
  }

  /// Imports the library that declares [element], which generated code writes
  /// with [typeRef].
  void add(Element element) {
    _named.add(element);
    final library = element.library!;
    if (!library.isDartCore) _libraries['${library.uri}'] = library;
  }

  /// Imports the library of [function], which generated code calls with
  /// [functionRef].
  void addFunction(ExecutableElement function) {
    final declaration = _declarationOf(function);
    add(declaration);
    final library = declaration.library!;
    if (_memberNames.any(
      (name) => library.exportNamespace.get2(name) != null,
    )) {
      _hidden.add('${library.uri}');
    }
  }

  /// The generated file made of [declarations], with its imports.
  String resolve(String declarations) {
    final declared = <String>{};
    for (final match in _declaration.allMatches(declarations)) {
      if (!declared.add(match[1]!)) {
        throw InvalidGenerationSourceError(
          'Two generated declarations are named ${match[1]}, because of the '
          'names of the Models. List one of the Models in another file.',
        );
      }
    }
    final prefixes = _prefixes(declared);
    final code = declarations.replaceAllMapped(_ref, (match) {
      final prefix = prefixes[match[1]];
      return prefix == null ? match[2]! : '$prefix.${match[2]}';
    });

    const dartFaker = 'package:dart_faker/dart_faker.dart';
    final imports = {
      'package:data_fixture_dart/data_fixture_dart.dart': '',
      for (final uri in _libraries.keys)
        _path(Uri.parse(uri)): prefixes[uri] == null
            ? ''
            : ' as ${prefixes[uri]}',
      if (_dartFaker) dartFaker: ' as dart_faker',
    };
    final lines = [
      for (final uri in imports.keys.toList()..sort())
        "import '$uri'${imports[uri]};",
    ].join('\n');

    return '$lines\n\n$code';
  }

  /// The prefixes of the libraries that need one.
  Map<String, String> _prefixes(Set<String> declared) {
    final clashing = {..._hidden};
    for (final element in _named) {
      final name = element.name!;
      final declarations = {
        element,
        for (final library in _libraries.values)
          ?library.exportNamespace.get2(name),
      };
      if (declarations.length == 1) continue;

      for (final MapEntry(key: uri, value: library) in _libraries.entries) {
        if (library.exportNamespace.get2(name) != null) clashing.add(uri);
      }
    }
    final reserved = {
      ..._dartCore.exportNamespace.definedNames2.keys,
      ...coreNames,
      ..._typeParameters,
      ...declared,
    };
    for (final MapEntry(key: uri, value: library) in _libraries.entries) {
      if (library.exportNamespace.definedNames2.entries.any(
        (entry) => reserved.contains(entry.key) && !_isOwn(entry.value),
      )) {
        clashing.add(uri);
      }
    }
    return {
      for (final (position, uri) in (clashing.toList()..sort()).indexed)
        uri: '_i${position + 1}',
    };
  }

  /// Whether [element] is one that generated code means by its name.
  bool _isOwn(Element element) {
    final uri = element.library!.uri;
    return element.library!.isDartCore ||
        uri.scheme == 'package' &&
            const {
              'data_fixture_dart',
              'dart_faker',
            }.contains(uri.pathSegments.first);
  }

  /// How the generated file imports the library at [uri].
  String _path(Uri uri) {
    if (!uri.isScheme('asset')) return '$uri';

    // A library outside `lib`, such as one in the test folder, has no
    // `package:` URI: it is imported with a path relative to the input.
    final [package, ...path] = uri.pathSegments;
    final target = AssetId(package, path.join('/'));
    final from = _input.pathSegments..removeLast();
    var shared = 0;
    while (shared < from.length &&
        shared < target.pathSegments.length - 1 &&
        from[shared] == target.pathSegments[shared]) {
      shared++;
    }
    return [
      for (var up = shared; up < from.length; up++) '..',
      ...target.pathSegments.skip(shared),
    ].join('/');
  }
}
