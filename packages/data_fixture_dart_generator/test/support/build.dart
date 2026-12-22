import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:build/build.dart';
import 'package:build_test/build_test.dart';
import 'package:data_fixture_dart_generator/builder.dart';
import 'package:test/test.dart';

const _output = 'test/fixtures.fixture.dart';

/// A library of package `a` that lists [models] with `@FixtureFor`, importing
/// [imports] from its `lib` folder.
String fixtures(List<String> imports, List<String> annotations) =>
    '''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
${imports.map((name) => "import 'package:a/$name';").join('\n')}

${annotations.join('\n')}
void fixtures() {}
''';

/// The result of building the fixtures of package `a`, made of [sources], whose
/// keys are paths in the package.
class Build {
  Build._(
    this._sources,
    this._languageVersion,
    this._generated,
    this.errors,
    this.warnings,
  );

  final Map<String, String> _sources;
  final String _languageVersion;
  final String? _generated;

  /// What the builder reported, empty when the build succeeded.
  final String errors;

  /// The warnings of the builder.
  final String warnings;

  /// The generated file.
  String get generated {
    expect(errors, isEmpty);
    expect(_generated, isNotNull, reason: 'Nothing was generated');
    return _generated!;
  }

  static Future<Build> of(
    Map<String, String> sources, {
    String languageVersion = '3.6',
  }) async {
    final readerWriter = TestReaderWriter(rootPackage: 'a');
    await readerWriter.testing.loadIsolateSources();

    final logged = <String>[];
    final warnings = <String>[];
    final result = await testBuilder(
      fixtureGeneratorBuilder(BuilderOptions.empty),
      {for (final entry in sources.entries) 'a|${entry.key}': entry.value},
      rootPackage: 'a',
      generateFor: {'a|test/fixtures.dart'},
      readerWriter: readerWriter,
      onLog: (record) {
        logged.add(record.message);
        if (record.level.name == 'WARNING') warnings.add(record.message);
      },
    );

    // The test build keeps its outputs out of the source folders.
    final output = AssetId('a', '.dart_tool/build/generated/a/$_output');
    return Build._(
      sources,
      languageVersion,
      result.succeeded && readerWriter.testing.exists(output)
          ? readerWriter.testing.readString(output)
          : null,
      result.succeeded ? '' : [...result.errors, ...logged].join('\n'),
      warnings.join('\n'),
    );
  }

  /// Compiles the generated file and runs [main], the body of a `main` that can
  /// use it and the libraries of [imports], paths in `lib` or `test/...`. Returns what it prints.
  Future<String> run(String main, {List<String> imports = const []}) async {
    final result = await _execute(main, imports);
    expect(result.exitCode, 0, reason: '${result.stderr}\n$generated');

    return (result.stdout as String).trim();
  }

  /// Why [main], written as for [run], does not compile.
  Future<String> compileErrors(
    String main, {
    List<String> imports = const [],
  }) async {
    final result = await _execute(main, imports);
    expect(result.exitCode, isNot(0), reason: 'It compiled:\n$main');

    return '${result.stderr}';
  }

  Future<ProcessResult> _execute(String main, List<String> imports) async {
    final directory = Directory.systemTemp.createTempSync('data_fixture_dart');
    addTearDown(() => directory.deleteSync(recursive: true));

    for (final entry in {..._sources, _output: generated}.entries) {
      File.fromUri(directory.uri.resolve(entry.key))
        ..createSync(recursive: true)
        ..writeAsStringSync(entry.value);
    }

    final config = (await Isolate.packageConfig)!;
    final packages = jsonDecode(
      File.fromUri(config).readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final package in packages['packages'] as List<dynamic>) {
      final entry = package as Map<String, dynamic>;
      final root = entry['rootUri'] as String;
      entry['rootUri'] =
          '${config.resolve(root.endsWith('/') ? root : '$root/')}';
    }
    (packages['packages'] as List<dynamic>).add({
      'name': 'a',
      'rootUri': '${directory.uri}',
      'packageUri': 'lib/',
      'languageVersion': _languageVersion,
    });
    final packageConfig = File.fromUri(directory.uri.resolve('packages.json'))
      ..writeAsStringSync(jsonEncode(packages));

    final entryPoint = File.fromUri(directory.uri.resolve('test/main.dart'))
      ..writeAsStringSync('''
import 'package:data_fixture_dart/data_fixture_dart.dart';
${imports.map(_importFromTest).join('\n')}

import 'fixtures.fixture.dart';

void main() {
$main
}
''');

    return Process.run(Platform.resolvedExecutable, [
      '--packages=${packageConfig.path}',
      entryPoint.path,
    ]);
  }
}

/// The import of [name], a path in the `lib` or the `test` folder of package
/// `a`, from a library in its `test` folder.
String _importFromTest(String name) => name.startsWith('test/')
    ? "import '${name.substring('test/'.length)}';"
    : "import 'package:a/$name';";
