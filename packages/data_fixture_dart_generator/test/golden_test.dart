import 'dart:io';

import 'package:test/test.dart';

import 'support/build.dart';

/// Set `UPDATE_GOLDENS=true` to write the goldens again.
void main() {
  test('the generated file is the golden one, and compiles', () async {
    final build = await Build.of({
      'lib/owner.dart': '''
import 'dog.dart';

class Owner {
  final int id;
  final String name;
  final Dog favourite;
  final List<Dog> dogs;
  final DateTime? since;

  Owner(this.id, {
    required this.name,
    required this.favourite,
    required this.dogs,
    this.since,
  });
}
''',
      'lib/dog.dart': '''
class Dog {
  final String name;

  Dog({required this.name});

  Map<String, dynamic> toJson() => {'name': name};
}
''',
      'test/fixtures.dart': fixtures(['owner.dart'], ['@FixtureFor(Owner)']),
    });
    final golden = File('test/goldens/owner.fixture.golden');

    if (Platform.environment['UPDATE_GOLDENS'] == 'true') {
      golden.writeAsStringSync(build.generated);
    }

    expect(build.generated, golden.readAsStringSync());
    await build.run('  OwnerFixture.factory().make();');
  });
}
