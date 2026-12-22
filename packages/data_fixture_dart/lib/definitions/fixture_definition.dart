import 'package:dart_faker/dart_faker.dart';
import 'package:data_fixture_dart/makers/fixture_maker.dart';
import 'package:data_fixture_dart/src/faker_scope.dart';

/// Type alias for fixture definition.
typedef FixtureDefinitionBuilder<Model> = Model Function(
    Faker faker, int index);

/// This defines a fixture to generate the model.
abstract class FixtureDefinition<Model> implements FixtureMaker<Model> {
  FixtureDefinition(this.definition, this.scope);

  final FixtureDefinitionBuilder<Model> definition;

  /// Decides which Faker the builder receives.
  final FakerScope scope;

  @override
  List<Model> makeMany(int number) => scope.run(
        (faker) => List.generate(
          number,
          (int index) => definition(faker, index),
        ),
      );

  @override
  Model make() => makeMany(1).first;

  /// This definition, drawing from the Faker that [scope] decides.
  FixtureDefinition<Model> withScope(FakerScope scope) =>
      _DerivedFixtureDefinition(definition, scope);

  /// This definition with [change] applied to every Model it builds.
  FixtureDefinition<Model> changed(
    Model Function(Model object, int index) change,
  ) =>
      _DerivedFixtureDefinition(
        (faker, index) => change(definition(faker, index), index),
        scope,
      );
}

class _DerivedFixtureDefinition<Model> extends FixtureDefinition<Model> {
  _DerivedFixtureDefinition(super.definition, super.scope);
}
