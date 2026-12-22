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
    final resolved = <(Model, List<FixtureValue>)>[];

    // Listed Models come first, so that they are never discovered again.
    final names = {for (final model in models) model.name: model.element};
    final pending = Queue<Model>.of(models);
    while (pending.isNotEmpty) {
      final model = pending.removeFirst();
      imports.add(model.element);

      final values = [
        for (final parameter in model.parameters)
          resolveValue(model, parameter),
      ];
      values.forEach(imports.addFor);
      for (final element in values.expand((value) => value.nestedModels)) {
        final known = names[element.name];
        if (known == null) {
          names[element.name!] = element;
          pending.add(readModel(element));
        } else if (known != element) {
          throw _sameName(element);
        }
      }

      resolved.add((model, values));
    }

    final (:values, :marked) = endRecursion(resolved);
    final declarations = StringBuffer();
    for (final (position, (model, _)) in resolved.indexed) {
      declarations
        ..writeln(
          emitFactory(
            model,
            values[position],
            isMarked: marked.contains(model.name),
          ),
        )
        ..writeln(emitFactoryExtension(model))
        ..writeln(emitHaving(model, imports));
    }
    if (values.any((values) => values.any((value) => value.usesSetOf))) {
      declarations.writeln(setOfHelper);
    }
    if (marked.isNotEmpty) declarations.writeln(buildHelper);

    return '// ignore_for_file: type=lint\n\n$imports\n\n$declarations';
  }

  /// The Models of the `@FixtureFor` annotations of [library].
  List<Model> _listedModels(LibraryReader library) {
    final models = <String, Model>{};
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
