## 4.0.0

* First version: Factories for the Models listed with `@FixtureFor` and for those nested in them, with Inferred values and JSON.
* Fake annotations on fields and constructor parameters choose the value of a field.
* Lists and sets have 3 elements, maps are empty, enums get a constant and nullable fields are filled. `@Fake.count` and `@Fake.nullable` change this.
* `@Fake.never` and `@Fake.except` leave enum constants out, `@Fake.nameOf` gives the name of one, and `@Fake.transform` passes a value through a function.
* `@FixtureFor(Book, toJson: bookToJson)` makes the JSON with a function, and a
  `toJson` that cannot be used gets a warning.
* Recursive Models end.
* `having` sets the fields of the Fixtures of one test.
* Sealed, `final`, Freezed and primary-constructor Models, and prefixed imports for types with the same name.
