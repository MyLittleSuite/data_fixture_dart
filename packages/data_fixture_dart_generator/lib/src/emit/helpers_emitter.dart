/// What generated code writes to reach the Generated factory of the Model
/// named [name].
String factoryAccess(String name) => '${name}Fixture.factory()';

/// The name of the helper that fills a set.
const setOfName = r'_$setOf';

/// The name of the set of the Models being built.
const buildingName = r'_$building';

/// The name of the helper that marks a Model as being built.
const buildName = r'_$build';

/// The helper that fills a set with exactly the asked number of elements,
/// drawing again for the duplicates. It gives up after many draws in a row that
/// add nothing, since the type has too few values.
const setOfHelper =
    '''
Set<E> $setOfName<E>(int length, List<E> Function(int missing) draw) {
  final set = <E>{};
  var draws = 0;
  while (set.length < length) {
    final before = set.length;
    set.addAll(draw(length - before));
    draws = set.length == before ? draws + 1 : 0;
    if (draws == 1000) {
      throw StateError('Cannot find \$length different elements for a set.');
    }
  }
  return set;
}
''';

/// The helper that remembers which Models are being built, so that a recursive
/// Model ends. Builders are synchronous, and the mark is removed even when a
/// build throws.
const buildHelper =
    '''
final $buildingName = <Type>{};

T $buildName<T>(T Function() build) {
  final isFirst = $buildingName.add(T);
  try {
    return build();
  } finally {
    if (isFirst) $buildingName.remove(T);
  }
}
''';
