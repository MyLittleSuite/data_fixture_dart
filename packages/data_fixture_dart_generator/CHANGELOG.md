## 4.0.0

* First version: Factories for the Models listed with `@FixtureFor` and for those nested in them, with Inferred values and JSON.
* Fake annotations on fields and constructor parameters choose the value of a field.
* Lists and sets have 3 elements, maps are empty, enums get a constant and nullable fields are filled. `@Fake.count` and `@Fake.nullable` change this.
* `@FixtureFor(Book, toJson: bookToJson)` makes the JSON with a function, and a
  `toJson` that cannot be used gets a warning.
* Recursive Models end.
* `having` sets the fields of the Fixtures of one test.
* Sealed, `final`, Freezed and primary-constructor Models, and prefixed imports for types with the same name.

## 4.0.0-dev.1

Prerelease of 4.0.0.
