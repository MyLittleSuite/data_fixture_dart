# Releasing

The three packages in `packages/` share one version. Pushing a tag equal to it,
without a `v` prefix, releases all of them (see
[ADR 0007](docs/adr/0007-releases-start-from-a-tag.md)).

## Release a version

1. On `main`, set the same `version` in the three pubspecs, add its entry to each
   `CHANGELOG.md`, and check that the generator's constraint on
   `data_fixture_dart_annotations` accepts it. For a new major or prerelease,
   also update the constraints in the generator's and the example's pubspecs.
2. Wait for CI to pass. It includes a publish dry run of each package and a check
   that the three versions agree.
3. Tag that commit and push the tag:

   ```sh
   git tag 4.0.0
   git push origin 4.0.0
   ```

The tag run then:

1. runs every check;
2. stops if the tag differs from any of the three versions, or if the generator
   does not accept the annotations version;
3. creates the GitHub Release, marked as a prerelease for tags such as
   `4.0.0-dev.1`;
4. publishes `data_fixture_dart` and `data_fixture_dart_annotations`;
5. waits, for at most 15 minutes, until pub.dev lists the annotations;
6. publishes `data_fixture_dart_generator`.

Steps 4 and 6 skip a package, with a notice, when pub.dev already lists its
version.

To run the checks of step 2 on your machine:

```sh
cd tool/release
dart pub get
dart run bin/check_release.dart 4.0.0
```

## When a tag run fails

- **Before anything is published**: fix the cause on `main`, then delete the tag
  and the GitHub Release, if it was created, and push the tag again.
- **After a package is published**: all jobs can be re-run, because the packages
  already published are skipped. A version cannot be published twice: if the fix
  changes the content of a published package, release a new version.

## Steps done by hand on pub.dev

They are needed once, before the first tag.

### Publish the new packages

pub.dev automates only packages that already exist, so publish
`data_fixture_dart_annotations` and `data_fixture_dart_generator` by hand, once,
at the version about to be tagged: `4.0.0`. The tag run skips them, because
pub.dev already lists that version.

Merge into `main` first. Then, from a clean checkout of `main`, with an account
that may publish under the publisher of `data_fixture_dart`, publish the
annotations:

```sh
cd packages/data_fixture_dart_annotations
dart pub publish
```

Once pub.dev lists the annotations, publish the generator, with Dart 3.13 or
later:

```sh
cd packages/data_fixture_dart_generator
dart pub get
dart pub publish
```

The hint about the overridden dependencies is expected: `.pubignore` keeps
`pubspec_overrides.yaml` out of the package.

Then, on each of the two packages' **Admin** tab, transfer it to the publisher of
`data_fixture_dart`, and [enable automated publishing](#enable-automated-publishing)
for the next releases.

### Enable automated publishing

On the **Admin** tab of each of the three packages
(`https://pub.dev/packages/<package>/admin`), under **Automated publishing**:

1. enable publishing from GitHub Actions;
2. set the repository to `MyLittleSuite/data_fixture_dart`;
3. set the tag pattern to `{{version}}`, with no `v` prefix;
4. leave publishing from `push` events enabled, and require no GitHub Actions
   environment: the workflow uses none.

`data_fixture_dart` already exists: check that its tag pattern is the same.

### Push the tag

Push the tag `4.0.0`, as in [Release a version](#release-a-version). It publishes
`data_fixture_dart` and skips the two packages already on pub.dev.
