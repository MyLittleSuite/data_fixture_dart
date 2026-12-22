# data_fixture_dart

![data_fixture_dart_ci](https://github.com/MyLittleSuite/data_fixture_dart/workflows/Dart%20CI/badge.svg)
[![Pub](https://img.shields.io/pub/v/data_fixture_dart.svg)](https://pub.dev/packages/data_fixture_dart)
[![Docs](https://img.shields.io/badge/Docs-docs.page-4f46e5)](https://docs.page/MyLittleSuite/data_fixture_dart)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](https://opensource.org/licenses/MIT)
[![contributions welcome](https://img.shields.io/badge/contributions-welcome-brightgreen.svg?style=flat)](https://github.com/dwyl/esta/issues)

Create data models easily, with no headache.

> This repository holds 4.0, whose packages are at `4.0.0-dev.1`. Until pub.dev lists a stable 4.0.0, `dart pub add` gets 3.0.0.

The full documentation is on [docs.page](https://docs.page/MyLittleSuite/data_fixture_dart).

## Packages

| Package | Description | Add it to | Dart |
| --- | --- | --- | --- |
| [data_fixture_dart](packages/data_fixture_dart) | Factories that create Fixtures of your Models and their JSON | `dev_dependencies` | 3.0 or later |
| [data_fixture_dart_annotations](packages/data_fixture_dart_annotations) | Annotations that say which Factories to generate, and their values | `dependencies` | 3.0 or later |
| [data_fixture_dart_generator](packages/data_fixture_dart_generator) | Writes the Factories | `dev_dependencies` | 3.13 or later |

Only the first is needed to write Factories by hand. Coming from 3.x? See the
[migration guide](https://docs.page/MyLittleSuite/data_fixture_dart/migration).

## Contributing

data_fixture_dart is an open source project, so feel free to contribute.
You can open an issue for problems or suggestions, and you can propose your own fixes by opening a pull request with the changes.

Each package lives in its own directory under `packages/`. Run the commands from that directory:

```shell
cd packages/data_fixture_dart
dart pub get
dart test
```
