import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

/// A pub.dev that answers the version listing with [listings], one per request,
/// and then repeats the last one. `null` stands for an unknown package.
Future<String> pubDev(List<List<String>?> listings) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));

  var requests = 0;
  server.listen((request) {
    final versions =
        listings[requests < listings.length ? requests++ : listings.length - 1];
    if (request.uri.path != '/api/packages/annotations' || versions == null) {
      request.response.statusCode = HttpStatus.notFound;
    } else {
      request.response.write(
        jsonEncode({
          'versions': [
            for (final version in versions) {'version': version},
          ],
        }),
      );
    }
    request.response.close();
  });

  return 'http://127.0.0.1:${server.port}';
}

Future<ProcessResult> waitForVersion(String url, {int timeout = 30}) =>
    Process.run(
      Platform.resolvedExecutable,
      [
        'run',
        'bin/wait_for_version.dart',
        '--timeout=$timeout',
        '--interval=1',
        'annotations',
        '4.0.0',
      ],
      environment: {'PUB_HOSTED_URL': url},
    );

void main() {
  test('passes once pub.dev lists the version', () async {
    final url = await pubDev([
      null,
      ['3.0.0'],
      ['3.0.0', '4.0.0'],
    ]);

    final result = await waitForVersion(url);

    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
    expect(result.stdout, contains('lists annotations 4.0.0'));
  });

  test('fails when pub.dev never lists the version', () async {
    final url = await pubDev([
      ['4.0.0-dev.1'],
    ]);

    final result = await waitForVersion(url, timeout: 2);

    expect(result.exitCode, 1);
    expect(
      result.stdout,
      contains('::error::pub.dev did not list annotations 4.0.0 within 2 s'),
    );
  });

  test('keeps waiting while pub.dev is unreachable, then fails', () async {
    final result = await waitForVersion('http://127.0.0.1:1', timeout: 2);

    expect(result.exitCode, 1);
    expect(result.stdout, contains('did not list'));
  });

  test('gives up on a request that never gets an answer', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((_) {});

    final result = await waitForVersion(
      'http://127.0.0.1:${server.port}',
      timeout: 2,
    );

    expect(result.exitCode, 1);
    expect(result.stdout, contains('did not list'));
  });
}
