import 'dart:convert';

import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:example/models/event.dart';
import 'package:example/models/payment.dart';
import 'package:example/models/shape.dart';
import 'package:test/test.dart';

import 'fixtures.fixture.dart';
import 'traits.dart';

/// Everything that is random in the graph of an Owner.
Map<String, Object?> _graph(Faker faker) {
  final owner = OwnerFixture.factory().using(faker).make();
  return {
    ...owner.toJson(),
    'dog': [owner.dog.name, owner.dog.age],
  };
}

void main() {
  test('a Generated factory creates Models with inferred values', () {
    final dogs = DogFixture.factory().makeMany(3);

    expect(dogs.map((dog) => dog.id), [0, 1, 2]);
    expect(dogs.map((dog) => dog.name), everyElement(isNotEmpty));
  });

  test('nested Models come from their Factories', () {
    final owner = OwnerFixture.factory().make();

    expect(owner.user.email, contains('@'));
    expect(owner.puppies, hasLength(3));
    expect(owner.nickname, isNotEmpty);
    expect(owner.dog.name, isNotEmpty);
  });

  test('Fake annotations choose the values', () {
    final dogs = DogFixture.factory().makeMany(20);
    final users = UserFixture.factory().makeMany(100);

    expect(dogs.map((dog) => dog.age), everyElement(inInclusiveRange(1, 15)));
    expect(users.map((user) => user.email).toSet(), hasLength(100));
  });

  test('one Seed reproduces the whole graph', () {
    expect(_graph(Faker(seed: 42)), _graph(Faker(seed: 42)));
    expect(_graph(Faker(seed: 42)), isNot(_graph(Faker(seed: 43))));
  });

  test('a Model with toJson has JSON', () {
    final (user, json) = UserFixture.factory().makeWithJson();

    expect(json, user.toJson());
    expect(OwnerFixture.factory().makeJson(), contains('user'));
  });

  test('the keys of the JSON are those of the toJson of the Model', () {
    final (user, json) = UserFixture.factory().makeWithJson();

    expect(json['email_address'], user.email);
    expect(json, isNot(contains('email')));
  });

  test('a toJson function makes the JSON of a Model without toJson', () {
    final (book, json) = BookFixture.factory().makeWithJson();

    expect(json, {'id': book.id, 'title': book.title});
  });

  test('a hand-written Trait works on a Generated factory', () {
    expect(DogFixture.factory().old().make().age, 20);

    final (user, json) = UserFixture.factory().verified().makeWithJson();
    expect(user.isVerified, isTrue);
    expect(json['isVerified'], isTrue);
  });

  test('having sets fields in the test, and the JSON shows them', () {
    expect(DogFixture.factory().having(name: 'Rex').old().make().name, 'Rex');
    expect(
      OwnerFixture.factory().having(nickname: null).make().nickname,
      isNull,
    );

    final (user, json) = UserFixture.factory()
        .having(name: 'Ada')
        .verified()
        .makeWithJson();
    expect(user.name, 'Ada');
    expect(json['name'], 'Ada');
    expect(json['isVerified'], isTrue);
  });

  test('a sealed Model picks a subtype, reproducible from the Seed', () {
    List<Type> types() => PaymentFixture.factory()
        .using(Faker(seed: 7))
        .makeMany(30)
        .map((payment) => payment.runtimeType)
        .toList();

    expect(types(), types());
    expect(types().toSet(), {Cash, Card, Transfer});
    expect(ElectronicFixture.factory().make(), isA<Electronic>());
    expect(TransferFixture.factory().having(iban: 'IT1').make().iban, 'IT1');
  });

  test('a primary constructor takes its annotations', () {
    final book = BookFixture.factory().having(id: 3).make();

    expect(book.id, 3);
    expect(book.title, isNotEmpty);
    expect(book.payment, isA<Payment>());
  });

  test('a Freezed union has a Factory per case, and JSON', () {
    final shapes = ShapeFixture.factory().makeMany(30);
    expect(
      shapes.map((shape) => shape.id),
      List.generate(30, (index) => index),
    );
    expect(shapes.whereType<Circle>(), isNotEmpty);
    expect(shapes.whereType<Circle>(), isNot(hasLength(30)));

    final circle = CircleFixture.factory().having(radius: 2).makeJson();
    expect(circle['radius'], 2);

    final (square, json) = ShapeFixture.square().makeWithJson();
    expect(json, square.toJson());
    expect(json['side'], inInclusiveRange(1, 9));
    expect(ShapeFixture.factory().makeJson(), contains('runtimeType'));
  });

  test('the JSON of every case of a union is read back', () {
    /// [model] after its JSON went through a string and `fromJson`.
    T roundTrip<T>(
      (T, Map<String, dynamic>) made,
      T Function(Map<String, dynamic> json) fromJson,
    ) => fromJson(jsonDecode(jsonEncode(made.$2)) as Map<String, dynamic>);

    for (final made in [
      CircleFixture.factory().makeWithJson(),
      CircleFixture.factory().having(radius: 2).makeWithJson(),
      ShapeFixture.square().makeWithJson(),
      ...ShapeFixture.factory().makeManyWithJson(20),
    ]) {
      expect(roundTrip<Shape>(made, Shape.fromJson), made.$1);
    }

    for (final made in [
      ClickFixture.factory().makeWithJson(),
      ClickFixture.factory().having(x: 1).makeWithJson(),
      CloseFixture.factory().makeWithJson(),
      CloseFixture.factory().having().makeWithJson(),
      EventFixture.scroll().makeWithJson(),
      ...EventFixture.factory().makeManyWithJson(30),
    ]) {
      expect(made.$2, contains('kind'));
      expect(roundTrip<Event>(made, Event.fromJson), made.$1);
    }
  });
}
