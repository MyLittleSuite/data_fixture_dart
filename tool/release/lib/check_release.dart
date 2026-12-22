import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

const _core = 'data_fixture_dart';
const _annotations = 'data_fixture_dart_annotations';
const _generator = 'data_fixture_dart_generator';

/// Checks the packages of the repository in [root] against [tag].
({String version, bool isPrerelease, List<String> errors}) checkRelease(
  Directory root, {
  String? tag,
}) {
  final pubspecs = {
    for (final name in [_core, _annotations, _generator])
      name: loadYaml(
        File(
          '${root.path}/packages/$name/pubspec.yaml',
        ).readAsStringSync(),
      ) as YamlMap,
  };
  final version = tag ?? '${pubspecs[_core]!['version']}';

  final errors = [
    for (final MapEntry(key: name, value: pubspec) in pubspecs.entries)
      if ('${pubspec['version']}' != version)
        '$name is at ${pubspec['version']}, not at $version.',
  ];
  // The other checks need the three packages to agree with the tag.
  if (errors.isNotEmpty) {
    return (version: version, isPrerelease: false, errors: errors);
  }

  final released = Version.parse(version);
  final dependencies = pubspecs[_generator]!['dependencies'] as YamlMap?;
  final constraint = dependencies?[_annotations];
  if (constraint is! String) {
    errors.add('$_generator has no version constraint on $_annotations.');
  } else if (!VersionConstraint.parse(constraint).allows(released)) {
    errors.add(
      '$_generator does not accept $_annotations $version: '
      'its constraint is $constraint.',
    );
  }

  return (
    version: version,
    isPrerelease: released.isPreRelease,
    errors: errors,
  );
}
