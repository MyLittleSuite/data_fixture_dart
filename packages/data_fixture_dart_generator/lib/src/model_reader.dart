import 'package:analyzer/dart/element/element.dart';
import 'package:source_gen/source_gen.dart';

import 'model.dart';

/// Why generated code cannot create [element], or `null` when it can.
String? whyNotConstructible(ClassElement element) {
  final name = element.name;
  if (element.library.uri.isScheme('dart')) {
    return '$name is a type of the Dart SDK';
  }
  if (element.isPrivate) return '$name is private';
  if (element.typeParameters.isNotEmpty) return '$name is generic';
  if (element.isSealed) return '$name is sealed';
  if (_constructors(element).isEmpty) {
    return element.isAbstract
        ? '$name is abstract'
        : '$name has no public constructor';
  }
  return null;
}

/// Reads [element] as a Model built by [constructorName], the unnamed
/// constructor when not given.
///
/// The Factory has JSON when the Model has a `toJson` method, unless [hasJson]
/// says otherwise.
Model readModel(
  ClassElement element, {
  String? constructorName,
  bool? hasJson,
}) {
  final reason = whyNotConstructible(element);
  if (reason != null) {
    throw InvalidGenerationSourceError(
      'Cannot generate a Factory for ${element.name}: $reason.',
      element: element,
    );
  }

  final constructor = _constructor(element, constructorName);
  final hasToJson = _hasToJson(element);
  if (hasJson == true && !hasToJson) {
    throw InvalidGenerationSourceError(
      '@FixtureFor(${element.name}, hasJson: true) needs a `toJson` method '
      'that takes no argument and returns a Map<String, dynamic>.',
      element: element,
    );
  }

  return Model(
    element: element,
    constructor: constructor,
    parameters: constructor.formalParameters.map(ModelParameter.new).toList(),
    hasJson: hasJson ?? hasToJson,
  );
}

/// The constructors that generated code can call.
Iterable<ConstructorElement> _constructors(ClassElement element) =>
    element.constructors.where(
      (constructor) =>
          !constructor.isPrivate &&
          (constructor.isFactory || !element.isAbstract),
    );

ConstructorElement _constructor(ClassElement element, String? name) {
  final constructors = _constructors(element).toList();
  final wanted = name == null || name.isEmpty ? 'new' : name;
  for (final constructor in constructors) {
    if (constructor.name == wanted) return constructor;
  }
  if (wanted == 'new' && constructors.length == 1) return constructors.single;

  final available = constructors
      .map((constructor) => "'${constructor.name}'")
      .join(', ');
  throw InvalidGenerationSourceError(
    wanted == 'new'
        ? '${element.name} has no unnamed constructor. Choose one with '
              '@FixtureFor(${element.name}, constructor: ...): $available.'
        : '${element.name} has no public constructor "$wanted". '
              'Available: $available.',
    element: element,
  );
}

bool _hasToJson(ClassElement element) {
  final method = element.thisType.lookUpMethod('toJson', element.library);
  if (method == null || method.isStatic) return false;
  if (method.formalParameters.any((parameter) => parameter.isRequired)) {
    return false;
  }

  final types = element.library.typeProvider;
  return element.library.typeSystem.isAssignableTo(
    method.returnType,
    types.mapType(types.stringType, types.dynamicType),
  );
}
