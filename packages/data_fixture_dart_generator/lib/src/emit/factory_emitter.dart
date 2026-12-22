import '../model.dart';
import '../values/value_resolver.dart';

/// The name of the class of the Generated factory of [model].
String factoryClassName(Model model) => '_\$${model.name}FixtureFactory';

/// The type that the Generated factory of [model] is seen as.
String factoryType(Model model) => model.hasJson
    ? 'JsonFixtureFactory<${model.name}>'
    : 'FixtureFactory<${model.name}>';

/// The class of the Generated factory of [model], whose parameters take
/// [values].
String emitFactory(Model model, List<FixtureValue> values) {
  final name = model.name;
  final usesFaker = values.any((value) => value.usesFaker);
  final usesIndex = values.any((value) => value.usesIndex);
  final faker = usesFaker ? 'faker' : '_';

  final define = usesIndex ? 'define.indexed' : 'define';
  final builderParameters = usesIndex ? '($faker, index)' : '($faker)';

  final arguments = [
    for (final (position, parameter) in model.parameters.indexed)
      parameter.isNamed
          ? '${parameter.name}: ${values[position].code},'
          : '${values[position].code},',
  ].join('\n');

  final json = model.hasJson
      ? '''

  @override
  JsonFixtureDefinition<$name> jsonDefinition() =>
      defineJson((model) => model.toJson());
'''
      : '';

  return '''
class ${factoryClassName(model)} extends ${factoryType(model)} {
  @override
  FixtureDefinition<$name> definition() => $define(
        $builderParameters => ${model.constructorCall}($arguments),
      );
$json}
''';
}
