import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

Future<Build> _build(String model, {String listed = 'Expr'}) => Build.of({
  'lib/model.dart': '$_annotations\n$model',
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor($listed)']),
});

/// Writes an expression, so that graphs can be compared.
const _expr = '''
sealed class Expr {}

class Add extends Expr {
  final Expr left;
  final Expr right;

  Add(this.left, this.right);

  @override
  String toString() => 'Add(\$left, \$right)';
}

class Literal extends Expr {
  final int value;

  Literal(this.value);

  @override
  String toString() => '\$value';
}
''';

void main() {
  test('a recursive sealed Model ends with a subtype that can', () async {
    final build = await _build(_expr);

    final output = await build.run('''
  String graph() => ExprFixture.factory()
      .using(Faker(seed: 8))
      .makeMany(30)
      .join(';');
  final all = ExprFixture.factory().makeMany(30);
  print(graph() == graph());
  print(all.map((expr) => expr.runtimeType.toString()).toSet().length);
  // The operands of an Add are never another Add.
  print(all.join().contains('Add(Add'));
  // Called directly, a subtype gives a complete Fixture.
  print(AddFixture.factory().make().runtimeType);
''');

    expect(output, 'true\n2\nfalse\nAdd');
  });

  test('a sealed element in a List, through two sealed types', () async {
    final build = await _build('''
sealed class Expr {}

class Block extends Expr {
  final List<Statement> statements;

  Block(this.statements);
}

class Negation extends Expr {
  final Statement operand;

  Negation(this.operand);
}

class Zero extends Expr {}

sealed class Statement {}

class Return extends Statement {
  final Expr value;

  Return(this.value);
}

sealed class Loop extends Statement {}

class While extends Loop {
  final Expr condition;
  final Statement? body;

  While(this.condition, this.body);
}
''');

    final output = await build.run('''
  ExprFixture.factory().makeMany(200);
  StatementFixture.factory().makeMany(200);
  LoopFixture.factory().makeMany(50);
  BlockFixture.factory().makeMany(50);
  print('ended');
''');

    expect(output, 'ended');
  });

  test('a recursive Freezed union, with JSON', () async {
    final build = await _build(r'''
mixin _$Expr {
  Map<String, dynamic> toJson();
}

sealed class Expr with _$Expr {
  const Expr._();

  const factory Expr.add(Expr left, Expr right) = _Add;

  const factory Expr.literal(int value) = Literal;
}

class _Add extends Expr {
  final Expr left;
  final Expr right;

  const _Add(this.left, this.right) : super._();

  @override
  Map<String, dynamic> toJson() =>
      {'add': [left.toJson(), right.toJson()]};
}

class Literal extends Expr {
  final int value;

  const Literal(this.value) : super._();

  @override
  Map<String, dynamic> toJson() => {'value': value};
}
''');

    final output = await build.run('''
  final sum = ExprFixture.add().makeJson();
  print((sum['add'] as List).every((e) => (e as Map).containsKey('value')));
  print(ExprFixture.factory().makeManyJson(30).map((e) => e.keys.single).toSet().length);
''');

    expect(output, 'true\n2');
  });

  test('it is an error only when no subtype can end', () async {
    final build = await _build('''
sealed class Expr {}

class Add extends Expr {
  final Expr left;

  Add(this.left);
}

class Negation extends Expr {
  final Expr operand;

  Negation(this.operand);
}
''');

    expect(build.errors, contains('Expr -> Add -> Expr'));
    expect(build.errors, contains('add a subtype that ends'));
  });

  test('a subtype that can never be created is an error', () async {
    final build = await _build('''
sealed class Expr {}

class Chain extends Expr {
  final Link link;

  Chain(this.link);
}

class Link {
  final Link next;

  Link(this.next);
}

class Zero extends Expr {}
''');

    expect(build.errors, contains('Link -> Link'));

    final other = await _build('''
sealed class Expr {}

class Endless extends Expr {
  Endless(Endless next);
}

class Zero extends Expr {}
''');
    expect(other.errors, contains('Endless -> Endless'));
  });

  test('enum and nullable fields on sealed and final Models', () async {
    final build = await _build('''
enum Kind { one, two }

sealed class Expr {}

final class Leaf extends Expr {
  final Kind kind;
  final Kind? other;
  final Expr? next;
  final Set<Kind> kinds;

  Leaf(this.kind, this.other, this.next, this.kinds);
}
''');

    final output = await build.run(
      '''
  final leaf = LeafFixture.factory().make();
  print([leaf.other != null, (leaf.next as Leaf?)?.next, leaf.kinds.length]);
  LeafFixture.factory().having(other: null, next: leaf).make();
  print(leaf.next.runtimeType);
  ExprFixture.factory().make();
''',
      imports: ['model.dart'],
    );

    expect(output, '[true, null, 2]\nLeaf');
  });
}
