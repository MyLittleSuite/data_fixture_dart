part of '../factories/fixture_factory.dart';

/// Turns a Model into its JSON, knowing its Index.
typedef JsonFixtureDefinitionBuilder<Model> = Map<String, dynamic> Function(
    Model model, int index);

/// The recipe that turns a Model into its JSON.
///
/// Create it with `defineJson` and ask the Factory for the JSON.
final class JsonFixtureDefinition<Model> {
  JsonFixtureDefinition._(this._builder);

  final JsonFixtureDefinitionBuilder<Model> _builder;
}

/// Creates the JSON definition of a Factory.
class DefineJson<Model> {
  DefineJson._();

  /// A JSON definition that does not need the Index.
  ///
  /// Throws an [ArgumentError] when [builder] accepts the Index too.
  JsonFixtureDefinition<Model> call(
    Map<String, dynamic> Function(Model model) builder,
  ) {
    _refuseTheIndex(builder, 'defineJson');
    return indexed((model, _) => builder(model));
  }

  /// A JSON definition that receives the Index too.
  JsonFixtureDefinition<Model> indexed(
    JsonFixtureDefinitionBuilder<Model> builder,
  ) =>
      JsonFixtureDefinition._(builder);
}
