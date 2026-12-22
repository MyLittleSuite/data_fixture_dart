import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

/// A Model that gets a Generated factory.
class Model {
  const Model({
    required this.element,
    required this.constructor,
    required this.parameters,
    required this.hasJson,
  });

  final ClassElement element;

  /// The constructor that builds the Model.
  final ConstructorElement constructor;

  final List<ModelParameter> parameters;

  /// Whether the Factory has JSON.
  final bool hasJson;

  String get name => element.name!;

  /// What generated code writes to build the Model, such as `Dog` or
  /// `Dog.puppy`.
  String get constructorCall =>
      constructor.name == 'new' ? name : '$name.${constructor.name}';
}

/// A parameter of the constructor of a [Model].
class ModelParameter {
  const ModelParameter(this.element);

  final FormalParameterElement element;

  String get name => element.name!;

  DartType get type => element.type;

  bool get isNamed => element.isNamed;
}
