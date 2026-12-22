# Traits are extensions on a chainable Factory

In 3.x a redefinition returns a definition, which can build Models but has no Traits, so two Traits cannot be combined. In 4.0 `redefine` returns a Factory, and Traits are declared in an extension on `FixtureFactory<Model>` (or `JsonFixtureFactory<Model>`), so `factory().old().named('Rex')` works.

## Considered Options

- **Traits as methods of the Factory class**: closer to 3.x, but Dart cannot return "the same subclass" from a base method, so every class would need cloning boilerplate.
- **One Factory type with optional JSON**: fewer types, but asking for JSON from a Factory without it would fail at runtime instead of at compile time.

## Consequences

A Trait that must keep JSON is declared on `JsonFixtureFactory<Model>`. A Trait on `FixtureFactory<Model>` can still be called on a JSON Factory, but its result has no JSON methods.
