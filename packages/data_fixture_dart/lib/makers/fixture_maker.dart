/// This class define a fixture maker.
abstract mixin class FixtureMaker<Model> {
  /// Create a list of models.
  List<Model> makeMany(int number, {bool growableList = false});

  /// Create a single model.
  Model makeSingle();
}
