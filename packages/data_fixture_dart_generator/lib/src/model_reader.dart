import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';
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
  if (element.isSealed && _plainConstructor(element) == null) {
    return _subtypes(element).isEmpty
        ? '$name is sealed and has no concrete subtype'
        : null;
  }
  if (_constructors(element).isEmpty) {
    return element.isAbstract
        ? '$name is abstract'
        : '$name has no public constructor';
  }
  return null;
}

/// Whether the Factory of [element], written in this file or in another, can
/// have `having`.
bool mayHaveHaving(ClassElement element) =>
    whyNotConstructible(element) == null &&
    (!element.isSealed || _plainConstructor(element) != null);

/// Reads [element] as a Model built by [constructorName], the unnamed
/// constructor when not given, or as a sealed Model.
///
/// The Factory has JSON when the Model has a `toJson` method, unless [hasJson]
/// says otherwise, and when [toJson] is given, which then makes it.
Declaration readModel(
  ClassElement element, {
  String? constructorName,
  bool? hasJson,
  ExecutableElement? toJson,
}) {
  final reason = whyNotConstructible(element);
  if (reason != null) {
    throw InvalidGenerationSourceError(
      'Cannot generate a Factory for ${element.name}: $reason.',
      element: element,
    );
  }

  if (toJson != null) _checkToJsonFunction(element, toJson, hasJson);
  if (element.isSealed && _plainConstructor(element) == null) {
    return _readSealed(element, constructorName, hasJson, toJson);
  }

  final constructor = _constructor(element, constructorName);
  final (:hasToJson, :problem) = _toJsonMethod(element);
  if (hasJson == true && !hasToJson && toJson == null) {
    throw InvalidGenerationSourceError(
      '@FixtureFor(${element.name}, hasJson: true) needs a `toJson` method '
      'with no required parameter that returns a Map<String, dynamic>, or a '
      '`toJson:` function that takes a ${element.name}.',
      element: element,
    );
  }
  if (problem != null && hasJson == null && toJson == null) {
    log.warning(
      '${element.name} gets no JSON: its `toJson` cannot be used, because '
      '$problem. Pass a function with '
      '`@FixtureFor(${element.name}, toJson: ...)`, or say `hasJson: false`.',
    );
  }

  return Model(
    element: element,
    constructor: constructor,
    parameters: _parameters(element, constructor),
    hasJson: hasJson ?? (toJson != null || hasToJson),
    toJsonFunction: toJson,
  );
}

SealedDeclaration _readSealed(
  ClassElement element,
  String? constructorName,
  bool? hasJson,
  ExecutableElement? toJson,
) {
  if (constructorName != null) {
    throw InvalidGenerationSourceError(
      '@FixtureFor(${element.name}) takes no constructor: ${element.name} is '
      'sealed, and its Factory picks a subtype.',
      element: element,
    );
  }

  final found = _subtypes(element);
  for (final reason in found.skipped) {
    log.warning(
      'The Factory of ${element.name} never picks a subtype: $reason.',
    );
  }
  final (:hasToJson, :problem) = _toJsonMethod(element);
  if (problem != null && hasJson == null && toJson == null) {
    log.warning(
      'The Factory of ${element.name} does not use the `toJson` of '
      '${element.name}, because $problem. It has JSON only if every subtype '
      'has. Pass a function with `@FixtureFor(${element.name}, toJson: ...)`, '
      'or say `hasJson: false`.',
    );
  }
  return SealedDeclaration(
    element,
    subtypes: found.classes,
    enums: found.enums,
    redirectedCases: [
      for (final (name, constructor) in found.redirectedCases)
        Model(
          element: element,
          constructor: constructor,
          parameters: _parameters(element, constructor),
          // A case is a Factory of the sealed type, so it has its JSON.
          hasJson: hasJson != false && (toJson != null || hasToJson),
          redirectedCase: name,
          toJsonFunction: toJson,
        ),
    ],
    isComplete: found.skipped.isEmpty,
    hasToJson: hasToJson,
    askedJson: hasJson,
    toJsonFunction: toJson,
  );
}

/// What the Factory of a sealed Model can pick.
class _Subtypes {
  final List<ClassElement> classes = [];
  final List<EnumElement> enums = [];
  final List<(String, ConstructorElement)> redirectedCases = [];

  /// Why the other subtypes are left out.
  final List<String> skipped = [];

  bool get isEmpty =>
      classes.isEmpty && enums.isEmpty && redirectedCases.isEmpty;
}

/// The direct subtypes of the sealed [element]. Those of a private sealed
/// subtype take its place.
_Subtypes _subtypes(ClassElement element) {
  final found = _Subtypes();

  void visit(ClassElement parent) {
    for (final subtype in _directSubtypes(parent)) {
      if (subtype is EnumElement && !subtype.isPrivate) {
        found.enums.add(subtype);
        continue;
      }
      if (subtype is! ClassElement) {
        found.skipped.add('${subtype.name} is not a class');
        continue;
      }
      if (!subtype.isPrivate) {
        final reason = whyNotConstructible(subtype);
        reason == null ? found.classes.add(subtype) : found.skipped.add(reason);
      } else if (subtype.isSealed) {
        visit(subtype);
      } else {
        // Freezed unions: only the redirecting factory can name the subtype.
        final constructor = _redirectingTo(element, subtype);
        final name = constructor?.name == 'new' ? 'unnamed' : constructor?.name;
        name == null || name == 'factory'
            ? found.skipped.add(
                '${subtype.name} is private, and no public redirecting '
                'constructor of ${element.name} builds it',
              )
            : found.redirectedCases.add((name, constructor!));
      }
    }
  }

  visit(element);
  return found;
}

