## 4.0.0

* First version: `@FixtureFor`, and the `@Fake` annotations that choose the
  value of a field.
* `toJson:` of `@FixtureFor` gives the function that makes the JSON of a Model.
* `@Fake.count` sets the length of a list or a set, and `@Fake.nullable` makes a
  field sometimes `null`.
* `@Fake.never`, `@Fake.except`, `@Fake.nameOf` and `@Fake.transform` leave
  enum constants out and derive values.
