# The Index appears only where it is asked for

Builders take only what they need: `define((faker) => ...)`, or `define.indexed((faker, index) => ...)` when the position matters. The same holds for `redefine`, `defineJson` and `redefineJson`. To allow this, `define` and the others are getters that return a callable object, which looks unusual in the source but reads as a normal call.

## Considered Options

- **`[int index = 0]` in every builder** (3.x): noise in every lambda, mostly unused.
- **An `index` property on the Factory**: short, but nothing shows where the value comes from, and reading it outside a builder fails only at runtime.
- **`IndexedFixtureFactory` and `IndexedJsonFixtureFactory`**: four Factory types that cannot be subtypes of each other, so adding an Index to a Factory would mean rewriting its Traits.
- **`defineIndexed` and similar**: same effect, with twice as many methods on the Factory.
