import 'package:test/test.dart';

import 'support/build.dart';

const _tag = '''
class Tag {
  final String label;

  Tag(this.label);

  Map<String, dynamic> toJson() => {'label': label};
}
''';

const _plain = '''
class Plain {
  final String label;

  Plain(this.label);
}
''';

/// `toJson` comes from a mixin, as in a Freezed Model.
const _post = '''
import 'plain.dart';
import 'tag.dart';

mixin PostJson {
  int get id;
  Tag get tag;

  Map<String, Object?> toJson() => {'id': id, 'tag': tag.toJson()};
}

class Post with PostJson {
  @override
  final int id;
  @override
  final Tag tag;
  final Plain plain;

  Post({required this.id, required this.tag, required this.plain});
}
''';

Future<Build> _build(List<String> annotations) => Build.of({
  'lib/tag.dart': _tag,
  'lib/plain.dart': _plain,
  'lib/post.dart': _post,
  'test/fixtures.dart': fixtures(['post.dart', 'plain.dart'], annotations),
});

const _user = '''
class User {
  final int id;
  final Pet pet;

  User(this.id, this.pet);

  Map<String, dynamic> toJson() => {'user_id': id, 'pet': pet.toJson()};

  static Map<String, Object?> dump(User user) => {'static': user.id};
}

class Pet {
  final String name;

  Pet(this.name);

  Map<String, dynamic> toJson() => {'pet_name': name};
}
''';

/// Builds User, with [declarations] in the file of the `@FixtureFor`.
Future<Build> _buildUser(
  List<String> declarations,
  String toJson, {
  Map<String, String> sources = const {},
  List<String> imports = const [],
}) => Build.of({
  'lib/user.dart': _user,
  ...sources,
  'test/fixtures.dart': fixtures(
    ['user.dart', ...imports],
    [...declarations, '@FixtureFor(User, toJson: $toJson)'],
  ),
});

