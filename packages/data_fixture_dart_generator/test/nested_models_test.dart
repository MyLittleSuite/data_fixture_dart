import 'package:test/test.dart';

import 'support/build.dart';

const _plug = '''
class Plug {
  final int id;
  final String email;

  Plug({required this.id, required this.email});
}
''';

const _engine = '''
import 'plug.dart';

class Engine {
  final int id;
  final Plug plug;

  Engine(this.id, this.plug);
}
''';

const _car = '''
import 'engine.dart';
import 'wheel.dart';
import 'seat.dart';

class Car {
  final Engine engine;
  final List<Wheel> wheels;
  final Seat? seat;

  Car({required this.engine, required this.wheels, this.seat});
}
''';

const _wheel = '''
class Wheel {
  final String brand;

  Wheel(this.brand);
}
''';

const _seat = '''
class Seat {
  final int rows;

  Seat({required this.rows});
}
''';

Map<String, String> _sources(List<String> annotations) => {
  'lib/plug.dart': _plug,
  'lib/engine.dart': _engine,
  'lib/wheel.dart': _wheel,
  'lib/seat.dart': _seat,
  'lib/car.dart': _car,
  'test/fixtures.dart': fixtures(['car.dart', 'plug.dart'], annotations),
};

int _count(String source, String part) => part.allMatches(source).length;

void main() {
  test('Factories of nested Models are discovered and generated', () async {
    final build = await Build.of(_sources(['@FixtureFor(Car)']));

    for (final model in ['Car', 'Engine', 'Plug', 'Wheel', 'Seat']) {
      expect(
        _count(build.generated, 'extension ${model}Fixture on $model {'),
        1,
      );
    }
    await build.run('  CarFixture.factory().make();');
  });

  test('one Seed reproduces the whole graph', () async {
    final build = await Build.of(_sources(['@FixtureFor(Car)']));

    final output = await build.run('''
  String graph() {
    final car = CarFixture.factory().using(Faker(seed: 42)).make();
    return '\${car.engine.id} \${car.engine.plug.email}';
  }

  print(graph() == graph());
''');

    expect(output, 'true');
  });

  test('a listed Model wins over discovery, in any order', () async {
    final build = await Build.of(
      _sources(['@FixtureFor(Car)', '@FixtureFor(Plug, hasJson: false)']),
    );

    expect(_count(build.generated, 'extension PlugFixture on Plug {'), 1);
    await build.run('  CarFixture.factory().make();');
  });

  test('two Models with the same name are an error', () async {
    final build = await Build.of({
      'lib/a.dart': 'class Part {}',
      'lib/b.dart': 'class Part {}',
      'lib/model.dart': '''
import 'a.dart' as a;
import 'b.dart' as b;

class Model {
  final a.Part first;
  final b.Part second;

  Model(this.first, this.second);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    expect(build.errors, contains('Two Models are named Part'));
  });
}
