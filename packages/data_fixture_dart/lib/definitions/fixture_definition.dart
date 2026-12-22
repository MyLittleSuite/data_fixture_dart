part of '../factories/fixture_factory.dart';

/// Builds one Model from fake values and its Index.
typedef FixtureDefinitionBuilder<Model> = Model Function(
    Faker faker, int index);

/// The default recipe of a Factory: how one Model is built from fake values.
///
/// Create it with `define` and ask the Factory for the Fixtures.
final class FixtureDefinition<Model> {
  FixtureDefinition._(this._builder);

  final FixtureDefinitionBuilder<Model> _builder;
}

/// Creates the Definition of a Factory.
class Define<Model> {
  Define._();

  /// A Definition that does not need the Index.
  ///
  /// Throws an [ArgumentError] when [builder] accepts the Index too.
  FixtureDefinition<Model> call(Model Function(Faker faker) builder) {
    _refuseTheIndex(builder, 'define');
    return indexed((faker, _) => builder(faker));
  }

  /// A Definition that receives the Index too.
  FixtureDefinition<Model> indexed(FixtureDefinitionBuilder<Model> builder) =>
      FixtureDefinition._(builder);
}
