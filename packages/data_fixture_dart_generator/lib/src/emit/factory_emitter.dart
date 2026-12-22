import '../imports.dart';
import '../model.dart';
import '../values/value_resolver.dart';
import 'helpers_emitter.dart';

/// The name of the class of the Generated factory of [model].
String factoryClassName(Declaration model) => '_\$${model.id}FixtureFactory';

/// The type that a Generated factory of [model] is seen as.
String factoryType(Declaration model, {required bool hasJson}) => hasJson
    ? 'JsonFixtureFactory<${model.type}>'
    : 'FixtureFactory<${model.type}>';

/// The function that creates [model], which the Factory of a sealed Model calls
/// with its own Index.
String _creatorName(Declaration model) => '_\$create${model.id}';

/// The class of the Generated factory of [model], whose parameters take
/// [values]. A marked Factory says that its Model is being built.
///
/// With [isSubtype], or for a variant, the recipe is a function of its own.
String emitFactory(
  Model model,
  List<FixtureValue> values, {
  required bool isMarked,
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
  final construction = '${model.constructorCall}($arguments)';
  final body = isMarked
      ? '$buildName<${model.type}>(() => $construction)'
      : construction;

  final define = usesIndex ? 'define.indexed' : 'define';
  final builderParameters = usesIndex ? '($faker, index)' : '($faker)';

  final function = shared
      ? '''
${model.type} ${_creatorName(model)}(Faker faker, int index) => $body;

'''
      : '';
  final definition = shared
      ? 'define.indexed(${_creatorName(model)})'
      : '$define($builderParameters => $body,)';

  return '$function${_factoryClass(model, hasJson: model.hasJson, definition: definition, json: 'defineJson((model) => model.toJson())')}';
}

/// The class of the Generated factory of the sealed [model], which picks one of
/// its [subtypes], [variants] or enums.
///
/// A marked Factory says that its Model is being built: meanwhile it picks only
/// among the [shallow] declarations, and its enums when [shallowEnums].
String emitSealedFactory(
  SealedModel model, {
  required bool hasJson,
  required List<Declaration> subtypes,
  required List<Model> variants,
  required bool isMarked,
  required Set<Declaration> shallow,
  required bool shallowEnums,
}) {
  final enums = [
    for (final element in model.enums)
      '(faker, index) => faker.pick(${typeRef(element)}.values)',
  ];
  final all = [
    for (final subtype in [...subtypes, ...variants]) _creatorName(subtype),
    ...enums,
  ];
  final ending = [
    for (final subtype in [...subtypes, ...variants])
      if (shallow.contains(subtype)) _creatorName(subtype),
    if (shallowEnums) ...enums,
  ];

  // Without a `toJson` of its own, the JSON is that of the picked subtype.
  final json = model.hasToJson
      ? 'defineJson((model) => model.toJson())'
      : '''
defineJson((model) => switch (model) {
  ${subtypes.map((subtype) => 'final ${subtype.type} value => '
            '${subtype.name}Fixture.factory().makeJsonFrom(value),').join('\n')}
})''';

  final type = '${model.type} Function(Faker, int)';
  String list(List<String> creators) => '<$type>[${creators.join(', ')},]';
  final signature =
      '${model.type} ${_creatorName(model)}(Faker faker, int index)';

  final String function;
  if (isMarked) {
    final creators = ending.length == all.length
        ? list(all)
        : '$buildingName.contains(${model.type}) '
              '? ${list(ending)} : ${list(all)}';
    function =
        '''
$signature {
  final creators = $creators;
  return $buildName<${model.type}>(() => faker.pick(creators)(faker, index));
}
''';
  } else {
    function = '$signature => faker.pick(${list(all)})(faker, index);\n';
  }

  return '''
$function
${_factoryClass(model, hasJson: hasJson, definition: 'define.indexed(${_creatorName(model)})', json: json)}''';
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
