import 'package:dart_faker/dart_faker.dart';

/// Decides which Faker a Factory draws from.
class FakerScope {
  FakerScope([this._chosen, this._onCreate]);

  /// The Faker set with `using`.
  final Faker? _chosen;

  /// Told the Seed of the Faker that this Root factory creates.
  final void Function(int seed)? _onCreate;

  /// The Faker of this Root factory, created on first use and kept.
  Faker? _own;

  /// The Faker of the build in progress.
  static Faker? _current;

  Faker _create() {
    // Kept before the report, so that an observer cannot make it run again.
    final faker = _own = Faker();
    _onCreate?.call(faker.seed!);
    return faker;
  }

  /// Runs [build], so that the Nested factories it calls inherit its Faker.
  R run<R>(R Function(Faker faker) build) {
    final inherited = _current;
    final faker = _chosen ?? inherited ?? (_own ?? _create());
    _current = faker;
    try {
      return build(faker);
    } finally {
      _current = inherited;
    }
  }
}
