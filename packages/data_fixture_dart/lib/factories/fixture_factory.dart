import 'package:dart_faker/dart_faker.dart';
import 'package:data_fixture_dart/makers/fixture_maker.dart';
import 'package:data_fixture_dart/makers/json_fixture_maker.dart';
import 'package:data_fixture_dart/src/faker_scope.dart';

part '../definitions/fixture_definition.dart';
part '../definitions/json_fixture_definition.dart';
part 'derived_fixture_factory.dart';
part 'json_fixture_factory.dart';
part 'redefinition.dart';

/// Refuses a [builder] given to the direct form of [name] when it accepts the
/// Index too, as `(faker, [int index = 0])` of 3.x does: it would compile and
/// always get 0.
void _refuseTheIndex(Function builder, String name) {
  // `Never` asks only for a second parameter that takes an `int`, whatever the
  // type of the first.
  if (builder is Object? Function(Never, int)) {
    throw ArgumentError(
      'This builder also accepts the Index, which $name((value) => ...) never '
      'passes. Use $name.indexed with a required index: '
      '$name.indexed((value, index) => ...). Or remove the parameter.',
    );
  }
}

/// Creates the Fixtures of one Model.
///
/// Traits are declared in an extension on this type.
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

  final FakerScope _rootScope =
      FakerScope(null, (seed) => onSeed?.call(Model, seed));

  /// Decides which Faker this Factory draws from.
  FakerScope get _scope => _rootScope;

  /// The default Definition.
  FixtureDefinition<Model> definition();

  /// Creates a Definition, with `define((faker) => ...)` or
  /// `define.indexed((faker, index) => ...)`.
  Define<Model> get define => Define._();

  /// Redefines this Factory, with `redefine((model) => ...)`,
  /// `redefine.indexed((model, index) => ...)` or
  /// `redefine.sequence(values, (model, value) => ...)`.
  Redefine<Model> get redefine => Redefine._(this);

  /// A Factory that draws from [faker].
  FixtureFactory<Model> using(Faker faker) => _UsingFixtureFactory(this, faker);

  @override
  List<Model> makeMany(int number) {
    final recipe = definition();
    return _scope.run(
      (faker) => List.generate(
        number,
        (index) => recipe._builder(faker, index),
      ),
    );
  }

  @override
  Model make() => makeMany(1).first;
}
