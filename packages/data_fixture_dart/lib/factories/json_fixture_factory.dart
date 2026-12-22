part of 'fixture_factory.dart';

/// Creates the Fixtures of one Model, and their JSON.
///
/// The Model and its JSON receive the same Index. Traits that keep JSON are
/// declared in an extension on this type.
abstract class JsonFixtureFactory<Model> extends FixtureFactory<Model>
    implements JsonFixtureMaker<Model> {
  /// The default JSON definition.
  JsonFixtureDefinition<Model> jsonDefinition();

  /// Creates a JSON definition, with `defineJson((model) => ...)` or
  /// `defineJson.indexed((model, index) => ...)`.
  DefineJson<Model> get defineJson => DefineJson._();

  /// Redefines the Models of this Factory, whose JSON follows, with
  /// `redefine((model) => ...)`, `redefine.indexed((model, index) => ...)` or
  /// `redefine.sequence(values, (model, value) => ...)`.
  @override
  JsonRedefine<Model> get redefine => JsonRedefine._(this);

  /// Redefines only the JSON of this Factory, with
  /// `redefineJson((json) => ...)` or
  /// `redefineJson.indexed((json, index) => ...)`.
  RedefineJson<Model> get redefineJson => RedefineJson._(this);

  @override
  JsonFixtureFactory<Model> using(Faker faker) =>
      _UsingJsonFixtureFactory(this, faker);

  @override
  Map<String, dynamic> makeJson() => makeManyJson(1).first;

  @override
  List<Map<String, dynamic>> makeManyJson(int number) =>
      makeManyWithJson(number).map((fixture) => fixture.$2).toList();

  @override
  (Model, Map<String, dynamic>) makeWithJson() => makeManyWithJson(1).first;

  @override
  List<(Model, Map<String, dynamic>)> makeManyWithJson(int number) {
    final recipe = jsonDefinition();
    return _scope.run((_) {
      final models = makeMany(number);
      return List.generate(
        number,
        (index) => (models[index], recipe._builder(models[index], index)),
      );
    });
  }

  @override
  Map<String, dynamic> makeJsonFrom(Model model) =>
      makeManyJsonFrom([model]).first;

  @override
  List<Map<String, dynamic>> makeManyJsonFrom(List<Model> models) {
    final recipe = jsonDefinition();
    return _scope.run(
      (_) => List.generate(
        models.length,
        (index) => recipe._builder(models[index], index),
      ),
    );
  }
}
