# Data Fixture

A Dart library that creates realistic model instances, and their JSON, for tests. It describes how a model is built once and lets every test ask for as many instances as it needs.

## Language

### Fixtures

**Model**:
The user's own class that a test needs instances of.
_Avoid_: Entity, object, fake

**Fixture**:
A Model instance, or its JSON, created for a test.
_Avoid_: Mock, stub, dummy

**Factory**:
The thing a test asks for Fixtures of one Model.
_Avoid_: Builder, maker, generator

**Definition**:
The default recipe of a Factory: how one Model is built from fake values.
_Avoid_: Template, blueprint

**JSON definition**:
The recipe that turns a Model into its JSON.
_Avoid_: Serializer, mapper

**Redefinition**:
A change applied on top of what a Factory already creates, which yields another Factory.
_Avoid_: Override, mutation

**Trait**:
A named Redefinition that describes a meaningful state of the Model, such as an old dog or a verified user. Traits of the same Model can be combined.
_Avoid_: Variant, state, preset

**Sequence**:
A list of values handed out in turn to the Fixtures of one batch, starting over when it ends.
_Avoid_: Cycle, rotation

**Index**:
The zero-based position of a Fixture in its batch.
_Avoid_: Counter, id

### Randomness

**Root factory**:
The Factory a test calls directly, as opposed to one called while another Fixture is being built.
_Avoid_: Parent, main factory

**Nested factory**:
A Factory called while the Fixture of another Factory is being built. It draws from the same Faker as its Root factory.
_Avoid_: Child factory, sub-factory

**Faker**, **Seed**, **Unique scope**:
Used with the meaning that dart_faker gives them.

### Generation

**Generated factory**:
A Factory written by the generator from the shape of a Model.
_Avoid_: Auto factory

**Inferred value**:
A fake value the generator chooses from the name and type of a field.
_Avoid_: Default, guess

**Fake annotation**:
A mark on a field of the Model that says which fake value it takes, when the Inferred value is not good enough.
_Avoid_: Field override, faker type

**Transformer**:
A function of the user that a Fake annotation names, through which a generated value passes before it fills a field.
_Avoid_: Converter, mapper, formatter

**Source value**:
The value generated for the parameter of a Transformer.
_Avoid_: Input, raw value

**Excluded constant**:
An enum constant that the generator never picks: everywhere when the constant itself says so, or in one field when the field does.
_Avoid_: Ignored, blacklisted, skipped value
