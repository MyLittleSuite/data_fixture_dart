# Nested factories inherit the Faker of the Root factory

A Factory called while another Fixture is being built uses the Faker of the Root factory, without being told to. One Seed then reproduces the whole object graph, and `faker.unique` holds across all of it. In 3.x every Factory made its own Faker, so a seed on the root did not reach nested Models.

## Considered Options

- **Pass the Faker explicitly**: visible, but forgetting it once loses reproducibility with no error.
- **One global Faker**: makes the values of a test depend on which tests ran before it, and goes against `dart_faker`, which has no global seed.

## Consequences

- The inheritance is implicit. It relies on builders being synchronous, so asynchronous builders are out of scope.
- `using(faker)` on a Nested factory wins over the inherited Faker.
- `FixtureFactory.onSeed` is global, but it only observes the Seed and never changes a value.
