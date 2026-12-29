import 'package:test/test.dart';

import 'support/build.dart';

const _dog = '''
class Dog {
  final int id;
  final String name;
  final int age;

  Dog({required this.id, required this.name, required this.age});
}
''';

void main() {
  test('a listed Model gets a Factory, and its id is the Index', () async {
    final build = await Build.of({
      'lib/dog.dart': _dog,
      'test/fixtures.dart': fixtures(['dog.dart'], ['@FixtureFor(Dog)']),
    });

    final output = await build.run(
      '''
  final dogs = DogFixture.factory().makeMany(3);
  print(dogs.map((dog) => dog.id).join(','));
''',
      imports: ['dog.dart'],
    );

    expect(output, '0,1,2');
  });
}
