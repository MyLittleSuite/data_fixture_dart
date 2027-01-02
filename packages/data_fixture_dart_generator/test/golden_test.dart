import 'dart:io';

import 'package:test/test.dart';

import 'support/build.dart';

const _annotations =
    "import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';";

/// One golden per row of the values table of the 4.0 spec, and one per kind of
/// special Model: the library of its Models, and the Model it lists. The row of
/// the unsupported types generates no file.
///
/// No two libraries may declare the same name, since one program imports all
/// the generated files.
const _goldens = {
  'index': (
    'Indexed',
    '''
class Indexed {
  final int id;

  Indexed(this.id);
}
''',
  ),
  'inferred_name': (
    'Contact',
    '''
class Contact {
  final String id;
  final String displayName;
  final String email;
  final String firstName;

  Contact({
    required this.id,
    required this.displayName,
    required this.email,
    required this.firstName,
  });
}
''',
  ),
  'value_of_type': (
    'Values',
    '''
class Values {
  final int size;
  final double ratio;
  final String label;
  final bool flag;
  final DateTime moment;

  Values(this.size, this.ratio, this.label, this.flag, this.moment);
}
''',
  ),
  'enum': (
    'Paint',
    '''
enum Colour { red, blue }

class Paint {
  final Colour colour;

  Paint(this.colour);
}
''',
  ),
  'nested_model': (
    'House',
    '''
class Room {}

class House {
  final Room room;

  House(this.room);
}
''',
  ),
  'collection': (
    'Box',
    '''
class Box {
  final List<String> words;
  final Iterable<int> counts;
  final Set<int> numbers;

  Box(this.words, this.counts, this.numbers);
}
''',
  ),
  'map': (
    'Index',
    '''
class Index {
  final Map<String, int> entries;

  Index(this.entries);
}
''',
  ),
  'nullable': (
    'Maybe',
    '''
class Maybe {
  final int? count;
  final String? note;

  Maybe({this.count, this.note});
}
''',
  ),
  'recursive': (
    'Node',
    '''
class Node {
  final Node? parent;
  final List<Node> children;

  Node(this.children, {this.parent});
}
''',
  ),
  'sealed': (
    'Payment',
    '''
sealed class Payment {}

class Cash extends Payment {
  final int amount;

  Cash(this.amount);
}

class Card extends Payment {
  final String holder;

  Card(this.holder);
}
''',
  ),
  // What Freezed writes for a union with JSON, by hand.
  'freezed': (
    'Shape',
    r'''
sealed class Shape {
  const factory Shape.circle({required int radius}) = Circle;

  const factory Shape.square({required int side}) = _Square;
}

class Circle implements Shape {
  final int radius;
  final String $type;

  const Circle({required this.radius, String? $type})
      : $type = $type ?? 'circle';
}

class _Square implements Shape {
  final int side;

  const _Square({required this.side});
}
''',
  ),
  'to_json': (
    'Parcel',
    '''
class Parcel {
  final int id;

  Parcel(this.id);
}

Map<String, dynamic> parcelToJson(Parcel parcel) => {'id': parcel.id};
''',
  ),
  'enum_exclusion': (
    'Table',
    '''
$_annotations

enum Deck { fibonacci, classic, @Fake.never() unknown }

enum Phase { open, voting, closed }

class Table {
  final Deck deck;
  final Set<Deck> decks;

  @Fake.except([Phase.closed])
  final Phase phase;

  Table(this.deck, this.decks, this.phase);
}
''',
  ),
  'transformers': (
    'Session',
    r'''
import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

enum Suit { hearts, spades }

class Host {}

String userCode(int id) => 'user-$id';

String suitCode(Suit suit) => suit.name;

String hostCode(Host host) => '$host';

class Session {
  @Fake.transform(userCode)
  final String id;

  @Fake.nameOf(Suit)
  final String suit;

  @Fake.transform(suitCode)
  final Set<String> suits;

  @Fake.transform(hostCode)
  final List<String> hosts;

  Session(this.id, this.suit, this.suits, this.hosts);
}
''',
  ),
  'primary_constructor': (
    'Book',
    '''
$_annotations

class Book(final int id, {@Fake.oneOf(['Emma']) required final String title});
''',
  ),
};

/// Set `UPDATE_GOLDENS=true` to write the goldens again.
void main() {
  // One build and one compilation for all of them.
  late final Future<Build> build = Build.of(
    {
      for (final MapEntry(key: name, value: (model, source))
          in _goldens.entries) ...{
        'lib/$name.dart': source,
        'test/$name.dart': fixtures(
          ['$name.dart'],
          [
            name == 'to_json'
                ? '@FixtureFor($model, toJson: parcelToJson)'
                : '@FixtureFor($model)',
          ],
        ),
      },
    },
    languageVersion: '3.13',
    inputs: [for (final name in _goldens.keys) 'test/$name.dart'],
  );

  for (final name in _goldens.keys) {
    test('the generated file of $name is the golden one', () async {
      final generated = (await build).generatedFor('test/$name.fixture.dart');
      final golden = File('test/goldens/$name.fixture.golden');

      if (Platform.environment['UPDATE_GOLDENS'] == 'true') {
        golden.writeAsStringSync(generated);
      }

      expect(generated, golden.readAsStringSync());
    });
  }

  test('the golden files compile', () async {
    final calls = [
      for (final (model, _) in _goldens.values)
        '  ${model}Fixture.factory().makeMany(3);',
    ];

    await (await build).run(calls.join('\n'));
  });
}