Iterable<InterfaceElement> _directSubtypes(ClassElement element) {
  final library = element.library;
  return <InterfaceElement>[
    ...library.classes,
    ...library.enums,
    ...library.mixins,
  ].where(
    (candidate) => [
      candidate.supertype,
      ...candidate.interfaces,
      ...candidate.mixins,
      if (candidate is MixinElement) ...candidate.superclassConstraints,
    ].any((type) => type?.element == element),
  );
}

/// The public constructor of [element] that redirects to [target].
ConstructorElement? _redirectingTo(
  ClassElement element,
  InterfaceElement target,
) {
  for (final constructor in element.constructors) {
    if (!constructor.isPrivate &&
        constructor.redirectedConstructor?.baseElement.enclosingElement ==
            target) {
      return constructor;
    }
  }
  return null;
}

/// The constructor of a sealed class that is not a union, such as a Freezed
/// class declared `sealed`: its only subtype is private, and this constructor
/// builds it.
ConstructorElement? _plainConstructor(ClassElement element) {
  final subtypes = _directSubtypes(element).toList();
  if (subtypes.length != 1 || !subtypes.single.isPrivate) return null;
  return _redirectingTo(element, subtypes.single);
}

/// The parameters of [constructor], each with its counterparts in the
/// constructors linked to it by a redirection.
List<ModelParameter> _parameters(
  ClassElement element,
  ConstructorElement constructor,
) {
  final linked = [
    ?constructor.redirectedConstructor?.baseElement,
    for (final supertype in element.allSupertypes)
      for (final other in supertype.element.constructors)
        if (other.redirectedConstructor?.baseElement == constructor) other,
  ];
  return [
    for (final (position, parameter) in constructor.formalParameters.indexed)
      ModelParameter(parameter, [
        for (final other in linked)
          for (final (index, candidate) in other.formalParameters.indexed)
            if (parameter.isNamed
                ? candidate.isNamed && candidate.name == parameter.name
                : !candidate.isNamed && index == position)
              candidate,
      ]),
  ];
}

/// The constructors that generated code can call.
Iterable<ConstructorElement> _constructors(ClassElement element) =>
    element.isSealed
    ? [?_plainConstructor(element)]
    : element.constructors.where(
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

/// Whether the `toJson` method of [element] can make its JSON, and the
/// [problem] when there is one that cannot.
({bool hasToJson, String? problem}) _toJsonMethod(ClassElement element) {
  final method =
      element.thisType.lookUpMethod('toJson', element.library) ??
      element.getMethod('toJson');
  if (method == null) return (hasToJson: false, problem: null);

  final problem = method.isStatic
      ? 'it is static'
      : method.formalParameters.any((parameter) => parameter.isRequired)
      ? 'it has required parameters'
      : !_isJson(element, method.returnType)
      ? 'it returns ${method.returnType.getDisplayString()}, not a '
            'Map<String, dynamic>'
      : null;
  return (hasToJson: problem == null, problem: problem);
}

/// Whether a value of [type] can be returned as JSON.
bool _isJson(ClassElement element, DartType type) {
  final types = element.library.typeProvider;
  return element.library.typeSystem.isAssignableTo(
    type,
    types.mapType(types.stringType, types.dynamicType),
  );
}

/// Throws an [InvalidGenerationSourceError] when generated code cannot make the
/// JSON of [element] with [function].
void _checkToJsonFunction(
  ClassElement element,
  ExecutableElement function,
  bool? hasJson,
) {
  final owner = function is MethodElement ? function.enclosingElement : null;
  final name = function is ConstructorElement
      ? function.displayName
      : owner == null
      ? function.name!
      : '${owner.displayName}.${function.name}';
  final annotation = '@FixtureFor(${element.name}, toJson: $name)';

  Never fail(String message) =>
      throw InvalidGenerationSourceError(message, element: element);

  if (hasJson == false) {
    fail(
      '@FixtureFor(${element.name}, hasJson: false, toJson: $name) contradicts '
      'itself: `hasJson: false` leaves the JSON out. Remove one of the two.',
    );
  }
  if (function is ConstructorElement) {
    fail(
      '$annotation cannot use $name, which is a constructor. Pass a public '
      'function that calls it.',
    );
  }
  if (function.isPrivate ||
      owner != null && (owner.name == null || owner.isPrivate)) {
    fail(
      '$annotation cannot call $name, which is private. Pass a public function '
      'that calls it.',
    );
  }

  // A generic function is accepted only when its type parameters have no bound
  // and do not change what it returns: then any call infers them.
  var type = function.type;
  if (type.typeParameters.isNotEmpty) {
    final types = element.library.typeProvider;
    FunctionType instantiate(DartType argument) => function.type.instantiate([
      for (final _ in function.type.typeParameters) argument,
    ]);
    type = instantiate(types.objectQuestionType);
    if (function.type.typeParameters.any((it) => it.bound != null) ||
        type.returnType != instantiate(types.neverType).returnType) {
      fail(
        '$annotation cannot use $name, which is generic. Pass a function '
        'without type parameters that calls it.',
      );
    }
  }

  final parameters = type.formalParameters;
  final positional = parameters.where((parameter) => parameter.isPositional);
  if (positional.isEmpty ||
      positional.skip(1).any((parameter) => parameter.isRequired) ||
      parameters.any((parameter) => parameter.isRequiredNamed) ||
      !element.library.typeSystem.isSubtypeOf(
        element.thisType,
        positional.first.type,
      )) {
    fail(
      '$annotation needs a function that can be called with a ${element.name} '
      'as its only argument.',
    );
  }
  if (!_isJson(element, type.returnType)) {
    fail(
      '$annotation needs a function that returns a Map<String, dynamic>, but '
      '$name returns ${type.returnType.getDisplayString()}.',
    );
  }
}
