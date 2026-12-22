import 'dart:math';

import 'package:source_gen/source_gen.dart';

import 'emit/helpers_emitter.dart';
import 'imports.dart';
import 'model.dart';
import 'values/fixture_value.dart';

/// The Models of a generated file made to end when they are recursive.
///
/// A field that leads back to its own Model is cut while one of its Models is
/// being built, and a sealed Model that is already being built picks a subtype
/// that ends soonest. Which Models are being built is known only while
/// building, so the checks are in the generated code. [marked] are the Models
/// that they ask about.
///
/// [ranks] tell, for each declaration, how many Models deep it must go to end.
///
/// Throws an [InvalidGenerationSourceError] that names the Models of a cycle
/// that nothing can end.
({
  Map<Model, List<FixtureValue>> values,
  Set<String> marked,
  Map<String, int> ranks,
})
endRecursion(
  Map<String, Declaration> declarations,
  Map<Model, List<FixtureValue>> values,
) {
  final nodes = <String, Declaration>{
    for (final declaration in declarations.values) ...{
      declaration.id: declaration,
      if (declaration is SealedDeclaration)
        for (final redirectedCase in declaration.redirectedCases)
          redirectedCase.id: redirectedCase,
    },
  };
  // What a Model always needs, and what a sealed Model can be.
  List<String> required(Model model) => [
    for (final value in values[model]!)
      if (value.whenCut == null)
        for (final nested in value.nestedModels) nested.name!,
  ];
  List<String> alternatives(SealedDeclaration model) => [
    for (final element in model.subtypes) element.name!,
    for (final redirectedCase in model.redirectedCases) redirectedCase.id,
  ];

  final ranks = _ranks(nodes, required, alternatives);

  for (final id in nodes.keys) {
    if (!ranks.containsKey(id)) {
      _neverEnds(id, nodes, ranks, required, alternatives);
    }
  }

  final edges = {
    for (final node in nodes.values)
      node.id: switch (node) {
        Model() => {
          for (final value in values[node]!)
            for (final nested in value.nestedModels) nested.name!,
        },
        SealedDeclaration() => alternatives(node).toSet(),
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

  final marked = <String>{
    for (final node in nodes.values)
      if (node is SealedDeclaration &&
          alternatives(node).any((id) => reaches(id, node.name)))
        node.name,
  };
  FixtureValue guard(Model model, FixtureValue value) {
    final whenCut = value.whenCut;
    final back = [
      for (final nested in value.nestedModels)
        if (reaches(nested.name!, model.name)) nested,
    ];
    if (whenCut == null || back.isEmpty) return value;

    marked.addAll(back.map((nested) => nested.name!));
    final isBuilding = back
        .map((nested) => '$buildingName.contains(${typeRef(nested)})')
        .toSet()
        .join(' || ');
    return value.wrap('$isBuilding ? $whenCut : ${value.code}');
  }

  return (
    values: {
      for (final MapEntry(key: model, value: list) in values.entries)
        model: [for (final value in list) guard(model, value)],
    },
    marked: marked,
    ranks: ranks,
  );
}

/// The rank of the declarations that can end: 0 for a Model that needs no
/// other, one more than the deepest it needs for the others, and one more than
/// its shallowest subtype for a sealed Model.
Map<String, int> _ranks(
  Map<String, Declaration> nodes,
  List<String> Function(Model model) required,
  List<String> Function(SealedDeclaration model) alternatives,
) {
  final ranks = <String, int>{};
  var found = <String, int>{};
  do {
    found = {};
    for (final MapEntry(key: id, value: node) in nodes.entries) {
      if (ranks.containsKey(id)) continue;
      switch (node) {
        case Model():
          final needed = required(node);
          if (needed.every(ranks.containsKey)) {
            found[id] = needed.fold(0, (rank, id) => max(rank, ranks[id]! + 1));
          }
        case SealedDeclaration():
          final ends = [
            // An enum is a subtype that needs nothing.
            if (node.enums.isNotEmpty) 0,
            for (final id in alternatives(node)) ?ranks[id],
          ];
          if (ends.isNotEmpty) found[id] = ends.reduce(min) + 1;
      }
    }
    ranks.addAll(found);
  } while (found.isNotEmpty);
  return ranks;
}

/// Throws the error of [start], which cannot end, naming the cycle it leads to.
Never _neverEnds(
  String start,
  Map<String, Declaration> nodes,
  Map<String, int> ranks,
  List<String> Function(Model model) required,
  List<String> Function(SealedDeclaration model) alternatives,
) {
  final path = [start];
  while (true) {
    final next = switch (nodes[path.last]!) {
      final Model model => required(model),
      final SealedDeclaration model => alternatives(model),
    }.firstWhere((id) => !ranks.containsKey(id));
    final from = path.indexOf(next);
    path.add(next);
    if (from < 0) continue;

    final cycle = path.skip(from).toList();
    final sealed = cycle.any((id) => nodes[id] is SealedDeclaration);
    throw InvalidGenerationSourceError(
      'Cannot generate a recursive Model that never ends: '
      '${cycle.join(' -> ').replaceAll(r'$', '.')}. Make one of the fields '
      'between them nullable or a collection'
      '${sealed ? ', or add a subtype that ends' : ''}.',
      element: nodes[next]!.element,
    );
  }
}
