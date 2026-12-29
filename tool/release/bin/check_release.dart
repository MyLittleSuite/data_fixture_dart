/// Checks that the repository can be released.
///
///     dart run bin/check_release.dart [--root=<repository>] [<tag>]
///
/// Without a tag, the version of the core takes its place, so that the check
/// also runs before a tag exists.
library;

import 'dart:io';

import 'package:release_tools/check_release.dart';

void main(List<String> arguments) {
  var root = '../..';
  String? tag;
  for (final argument in arguments) {
    if (argument.startsWith('--root=')) {
      root = argument.substring('--root='.length);
    } else {
      tag = argument;
    }
  }

  final release = checkRelease(Directory(root), tag: tag);
  if (release.errors.isNotEmpty) {
    for (final error in release.errors) {
      stdout.writeln('::error::$error');
    }
    exitCode = 1;
    return;
  }

  stdout.writeln('Ready to release ${release.version}.');
  final output = Platform.environment['GITHUB_OUTPUT'];
  if (output != null) {
    File(output).writeAsStringSync(
      'prerelease=${release.isPrerelease}\n',
      mode: FileMode.append,
    );
  }
}
