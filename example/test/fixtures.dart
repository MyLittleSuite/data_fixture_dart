import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:example/models/book.dart';
import 'package:example/models/event.dart';
import 'package:example/models/owner.dart';
import 'package:example/models/shape.dart';

// The Factories of User and Dog are generated too, because Owner holds them.
@FixtureFor(Owner)
// Book holds a Payment, whose subtypes get their Factories too. It has no
// `toJson`, so a function makes its JSON.
@FixtureFor(Book, toJson: bookToJson)
@FixtureFor(Shape)
@FixtureFor(Event)
void fixtures() {}
