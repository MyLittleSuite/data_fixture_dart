// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// FixtureGenerator
// **************************************************************************

// ignore_for_file: type=lint

import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:example/models/book.dart';
import 'package:example/models/dog.dart';
import 'package:example/models/event.dart';
import 'package:example/models/owner.dart';
import 'package:example/models/payment.dart';
import 'package:example/models/shape.dart';
import 'package:example/models/user.dart';

class _$OwnerFixtureFactory extends JsonFixtureFactory<Owner> {
  @override
  FixtureDefinition<Owner> definition() => define.indexed(
    (faker, index) => Owner(
      id: index,
      user: UserFixture.factory().make(),
      dog: DogFixture.factory().make(),
      puppies: DogFixture.factory().makeMany(3),
      birthday: faker.date.birthdate(),
      nickname: faker.lorem.word(),
    ),
  );

  @override
  JsonFixtureDefinition<Owner> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension OwnerFixture on Owner {
  static JsonFixtureFactory<Owner> factory() => _$OwnerFixtureFactory();
}

/// The type of `having` on the Factories of [Owner].
abstract class OwnerHaving<F extends FixtureFactory<Owner>> {
  F call({
    int id,
    User user,
    Dog dog,
    List<Dog> puppies,
    DateTime birthday,
    String? nickname,
  });
}

class _$OwnerHaving<F extends FixtureFactory<Owner>> implements OwnerHaving<F> {
  _$OwnerHaving(this._redefine);

  final F Function(Owner Function(Owner model) change) _redefine;

  @override
  F call({
    Object? id = const _$OwnerOmitted(),
    Object? user = const _$OwnerOmitted(),
    Object? dog = const _$OwnerOmitted(),
    Object? puppies = const _$OwnerOmitted(),
    Object? birthday = const _$OwnerOmitted(),
    Object? nickname = const _$OwnerOmitted(),
  }) => _redefine(
    (_$model) => Owner(
      id: id is _$OwnerOmitted ? _$model.id : id as int,
      user: user is _$OwnerOmitted ? _$model.user : user as User,
      dog: dog is _$OwnerOmitted ? _$model.dog : dog as Dog,
      puppies: puppies is _$OwnerOmitted
          ? _$model.puppies
          : puppies as List<Dog>,
      birthday: birthday is _$OwnerOmitted
          ? _$model.birthday
          : birthday as DateTime,
      nickname: nickname is _$OwnerOmitted
          ? _$model.nickname
          : nickname as String?,
    ),
  );
}

class _$OwnerOmitted {
  const _$OwnerOmitted();
}

extension OwnerFixtureHaving on FixtureFactory<Owner> {
  /// A Factory whose Models have the passed values in these fields.
  OwnerHaving<FixtureFactory<Owner>> get having => _$OwnerHaving(redefine.call);
}

extension OwnerFixtureHavingJson on JsonFixtureFactory<Owner> {
  /// A Factory whose Models have the passed values in these fields.
  OwnerHaving<JsonFixtureFactory<Owner>> get having =>
      _$OwnerHaving(redefine.call);
}

class _$BookFixtureFactory extends JsonFixtureFactory<Book> {
  @override
  FixtureDefinition<Book> definition() => define.indexed(
    (faker, index) => Book(
      index,
      title: faker.location.city(),
      payment: PaymentFixture.factory().make(),
    ),
  );

  @override
  JsonFixtureDefinition<Book> jsonDefinition() =>
      defineJson((model) => bookToJson(model));
}

extension BookFixture on Book {
  static JsonFixtureFactory<Book> factory() => _$BookFixtureFactory();
}

/// The type of `having` on the Factories of [Book].
abstract class BookHaving<F extends FixtureFactory<Book>> {
  F call({int id, String title, Payment payment});
}

class _$BookHaving<F extends FixtureFactory<Book>> implements BookHaving<F> {
  _$BookHaving(this._redefine);

  final F Function(Book Function(Book model) change) _redefine;

