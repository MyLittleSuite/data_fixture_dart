import 'package:data_fixture_dart/makers/fixture_maker.dart';

/// Creates Fixtures as Models and as JSON.
abstract class JsonFixtureMaker<Model> extends FixtureMaker<Model> {
  /// The JSON of a new Model.
  Map<String, dynamic> makeJson();

  /// The JSON of [number] new Models, in a growable list.
  List<Map<String, dynamic>> makeManyJson(int number);

  /// A new Model with its JSON.
  (Model, Map<String, dynamic>) makeWithJson();

  /// [number] new Models, each with its JSON, in a growable list.
  List<(Model, Map<String, dynamic>)> makeManyWithJson(int number);

  /// The JSON of [model], which already exists: the changes of `redefineJson`
  /// apply to it, those of `redefine` do not.
  Map<String, dynamic> makeJsonFrom(Model model);

  /// The JSON of [models], which already exist, each with its position in the
  /// list as Index. The changes of `redefineJson` apply, those of `redefine` do
  /// not.
  List<Map<String, dynamic>> makeManyJsonFrom(List<Model> models);
}
