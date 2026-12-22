import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

void main() {
  test('types with the same name are imported with a prefix', () async {
    final build = await Build.of({
      'lib/a.dart': 'enum Color { red }',
      'lib/b.dart': 'enum Color { blue }\nclass Model {}',
      'lib/model.dart':
          '''
$_annotations
import 'a.dart' as a;
import 'b.dart' as b;

class Model {
  @Fake.oneOf([a.Color.red])
  final a.Color first;

  @Fake.oneOf([b.Color.blue])
  final b.Color second;

  Model(this.first, this.second);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.first.name} \${model.second.name}');
''');

    expect(output, 'red blue');
  });
}
