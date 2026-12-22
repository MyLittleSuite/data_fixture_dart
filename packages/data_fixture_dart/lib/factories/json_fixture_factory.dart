import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:data_fixture_dart/makers/json_fixture_maker.dart';
import 'package:data_fixture_dart/misc/fixture_tuple.dart';
import 'package:data_fixture_dart/src/faker_scope.dart';

/// This class defines the rules to create a JSON Object from a model.
abstract class JsonFixtureFactory<Model> extends FixtureFactory<Model>
    implements JsonFixtureMaker<Model> {
  /// The default JSON model definition.
  JsonFixtureDefinition<Model> jsonDefinition();

  /// Create a new JSON model fixture definition.
  JsonFixtureDefinition<Model> defineJson(
    JsonFixtureDefinitionBuilder<Model> jsonDefinition, {
    FixtureDefinition<Model>? modelDefinition,
  }) =>
      _JsonFixtureDefinition(
        modelDefinition ?? definition(),
        jsonDefinition,
      );

  /// Edit the default JSON fixture definition.
  JsonFixtureDefinition<Model> redefineJson(
    FixtureRedefinitionBuilder<Model> redefinition,
  ) =>
      _JsonFixtureDefinition(
        redefine(redefinition),
        jsonDefinition().jsonDefinition,
      );

  @override
  JsonFixtureFactory<Model> using(Faker faker) =>
      _UsingJsonFixtureFactory(this, faker);

  @override
  List<Map<String, dynamic>> makeJsonArray(int number) =>
      jsonDefinition().makeJsonArray(number);

  @override
  List<Map<String, dynamic>> makeJsonArrayFromMany(List<Model> objects) =>
      jsonDefinition().makeJsonArrayFromMany(objects);

  @override
  Map<String, dynamic> makeJsonObject() => jsonDefinition().makeJsonObject();

  @override
  Map<String, dynamic> makeJsonObjectFromSingle(Model object) =>
      jsonDefinition().makeJsonObjectFromSingle(object);

  @override
  List<FixtureTuple<Model>> makeManyWithJsonArray(int number) =>
      jsonDefinition().makeManyWithJsonArray(number);

  @override
  FixtureTuple<Model> makeSingleWithJsonObject() =>
      jsonDefinition().makeSingleWithJsonObject();
}

class _UsingJsonFixtureFactory<Model> extends JsonFixtureFactory<Model> {
  _UsingJsonFixtureFactory(this._source, Faker faker)
      : _fakerScope = FakerScope(faker);

  final JsonFixtureFactory<Model> _source;
  final FakerScope _fakerScope;

  @override
  FixtureDefinition<Model> definition() =>
      _source.definition().withScope(_fakerScope);

  @override
  JsonFixtureDefinition<Model> jsonDefinition() =>
      defineJson(_source.jsonDefinition().jsonDefinition);
}

class _JsonFixtureDefinition<Model> extends JsonFixtureDefinition<Model> {
  _JsonFixtureDefinition(
    FixtureDefinition<Model> fixtureDefinition,
    JsonFixtureDefinitionBuilder<Model> jsonDefinition,
  ) : super(fixtureDefinition, jsonDefinition);
}
