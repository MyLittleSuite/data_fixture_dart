part of 'fixture_factory.dart';

/// A change applied to a built Model, which receives its Index.
typedef _Change<Model> = Model Function(Model model, int index);

/// Redefines a Factory. Every form returns a new Factory and leaves the one it
/// is called on unchanged.
class Redefine<Model> {
  Redefine._(this._source);

  final FixtureFactory<Model> _source;

  /// Changes every Model.
  FixtureFactory<Model> call(Model Function(Model model) change) =>
      indexed((model, _) => change(model));

  /// Changes every Model, knowing its Index.
  FixtureFactory<Model> indexed(
    Model Function(Model model, int index) change,
  ) =>
      _RedefinedFixtureFactory(_source, change);

  /// Changes every Model with the next of [values], starting over when they
  /// end.
  ///
  /// Throws an [ArgumentError] when [values] is empty.
  FixtureFactory<Model> sequence<V>(
    List<V> values,
    Model Function(Model model, V value) change,
  ) =>
      indexed(_inTurn(values, change));

  static _Change<Model> _inTurn<Model, V>(
    List<V> values,
    Model Function(Model model, V value) change,
  ) {
    if (values.isEmpty) {
      throw ArgumentError.value(values, 'values', 'A Sequence needs a value');
    }
    final sequence = List<V>.of(values);
    return (model, index) => change(model, sequence[index % sequence.length]);
  }
}

/// Redefines a JSON Factory: every form keeps its JSON.
class JsonRedefine<Model> extends Redefine<Model> {
  JsonRedefine._(JsonFixtureFactory<Model> super.source) : super._();

  @override
  JsonFixtureFactory<Model> call(Model Function(Model model) change) =>
      indexed((model, _) => change(model));

  @override
  JsonFixtureFactory<Model> indexed(
    Model Function(Model model, int index) change,
  ) =>
      _RedefinedJsonFixtureFactory(
        _source as JsonFixtureFactory<Model>,
        change,
      );

  @override
  JsonFixtureFactory<Model> sequence<V>(
    List<V> values,
    Model Function(Model model, V value) change,
  ) =>
      indexed(Redefine._inTurn(values, change));
}
