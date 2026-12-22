part of 'fixture_factory.dart';

/// Creates the Fixtures of one Model, and their JSON.
///
/// Traits that keep JSON are declared in an extension on this type.
abstract class JsonFixtureFactory<Model> extends FixtureFactory<Model>
    implements JsonFixtureMaker<Model> {
  /// The default JSON definition.
  JsonFixtureDefinition<Model> jsonDefinition();

  /// Creates a JSON definition.
  JsonFixtureDefinition<Model> defineJson(
    JsonFixtureDefinitionBuilder<Model> builder,
  ) =>
      JsonFixtureDefinition._(builder);

  @override
  JsonRedefine<Model> get redefine => JsonRedefine._(this);

  @override
  JsonFixtureFactory<Model> using(Faker faker) =>
      _UsingJsonFixtureFactory(this, faker);

  @override
  List<Map<String, dynamic>> makeJsonArray(int number) {
    final recipe = jsonDefinition();
    return _scope.run(
      (_) => List.generate(
        number,
        (index) => recipe._builder(make(), index),
      ),
    );
  }

  @override
  List<Map<String, dynamic>> makeJsonArrayFromMany(List<Model> objects) {
    final recipe = jsonDefinition();
    return _scope.run(
      (_) => objects
          .map((model) => recipe._builder(model, objects.indexOf(model)))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> makeJsonObject() => makeJsonArray(1).first;

  @override
  Map<String, dynamic> makeJsonObjectFromSingle(Model object) =>
      makeJsonArrayFromMany([object]).first;

  @override
  List<FixtureTuple<Model>> makeManyWithJsonArray(int number) {
    final recipe = jsonDefinition();
    return _scope.run((_) {
      final models = makeMany(number);
      return List.generate(
        number,
        (index) => FixtureTuple(
          object: models[index],
          json: recipe._builder(models[index], index),
        ),
      );
    });
  }

  @override
  FixtureTuple<Model> makeSingleWithJsonObject() =>
      makeManyWithJsonArray(1).first;
}
