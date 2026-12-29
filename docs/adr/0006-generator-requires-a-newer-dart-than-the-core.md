# The generator requires a newer Dart than the core

The core and the annotations support Dart 3.0, like `dart_faker`. The generator requires Dart 3.13, because it follows current versions of `analyzer` and `source_gen`: they are needed to read new syntax such as primary constructors, stable since 3.13. Users on an older Dart can still write Factories by hand.
