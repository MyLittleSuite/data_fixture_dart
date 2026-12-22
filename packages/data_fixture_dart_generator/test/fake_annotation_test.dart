import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

Future<Build> _build(String model) => Build.of({
  'lib/model.dart': '$_annotations\n$model',
  'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
});

void main() {
  test('a Fake annotation wins over the Inferred value', () async {
    final build = await _build('''
class Model {
  @Fake.city()
  final String email;

  @Fake.integer(min: 7, max: 7)
  final int id;

  Model({required this.email, required this.id});
}
''');

    expect(build.generated, contains('faker.location.city()'));
    expect(build.generated, isNot(contains('index')));
    await build.run('  ModelFixture.factory().make();');
  });

  test('the arguments of the annotation reach dart_faker', () async {
    final build = await _build(r'''
class Model {
  @Fake.pattern(r'$\x\##')
  final String code;

  @Fake.firstName(sex: FakeSex.female, weighted: true)
  final String firstName;

  @Fake.price(min: 2, max: 2)
  final double cost;

  @Fake.duration(min: Duration(days: 1), max: Duration(days: 1))
  final Duration stay;

  Model({
    required this.code,
    required this.firstName,
    required this.cost,
    required this.stay,
  });
}
''');

    expect(build.generated, contains('sex: dart_faker.Sex.female'));
    final output = await build.run(r'''
  final model = ModelFixture.factory().make();
  print('${model.code.substring(0, 3)} ${model.cost} ${model.stay.inDays}');
''');

    expect(output, r'$x# 2.0 1');
  });

  test('unique: true gives values that do not repeat', () async {
    final build = await _build('''
class Model {
  @Fake.bloodType(unique: true)
  final String group;

  Model({required this.group});
}
''');

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(8);
  print(models.map((model) => model.group).toSet().length);
''');

    expect(output, '8');
    expect(build.generated, contains('faker.unique.medical.bloodType()'));
  });

  test('Fake.oneOf picks one of the constants', () async {
    final build = await Build.of({
      'lib/role.dart': 'enum Role { admin, user, guest }',
      'lib/model.dart':
          '''
$_annotations
import 'role.dart';

class Model {
  @Fake.oneOf(['a', "it's"])
  final String letter;

  @Fake.oneOf([1, 2])
  final double ratio;

  @Fake.oneOf([Role.admin, Role.user])
  final Role role;

  @Fake.oneOf([null])
  final int? none;

  Model(this.letter, this.ratio, this.role, this.none);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run('''
  final models = ModelFixture.factory().makeMany(50);
  print(models.map((m) => m.letter).toSet().toList()..sort());
  print(models.map((m) => m.ratio).toSet().toList()..sort());
  print(models.map((m) => m.role.name).toSet().toList()..sort());
  print(models.map((m) => m.none).toSet());
''');

    expect(output, "[a, it's]\n[1.0, 2.0]\n[admin, user]\n{null}");
  });

  test('a field, a parameter and a super parameter are all read', () async {
    final build = await Build.of({
      'lib/base.dart':
          '''
$_annotations

class Base {
  @Fake.oneOf(['inherited'])
  final String inherited;

  Base(this.inherited);
}
''',
      'lib/model.dart':
          '''
$_annotations
import 'base.dart';

class Model extends Base {
  @Fake.oneOf(['field'])
  final String plain;

  final String parameter;

  Model(
    super.inherited,
    String plain,
    @Fake.oneOf(['parameter']) this.parameter,
  ) : plain = plain;
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run(r'''
  final model = ModelFixture.factory().make();
  print('${model.inherited} ${model.plain} ${model.parameter}');
''');

    expect(output, 'inherited field parameter');
  });

  test('an explicit getter of a parameter is read', () async {
    final build = await _build('''
class Model {
  final String _name;

  final String _code;

  Model(this._code, {required String name}) : _name = name;

  @Fake.oneOf(['name'])
  String get name => _name;

  @Fake.oneOf(['code'])
  String get code => _code;
}
''');

    final output = await build.run(r'''
  final model = ModelFixture.factory().make();
  print('${model.name} ${model.code}');
''');

    expect(output, 'name code');
  });

  test('a discovered nested Model keeps its annotations', () async {
    final build = await Build.of({
      'lib/plug.dart':
          '''
$_annotations

class Plug {
  @Fake.oneOf(['eu'])
  final String type;

  Plug(this.type);
}
''',
      'lib/model.dart': '''
import 'plug.dart';

class Model {
  final Plug plug;

  Model(this.plug);
}
''',
      'test/fixtures.dart': fixtures(['model.dart'], ['@FixtureFor(Model)']),
    });

    final output = await build.run(
      '  print(ModelFixture.factory().make().plug.type);',
    );

    expect(output, 'eu');
  });

  for (final (field, annotation, messages) in [
    ('int age', 'Fake.email()', ['@Fake.email', 'String', 'int']),
    ('int age', 'Fake.decimal()', ['@Fake.decimal', 'double', 'int']),
    ('List<int> tags', 'Fake.city()', ['@Fake.city', 'String', 'int']),
    ('int age', "Fake.oneOf([1, 'two'])", ['@Fake.oneOf', "'two'", 'int']),
    ('String name', 'Fake.oneOf([null])', ['@Fake.oneOf', 'null', 'String']),
    ('String name', 'Fake.oneOf([])', ['@Fake.oneOf', 'at least one']),
    ('Object name', 'Fake.oneOf([Object()])', ['@Fake.oneOf', 'cannot be']),
    (
      'String name',
      'Fake.firstName(unique: true, weighted: true)',
      ['@Fake.firstName', 'weighted', 'unique'],
    ),
  ]) {
    test('@$annotation on "$field" is an error', () async {
      final name = field.split(' ').last;
      final build = await _build('''
class Model {
  @$annotation
  final $field;

  Model(this.$name);
}
''');

      expect(
        build.errors,
        allOf([
          contains('"$name" of Model'),
          for (final message in messages) contains(message),
        ]),
      );
    });
  }

  test('two different annotations on one field are an error', () async {
    final build = await _build('''
class Model {
  @Fake.city()
  final String name;

  Model(@Fake.country() this.name);
}
''');

    expect(build.errors, allOf(contains('"name" of Model'), contains('two')));
  });
}
