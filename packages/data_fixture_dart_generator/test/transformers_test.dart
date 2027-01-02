import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

const _enums = '''
enum Deck { fibonacci, tShirt, @Fake.never() unknown }

enum Status { open, voting, closed }
''';

Future<Build> _build(String model) => Build.of({
  'lib/model.dart': '$_annotations\n$_enums\n$model',
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
});

Future<String> _errors(String field, [String functions = '']) async =>
    (await _build('''
$functions

class Model {
  $field;

  Model(this.value);
}
''')).errors;

void main() {
  test('nameOf gives the Dart name of an allowed constant', () async {
    final build = await _build('''
class Model {
  @Fake.nameOf(Deck)
  final String deck;

  @Fake.nameOf(Status)
  @Fake.except([Status.closed])
  final String status;

  @Fake.nameOf(Deck)
  final Set<String> decks;

  @Fake.count(4)
  @Fake.nameOf(Deck)
  final List<String> many;

  @Fake.nameOf(Deck)
  @Fake.nullable(probability: 0.5)
  final String? maybe;

  Model(this.deck, this.status, this.decks, this.many, this.maybe);
}
''');

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(100);
  print(models.map((m) => m.deck).toSet().toList()..sort());
  print(models.map((m) => m.status).toSet().toList()..sort());
  print(models.map((m) => m.decks.length).toSet());
  print(models.map((m) => m.many.length).toSet());
  print(models.map((m) => m.maybe == null).toSet().length);
''');

    expect(output, '[fibonacci, tShirt]\n[open, voting]\n{2}\n{4}\n2');
  });

  test('nameOf gives the Dart name of an enum with a name member', () async {
    final build = await _build('''
enum Named {
  one;

  String get name => 'other';
}

class Model {
  @Fake.nameOf(Named)
  final String value;

  Model(this.value);
}
''');

    expect(
      await build.run('  print(ModelFixture.factory().make().value);'),
      'one',
    );
  });

  test('nameOf errors', () async {
    expect(
      await _errors('@Fake.nameOf(int) final String value'),
      contains(
        'The annotation @Fake.nameOf of the field "value" of Model needs an '
        'enum, not int.',
      ),
    );
    expect(
      await _errors(
        '@Fake.nameOf(_Hidden) final String value',
        'enum _Hidden { one }',
      ),
      contains('cannot use _Hidden, which is private.'),
    );
    expect(
      await _errors('@Fake.nameOf(Deck) final int value'),
      contains('gives a String, which does not fit its type int.'),
    );
    expect(
      await _errors('@Fake.nameOf(Deck) @Fake.city() final String value'),
      contains('two Fake annotations of the same kind'),
    );
  });

  test('transform calls the function on the value of its parameter', () async {
    final build = await _build(r'''
class Coder {
  static String deck(Deck deck, [String prefix = 'd']) => '$prefix-${deck.name}';
}

String userCode(int id) => 'user-$id';

String initials(String name) => name.split(' ').map((part) => part[0]).join('.');

String first(String? letter) => letter ?? 'none';

class Model {
  @Fake.transform(userCode)
  final String id;

  @Fake.transform(Coder.deck)
  @Fake.except([Deck.tShirt])
  final String code;

  @Fake.fullName()
  @Fake.transform(initials)
  final String initial;

  @Fake.oneOf([null, 'a'])
  @Fake.transform(first)
  final String letter;

  @Fake.nameOf(Status)
  @Fake.transform(initials)
  final String status;

  Model({
    required this.id,
    required this.code,
    required this.initial,
    required this.letter,
    required this.status,
  });
}
''');

    final output = await build.run(r'''
  final models = ModelFixture.factory().makeMany(100);
  print(models.take(3).map((m) => m.id).join(' '));
  print(models.map((m) => m.code).toSet());
  print(RegExp(r'^\w\S*(\.\S+)+$').hasMatch(models.first.initial));
  print(models.map((m) => m.letter).toSet().toList()..sort());
  print(models.map((m) => m.status).toSet().toList()..sort());
''');

    expect(
      output,
      'user-0 user-1 user-2\n{d-fibonacci}\ntrue\n[a, none]\n[c, o, v]',
    );
  });

  test('transform applies to each element or to the whole value', () async {
    final build = await _build(r'''
String label(int number) => '#$number';

List<String> split(String text) => text.split('');

String join(List<Status> statuses) => statuses.map((s) => s.name).join(',');

num half(int number) => number;

class Model {
  @Fake.count(2)
  @Fake.integer(min: 7, max: 7)
  @Fake.transform(label)
  final List<String> each;

  @Fake.transform(label)
  final Set<String> set;

  @Fake.oneOf(['ab'])
  @Fake.transform(split)
  final List<String> whole;

  @Fake.oneOf([Status.open])
  @Fake.transform(join)
  final String joined;

  @Fake.transform(label)
  @Fake.nullable(probability: 1)
  final String? none;

  @Fake.transform(half)
  final List<num> numbers;

  Model(this.each, this.set, this.whole, this.joined, this.none, this.numbers);
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print(model.each);
  print(model.set.length);
  print(model.whole);
  print(model.joined);
  print(model.none);
  model.numbers.add(0.5);
''');

    expect(output, '[#7, #7]\n3\n[a, b]\nopen,open,open\nnull');
  });

  test('transform of a set counts the values of its source', () async {
    const functions = 'String label(Deck deck) => deck.name;';
    final build = await _build('''
$functions

class Model {
  @Fake.transform(label)
  final Set<String> value;

  Model(this.value);
}
''');

    expect(
      await build.run('  print(ModelFixture.factory().make().value.length);'),
      '2',
    );
    expect(
      await _errors(
        '@Fake.count(3) @Fake.transform(label) final Set<String> value',
        functions,
      ),
      contains('there are only 2 different values'),
    );
  });

  test('a Model source gets its Factory, and its recursion ends', () async {
    final build = await Build.of({
      'lib/other.dart': r'''
class Room {
  final int id;

  Room(this.id);
}

String roomCode(Room room) => 'room-${room.id}';

class Codes {
  static String of(Room room) => 'code-${room.id}';
}
''',
      'lib/model.dart':
          '''
$_annotations
import 'other.dart' as other;

String parentCode(Model? parent) => parent == null ? 'root' : 'child';

String childCodes(List<Model> children) => '\${children.length}';

class Model {
  @Fake.transform(other.roomCode)
  final String room;

  @Fake.transform(other.Codes.of)
  final List<String> rooms;

  @Fake.transform(parentCode)
  final String parent;

  @Fake.transform(childCodes)
  final String children;

  Model(this.room, this.rooms, this.parent, this.children);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.room} \${model.rooms} \${model.parent} \${model.children}');
''');

    expect(output, 'room-0 [code-0, code-1, code-2] root 0');
  });

  test('an annotation that chooses each Model needs no Factory', () async {
    final build = await _build(r'''
class Child {
  Child(this.id);

  final int id;
}

String label(Child? child) => '$child';

class Model {
  @Fake.oneOf([null])
  final Child? one;

  @Fake.oneOf([null])
  final List<Child?> list;

  @Fake.oneOf([null])
  final Set<Child?> set;

  @Fake.oneOf([null])
  @Fake.transform(label)
  final List<String> labels;

  @Fake.oneOf([null])
  @Fake.transform(label)
  final Set<String> labelSet;

  Model(this.one, this.list, this.set, this.labels, this.labelSet);
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.one} \${model.list} \${model.set}');
  print('\${model.labels} \${model.labelSet}');
''');

    expect(output, 'null [null, null, null] {null}\n[null, null, null] {null}');
  });

  test('nameOf gives the Dart name when the enum has a name', () async {
    final build = await _build('''
enum Method {
  first;

  String name() => 'method';
}

enum Setter {
  second;

  set name(String value) {}
}

class Model {
  @Fake.nameOf(Method)
  final String method;

  @Fake.nameOf(Setter)
  final Set<String> setter;

  Model(this.method, this.setter);
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.method} \${model.setter}');
''');

    expect(output, 'first {second}');
  });

  test('nameOf is not changed by an extension with a name getter', () async {
    final build = await _build('''
enum Labelled { open }

extension Labels on Labelled {
  String get name => 'label';
}

class Model {
  @Fake.nameOf(Labelled)
  final String value;

  @Fake.nameOf(Labelled)
  final Set<String> values;

  Model(this.value, this.values);
}
''');

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.value} \${model.values}');
''');

    expect(output, 'open {open}');
  });

  test('nameOf compiles beside a Model named EnumName', () async {
    final build = await Build.of({
      'lib/other.dart': '''
class EnumName {
  final int id;

  EnumName(this.id);
}
''',
      'lib/model.dart':
          '''
$_annotations
import 'other.dart';

enum Kind { first }

class Model {
  final EnumName other;

  @Fake.nameOf(Kind)
  final String value;

  @Fake.nameOf(Kind)
  final Set<String> values;

  Model(this.other, this.value, this.values);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  final model = ModelFixture.factory().make();
  print('\${model.other.id} \${model.value} \${model.values}');
''');

    expect(output, '0 first {first}');
  });

  test('transform of a set counts the values of its elements', () async {
    final build = await _build('''
enum Light { red, green, @Fake.never() off }

bool flag(int number) => number.isEven;

bool? maybeFlag(int number) => [true, false, null][number % 3];

Light light(int number) => Light.values[number % 3];

class Model {
  @Fake.transform(flag)
  final Set<bool> flags;

  @Fake.transform(flag)
  final Set<bool?> nullableFlags;

  @Fake.transform(maybeFlag)
  final Set<bool?> maybeFlags;

  @Fake.transform(light)
  final Set<Light> lights;

  @Fake.count(3)
  @Fake.transform(light)
  final Set<Light> allLights;

  @Fake.transform(flag)
  final Set<Object> objects;

  Model({
    required this.flags,
    required this.nullableFlags,
    required this.maybeFlags,
    required this.lights,
    required this.allLights,
    required this.objects,
  });
}
''');

    final output = await build.run('''
  final m = ModelFixture.factory().make();
  print([m.flags, m.nullableFlags, m.maybeFlags, m.lights, m.allLights, m.objects]
      .map((set) => set.length)
      .toList());
''');

    expect(output, '[2, 2, 3, 3, 3, 2]');
    for (final (field, function) in [
      ('Set<bool> value', 'bool f(int x) => true;'),
      ('Set<E> value', 'enum E { a, b } E f(int x) => E.a;'),
    ]) {
      expect(
        await _errors(
          '@Fake.count(3) @Fake.transform(f) final $field',
          function,
        ),
        contains('there are only 2 different values'),
        reason: field,
      );
    }
  });

  test('transform that returns the whole set counts its source', () async {
    final build = await _build('''
Set<bool> flags(List<int> numbers) => numbers.length == 5
    ? {true, false}
    : throw StateError('Expected 5 numbers, got \${numbers.length}');

class Model {
  @Fake.count(5)
  @Fake.transform(flags)
  final Set<bool> value;

  Model(this.value);
}
''');

    expect(
      await build.run('  print(ModelFixture.factory().make().value.length);'),
      '2',
    );
  });

  test('transform errors', () async {
    const field = '@Fake.transform(f) final String value';
    const prefix =
        'The annotation @Fake.transform of the field "value" of Model';

    for (final (function, message) in [
      (
        'int f(int x) => x;',
        'returns int, which does not fit its type String.',
      ),
      ('String? f(int x) => null;', 'returns String?, which does not fit'),
      ('dynamic f(int x) => x;', 'returns dynamic, which does not fit'),
      ('String f<T>(T x) => "";', 'cannot use f, which is generic.'),
      ('String f() => "";', 'needs a function with one required parameter'),
      ('String f(int x, int y) => "";', 'needs a function with one required'),
      (
        'String f(int x, {required int y}) => "";',
        'needs a function with one required',
      ),
      ('String f({int? x}) => "";', 'needs a function with one required'),
    ]) {
      expect(
        await _errors(field, function),
        contains('$prefix $message'),
        reason: function,
      );
    }

    expect(
      await _errors(
        '@Fake.transform(_f) final String value',
        'String _f(int x) => "";',
      ),
      contains('$prefix cannot call _f, which is private.'),
    );
    expect(
      await _errors(
        '@Fake.transform(_C.f) final String value',
        'class _C { static String f(int x) => ""; }',
      ),
      contains('$prefix cannot call _C.f, which is private.'),
    );
    expect(
      await _errors('@Fake.count(2) $field', 'String f(int x) => "";'),
      contains('needs a list or a set, not String.'),
    );
    expect(
      await _errors(
        '@Fake.count(2) @Fake.transform(f) final List<String> value',
        'List<String> f(int x) => [];',
      ),
      contains('needs a list or a set'),
    );
    expect(
      await _errors('@Fake.city() $field', 'String f(int x) => "";'),
      contains('gives a String, which does not fit the source type int.'),
    );
    expect(
      await _errors(field, 'String f(Uri x) => "";'),
      contains('the source type Uri of its @Fake.transform is not supported'),
    );
  });
}
