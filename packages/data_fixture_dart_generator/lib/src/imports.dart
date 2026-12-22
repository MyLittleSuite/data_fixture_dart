import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';

import 'values/fixture_value.dart';

/// Stands for the name of [element] in generated code, until [Imports.resolve]
/// knows whether it needs a prefix.
String typeRef(Element element) =>
    '\x00${element.library!.uri}\x00${element.name}\x00';

final _ref = RegExp('\x00([^\x00]*)\x00([^\x00]*)\x00');

/// The names that generated code takes from the core.
const _coreNames = {
  'Faker',
  'FixtureDefinition',
  'FixtureFactory',
  'JsonFixtureDefinition',
  'JsonFixtureFactory',
};

/// The imports of a generated file.
///
/// A library is imported with a prefix when a name that generated code writes
/// is declared by more than one of them.
class Imports {
  Imports(this._input);

  /// The library whose generated file is being written.
  final AssetId _input;

  /// The libraries to import, by their URI in the analyzer.
  final Map<String, LibraryElement> _libraries = {};

  /// The declarations that generated code names.
  final Set<Element> _named = {};

  /// Whether `dart_faker` is imported, with its name as prefix: names such as
  /// `Person` would clash with Models.
  bool _dartFaker = false;

  /// Imports what the code of [value] refers to.
  void addFor(FixtureValue value) {
    value.imports.forEach(add);
    _dartFaker = _dartFaker || value.usesDartFaker;
  }

  /// Imports the library that declares [element], which generated code writes
  /// with [typeRef].
  void add(Element element) {
    _named.add(element);
    final library = element.library!;
    if (!library.isDartCore) _libraries['${library.uri}'] = library;
  }

  /// The generated file made of [declarations], with its imports.
  String resolve(String declarations) {
    final prefixes = _prefixes();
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
  Map<String, String> _prefixes() {
    final clashing = <String>{};
    for (final element in _named) {
      final name = element.name!;
      final declarations = {
        element,
        for (final library in _libraries.values)
          ?library.exportNamespace.get2(name),
      };
      if (declarations.length == 1 && !_coreNames.contains(name)) continue;

      for (final MapEntry(key: uri, value: library) in _libraries.entries) {
        if (library.exportNamespace.get2(name) != null) clashing.add(uri);
      }
    }
    return {
      for (final (position, uri) in (clashing.toList()..sort()).indexed)
        uri: '_i${position + 1}',
    };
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
