import 'package:test/test.dart';

import 'support/build.dart';

const _shape = '''
sealed class Shape {}

final class Circle extends Shape {
  final int id;
  final double radius;

  Circle(this.id, this.radius);

  Map<String, dynamic> toJson() => {'circle': id};
}

sealed class Polygon extends Shape {}

sealed class _Regular extends Polygon {}

class Square extends _Regular {
  final int id;

  Square(this.id);

  Map<String, dynamic> toJson() => {'square': id};
}

base class Triangle extends Polygon {
  final int id;

  Triangle(this.id);

  Map<String, dynamic> toJson() => {'triangle': id};
}

final class _Hidden extends Shape {}
''';

Future<Build> _build(String model, {String listed = 'Shape'}) => Build.of({
  'lib/model.dart': model,
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor($listed)']),
});

void main() {
  test(
    'a sealed Model has a Factory per subtype, and one that picks one',
    () async {
      final build = await _build(_shape);

      final output = await build.run(
        '''
  String graph() => ShapeFixture.factory()
      .using(Faker(seed: 3))
      .makeMany(20)
      .map((shape) => shape.runtimeType)
      .join(',');
  final shapes = ShapeFixture.factory().using(Faker(seed: 3)).makeMany(20);
  print(graph() == graph());
  print(shapes.map((shape) => shape.runtimeType.toString()).toSet().toList()..sort());
  print(shapes.indexed.every((entry) => switch (entry.\$2) {
    Circle(:final id) || Square(:final id) || Triangle(:final id) => id == entry.\$1,
    _ => false,
  }));
  print(CircleFixture.factory().makeMany(2).map((circle) => circle.id).toList());
  PolygonFixture.factory().make();
  SquareFixture.factory().having(id: 4).make();
''',
        imports: ['model.dart'],
      );

      expect(output, 'true\n[Circle, Square, Triangle]\ntrue\n[0, 1]');
      expect(build.warnings, contains('_Hidden is private'));
      expect(build.generated, isNot(contains('ShapeHaving')));
    },
  );

  test('a sealed Factory has JSON when every subtype has', () async {
    final build = await _build(
      _shape.replaceAll('final class _Hidden extends Shape {}', ''),
    );

    final output = await build.run('''
  final (shape, json) = ShapeFixture.factory().makeWithJson();
  print(json.keys.single == shape.runtimeType.toString().toLowerCase());
  print(PolygonFixture.factory().makeJson().length);
''');

    expect(output, 'true\n1');
  });

  test('a subtype without JSON leaves the sealed Factory without', () async {
    final build = await _build(
      _shape.replaceAll(
        "Map<String, dynamic> toJson() => {'triangle': id};",
        '',
      ),
    );

    final errors = await build.compileErrors(
      '  ShapeFixture.factory().makeJson();',
    );

    expect(errors, contains('makeJson'));
  });

  test('a field of a sealed type is filled with a subtype', () async {
    final build = await Build.of({
      'lib/shape.dart': _shape,
      'lib/model.dart': '''
import 'shape.dart';

class Board {
  final Shape shape;

  Board(this.shape);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Board)']),
    });

    final output = await build.run('''
  final board = BoardFixture.factory().make();
  print(board.shape.runtimeType != Null);
  BoardFixture.factory().having(shape: CircleFixture.factory().make()).make();
''');

    expect(output, 'true');
  });

  test('a sealed Model with no concrete subtype is an error', () async {
    final build = await _build('''
sealed class Shape {}

sealed class Polygon extends Shape {}
''');

    expect(
      build.errors,
      contains('Shape is sealed and has no concrete subtype'),
    );
  });

  test('enum subtypes and variants without toJson give no JSON', () async {
    final build = await _build('''
sealed class Shape {
  const factory Shape.dot() = _Dot;
}

class _Dot implements Shape {
  const _Dot();
}

enum Flat implements Shape { line }
''');

    final output = await build.run('''
  final shapes = ShapeFixture.factory().makeMany(20);
  print(shapes.map((shape) => shape.runtimeType).toSet().length);
  ShapeFixture.dot().make();
''');

    expect(output, '2');
    expect(build.generated, isNot(contains('JsonFixtureFactory<Shape>')));
  });

  test('hasJson: true needs JSON for every subtype', () async {
    final build = await _build(
      'sealed class Shape {}\nclass Dot extends Shape {}',
      listed: 'Shape, hasJson: true',
    );

    expect(build.errors, contains('needs JSON for every subtype of Shape'));
  });

  test('a sealed Model takes no constructor', () async {
    final build = await _build(
      'sealed class Shape {}\nclass Dot extends Shape {}',
      listed: "Shape, constructor: 'dot'",
    );

    expect(build.errors, contains('takes no constructor'));
  });

  test('a toJson function serves the whole sealed type', () async {
    final build = await Build.of({
      'lib/model.dart': '''
sealed class Shape {
  const factory Shape.dot() = _Dot;
}

class _Dot implements Shape {
  const _Dot();
}

class Circle implements Shape {}

class Ring implements Shape {
  Map<String, dynamic> toJson() => {'ring': 1};
}

enum Flat implements Shape { line }
''',
      'test/fixtures.dart': fixtures(
        ['model.dart'],
        [
          "Map<String, dynamic> shapeToJson(Shape shape) => {'shape': 1};",
          '@FixtureFor(Shape, hasJson: true, toJson: shapeToJson)',
        ],
      ),
    });

    final output = await build.run('''
  print(ShapeFixture.factory().makeManyJson(20).map((json) => '\$json').toSet());
  print(ShapeFixture.dot().makeJson());
  print(RingFixture.factory().makeJson());
  print(CircleFixture.factory() is JsonFixtureFactory);
''');

    expect(output, '{{shape: 1}}\n{shape: 1}\n{ring: 1}\nfalse');
  });

  test('a subtype listed with toJson gives its JSON to the sealed one', () async {
    final build = await Build.of({
      'lib/model.dart': '''
sealed class Shape {}

class Circle extends Shape {}
''',
      'test/fixtures.dart': fixtures(
        ['model.dart'],
        [
          "Map<String, dynamic> circleToJson(Circle circle) => {'circle': 1};",
          '@FixtureFor(Shape)',
          '@FixtureFor(Circle, toJson: circleToJson)',
        ],
      ),
    });

    final output = await build.run(
      '  print(ShapeFixture.factory().makeJson());',
    );

    expect(output, '{circle: 1}');
  });

  test('a sealed toJson that cannot be used is warned about', () async {
    final build = await _build('''
sealed class Shape {
  String toJson() => '';
}

class Circle extends Shape {}
''');

    expect(
      build.warnings,
      contains(
        'The Factory of Shape does not use the `toJson` of Shape, because it '
        'returns String',
      ),
    );
    expect(build.warnings, contains('Circle gets no JSON'));
  });

  test('final Models work', () async {
    final build = await _build('''
final class Dog {
  final String name;

  Dog(this.name);
}
''', listed: 'Dog');

    await build.run("  DogFixture.factory().having(name: 'Rex').make();");
  });
}
