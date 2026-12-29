import 'package:data_fixture_dart_annotations/data_fixture_dart_annotations.dart';

import 'payment.dart';

/// A Model with a primary constructor.
class Book(
  final int id, {
  @Fake.city() required final String title,
  required final Payment payment,
});

/// The JSON of [book], which has no `toJson` of its own.
Map<String, dynamic> bookToJson(Book book) => {
  'id': book.id,
  'title': book.title,
};
