import 'dart:io';

import 'package:test/test.dart';

/// Compiles [body] in a file of its own and returns what the compiler says.
Future<ProcessResult> _compile(String body) async {
  final directory = Directory.systemTemp.createTempSync('data_fixture_dart');
  addTearDown(() => directory.deleteSync(recursive: true));

  final package = Directory.current.uri;
  final source = File.fromUri(directory.uri.resolve('source.dart'))
    ..writeAsStringSync('''
import 'package:data_fixture_dart/data_fixture_dart.dart';

import '${package.resolve('test/models/dog.dart')}';

$body
''');

  return Process.run(Platform.resolvedExecutable, [
    '--packages=${package.resolve('.dart_tool/package_config.json').toFilePath()}',
    source.path,
  ]);
}

Future<void> _expectError(String body, String message) async {
  final result = await _compile(body);

  expect(result.exitCode, isNot(0), reason: '${result.stdout}');
  expect('${result.stderr}', contains(message));
}

void main() {
  // Without this, a mistake in the setup would pass for a compile error.
  test('the 4.0 forms compile', () async {
    final result = await _compile('''
class Plain extends FixtureFactory<int> {
  @override
  FixtureDefinition<int> definition() => define((_) => 0);
}

void main() {
  DogFixture.factory().old().redefineJson((json) => json).makeJson();
  Plain().make();
}
''');

    expect(result.exitCode, 0, reason: '${result.stderr}');
  });

  test('asking for JSON from a Factory without it does not compile', () async {
    await _expectError('''
class Plain extends FixtureFactory<int> {
  @override
  FixtureDefinition<int> definition() => define((_) => 0);
}

void main() {
  Plain().makeJson();
}
''', "'makeJson' isn't defined");
  });

  test('a 3.x use of redefineJson that returns a Model does not compile',
      () async {
    await _expectError('''
void main() {
  DogFixture.factory().redefineJson(
    (dog, [int index = 0]) => Dog(id: 0, name: 'Rex', age: 20),
  );
}
''', "'Dog' can't be");
  });
}
