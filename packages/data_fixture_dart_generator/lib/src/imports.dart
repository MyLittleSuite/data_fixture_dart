import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';

/// The imports of a generated file.
class Imports {
  Imports(this._input);

  /// The library whose generated file is being written.
  final AssetId _input;

  final Set<String> _uris = {
    'package:data_fixture_dart/data_fixture_dart.dart',
  };

  /// Imports the library that declares [element].
  void add(Element element) {
    final uri = element.library!.uri;
    if (!uri.isScheme('asset')) {
      _uris.add('$uri');
      return;
    }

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
    _uris.add(
      [
        for (var up = shared; up < from.length; up++) '..',
        ...target.pathSegments.skip(shared),
      ].join('/'),
    );
  }

  @override
  String toString() =>
      (_uris.toList()..sort()).map((uri) => "import '$uri';").join('\n');
}