  @override
  F call({
    Object? id = const _$BookOmitted(),
    Object? title = const _$BookOmitted(),
    Object? payment = const _$BookOmitted(),
  }) => _redefine(
    (_$model) => Book(
      id is _$BookOmitted ? _$model.id : id as int,
      title: title is _$BookOmitted ? _$model.title : title as String,
      payment: payment is _$BookOmitted ? _$model.payment : payment as Payment,
    ),
  );
}

class _$BookOmitted {
  const _$BookOmitted();
}

extension BookFixtureHaving on FixtureFactory<Book> {
  /// A Factory whose Models have the passed values in these fields.
  BookHaving<FixtureFactory<Book>> get having => _$BookHaving(redefine.call);
}

extension BookFixtureHavingJson on JsonFixtureFactory<Book> {
  /// A Factory whose Models have the passed values in these fields.
  BookHaving<JsonFixtureFactory<Book>> get having =>
      _$BookHaving(redefine.call);
}

Shape _$createShape(Faker faker, int index) => faker.pick(
  <Shape Function(Faker, int)>[_$createCircle, _$createShape$square],
)(faker, index);

class _$ShapeFixtureFactory extends JsonFixtureFactory<Shape> {
  @override
  FixtureDefinition<Shape> definition() => define.indexed(_$createShape);

  @override
  JsonFixtureDefinition<Shape> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension ShapeFixture on Shape {
  static JsonFixtureFactory<Shape> factory() => _$ShapeFixtureFactory();
  static JsonFixtureFactory<Shape> square() => _$Shape$squareFixtureFactory();
}

Shape _$createShape$square(Faker faker, int index) =>
    Shape.square(id: index, side: faker.integer(min: 1, max: 9));

class _$Shape$squareFixtureFactory extends JsonFixtureFactory<Shape> {
  @override
  FixtureDefinition<Shape> definition() => define.indexed(_$createShape$square);

  @override
  JsonFixtureDefinition<Shape> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

Event _$createEvent(Faker faker, int index) =>
    faker.pick(<Event Function(Faker, int)>[
      _$createClick,
      _$createClose,
      _$createEvent$scroll,
    ])(faker, index);

class _$EventFixtureFactory extends JsonFixtureFactory<Event> {
  @override
  FixtureDefinition<Event> definition() => define.indexed(_$createEvent);

  @override
  JsonFixtureDefinition<Event> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension EventFixture on Event {
  static JsonFixtureFactory<Event> factory() => _$EventFixtureFactory();
  static JsonFixtureFactory<Event> scroll() => _$Event$scrollFixtureFactory();
}

Event _$createEvent$scroll(Faker faker, int index) =>
    Event.scroll(offset: faker.integer(min: 0, max: 99));

class _$Event$scrollFixtureFactory extends JsonFixtureFactory<Event> {
  @override
  FixtureDefinition<Event> definition() => define.indexed(_$createEvent$scroll);

  @override
  JsonFixtureDefinition<Event> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

class _$UserFixtureFactory extends JsonFixtureFactory<User> {
  @override
  FixtureDefinition<User> definition() => define.indexed(
    (faker, index) => User(
      id: index,
      name: faker.person.fullName(),
      email: faker.unique.internet.email(),
      isVerified: faker.boolean(),
    ),
  );

  @override
  JsonFixtureDefinition<User> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension UserFixture on User {
  static JsonFixtureFactory<User> factory() => _$UserFixtureFactory();
}

/// The type of `having` on the Factories of [User].
abstract class UserHaving<F extends FixtureFactory<User>> {
  F call({int id, String name, String email, bool isVerified});
}

class _$UserHaving<F extends FixtureFactory<User>> implements UserHaving<F> {
  _$UserHaving(this._redefine);

  final F Function(User Function(User model) change) _redefine;

