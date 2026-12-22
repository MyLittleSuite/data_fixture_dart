import 'package:dart_faker/dart_faker.dart';
import 'package:data_fixture_dart/definitions/fixture_definition.dart';
import 'package:data_fixture_dart/makers/fixture_maker.dart';
import 'package:data_fixture_dart/src/faker_scope.dart';

/// Type alias for fixture redefinition.
typedef FixtureRedefinitionBuilder<Model> = Model Function(Model object,
    [int i]);

/// This abstract class specifies the definitions to create an object.
abstract mixin class FixtureFactory<Model> implements FixtureMaker<Model> {
  /// Called with the Model type and the Seed when a Root factory creates its
  /// Faker, so that a failed test can be replayed with `using`:
  ///
  /// ```dart
  /// FixtureFactory.onSeed =
  ///     (model, seed) => printOnFailure('$model: seed $seed');
  /// ```
  ///
  /// It is not called for Nested factories, nor for a Faker passed to `using`.
  static void Function(Type model, int seed)? onSeed;

  final FakerScope _scope =
      FakerScope(null, (seed) => onSeed?.call(Model, seed));

  /// The default model definition.
  FixtureDefinition<Model> definition();

  /// Create a new model fixture definition, with `define((faker) => ...)` or
  /// `define.indexed((faker, index) => ...)`.
  Define<Model> get define => Define._(_scope);

  /// Edit the default fixture definition.
  FixtureDefinition<Model> redefine(
    FixtureRedefinitionBuilder<Model> redefinition,
  ) =>
      definition().changed(redefinition);

  /// A Factory that draws from [faker].
  FixtureFactory<Model> using(Faker faker) => _UsingFixtureFactory(this, faker);

  @override
  List<Model> makeMany(int number) => definition().makeMany(number);

  @override
  Model make() => definition().make();
}

/// Creates the definition of a Factory.
class Define<Model> {
  Define._(this._scope);

  final FakerScope _scope;

  /// A definition that does not need the Index.
  FixtureDefinition<Model> call(Model Function(Faker faker) builder) =>
      indexed((faker, _) => builder(faker));

  /// A definition that receives the Index too.
  FixtureDefinition<Model> indexed(FixtureDefinitionBuilder<Model> builder) =>
      _FixtureDefinitionImpl(builder, _scope);
}

class _UsingFixtureFactory<Model> extends FixtureFactory<Model> {
  _UsingFixtureFactory(this._source, Faker faker)
      : _fakerScope = FakerScope(faker);

  final FixtureFactory<Model> _source;
  final FakerScope _fakerScope;

  @override
  FixtureDefinition<Model> definition() =>
      _source.definition().withScope(_fakerScope);
}

class _FixtureDefinitionImpl<Model> extends FixtureDefinition<Model> {
  _FixtureDefinitionImpl(super.definition, super.scope);
}
