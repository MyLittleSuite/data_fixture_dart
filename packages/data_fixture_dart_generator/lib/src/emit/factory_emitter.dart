import '../imports.dart';
import '../model.dart';
import '../values/value_resolver.dart';

/// The name of the class of the Generated factory of [model].
String factoryClassName(Declaration model) => '_\$${model.id}FixtureFactory';

/// The type that a Generated factory of [model] is seen as.
String factoryType(Declaration model, {required bool hasJson}) => hasJson
    ? 'JsonFixtureFactory<${model.type}>'
    : 'FixtureFactory<${model.type}>';

/// The function that builds [model], which the Factory of a sealed Model calls
/// with its own Index.
String _builderName(Declaration model) => '_\$build${model.id}';

/// The class of the Generated factory of [model], whose parameters take
/// [values].
///
/// With [isSubtype], or for a variant, the recipe is a function of its own.
String emitFactory(
  Model model,
  List<FixtureValue> values, {
  bool isSubtype = false,
}) {
  final shared = isSubtype || model.variant != null;
  final usesFaker = values.any((value) => value.usesFaker);
  final usesIndex = values.any((value) => value.usesIndex);
  final faker = usesFaker ? 'faker' : '_';

  final arguments = [
    for (final (position, parameter) in model.parameters.indexed)
      parameter.isNamed
          ? '${parameter.name}: ${values[position].code},'
          : '${values[position].code},',
  ].join('\n');
  final build = '${model.constructorCall}($arguments)';

  final define = usesIndex ? 'define.indexed' : 'define';
  final builderParameters = usesIndex ? '($faker, index)' : '($faker)';

  final function = shared
      ? '''
${model.type} ${_builderName(model)}(Faker faker, int index) => $build;

'''
      : '';

  return '''
$function${_factoryClass(model, hasJson: model.hasJson, definition: shared ? 'define.indexed(${_builderName(model)})' : '$define($builderParameters => $build,)', json: 'defineJson((model) => model.toJson())')}''';
}

/// The class of the Generated factory of the sealed [model], which picks one of
/// its subtypes.
String emitSealedFactory(
  SealedModel model, {
  required bool hasJson,
  required List<Declaration> subtypes,
}) {
  final builders = [
    for (final subtype in [...subtypes, ...model.variants])
      '${_builderName(subtype)},',
    for (final element in model.enums)
      '(faker, index) => faker.pick(${typeRef(element)}.values),',
  ].join('\n');

  // Without a `toJson` of its own, the JSON is that of the picked subtype.
  final json = model.hasToJson
      ? 'defineJson((model) => model.toJson())'
      : '''
defineJson((model) => switch (model) {
  ${subtypes.map((subtype) => 'final ${subtype.type} value => '
            '${subtype.name}Fixture.factory().makeJsonFrom(value),').join('\n')}
})''';

  final picked =
      'faker.pick<${model.type} Function(Faker, int)>([$builders])'
      '(faker, index)';

  return '''
${model.type} ${_builderName(model)}(Faker faker, int index) => $picked;

${_factoryClass(model, hasJson: hasJson, definition: 'define.indexed(${_builderName(model)})', json: json)}''';
}

String _factoryClass(
  Declaration model, {
  required bool hasJson,
  required String definition,
  required String json,
}) {
  final jsonDefinition = hasJson
      ? '''

  @override
  JsonFixtureDefinition<${model.type}> jsonDefinition() => $json;
'''
      : '';

  return '''
class ${factoryClassName(model)} extends ${factoryType(model, hasJson: hasJson)} {
  @override
  FixtureDefinition<${model.type}> definition() => $definition;
$jsonDefinition}
''';
}
