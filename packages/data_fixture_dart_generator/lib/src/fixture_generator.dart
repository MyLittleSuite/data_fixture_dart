import 'dart:collection';

import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:source_gen/source_gen.dart';

import 'emit/extension_emitter.dart';
import 'emit/factory_emitter.dart';
import 'emit/having_emitter.dart';
import 'emit/helpers_emitter.dart';
import 'imports.dart';
import 'model.dart';
import 'model_reader.dart';
import 'recursion.dart';
import 'values/fake_annotation.dart';
import 'values/value_resolver.dart';

const _fixtureFor = TypeChecker.typeNamed(
  FixtureFor,
  inPackage: 'data_fixture_dart_annotations',
);

/// Writes the Factories of the Models that a library lists with `@FixtureFor`,
/// and of the Models nested in them.
class FixtureGenerator extends Generator {
  @override
  String? generate(LibraryReader library, BuildStep buildStep) {
    final models = _listedModels(library);
    if (models.isEmpty) return null;

    final imports = Imports(
      buildStep.inputId,
      library.element.typeProvider.objectType.element.library,
    );

    // Listed Models come first, so that they are never discovered again.
    final found = <String, Declaration>{
      for (final model in models) model.name: model,
    };
    final values = <Model, List<FixtureValue>>{};
    final pending = Queue<Declaration>.of(models);

    void discover(ClassElement element) {
      final known = found[element.name];
      if (known == null) {
        final model = readModel(element);
        found[element.name!] = model;
        pending.add(model);
      } else if (known.element != element) {
        throw _sameName(element);
      }
    }

    void resolve(Model model) {
      final resolved = [
        for (final parameter in model.parameters)
          resolveValue(model, parameter),
      ];
      values[model] = resolved;
      resolved.forEach(imports.addFor);
      resolved.expand((value) => value.nestedModels).forEach(discover);
    }

    while (pending.isNotEmpty) {
      final model = pending.removeFirst();
      rejectNever(model.element);
      imports.add(model.element);
      if (model.toJsonFunction case final function?) {
        imports.addFunction(function);
      }
      switch (model) {
        case Model():
          resolve(model);
        case SealedDeclaration():
          model.subtypes.forEach(discover);
          model.enums.forEach(imports.add);
          model.redirectedCases.forEach(resolve);
      }
    }

    final recursion = endRecursion(found, values);

    List<Declaration> subtypesOf(SealedDeclaration model) => [
      for (final element in model.subtypes) found[element.name]!,
    ];

    // A sealed Factory gives JSON with a `toJson` function, or when it can for
    // every subtype.
    bool hasJson(Declaration model) => switch (model) {
      Model() => model.hasJson,
      SealedDeclaration(askedJson: false) => false,
      SealedDeclaration(toJsonFunction: _?) => true,
      SealedDeclaration() =>
        subtypesOf(model).every(hasJson) &&
            (model.hasToJson ||
                model.isComplete &&
                    model.enums.isEmpty &&
                    model.redirectedCases.isEmpty),
    };

    // The Models that a sealed Factory creates.
    final picked = <ClassElement>{
      for (final model in found.values)
        if (model is SealedDeclaration) ...model.subtypes,
    };

    final declarations = StringBuffer();
    String factoryOf(Model model) => emitFactory(
      model,
      recursion.values[model]!,
      isMarked: recursion.marked.contains(model.name),
      isSubtype: model.redirectedCase == null && picked.contains(model.element),
    );
    for (final model in found.values) {
      switch (model) {
        case Model():
          declarations
            ..writeln(factoryOf(model))
            ..writeln(emitFactoryExtension(model, hasJson: model.hasJson))
            ..writeln(emitHaving(model, imports));
        case SealedDeclaration():
          final json = hasJson(model);
          if (model.askedJson == true && !json) {
            throw InvalidGenerationSourceError(
              '@FixtureFor(${model.name}, hasJson: true) needs JSON for every '
              'subtype of ${model.name}, or a `toJson:` function that takes a '
              '${model.name}.',
              element: model.element,
            );
          }
          declarations
            ..writeln(
              emitSealedFactory(
                model,
                hasJson: json,
                subtypes: subtypesOf(model),
                isMarked: recursion.marked.contains(model.name),
                ranks: recursion.ranks,
              ),
            )
            ..writeln(
              emitFactoryExtension(
                model,
                hasJson: json,
                redirectedCases: model.redirectedCases,
              ),
            )
            ..writeln(emitNoHaving(model));
          for (final redirectedCase in model.redirectedCases) {
            declarations.writeln(factoryOf(redirectedCase));
            log.warning(
              '${model.name}Fixture.${redirectedCase.redirectedCase}() gets no `having`: it '
              'builds a private subtype of ${model.name}.',
            );
          }
      }
    }
    if (recursion.values.values.any(
      (values) => values.any((value) => value.usesSetOf),
    )) {
      declarations.writeln(setOfHelper);
    }
    if (recursion.marked.isNotEmpty) declarations.writeln(buildHelper);

    return '// ignore_for_file: type=lint\n\n'
        '${imports.resolve('$declarations')}';
  }

  /// The Models of the `@FixtureFor` annotations of [library].
  List<Declaration> _listedModels(LibraryReader library) {
    final models = <String, Declaration>{};
    for (final annotated in library.allElements) {
      for (final annotation in _fixtureFor.annotationsOf(annotated)) {
        final reader = ConstantReader(annotation);
        final type = reader.read('modelType').typeValue;
        final element = type.element;
        if (element is! ClassElement) {
          throw InvalidGenerationSourceError(
            '@FixtureFor needs a class, not ${type.getDisplayString()}.',
            element: annotated,
          );
        }

        final model = readModel(
          element,
          constructorName: reader.peek('constructor')?.stringValue,
          hasJson: reader.peek('hasJson')?.boolValue,
          toJson: reader.peek('toJson')?.objectValue.toFunctionValue(),
        );
        final previous = models[model.name];
        if (previous != null) {
          throw previous.element == element
              ? InvalidGenerationSourceError(
                  '${model.name} is listed twice with @FixtureFor.',
                  element: annotated,
                )
              : _sameName(element);
        }
        models[model.name] = model;
      }
    }
    return models.values.toList();
  }

  InvalidGenerationSourceError _sameName(ClassElement element) =>
      InvalidGenerationSourceError(
        'Two Models are named ${element.name}: their Factories would clash. '
        'List one of them in another file.',
        element: element,
      );
}
