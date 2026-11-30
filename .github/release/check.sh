#!/usr/bin/env bash
# Written by pharo-release-tools, from its release/ directory: change it there.
#
# Compares the version this repository declares, which .github/release/version
# prints, with its highest vX.Y.Z tag on origin.
#
#   check.sh pull-request   fail when the declared version is below that tag
#   check.sh release        the same, then say in GITHUB_OUTPUT whether the
#                           declared version is still to be released
set -euo pipefail

mode=${1:?Say pull-request or release}
declared="$(bash .github/release/version)"
if ! [[ "$declared" =~ ^([0-9]+\.[0-9]+\.[0-9]+)(-[0-9A-Za-z.-]+)?$ ]]; then
  echo ".github/release/version printed '$declared', which is no SemVer version." >&2
  exit 1
fi
core=${BASH_REMATCH[1]}

latest="$(git ls-remote --tags --refs origin 'refs/tags/v*' |
  sed -nE 's|.*refs/tags/v([0-9]+\.[0-9]+\.[0-9]+)$|\1|p' | sort -V | tail -n 1)"
if [ -n "$latest" ] && [ "$(printf '%s\n%s\n' "$latest" "$core" | sort -V | head -n 1)" != "$latest" ]; then
  echo "The declared version $declared is below the latest release, v$latest." >&2
  exit 1
fi
echo "Declared $declared; the latest release is ${latest:+v}${latest:-none}."

[ "$mode" = release ] || exit 0

say() {
  echo "$1" >> "${GITHUB_OUTPUT:-/dev/null}"
}
if [ "$declared" != "$core" ]; then
  echo "$declared is a prerelease; nothing to release."
  say should_release=false
elif git ls-remote --exit-code --refs origin "refs/tags/v$declared" >/dev/null; then
  echo "v$declared is released already; nothing to release."
  say should_release=false
else
  echo "v$declared is to be released."
  say "version=$declared"
  say "tag=v$declared"
  say should_release=true
fi
