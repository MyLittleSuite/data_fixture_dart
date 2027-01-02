# Constants are excluded where they live, and Transformers name their own source type

Some enum constants, such as an `unknown` for values of a newer server, should never appear in a Fixture, and some fields hold a value derived from another type, such as a code made from an enum or from the Index. `@Fake.oneOf` covered both by listing values by hand, which goes stale when the enum grows.

`@Fake.never` sits on the enum constant, because that a constant is not a real value is true wherever the enum is used, including lists, sets and sealed Models that no field annotation reaches. `@Fake.except` stays on the field, for a rule of one field and for enums that cannot be annotated. Both only limit what the generator picks: a value chosen with `oneOf` or `having` is used as asked.

`@Fake.transform` takes the type of the value it generates from the parameter of the function, so the annotation names nothing twice and the compiler keeps the function and its argument in step. The value is then resolved as for a field of that type with the same name, so `int id` takes the Index and the other annotations keep working.

`@Fake.nameOf` exists because a field that holds the name of a constant as a `String` is common and would otherwise need one function per enum. It gives the Dart name, not the `@JsonValue`: the generator does not depend on a serialization library, and the two can differ per library. A field that needs another spelling uses a Transformer.

## Considered Options

- **A list of excluded constants in `@FixtureFor`**: far from the enum, and repeated in every file that lists a Model.
- **Skipping constants named `unknown`**: a guess about names, with no way to keep one that is meant.
- **`@Fake.transform(function, from: Type)`**: the type is written twice and can disagree with the parameter.

## Consequences

A Transformer whose argument needs two fields cannot be expressed: such a Model uses a Trait or a hand-written Factory.
