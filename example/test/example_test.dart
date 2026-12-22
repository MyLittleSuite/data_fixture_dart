import 'package:data_fixture_dart/data_fixture_dart.dart';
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
}
