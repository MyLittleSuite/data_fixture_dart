import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

Future<Build> _build(String model) => Build.of({
  'lib/kind.dart': 'enum Kind { one, two, three, four }',
  'lib/model.dart': "$_annotations\nimport 'kind.dart';\n$model",
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
});

void main() {
  test('lists and sets get 3 elements and maps are empty', () async {
    final build = await _build('''
class Part {
  final int id;

  Part(this.id);
}

class Model {
  final List<String> words;
  final Set<int> numbers;
  final Iterable<bool> flags;
  final List<Part> parts;
  final Set<Part> spares;
  final List<List<double>> grid;
  final Map<String, int> map;

  Model({
    required this.words,
    required this.numbers,
    required this.flags,
    required this.parts,
    required this.spares,
    required this.grid,
    required this.map,
  });
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print([
    model.words.length,
    model.numbers.length,
    model.flags.length,
    model.parts.map((part) => part.id).join(),
    model.spares.length,
    model.grid.map((row) => row.length).join(),
    model.map.length,
  ]);
''');

    expect(output, '[3, 3, 3, 012, 3, 333, 0]');
  });

  test('@Fake.count sets the length, with any choice of elements', () async {
    final build = await _build('''
class Model {
  @Fake.count(5)
  final List<String> words;

  @Fake.count(2)
  @Fake.city()
  final List<String> cities;

  @Fake.oneOf(['x'])
  final List<String> letters;

  @Fake.count(0)
  final List<Uri> links;

  @Fake.count(20)
  @Fake.integer(min: 0, max: 19)
  final Set<int> numbers;

  Model(this.words, this.cities, this.letters, this.links, this.numbers);
}
''');

    expect(build.generated, contains('faker.location.city()'));
    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print([model.words.length, model.cities.length, model.letters, model.links, model.numbers.length]);
''');

    expect(output, '[5, 2, [x, x, x], [], 20]');
  });

  test('enums get a random constant, the same for the same Seed', () async {
    final build = await _build('''
class Model {
  final Kind kind;
  final List<Kind> kinds;

  Model(this.kind, this.kinds);
}
''');

    final output = await build.run('''
  String graph() => ModelFixture.factory()
      .using(Faker(seed: 7))
      .makeMany(20)
      .map((model) => '\${model.kind.name}\${model.kinds.length}')
      .join();

  print(graph() == graph());
  print(ModelFixture.factory().makeMany(100).map((model) => model.kind).toSet().length);
''');

    expect(output, 'true\n4');
  });

  group('a Set of a type with few values', () {
    test('has each value once, at most 3 by default', () async {
      final build = await _build('''
class Model {
  final Set<bool> flags;
  final Set<Kind> kinds;

  @Fake.oneOf([1, 2, 2])
  final Set<double> numbers;

  @Fake.count(4)
  final Set<Kind> all;

  Model(this.flags, this.kinds, this.numbers, this.all);
}
''');

      final output = await build.run('''
  final model = ModelFixture.factory().make();
  print([model.flags.length, model.kinds.length, model.numbers.length, model.all.length]);
''');

      expect(output, '[2, 3, 2, 4]');
    });

    test('cannot be asked for more than it has', () async {
      final build = await _build('''
class Model {
  @Fake.count(3)
  final Set<bool> flags;

  Model(this.flags);
}
''');

      expect(build.errors, contains('"flags"'));
      expect(build.errors, contains('only 2'));
    });

    test('compares the constants by value, not as they are written', () async {
      const model = '''
class Model {
  @Fake.oneOf([Duration(days: 1), Duration(hours: 24), Duration(days: 2)])
  final Set<Duration> waits;

  @Fake.oneOf([1, 1.0, 2])
  final Set<num> numbers;

  Model(this.waits, this.numbers);
}
''';
      final build = await _build(model);
      final output = await build.run(r'''
  final model = ModelFixture.factory().make();
  print('${model.waits.length} ${model.numbers.length}');
''');

      expect(output, '2 2');
      for (final field in ['waits', 'numbers']) {
        final tooMany = await _build(
          model.replaceFirst(
            RegExp('(?=@Fake.oneOf[^\\n]*\\n  final Set<\\w+> $field)'),
            '@Fake.count(3)\n  ',
          ),
        );

        expect(
          tooMany.errors,
          allOf(contains('"$field"'), contains('only 2')),
        );
      }
    });

    test('throws when the values run out while building', () async {
      final build = await _build('''
class Model {
  @Fake.integer(min: 1, max: 2)
  final Set<int> numbers;

  Model(this.numbers);
}
''');

      final output = await build.run('''
  try {
    ModelFixture.factory().make();
  } on StateError catch (error) {
    print(error.message);
  }
''');

      expect(output, contains('3 different elements'));
    });
  });

  test('nullable fields are filled', () async {
    final build = await _build('''
class Part {}

class Model {
  final int? id;
  final String? nickname;
  final Kind? kind;
  final Part? part;
  final List<String?>? words;
  final Map<String, int>? map;

  Model({this.id, this.nickname, this.kind, this.part, this.words, this.map});
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print([model.id, model.nickname != null, model.kind != null, model.part != null, model.words?.nonNulls.length, model.map]);
''', imports: []);

    expect(output, '[0, true, true, true, 3, {}]');
  });

  test('@Fake.nullable gives null sometimes, reproducibly', () async {
    final build = await _build('''
class Model {
  @Fake.nullable(probability: 0.3)
  final String? nickname;

  @Fake.nullable(probability: 1)
  @Fake.city()
  final String? never;

  @Fake.nullable(probability: 0)
  final List<int>? always;

  Model({this.nickname, this.never, this.always});
}
''');

    final output = await build.run('''
  String graph() => ModelFixture.factory()
      .using(Faker(seed: 3))
      .makeMany(1000)
      .map((model) => model.nickname ?? '-')
      .join(',');

  print(graph() == graph());
  final nulls = graph().split(',').where((name) => name == '-').length;
  print(nulls > 230 && nulls < 370);
  final model = ModelFixture.factory().make();
  print([model.never, model.always?.length]);
''');

    expect(output, 'true\ntrue\n[null, 3]');
  });

  group('is an error for', () {
    const cases = {
      '@Fake.count on a field that is not a list or a set':
          '@Fake.count(2) final String broken;',
      '@Fake.count on a map': '@Fake.count(2) final Map<int, int> broken;',
      'a negative count': '@Fake.count(-1) final List<int> broken;',
      'two counts': '@Fake.count(1) @Fake.count(2) final List<int> broken;',
      '@Fake.nullable on a field that is not nullable':
          '@Fake.nullable(probability: 0.5) final String broken;',
      'a probability above 1':
          '@Fake.nullable(probability: 2) final String? broken;',
      'a value that does not fit the elements':
          '@Fake.city() final List<int> broken;',
    };

    for (final MapEntry(key: name, value: field) in cases.entries) {
      test(name, () async {
        final build = await _build('''
class Model {
  $field

  Model(this.broken);
}
''');

        expect(build.errors, contains('"broken"'));
        expect(build.errors, contains('Model'));
      });
    }
  });
}
