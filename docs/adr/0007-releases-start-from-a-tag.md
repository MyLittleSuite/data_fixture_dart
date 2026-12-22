# Releases start from a tag

Pushing a tag equal to the `pubspec.yaml` version, such as `4.0.0`, runs the checks, creates the GitHub Release and publishes to pub.dev through OIDC. Nothing is released when a check fails or the tag and the version differ. This is the flow of the author's other Dart projects. Computing versions from commit messages was not adopted, to keep that flow.

Tags have no `v` prefix here, as in every earlier release of this package. The tag pattern configured on pub.dev must match.
