# dart_faker replaces faker, in a breaking 4.0

4.0 depends on `dart_faker` instead of `faker`, for its reproducible seeds, unique values and locales. The change touches almost every `definition()` anyway, so 4.0 also breaks the rest of the API where that makes it clearer, with a migration guide and no deprecated aliases. 3.0.0 is already on pub.dev, so this cannot be a 3.0.

Only `Faker`, `FakerLocale` and `UniqueExhaustedException` are re-exported. `dart_faker` also exports names such as `Person`, `Company` and `Vehicle`, which are typical names of the user's own Models: re-exporting them would make every import of both ambiguous.
