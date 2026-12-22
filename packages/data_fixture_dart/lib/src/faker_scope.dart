import 'package:dart_faker/dart_faker.dart';

/// Decides which Faker a Factory draws from.
class FakerScope {
  FakerScope([this._chosen]);

  /// The Faker set with `using`.
  final Faker? _chosen;

  /// The Faker of this Root factory, created on first use and kept.
  Faker? _own;

  /// The Faker of the build in progress.
  static Faker? _current;

  /// Runs [build], so that the Nested factories it calls inherit its Faker.
  R run<R>(R Function(Faker faker) build) {
    final inherited = _current;
    final faker = _chosen ?? inherited ?? (_own ??= Faker());
    _current = faker;
    try {
      return build(faker);
    } finally {
      _current = inherited;
    }
  }
}
