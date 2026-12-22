import '../model.dart';
import '../values/value_resolver.dart';
import 'helpers_emitter.dart';

/// The name of the class of the Generated factory of [model].
String factoryClassName(Model model) => '_\$${model.name}FixtureFactory';

/// The type that the Generated factory of [model] is seen as.
String factoryType(Model model) => model.hasJson
    ? 'JsonFixtureFactory<${model.name}>'
    : 'FixtureFactory<${model.name}>';

/// The class of the Generated factory of [model], whose parameters take
/// [values]. A marked Factory says that its Model is being built.
String emitFactory(
  Model model,
  List<FixtureValue> values, {
  required bool isMarked,
}) {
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

  final construction = '${model.constructorCall}($arguments)';
  final body = isMarked
      ? '$buildName<$name>(() => $construction)'
      : construction;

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
        $builderParameters => $body,
      );
$json}
''';
}
