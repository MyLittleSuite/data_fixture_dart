import 'package:data_fixture_dart/definitions/fixture_definition.dart';
import 'package:data_fixture_dart/makers/json_fixture_maker.dart';
import 'package:data_fixture_dart/misc/fixture_tuple.dart';

/// Type alias for JSON fixture definition.
typedef JsonFixtureDefinitionBuilder<Model> = Map<String, dynamic>
    Function(Model object, [int index]);

/// It defines a fixture to generate the model and the associated JSON.
abstract class JsonFixtureDefinition<Model> extends JsonFixtureMaker<Model> {
  final FixtureDefinition<Model> fixtureDefinition;
  final JsonFixtureDefinitionBuilder<Model> jsonDefinition;

  JsonFixtureDefinition(this.fixtureDefinition, this.jsonDefinition);

  @override
  List<Map<String, dynamic>> makeJsonArray(int number) =>
      fixtureDefinition.scope.run(
        (_) => List.generate(
          number,
          (int index) => jsonDefinition(fixtureDefinition.make(), index),
        ),
      );

  @override
  List<Map<String, dynamic>> makeJsonArrayFromMany(List<Model> objects) =>
      fixtureDefinition.scope.run(
        (_) => objects
            .map((Model model) => jsonDefinition(model, objects.indexOf(model)))
            .toList(),
      );

  @override
  Map<String, dynamic> makeJsonObject() => makeJsonArray(1).first;

  @override
  Map<String, dynamic> makeJsonObjectFromSingle(Model object) {
    assert(object != null);
    return makeJsonArrayFromMany([object]).first;
  }

  @override
  List<FixtureTuple<Model>> makeManyWithJsonArray(int number) =>
      fixtureDefinition.scope.run(
        (_) => fixtureDefinition
            .makeMany(number)
            .asMap()
            .entries
            .map((MapEntry<int, Model> entry) => FixtureTuple(
                  object: entry.value,
                  json: jsonDefinition(entry.value, entry.key),
                ))
            .toList(),
      );

  @override
  FixtureTuple<Model> makeSingleWithJsonObject() =>
      makeManyWithJsonArray(1).first;

  @override
  List<Model> makeMany(int number) => fixtureDefinition.makeMany(number);

  @override
  Model make() => fixtureDefinition.make();
}
