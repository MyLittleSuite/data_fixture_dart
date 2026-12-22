part of '../factories/fixture_factory.dart';

/// Turns a Model into its JSON.
typedef JsonFixtureDefinitionBuilder<Model> = Map<String, dynamic>
    Function(Model object, [int index]);

/// The recipe that turns a Model into its JSON.
///
/// Create it with `defineJson` and ask the Factory for the JSON.
final class JsonFixtureDefinition<Model> {
  JsonFixtureDefinition._(this._builder);

  final JsonFixtureDefinitionBuilder<Model> _builder;
}
