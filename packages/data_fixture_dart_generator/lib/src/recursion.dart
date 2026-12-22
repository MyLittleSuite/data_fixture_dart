import 'package:source_gen/source_gen.dart';

import 'emit/helpers_emitter.dart';
import 'model.dart';
import 'values/fixture_value.dart';

/// The Models of a generated file, with the values of their parameters, made to
/// end when they are recursive.
///
/// A field that leads back to its own Model is cut while one of its Models is
/// being built: which ones are is known only while building, so the check is in
/// the generated code. [marked] are the Models that it asks about.
///
/// Throws an [InvalidGenerationSourceError] that names the Models of a cycle
/// that no field can cut.
({List<List<FixtureValue>> values, Set<String> marked}) endRecursion(
  List<(Model, List<FixtureValue>)> models,
) {
  _checkRequired(models);

  final edges = {
    for (final (model, values) in models)
      model.name: {
        for (final value in values)
          for (final nested in value.nestedModels) nested.name!,
      },
  };
  bool reaches(String from, String to) {
    final seen = <String>{};
    final pending = [from];
    while (pending.isNotEmpty) {
      final name = pending.removeLast();
      if (name == to) return true;
      if (seen.add(name)) pending.addAll(edges[name] ?? const {});
    }
    return false;
  }

  final marked = <String>{};
  FixtureValue guard(Model model, FixtureValue value) {
    final whenCut = value.whenCut;
    final back = {
      for (final nested in value.nestedModels)
        if (reaches(nested.name!, model.name)) nested.name!,
    };
    if (whenCut == null || back.isEmpty) return value;

    marked.addAll(back);
    final isBuilding = back
        .map((name) => '$buildingName.contains($name)')
        .join(' || ');
    return value.wrap('$isBuilding ? $whenCut : ${value.code}');
  }

  return (
    values: [
      for (final (model, values) in models)
        [for (final value in values) guard(model, value)],
    ],
    marked: marked,
  );
}

/// Throws when some Models always need each other.
void _checkRequired(List<(Model, List<FixtureValue>)> models) {
  final byName = {for (final (model, values) in models) model.name: values};
  final modelsByName = {for (final (model, _) in models) model.name: model};
  final done = <String>{};
  final path = <String>[];

  void visit(String name) {
    final start = path.indexOf(name);
    if (start >= 0) {
      throw InvalidGenerationSourceError(
        'Cannot generate a recursive Model that never ends: '
        '${[...path.skip(start), name].join(' -> ')}. Make one of the fields '
        'between them nullable or a collection.',
        element: modelsByName[name]!.element,
      );
    }
    if (done.contains(name)) return;

    path.add(name);
    for (final value in byName[name]!) {
      if (value.whenCut != null) continue;
      for (final nested in value.nestedModels) {
        visit(nested.name!);
      }
    }
    path.removeLast();
    done.add(name);
  }

  byName.keys.forEach(visit);
}
