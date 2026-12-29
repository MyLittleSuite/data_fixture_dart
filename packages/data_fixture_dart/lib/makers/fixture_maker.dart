/// Creates Fixtures as Models.
abstract mixin class FixtureMaker<Model> {
  /// [number] new Models, in a growable list.
  List<Model> makeMany(int number);

  /// A new Model.
  Model make();
}
