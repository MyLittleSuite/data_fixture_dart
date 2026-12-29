import 'dart:io';

import 'package:test/test.dart';

/// A repository holding only the pubspecs of the three packages.
Directory repository({
  String core = '4.0.0',
  String annotations = '4.0.0',
  String generator = '4.0.0',
  String? constraint = '^4.0.0',
}) {
  final root = Directory.systemTemp.createTempSync('release');
  addTearDown(() => root.deleteSync(recursive: true));

  void pubspec(String name, String version, [String extra = '']) {
    File('${root.path}/packages/$name/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: $name\nversion: $version\n$extra');
  }

  pubspec('data_fixture_dart', core);
  pubspec('data_fixture_dart_annotations', annotations);
  pubspec(
    'data_fixture_dart_generator',
    generator,
    constraint == null
        ? ''
        : 'dependencies:\n  data_fixture_dart_annotations: $constraint\n',
  );

  return root;
}

Future<ProcessResult> checkRelease(
  Directory root, [
  String? tag,
  Map<String, String>? environment,
]) =>
    Process.run(
        Platform.resolvedExecutable,
        [
          'run',
          'bin/check_release.dart',
          '--root=${root.path}',
          if (tag != null) tag,
        ],
        environment: environment);

void main() {
  test('passes when the tag is the version of the three packages', () async {
    final result = await checkRelease(repository(), '4.0.0');

    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  });

  test('fails when the tag differs from the versions', () async {
    final result = await checkRelease(repository(), '4.0.1');

    expect(result.exitCode, 1);
    expect(
      result.stdout,
      allOf(
        contains('data_fixture_dart is at 4.0.0'),
        contains('data_fixture_dart_annotations is at 4.0.0'),
        contains('data_fixture_dart_generator is at 4.0.0'),
      ),
    );
  });

  test('rejects a tag with a v prefix', () async {
    final result = await checkRelease(repository(), 'v4.0.0');

    expect(result.exitCode, 1);
  });

  for (final (name, root) in [
    ('data_fixture_dart', () => repository(core: '4.0.1')),
    ('data_fixture_dart_annotations', () => repository(annotations: '4.0.1')),
    ('data_fixture_dart_generator', () => repository(generator: '4.0.1')),
  ]) {
    test('fails when only the version of $name differs', () async {
      final result = await checkRelease(root(), '4.0.0');

      expect(result.exitCode, 1);
      expect(result.stdout, contains('::error::$name is at 4.0.1'));
    });
  }

  for (final constraint in ['^3.0.0', "'>=4.0.1 <5.0.0'"]) {
    test('fails when the generator constraint is $constraint', () async {
      final result = await checkRelease(
        repository(constraint: constraint),
        '4.0.0',
      );

      expect(result.exitCode, 1);
      expect(result.stdout, contains('does not accept'));
    });
  }

  test('fails when the generator does not depend on the annotations', () async {
    final result = await checkRelease(repository(constraint: null), '4.0.0');

    expect(result.exitCode, 1);
    expect(result.stdout, contains('no version constraint'));
  });

  test('without a tag, checks against the version of the core', () async {
    expect((await checkRelease(repository())).exitCode, 0);
    expect((await checkRelease(repository(generator: '4.1.0'))).exitCode, 1);
  });

  for (final (version, prerelease) in [
    ('4.0.0', false),
    ('4.0.0-dev.1', true),
    ('4.0.0+build-1', false),
  ]) {
    test('tells whether $version is a prerelease', () async {
      final root = repository(
        core: version,
        annotations: version,
        generator: version,
        constraint: '^$version',
      );
      final output = File('${root.path}/output');

      final result = await checkRelease(root, version, {
        'GITHUB_OUTPUT': output.path,
      });

      expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
      expect(output.readAsStringSync(), 'prerelease=$prerelease\n');
    });
  }
}
