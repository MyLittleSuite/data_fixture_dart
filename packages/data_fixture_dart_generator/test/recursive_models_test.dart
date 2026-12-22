import 'package:test/test.dart';

import 'support/build.dart';

Future<Build> _build(String models, [String listed = 'A']) => Build.of({
  'lib/model.dart': models,
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor($listed)']),
});

void main() {
  test('a Model already being built is not built again', () async {
    final build = await _build('''
class A {
  final A? parent;
  final List<A> list;
  final Set<A> set;
  final List<List<A>>? nested;

  A(this.parent, this.list, this.set, this.nested);
}
''');

    final output = await build.run('''
  for (final a in AFixture.factory().makeMany(2)) {
    print([a.parent, a.list, a.set, a.nested]);
  }
''');

    expect(output, '[null, [], {}, null]\n[null, [], {}, null]');
  });

  test('also through intermediate Models, from any of them', () async {
    final build = await _build('''
class A {
  final B b;

  A(this.b);
}

class B {
  final C c;
  final D d;

  B(this.c, this.d);
}

class C {
  final A? a;
  final List<B> bs;

  C(this.a, this.bs);
}

class D {
  final C c;

  D(this.c);
}
''');

    final output = await build.run('''
  String c(dynamic c, String inner) =>
      'C(\${c.a == null ? null : 'A'}, \${c.bs.length})';
  final a = AFixture.factory().make();
  print([c(a.b.c, ''), c(a.b.d.c, '')]);

  // Called directly, a Nested factory gives a complete Fixture.
  final direct = CFixture.factory().make();
  print([direct.a != null, direct.bs.length, direct.a?.b.c.a, direct.a?.b.c.bs.length]);
  print([BFixture.factory().make().c.a?.b.c.a, DFixture.factory().make().c.bs.length]);
''');

    expect(output, '[C(null, 0), C(null, 0)]\n[true, 3, null, 0]\n[null, 3]');
  });

  test('one Seed reproduces a recursive graph', () async {
    final build = await _build('''
class A {
  final String name;
  final List<B> bs;

  A(this.name, this.bs);
}

class B {
  final String name;
  final A? a;
  final B? b;

  B(this.name, this.a, this.b);
}
''');

    final output = await build.run('''
  String graph() => AFixture.factory()
      .using(Faker(seed: 5))
      .make()
      .bs
      .map((b) => '\${b.name} \${b.a} \${b.b}')
      .join();

  print(graph() == graph());
  print(AFixture.factory().make().bs.length);
''');

    expect(output, 'true\n3');
  });

  test('a build that throws does not affect the next one', () async {
    final build = await _build('''
class A {
  static bool fail = true;

  final B? b;

  A(this.b);
}

class B {
  final A? a;

  B(this.a) {
    if (A.fail) throw StateError('no');
  }
}
''');

    final output = await build.run(
      '''
  try {
    AFixture.factory().make();
  } on StateError {
    A.fail = false;
  }
  print([AFixture.factory().make().b != null, BFixture.factory().make().a != null]);
''',
      imports: ['model.dart'],
    );

    expect(output, '[true, true]');
  });

  test('a cycle with no nullable field or collection is an error', () async {
    final build = await _build('''
class A {
  final B b;

  A(this.b);
}

class B {
  final C? other;
  final C c;

  B(this.other, this.c);
}

class C {
  final A a;

  C(this.a);
}
''');

    expect(build.errors, contains('A -> B -> C -> A'));
  });
}
