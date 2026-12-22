import 'dart:collection';

import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:source_gen/source_gen.dart';

import 'emit/extension_emitter.dart';
import 'emit/factory_emitter.dart';
import 'emit/having_emitter.dart';
import 'imports.dart';
import 'model.dart';
import 'model_reader.dart';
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

    final imports = Imports(buildStep.inputId);

    // Listed Models come first, so that they are never discovered again.
    final found = <String, Declaration>{
      for (final model in models) model.name: model,
    };
    final values = <Declaration, List<FixtureValue>>{};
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
      imports.add(model.element);
      switch (model) {
        case Model():
          resolve(model);
        case SealedModel():
          model.subtypes.forEach(discover);
          model.enums.forEach(imports.add);
          model.variants.forEach(resolve);
      }
    }

    // A sealed Factory gives JSON when it can for every subtype.
    bool hasJson(Declaration model) => switch (model) {
      Model() => model.hasJson,
      SealedModel(askedJson: false) => false,
      SealedModel() =>
        model.subtypes.every((element) => hasJson(found[element.name]!)) &&
            (model.hasToJson ||
                model.isComplete &&
                    model.enums.isEmpty &&
                    model.variants.isEmpty),
    };

    // The Models that a sealed Factory builds.
    final picked = <ClassElement>{
      for (final model in found.values)
        if (model is SealedModel) ...model.subtypes,
    };

    final declarations = StringBuffer();
    for (final model in found.values) {
      switch (model) {
        case Model():
          declarations
            ..writeln(
              emitFactory(
                model,
                values[model]!,
                isSubtype: picked.contains(model.element),
              ),
            )
            ..writeln(emitFactoryExtension(model, hasJson: model.hasJson))
            ..writeln(emitHaving(model, imports));
        case SealedModel():
          final json = hasJson(model);
          if (model.askedJson == true && !json) {
            throw InvalidGenerationSourceError(
              '@FixtureFor(${model.name}, hasJson: true) needs JSON for every '
              'subtype of ${model.name}.',
              element: model.element,
            );
          }
          declarations
            ..writeln(
              emitSealedFactory(
                model,
                hasJson: json,
                subtypes: [
                  for (final element in model.subtypes) found[element.name]!,
                ],
              ),
            )
            ..writeln(
              emitFactoryExtension(
                model,
                hasJson: json,
                variants: model.variants,
              ),
            );
          for (final variant in model.variants) {
            declarations.writeln(emitFactory(variant, values[variant]!));
            log.warning(
              '${model.name}Fixture.${variant.variant}() gets no `having`: it '
              'builds a private subtype of ${model.name}.',
            );
          }
      }
    }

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