  @override
  F call({
    Object? id = const _$UserOmitted(),
    Object? name = const _$UserOmitted(),
    Object? email = const _$UserOmitted(),
    Object? isVerified = const _$UserOmitted(),
  }) => _redefine(
    (_$model) => User(
      id: id is _$UserOmitted ? _$model.id : id as int,
      name: name is _$UserOmitted ? _$model.name : name as String,
      email: email is _$UserOmitted ? _$model.email : email as String,
      isVerified: isVerified is _$UserOmitted
          ? _$model.isVerified
          : isVerified as bool,
    ),
  );
}

class _$UserOmitted {
  const _$UserOmitted();
}

extension UserFixtureHaving on FixtureFactory<User> {
  /// A Factory whose Models have the passed values in these fields.
  UserHaving<FixtureFactory<User>> get having => _$UserHaving(redefine.call);
}

extension UserFixtureHavingJson on JsonFixtureFactory<User> {
  /// A Factory whose Models have the passed values in these fields.
  UserHaving<JsonFixtureFactory<User>> get having =>
      _$UserHaving(redefine.call);
}

class _$DogFixtureFactory extends FixtureFactory<Dog> {
  @override
  FixtureDefinition<Dog> definition() => define.indexed(
    (faker, index) => Dog(
      id: index,
      name: faker.animal.petName(),
      age: faker.integer(min: 1, max: 15),
    ),
  );
}

extension DogFixture on Dog {
  static FixtureFactory<Dog> factory() => _$DogFixtureFactory();
}

/// The type of `having` on the Factories of [Dog].
abstract class DogHaving<F extends FixtureFactory<Dog>> {
  F call({int id, String name, int age});
}

class _$DogHaving<F extends FixtureFactory<Dog>> implements DogHaving<F> {
  _$DogHaving(this._redefine);

  final F Function(Dog Function(Dog model) change) _redefine;

  @override
  F call({
    Object? id = const _$DogOmitted(),
    Object? name = const _$DogOmitted(),
    Object? age = const _$DogOmitted(),
  }) => _redefine(
    (_$model) => Dog(
      id: id is _$DogOmitted ? _$model.id : id as int,
      name: name is _$DogOmitted ? _$model.name : name as String,
      age: age is _$DogOmitted ? _$model.age : age as int,
    ),
  );
}

class _$DogOmitted {
  const _$DogOmitted();
}

extension DogFixtureHaving on FixtureFactory<Dog> {
  /// A Factory whose Models have the passed values in these fields.
  DogHaving<FixtureFactory<Dog>> get having => _$DogHaving(redefine.call);
}

extension DogFixtureHavingJson on JsonFixtureFactory<Dog> {
  /// A Factory whose Models have the passed values in these fields.
  DogHaving<JsonFixtureFactory<Dog>> get having => _$DogHaving(redefine.call);
}

Payment _$createPayment(Faker faker, int index) => faker.pick(
  <Payment Function(Faker, int)>[_$createCash, _$createElectronic],
)(faker, index);

class _$PaymentFixtureFactory extends FixtureFactory<Payment> {
  @override
  FixtureDefinition<Payment> definition() => define.indexed(_$createPayment);
}

extension PaymentFixture on Payment {
  static FixtureFactory<Payment> factory() => _$PaymentFixtureFactory();
}

Circle _$createCircle(Faker faker, int index) =>
    Circle(id: index, radius: faker.integer(min: 1, max: 9));

class _$CircleFixtureFactory extends JsonFixtureFactory<Circle> {
  @override
  FixtureDefinition<Circle> definition() => define.indexed(_$createCircle);

  @override
  JsonFixtureDefinition<Circle> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension CircleFixture on Circle {
  static JsonFixtureFactory<Circle> factory() => _$CircleFixtureFactory();
}

/// The type of `having` on the Factories of [Circle].
abstract class CircleHaving<F extends FixtureFactory<Circle>> {
  F call({int id, int radius});
}

class _$CircleHaving<F extends FixtureFactory<Circle>>
    implements CircleHaving<F> {
  _$CircleHaving(this._redefine);

  final F Function(Circle Function(Circle model) change) _redefine;

  @override
  F call({
    Object? id = const _$CircleOmitted(),
    Object? radius = const _$CircleOmitted(),
  }) => _redefine(
    (_$model) => Circle(
      id: id is _$CircleOmitted ? _$model.id : id as int,
      radius: radius is _$CircleOmitted ? _$model.radius : radius as int,
      $type: _$model.$type,
    ),
  );
}

class _$CircleOmitted {
  const _$CircleOmitted();
}

extension CircleFixtureHaving on FixtureFactory<Circle> {
  /// A Factory whose Models have the passed values in these fields.
  CircleHaving<FixtureFactory<Circle>> get having =>
      _$CircleHaving(redefine.call);
}

extension CircleFixtureHavingJson on JsonFixtureFactory<Circle> {
  /// A Factory whose Models have the passed values in these fields.
  CircleHaving<JsonFixtureFactory<Circle>> get having =>
      _$CircleHaving(redefine.call);
}

Click _$createClick(Faker faker, int index) =>
    Click(x: faker.integer(min: 0, max: 99), y: faker.integer(min: 0, max: 99));

class _$ClickFixtureFactory extends JsonFixtureFactory<Click> {
  @override
  FixtureDefinition<Click> definition() => define.indexed(_$createClick);

