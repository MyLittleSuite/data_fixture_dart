import '../model.dart';
import 'factory_emitter.dart';

/// The extension through which a test reaches the Generated factory of [model],
/// and those of its [redirectedCases].
String emitFactoryExtension(
  Declaration model, {
  required bool hasJson,
  List<Model> redirectedCases = const [],
}) {
  String accessor(String name, Declaration of, bool hasJson) =>
      'static ${factoryType(of, hasJson: hasJson)} $name() => '
      '${factoryClassName(of)}();';

  return '''
extension ${model.name}Fixture on ${model.type} {
  ${accessor('factory', model, hasJson)}
  ${[for (final redirectedCase in redirectedCases) accessor(redirectedCase.redirectedCase!, redirectedCase, redirectedCase.hasJson)].join('\n')}
}
''';
}
