#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

fixture="$(mktemp --suffix=.md)"
trap 'rm -f "$fixture"' EXIT
printf '[dead](https://example.invalid/not-found)\n' > "$fixture"

set +e
output="$(./scripts/check-docs.sh "$fixture" 2>&1)"
status=$?
set -e

if ((status == 0)); then
  printf 'expected dead link check to fail\n' >&2
  exit 1
fi

if ! grep -q 'dead links' <<<"$output"; then
  printf 'expected dead link summary, got:\n%s\n' "$output" >&2
  exit 1
fi