  @override
  JsonFixtureDefinition<Click> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension ClickFixture on Click {
  static JsonFixtureFactory<Click> factory() => _$ClickFixtureFactory();
}

/// The type of `having` on the Factories of [Click].
abstract class ClickHaving<F extends FixtureFactory<Click>> {
  F call({int x, int y});
}

class _$ClickHaving<F extends FixtureFactory<Click>> implements ClickHaving<F> {
  _$ClickHaving(this._redefine);

  final F Function(Click Function(Click model) change) _redefine;

  @override
  F call({
    Object? x = const _$ClickOmitted(),
    Object? y = const _$ClickOmitted(),
  }) => _redefine(
    (_$model) => Click(
      x: x is _$ClickOmitted ? _$model.x : x as int,
      y: y is _$ClickOmitted ? _$model.y : y as int,
      $type: _$model.$type,
    ),
  );
}

class _$ClickOmitted {
  const _$ClickOmitted();
}

extension ClickFixtureHaving on FixtureFactory<Click> {
  /// A Factory whose Models have the passed values in these fields.
  ClickHaving<FixtureFactory<Click>> get having => _$ClickHaving(redefine.call);
}

extension ClickFixtureHavingJson on JsonFixtureFactory<Click> {
  /// A Factory whose Models have the passed values in these fields.
  ClickHaving<JsonFixtureFactory<Click>> get having =>
      _$ClickHaving(redefine.call);
}

Close _$createClose(Faker faker, int index) => Close();

class _$CloseFixtureFactory extends JsonFixtureFactory<Close> {
  @override
  FixtureDefinition<Close> definition() => define.indexed(_$createClose);

  @override
  JsonFixtureDefinition<Close> jsonDefinition() =>
      defineJson((model) => model.toJson());
}

extension CloseFixture on Close {
  static JsonFixtureFactory<Close> factory() => _$CloseFixtureFactory();
}

/// The type of `having` on the Factories of [Close].
abstract class CloseHaving<F extends FixtureFactory<Close>> {
  F call();
}

class _$CloseHaving<F extends FixtureFactory<Close>> implements CloseHaving<F> {
  _$CloseHaving(this._redefine);

  final F Function(Close Function(Close model) change) _redefine;

  @override
  F call() => _redefine((_$model) => Close($type: _$model.$type));
}

extension CloseFixtureHaving on FixtureFactory<Close> {
  /// A Factory whose Models have the passed values in these fields.
  CloseHaving<FixtureFactory<Close>> get having => _$CloseHaving(redefine.call);
}

extension CloseFixtureHavingJson on JsonFixtureFactory<Close> {
  /// A Factory whose Models have the passed values in these fields.
  CloseHaving<JsonFixtureFactory<Close>> get having =>
      _$CloseHaving(redefine.call);
}

Cash _$createCash(Faker faker, int index) =>
    Cash(id: index, amount: faker.decimal());

class _$CashFixtureFactory extends FixtureFactory<Cash> {
  @override
  FixtureDefinition<Cash> definition() => define.indexed(_$createCash);
}

extension CashFixture on Cash {
  static FixtureFactory<Cash> factory() => _$CashFixtureFactory();
}

/// The type of `having` on the Factories of [Cash].
abstract class CashHaving<F extends FixtureFactory<Cash>> {
  F call({int id, double amount});
}

class _$CashHaving<F extends FixtureFactory<Cash>> implements CashHaving<F> {
  _$CashHaving(this._redefine);

  final F Function(Cash Function(Cash model) change) _redefine;

