import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Asks the repository at [hostedUrl] for the versions of [package] until
/// [version] is one of them, or [timeout] has passed.
///
/// Returns whether the version is listed, and what the last request found.
Future<({bool listed, String last})> waitForVersion(
  String package,
  String version, {
  required Uri hostedUrl,
  required Duration timeout,
  required Duration interval,
}) async {
  final url = hostedUrl.resolve('/api/packages/$package');
  final elapsed = Stopwatch()..start();
  final client = HttpClient();
  var last = 'no answer';

  try {
    while (elapsed.elapsed < timeout) {
      try {
        final (status, body) = await _get(
          client,
          url,
        ).timeout(timeout - elapsed.elapsed);
        if (status == HttpStatus.ok) {
          final listing = jsonDecode(body) as Map<String, dynamic>;
          final versions = [
            for (final entry in listing['versions'] as List)
              (entry as Map)['version'],
          ];
          if (versions.contains(version)) return (listed: true, last: 'listed');
          last = 'the latest listed version is ${versions.lastOrNull}';
        } else {
          last = 'HTTP $status';
        }
      } on Exception catch (error) {
        // A network failure is no reason to give up before the time limit.
        last = '$error';
      }
      stdout.writeln('Waiting for $package $version: $last.');
      await Future<void>.delayed(interval);
    }
    return (listed: false, last: last);
  } finally {
    client.close(force: true);
  }
}

Future<(int, String)> _get(HttpClient client, Uri url) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.pub.v2+json');
  final response = await request.close();
  return (response.statusCode, await response.transform(utf8.decoder).join());
}
