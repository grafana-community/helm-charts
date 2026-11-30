#!/usr/bin/env bash

set -euo pipefail

chart_directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
scratch_directory=${TMPDIR:-${XDG_CACHE_HOME:-$HOME/.cache}/tmp}
mkdir -p "$scratch_directory"
temporary_directory=$(mktemp -d "$scratch_directory/tempo-umbrella.XXXXXX")
trap 'rm -rf "$temporary_directory"' EXIT

cp -R "$chart_directory/ci/umbrella" "$temporary_directory/umbrella"
mkdir -p "$temporary_directory/umbrella/charts"
helm package "$chart_directory" --destination "$temporary_directory/umbrella/charts"
helm unittest --strict --with-subchart=false --file 'tests/*_test.yaml' "$temporary_directory/umbrella"