  @override
  F call({
    Object? id = const _$CashOmitted(),
    Object? amount = const _$CashOmitted(),
  }) => _redefine(
    (_$model) => Cash(
      id: id is _$CashOmitted ? _$model.id : id as int,
      amount: amount is _$CashOmitted ? _$model.amount : amount as double,
    ),
  );
}

class _$CashOmitted {
  const _$CashOmitted();
}

extension CashFixtureHaving on FixtureFactory<Cash> {
  /// A Factory whose Models have the passed values in these fields.
  CashHaving<FixtureFactory<Cash>> get having => _$CashHaving(redefine.call);
}

extension CashFixtureHavingJson on JsonFixtureFactory<Cash> {
  /// A Factory whose Models have the passed values in these fields.
  CashHaving<JsonFixtureFactory<Cash>> get having =>
      _$CashHaving(redefine.call);
}

Electronic _$createElectronic(Faker faker, int index) => faker.pick(
  <Electronic Function(Faker, int)>[_$createCard, _$createTransfer],
)(faker, index);

class _$ElectronicFixtureFactory extends FixtureFactory<Electronic> {
  @override
  FixtureDefinition<Electronic> definition() =>
      define.indexed(_$createElectronic);
}

extension ElectronicFixture on Electronic {
  static FixtureFactory<Electronic> factory() => _$ElectronicFixtureFactory();
}

Card _$createCard(Faker faker, int index) =>
    Card(id: index, holder: faker.lorem.word());

class _$CardFixtureFactory extends FixtureFactory<Card> {
  @override
  FixtureDefinition<Card> definition() => define.indexed(_$createCard);
}

extension CardFixture on Card {
  static FixtureFactory<Card> factory() => _$CardFixtureFactory();
}

/// The type of `having` on the Factories of [Card].
abstract class CardHaving<F extends FixtureFactory<Card>> {
  F call({int id, String holder});
}

class _$CardHaving<F extends FixtureFactory<Card>> implements CardHaving<F> {
  _$CardHaving(this._redefine);

  final F Function(Card Function(Card model) change) _redefine;

  @override
  F call({
    Object? id = const _$CardOmitted(),
    Object? holder = const _$CardOmitted(),
  }) => _redefine(
    (_$model) => Card(
      id: id is _$CardOmitted ? _$model.id : id as int,
      holder: holder is _$CardOmitted ? _$model.holder : holder as String,
    ),
  );
}

class _$CardOmitted {
  const _$CardOmitted();
}

extension CardFixtureHaving on FixtureFactory<Card> {
  /// A Factory whose Models have the passed values in these fields.
  CardHaving<FixtureFactory<Card>> get having => _$CardHaving(redefine.call);
}

extension CardFixtureHavingJson on JsonFixtureFactory<Card> {
  /// A Factory whose Models have the passed values in these fields.
  CardHaving<JsonFixtureFactory<Card>> get having =>
      _$CardHaving(redefine.call);
}

Transfer _$createTransfer(Faker faker, int index) =>
    Transfer(id: index, iban: faker.lorem.word());

class _$TransferFixtureFactory extends FixtureFactory<Transfer> {
  @override
  FixtureDefinition<Transfer> definition() => define.indexed(_$createTransfer);
}

extension TransferFixture on Transfer {
  static FixtureFactory<Transfer> factory() => _$TransferFixtureFactory();
}

/// The type of `having` on the Factories of [Transfer].
abstract class TransferHaving<F extends FixtureFactory<Transfer>> {
  F call({int id, String iban});
}

class _$TransferHaving<F extends FixtureFactory<Transfer>>
    implements TransferHaving<F> {
  _$TransferHaving(this._redefine);

  final F Function(Transfer Function(Transfer model) change) _redefine;

  @override
  F call({
    Object? id = const _$TransferOmitted(),
    Object? iban = const _$TransferOmitted(),
  }) => _redefine(
    (_$model) => Transfer(
      id: id is _$TransferOmitted ? _$model.id : id as int,
      iban: iban is _$TransferOmitted ? _$model.iban : iban as String,
    ),
  );
}

class _$TransferOmitted {
  const _$TransferOmitted();
}

extension TransferFixtureHaving on FixtureFactory<Transfer> {
  /// A Factory whose Models have the passed values in these fields.
  TransferHaving<FixtureFactory<Transfer>> get having =>
      _$TransferHaving(redefine.call);
}

extension TransferFixtureHavingJson on JsonFixtureFactory<Transfer> {
  /// A Factory whose Models have the passed values in these fields.
  TransferHaving<JsonFixtureFactory<Transfer>> get having =>
      _$TransferHaving(redefine.call);
}
