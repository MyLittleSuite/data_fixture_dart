import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

import 'payment.dart';

/// A Model with a primary constructor.
class Book(
  final int id, {
  @Fake.city() required final String title,
  required final Payment payment,
});
