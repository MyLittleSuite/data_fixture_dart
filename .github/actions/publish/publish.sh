#!/usr/bin/env bash
# Publishes the package of the current directory, named $PACKAGE, unless pub.dev
# already lists its version $VERSION.
set -euo pipefail

# A package that pub.dev does not have (404) and a failed lookup both leave the
# response empty, so they lead to publishing: nothing is skipped by mistake.
response=$(curl --fail --silent --show-error --max-time 30 --retry 3 \
  "https://pub.dev/api/packages/$PACKAGE") || response=''

listed=$(jq --arg version "$VERSION" \
  'any(.versions[].version; . == $version)' <<<"$response") || listed=false

if [[ $listed == true ]]; then
  echo "::notice::$PACKAGE $VERSION is already on pub.dev, so it is not published."
else
  dart pub publish --force
fi
