/// Waits until pub.dev lists a version of a package.
///
///     dart run bin/wait_for_version.dart [--timeout=<s>] [--interval=<s>] <package> <version>
///
/// `PUB_HOSTED_URL` replaces pub.dev.
library;

import 'dart:io';

import 'package:release_tools/wait_for_version.dart';

Future<void> main(List<String> arguments) async {
  var timeout = 900;
  var interval = 15;
  final positional = <String>[];
  for (final argument in arguments) {
    if (argument.startsWith('--timeout=')) {
      timeout = int.parse(argument.substring('--timeout='.length));
    } else if (argument.startsWith('--interval=')) {
      interval = int.parse(argument.substring('--interval='.length));
    } else {
      positional.add(argument);
    }
  }
  if (positional.length != 2) {
    stderr.writeln('Usage: wait_for_version <package> <version>');
    exit(64);
  }
  final [package, version] = positional;
  final hostedUrl = Uri.parse(
    Platform.environment['PUB_HOSTED_URL'] ?? 'https://pub.dev',
  );

  final result = await waitForVersion(
    package,
    version,
    hostedUrl: hostedUrl,
    timeout: Duration(seconds: timeout),
    interval: Duration(seconds: interval),
  );

  if (result.listed) {
    stdout.writeln('$hostedUrl lists $package $version.');
  } else {
    stdout.writeln(
      '::error::pub.dev did not list $package $version within $timeout s '
      '(${result.last}). Check that it was published, then re-run the failed '
      'jobs.',
    );
    exitCode = 1;
  }
}
