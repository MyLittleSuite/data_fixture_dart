import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

/// What Freezed writes for a union, by hand.
const _shape =
    '''
$_annotations

mixin _\$Shape {
  Map<String, dynamic> toJson();
}

sealed class Shape with _\$Shape {
  const Shape._();

  const factory Shape.circle(@Fake.integer(min: 7, max: 7) int radius) = Circle;

  const factory Shape.square({@Fake.integer(min: 5, max: 5) int side}) = _Square;

  factory Shape.fromJson(Map<String, dynamic> json) => throw '';
}

class Circle extends Shape {
  final int radius;

  const Circle(this.radius) : super._();

  @override
  Map<String, dynamic> toJson() => {'radius': radius};
}

class _Square extends Shape {
  final int side;

  const _Square({this.side = 1}) : super._();

  @override
  Map<String, dynamic> toJson() => {'side': side};
}
''';

/// A Freezed class declared `sealed` that is not a union.
const _user = '''
sealed class User {
  const factory User({required int id, required String name}) = _User;

  int get id;
  String get name;
}

class _User implements User {
  const _User({required this.id, required this.name});

  @override
  final int id;

  @override
  final String name;
}
''';

Future<Build> _build(String model, String listed) => Build.of({
  'lib/model.dart': model.replaceFirst(r'$_annotations', _annotations),
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor($listed)']),
});

void main() {
  test('a union is built through its redirecting constructors', () async {
    final build = await _build(_shape, 'Shape');

    final output = await build.run(
      '''
  final circle = CircleFixture.factory().make();
  print('\${circle.radius} \${ShapeFixture.square().makeJson()}');
  print(CircleFixture.factory().having(radius: 1).makeJson());
  final shapes = ShapeFixture.factory().makeManyJson(20);
  print(shapes.map((json) => json.keys.single).toSet().length);
''',
      imports: ['model.dart'],
    );

    expect(output, '7 {side: 5}\n{radius: 1}\n2');
    expect(build.warnings, contains('ShapeFixture.square() gets no `having`'));
  });

  test('a sealed Model that is not a union is built as any other', () async {
    final build = await _build(_user, 'User');

    final output = await build.run('''
  final users = UserFixture.factory().having(name: 'Ada').makeMany(2);
  print(users.map((user) => '\${user.id} \${user.name}').join(', '));
''');

    expect(output, '0 Ada, 1 Ada');
    expect(build.warnings, isEmpty);
  });
}
