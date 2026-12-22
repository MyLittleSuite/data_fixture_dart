import 'package:test/test.dart';

import 'support/build.dart';

void main() {
  test(
    'a primary constructor takes the annotations of its parameters',
    () async {
      final build = await Build.of({
        'lib/model.dart': '''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

class Dog(
  final int id, {
  @Fake.integer(min: 7, max: 7) required final int age,
  @Fake.oneOf(['Rex']) required String name,
}) {
  final String name = name;
}
''',
        'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Dog)']),
      }, languageVersion: '3.13');

      final output = await build.run('''
  final dog = DogFixture.factory().having(id: 3).make();
  print('\${dog.id} \${dog.age} \${dog.name}');
''');

      expect(output, '3 7 Rex');
    },
  );
}
