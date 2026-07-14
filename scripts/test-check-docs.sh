#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

expect_dead_link() {
  local label="$1"
  local markdown="$2"
  local fixture=''
  local output=''
  local status=0

  fixture="$(mktemp --suffix=.md)"
  printf '%s\n' "$markdown" > "$fixture"

  set +e
  output="$(./scripts/check-docs.sh "$fixture" 2>&1)"
  status=$?
  set -e
  rm -f "$fixture"

  if ((status == 0)); then
    printf '%s: expected dead link check to fail\n' "$label" >&2
    exit 1
  fi

  if ! grep -Eq 'dead links?' <<<"$output"; then
    printf '%s: expected dead link summary, got:\n%s\n' \
      "$label" "$output" >&2
    exit 1
  fi
}

expect_dead_link \
  'inline external link' \
  '[dead](https://example.invalid/inline-link)'

expect_dead_link \
  'reference-style external link' \
  $'[dead][target]\n\n[target]: https://example.invalid/reference-link'

expect_dead_link \
  'autolink external link' \
  '<https://example.invalid/autolink>'

expect_dead_link \
  'missing relative link' \
  '[missing](./file-that-does-not-exist.md)'