void main() {
  test('the keys of the JSON are those of the toJson of the Model', () async {
    // A custom key, as `@JsonKey(name: 'user_id')` gives.
    final build = await Build.of({
      'lib/user.dart': _user,
      'test/fixtures.dart': fixtures(['user.dart'], ['@FixtureFor(User)']),
    });

    final output = await build.run(
      '  print(UserFixture.factory().makeJson().keys);',
    );

    expect(output, '(user_id, pet)');
  });

  test('a toJson function wins over the toJson of the Model', () async {
    final build = await _buildUser([
      "Map<String, dynamic> userToJson(User user) => {'function': user.id};",
    ], 'userToJson');

    final output = await build.run('''
  final (user, json) = UserFixture.factory().having(id: 3).makeWithJson();
  print(json);
  print(UserFixture.factory().makeJsonFrom(user));
  print(PetFixture.factory().makeJson().keys);
''');

    expect(output, '{function: 3}\n{function: 3}\n(pet_name)');
    expect(build.warnings, isEmpty);
  });

  test('a static method is a toJson function', () async {
    final build = await _buildUser([], 'User.dump, hasJson: true');

    final output = await build.run(
      '  print(UserFixture.factory().makeJson());',
    );

    expect(output, '{static: 0}');
    expect(build.generated, contains('User.dump(model)'));
  });

  test('a nested Model listed with toJson uses it', () async {
    final build = await _buildUser([
      "Map<String, dynamic> petToJson(Pet pet) => {'listed': 1};",
      '@FixtureFor(Pet, toJson: petToJson)',
    ], 'User.dump');

    final output = await build.run('  print(PetFixture.factory().makeJson());');

    expect(output, '{listed: 1}');
  });

  test('functions of any accepted signature work', () async {
    for (final function in [
      "Map<String, dynamic> f(User user, [int extra = 0]) => {'a': 1};",
      "Map<String, dynamic> f(User user, {int extra = 0}) => {'a': 1};",
      "Map<String, dynamic> f([User? user]) => {'a': 1};",
      "Map<String, dynamic> f(Object? user) => {'a': 1};",
      "Map<String, Object?> f(dynamic user) => {'a': 1};",
      "dynamic f(User user) => <String, dynamic>{'a': 1};",
      "Map<String, dynamic> f<T>(T user) => {'a': 1};",
    ]) {
      final build = await _buildUser([function], 'f');

      final output = await build.run(
        '  print(UserFixture.factory().makeJson());',
      );

      expect(output, '{a: 1}', reason: function);
    }
  });

  test('a function may have a name that generated code uses', () async {
    for (final name in [
      'model',
      'definition',
      'jsonDefinition',
      'defineJson',
      'define',
      'redefine',
      'make',
      'identical',
      'DogFixture',
      'UserFixture',
    ]) {
      final build = await _buildUser(
        [],
        name,
        sources: {
          'lib/dump.dart':
              "import 'user.dart';\n"
              "Map<String, dynamic> $name(User user) => {'a': 1};",
        },
        imports: ['dump.dart'],
      );

      final output = await build.run(
        '  print(UserFixture.factory().makeJson());',
      );

      expect(output, '{a: 1}', reason: name);
    }
  });

  test('a function of a toJson must be public', () async {
    for (final (declaration, name) in [
      ('Map<String, dynamic> _f(User user) => {};', '_f'),
      (
        'class Dumps { static Map<String, dynamic> _f(User user) => {}; }',
        'Dumps._f',
      ),
      (
        'class _Dumps { static Map<String, dynamic> f(User user) => {}; }',
        '_Dumps.f',
      ),
    ]) {
      final build = await _buildUser([declaration], name);

      expect(
        build.errors,
        contains(
          '@FixtureFor(User, toJson: $name) cannot call $name, which is '
          'private. Pass a public function that calls it.',
        ),
      );
    }
  });

  test('a constructor is not a toJson function', () async {
    final build = await _buildUser([
      'class Dumps { Dumps(User user); }',
    ], 'Dumps.new');

    expect(build.errors, contains('which is a constructor'));
  });

  test('a toJson function must take the Model alone', () async {
    for (final function in [
      'Map<String, dynamic> f() => {};',
      'Map<String, dynamic> f({User? user}) => {};',
      'Map<String, dynamic> f(User user, int other) => {};',
      'Map<String, dynamic> f(User user, {required int other}) => {};',
      'Map<String, dynamic> f(Pet pet) => {};',
    ]) {
      final build = await _buildUser([function], 'f');

      expect(
        build.errors,
        contains(
          '@FixtureFor(User, toJson: f) needs a function that can be called '
          'with a User as its only argument.',
        ),
        reason: function,
      );
    }
  });

  test('a toJson function must return JSON', () async {
    for (final type in [
      'String',
      'List<int>',
      'void',
      'Future<Map<String, dynamic>>',
      'Map<String, dynamic>?',
    ]) {
      final build = await _buildUser(['external $type f(User user);'], 'f');

      expect(
        build.errors,
        contains(
          '@FixtureFor(User, toJson: f) needs a function that returns a '
          'Map<String, dynamic>, but f returns $type.',
        ),
      );
    }
  });

  test('a generic toJson function must be inferred by any call', () async {
    for (final function in [
      'Map<String, dynamic> f<T extends num>(User user) => {};',
      'T f<T>(User user) => throw 1;',
    ]) {
      final build = await _buildUser([function], 'f');

      expect(build.errors, contains('cannot use f, which is generic'));
    }
  });

  test('toJson contradicts hasJson: false', () async {
    final build = await _buildUser([], 'User.dump, hasJson: false');

    expect(build.errors, contains('contradicts itself'));
  });

  test('a toJson that cannot be used is warned about', () async {
    for (final (method, reason) in [
      ('static Map<String, dynamic> toJson() => {};', 'it is static'),
      (
        'Map<String, dynamic> toJson(int depth) => {};',
        'it has required parameters',
      ),
      ("String toJson() => '';", 'it returns String, not a'),
    ]) {
      final build = await Build.of({
        'lib/model.dart':
            '''
class Toy { $method }
class Cat { final Toy toy; Cat(this.toy); }
class Owner { final Toy toy; final Cat cat; Owner(this.toy, this.cat); }
''',
        'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Owner)']),
      });

      expect(
        build.warnings,
        contains(
          'Toy gets no JSON: its `toJson` cannot be used, because $reason',
        ),
      );
      expect('Toy gets no JSON'.allMatches(build.warnings), hasLength(1));
      expect(
        build.warnings,
        contains(
          'Pass a function with `@FixtureFor(Toy, toJson: ...)`, or say '
          '`hasJson: false`.',
        ),
      );
      expect(build.generated, contains('extends FixtureFactory<Toy>'));
    }
  });

  test('no warning when the JSON is chosen or there is no toJson', () async {
    final build = await Build.of({
      'lib/model.dart': '''
class Toy { String toJson() => ''; }
class Cat { String toJson() => ''; }
class Ball {}
class Box {}
extension BoxJson on Box { Map<String, dynamic> toJson() => {}; }
''',
      'test/fixtures.dart': fixtures(
        ['model.dart'],
        [
          'Map<String, dynamic> catToJson(Cat cat) => {};',
          '@FixtureFor(Toy, hasJson: false)',
          '@FixtureFor(Cat, toJson: catToJson)',
          '@FixtureFor(Ball)',
          '@FixtureFor(Box)',
        ],
      ),
    });

    expect(build.errors, isEmpty);
    expect(build.warnings, isEmpty);
    expect(build.generated, contains('extends FixtureFactory<Box>'));
  });

  test('a Model with toJson gets a JSON Factory', () async {
    final build = await _build(['@FixtureFor(Post)']);

    final output = await build.run('''
  final (post, json) = PostFixture.factory().makeWithJson();
  print(json['id'] == post.id && (json['tag'] as Map)['label'] == post.tag.label);
  print(TagFixture.factory().makeJson().keys);
  print(PlainFixture.factory() is JsonFixtureFactory);
''');

    expect(output, 'true\n(label)\nfalse');
  });

  test('hasJson: false leaves the JSON out', () async {
    final build = await _build(['@FixtureFor(Post, hasJson: false)']);

    final output = await build.run('''
  print(PostFixture.factory() is JsonFixtureFactory);
  print(TagFixture.factory() is JsonFixtureFactory);
''');

    expect(output, 'false\ntrue');
  });

  test('hasJson: true needs toJson', () async {
    final build = await _build(['@FixtureFor(Plain, hasJson: true)']);

    expect(
      build.errors,
      contains(
        '@FixtureFor(Plain, hasJson: true) needs a `toJson` method with no '
        'required parameter that returns a Map<String, dynamic>, or a '
        '`toJson:` function that takes a Plain.',
      ),
    );
  });
}
