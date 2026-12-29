import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

import 'imports.dart';

/// Something of a Model that gets a Generated factory.
sealed class Declaration {
  const Declaration(this.element, {this.toJsonFunction});

  final ClassElement element;

  /// The function given to `@FixtureFor` as `toJson`, which makes the JSON
  /// instead of the `toJson` of the Model.
  final ExecutableElement? toJsonFunction;

  String get name => element.name!;

  /// The type of the Model, as generated code writes it.
  String get type => typeRef(element);

  /// What tells the declarations of this Factory from those of the others.
  String get id => name;
}

/// A Model that a constructor builds.
class Model extends Declaration {
  Model({
    required ClassElement element,
    required this.constructor,
    required List<ModelParameter> parameters,
    required this.hasJson,
    this.redirectedCase,
    super.toJsonFunction,
  }) : parameters = [
         ...parameters.where((parameter) => !parameter.isDiscriminator),
       ],
       discriminator = parameters
           .where((parameter) => parameter.isDiscriminator)
           .firstOrNull,
       super(element);

  /// The constructor that builds the Model.
  final ConstructorElement constructor;

  /// The parameters that take a value: all but the [discriminator].
  final List<ModelParameter> parameters;

  /// The parameter that names the case of a Freezed union in its JSON. It is
  /// left to its default.
  final ModelParameter? discriminator;

  /// Whether the Factory has JSON.
  final bool hasJson;

  /// For a subtype of a sealed Model that only a constructor of the latter can
  /// build, the name under which its Factory is found.
  final String? redirectedCase;

  @override
  String get id => redirectedCase == null ? name : '$name\$$redirectedCase';

  /// What generated code writes to build the Model, such as `Dog` or
  /// `Dog.puppy`.
  String get constructorCall =>
      constructor.name == 'new' ? type : '$type.${constructor.name}';
}

/// A sealed Model, whose Factory picks one of its subtypes.
class SealedDeclaration extends Declaration {
  const SealedDeclaration(
    super.element, {
    required this.subtypes,
    required this.enums,
    required this.redirectedCases,
    required this.isComplete,
    required this.hasToJson,
    required this.askedJson,
    super.toJsonFunction,
  });

  /// The subtypes that have a Factory of their own.
  final List<ClassElement> subtypes;

  /// The enums that implement the Model.
  final List<EnumElement> enums;

  /// The subtypes built by a constructor of the Model.
  final List<Model> redirectedCases;

  /// Whether no subtype was left out.
  final bool isComplete;

  /// Whether the sealed type itself has `toJson`.
  final bool hasToJson;

  /// The `hasJson` of `@FixtureFor`.
  final bool? askedJson;
}

/// A parameter of the constructor of a [Model].
class ModelParameter {
  const ModelParameter(this.element, [this.counterparts = const []]);

  final FormalParameterElement element;

  /// The same parameter in the constructors that redirect to, or are
  /// redirected to by, the one of the Model. Annotations may be on them.
  final List<FormalParameterElement> counterparts;

  String get name => element.name!;

  DartType get type => element.type;

  bool get isNamed => element.isNamed;

  /// Whether Freezed wrote this parameter to tell the cases of a union apart.
  bool get isDiscriminator => element.isOptionalNamed && name == r'$type';
}
