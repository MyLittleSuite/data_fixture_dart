part of 'fixture_factory.dart';

/// A change applied to a built Model, which receives its Index.
typedef _Change<Model> = Model Function(Model model, int index);

/// Redefines a Factory. Every form returns a new Factory and leaves the one it
/// is called on unchanged.
class Redefine<Model> {
  Redefine._(this._source);

  final FixtureFactory<Model> _source;

  /// Changes every Model.
  ///
  /// Throws an [ArgumentError] when [change] accepts the Index too.
  FixtureFactory<Model> call(Model Function(Model model) change) {
    _refuseTheIndex(change, 'redefine');
    return indexed((model, _) => change(model));
  }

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
  JsonFixtureFactory<Model> call(Model Function(Model model) change) {
    _refuseTheIndex(change, 'redefine');
    return indexed((model, _) => change(model));
  }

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

/// A change applied to the JSON of a Model, which receives its Index.
typedef _JsonChange = Map<String, dynamic> Function(
    Map<String, dynamic> json, int index);

/// Redefines the JSON of a Factory and leaves its Models as they are.
///
/// The change receives a copy of the JSON, which it may edit and return. The
/// maps and lists nested in it are not copied.
class RedefineJson<Model> {
  RedefineJson._(this._source);

  final JsonFixtureFactory<Model> _source;

  /// Changes every JSON.
  ///
  /// Throws an [ArgumentError] when [change] accepts the Index too.
  JsonFixtureFactory<Model> call(
    Map<String, dynamic> Function(Map<String, dynamic> json) change,
  ) {
    _refuseTheIndex(change, 'redefineJson');
    return indexed((json, _) => change(json));
  }

  /// Changes every JSON, knowing its Index.
  JsonFixtureFactory<Model> indexed(
    Map<String, dynamic> Function(Map<String, dynamic> json, int index) change,
  ) =>
      _JsonRedefinedFixtureFactory(_source, change);
}
