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

  test('functions with the same name are imported with a prefix', () async {
    String dump(String model) =>
        "import 'model.dart';\n"
        "Map<String, dynamic> dump($model model) => {'of': '$model'};\n"
        'class Dumps {\n'
        "  static Map<String, dynamic> all($model model) => {'all': '$model'};\n"
        '}';
    final build = await Build.of({
      'lib/model.dart':
          'class Cat {}\nclass Dog {}\nclass Fox {}\nclass Owl {}',
      'lib/a.dart': dump('Cat'),
      'lib/b.dart': dump('Dog'),
      'lib/c.dart': dump('Fox'),
      'lib/d.dart': dump('Owl'),
      'test/fixtures.dart':
          '''
$_annotations
import 'package:a/model.dart';
import 'package:a/a.dart' as a;
import 'package:a/b.dart' as b;
import 'package:a/c.dart' as c;
import 'package:a/d.dart' as d;

@FixtureFor(Cat, toJson: a.dump)
@FixtureFor(Dog, toJson: b.dump)
@FixtureFor(Fox, toJson: c.Dumps.all)
@FixtureFor(Owl, toJson: d.Dumps.all)
void fixtures() {}
''',
    });

    final output = await build.run('''
  print(CatFixture.factory().makeJson());
  print(DogFixture.factory().makeJson());
  print(FoxFixture.factory().makeJson());
  print(OwlFixture.factory().makeJson());
''');

    expect(output, '{of: Cat}\n{of: Dog}\n{all: Fox}\n{all: Owl}');
  });
}
