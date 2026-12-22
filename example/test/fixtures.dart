import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';
import 'package:example/models/owner.dart';

// The Factories of User and Dog are generated too, because Owner holds them.
@FixtureFor(Owner)
void fixtures() {}
