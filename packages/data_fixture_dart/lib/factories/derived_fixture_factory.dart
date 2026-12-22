part of 'fixture_factory.dart';

// The Factories made from another one, which they keep as their source.

/// [FixtureFactory.using]: the recipe of the source, with another Faker.
mixin _Using<Model> on FixtureFactory<Model> {
  FixtureFactory<Model> get _source;

  @override
  FixtureDefinition<Model> definition() => _source.definition();
}

/// A Redefinition: a change on top of the source, whose Faker it shares.
mixin _Redefined<Model> on FixtureFactory<Model> {
  FixtureFactory<Model> get _source;

  _Change<Model> get _change;

  @override
  FakerScope get _scope => _source._scope;

  @override
  FixtureDefinition<Model> definition() {
    final source = _source.definition();
    return FixtureDefinition._(
      (faker, index) => _change(source._builder(faker, index), index),
    );
  }
}

class _UsingFixtureFactory<Model> extends FixtureFactory<Model>
    with _Using<Model> {
  _UsingFixtureFactory(this._source, Faker faker) : _scope = FakerScope(faker);

  @override
  final FixtureFactory<Model> _source;

  @override
  final FakerScope _scope;
}

class _UsingJsonFixtureFactory<Model> extends JsonFixtureFactory<Model>
    with _Using<Model> {
  _UsingJsonFixtureFactory(this._source, Faker faker)
      : _scope = FakerScope(faker);

  @override
  final JsonFixtureFactory<Model> _source;

  @override
  final FakerScope _scope;

  @override
  JsonFixtureDefinition<Model> jsonDefinition() => _source.jsonDefinition();
}

class _RedefinedFixtureFactory<Model> extends FixtureFactory<Model>
    with _Redefined<Model> {
  _RedefinedFixtureFactory(this._source, this._change);

  @override
  final FixtureFactory<Model> _source;

  @override
  final _Change<Model> _change;
}

class _RedefinedJsonFixtureFactory<Model> extends JsonFixtureFactory<Model>
    with _Redefined<Model> {
  _RedefinedJsonFixtureFactory(this._source, this._change);

  @override
  final JsonFixtureFactory<Model> _source;

  @override
  final _Change<Model> _change;

  @override
  JsonFixtureDefinition<Model> jsonDefinition() => _source.jsonDefinition();
}

/// A Redefinition of the JSON only: the Models are those of the source, whose
/// Faker it shares.
class _JsonRedefinedFixtureFactory<Model> extends JsonFixtureFactory<Model> {
  _JsonRedefinedFixtureFactory(this._source, this._change);

  final JsonFixtureFactory<Model> _source;

  final _JsonChange _change;

  @override
  FakerScope get _scope => _source._scope;

  @override
  FixtureDefinition<Model> definition() => _source.definition();

  @override
  JsonFixtureDefinition<Model> jsonDefinition() {
    final source = _source.jsonDefinition();
    return JsonFixtureDefinition._(
      // A copy, which the change can edit even if the source gives a constant
      // or typed map.
      (model, index) => _change(
        Map<String, dynamic>.of(source._builder(model, index)),
        index,
      ),
    );
  }
}
