import '../model.dart';
import 'factory_emitter.dart';

/// The extension through which a test reaches the Generated factory of [model].
String emitFactoryExtension(Model model) =>
    '''
extension ${model.name}Fixture on ${model.name} {
  static ${factoryType(model)} factory() => ${factoryClassName(model)}();
}
''';
