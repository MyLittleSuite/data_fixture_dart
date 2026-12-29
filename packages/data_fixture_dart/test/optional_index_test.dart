import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:test/test.dart';

class _Factory extends JsonFixtureFactory<String> {
  _Factory({this.definitionOf, this.jsonDefinitionOf});

  final FixtureDefinition<String> Function(Define<String> define)? definitionOf;

  final JsonFixtureDefinition<String> Function(DefineJson<String> defineJson)?
      jsonDefinitionOf;

  @override
  FixtureDefinition<String> definition() =>
      definitionOf?.call(define) ?? define((_) => 'a');

  @override
  JsonFixtureDefinition<String> jsonDefinition() =>
      jsonDefinitionOf?.call(defineJson) ??
      defineJson((value) => {'value': value});
}

/// An error that sends to the `indexed` form of [call].
Matcher _refusesTheIndex(String call) => throwsA(
      isA<ArgumentError>().having(
        (error) => '${error.message}',
        'message',
        allOf(contains('$call.indexed'), contains('required')),
      ),
    );

void main() {
  // What 3.x builders declare: it compiles, and would always get Index 0.
  test('define refuses a builder that also accepts the Index', () {
    final factory = _Factory(
      definitionOf: (define) => define((_, [int index = 0]) => '$index'),
    );

    expect(factory.make, _refusesTheIndex('define'));
  });

  test('redefine refuses a change that also accepts the Index', () {
    String change(String value, [int? index]) => value;

    expect(() => _Factory().redefine(change), _refusesTheIndex('redefine'));
    final FixtureFactory<String> plain = _Factory();
    expect(() => plain.redefine(change), _refusesTheIndex('redefine'));
  });

  test('defineJson refuses a builder that also accepts the Index', () {
    final factory = _Factory(
      jsonDefinitionOf: (defineJson) =>
          defineJson((value, [int index = 0]) => {'index': index}),
    );

    expect(factory.makeJson, _refusesTheIndex('defineJson'));
  });

  test('redefineJson refuses a change that also accepts the Index', () {
    expect(
      () => _Factory().redefineJson((json, [int index = 0]) => json),
      _refusesTheIndex('redefineJson'),
    );
  });

  test('a builder that cannot take the Index is left alone', () {
    String shout(String value, [String end = '!', int? more]) => '$value$end';
    String named(String value, {int index = 0}) => '$value$index';

    final factory = _Factory(
      definitionOf: (define) => define((_, [String suffix = 'b']) => suffix),
    ).redefine(shout).redefine(named);

    expect(factory.make(), 'b!0');
  });

  test('a Model may be of the type of the Index', () {
    int twice(int value, [String? unused]) => value * 2;

    expect(_Numbers().redefine(twice).make(), 2);
    // A supertype of the Model must not hide the Index.
    int later(Object value, [int index = 0]) => index;

    expect(() => _Numbers().redefine(later), _refusesTheIndex('redefine'));
  });
}

class _Numbers extends FixtureFactory<int> {
  @override
  FixtureDefinition<int> definition() => define((_) => 1);
}
