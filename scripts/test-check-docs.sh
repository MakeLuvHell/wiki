#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

worktree_root='.worktrees'
worktree_root_created=0
if [[ ! -d "$worktree_root" ]]; then
  mkdir "$worktree_root"
  worktree_root_created=1
fi

worktree_fixture_dir="$(mktemp -d "$worktree_root/docs-check-fixture.XXXXXX")"
worktree_fixture="$worktree_fixture_dir/ignored.md"
valid_fixture="$(mktemp --suffix=.md)"
printf '%s\n' 'not a valid maintained page' > "$worktree_fixture"
printf '%s\n' '# Valid fixture' > "$valid_fixture"

set +e
./scripts/check-docs.sh "$valid_fixture" >/dev/null 2>&1
status=$?
set -e

rm -f "$worktree_fixture" "$valid_fixture"
rmdir "$worktree_fixture_dir"
if ((worktree_root_created)); then
  rmdir "$worktree_root"
fi

if ((status != 0)); then
  printf 'nested worktree: expected documentation check to ignore .worktrees/\n' >&2
  exit 1
fi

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
  'external image' \
  '![dead image](https://example.invalid/image.png)'

expect_dead_link \
  'missing relative link' \
  '[missing](./file-that-does-not-exist.md)'

set +e
output="$(./scripts/check-docs.sh ./file-that-does-not-exist.md 2>&1)"
status=$?
set -e

if ((status == 0)); then
  printf 'missing input: expected documentation check to fail\n' >&2
  exit 1
fi

if ! grep -q 'not a readable Markdown file' <<<"$output"; then
  printf 'missing input: expected readable-file error, got:\n%s\n' \
    "$output" >&2
  exit 1
fi

fixture="$(mktemp --suffix=.md)"
retry_state="$(mktemp)"
printf '%s\n' '[eventually alive](https://example.invalid/transient)' > "$fixture"

set +e
output="$(
  PATH="$repo_root/scripts/test-fixtures:$PATH" \
    WIKI_TEST_CURL_STATE="$retry_state" \
    ./scripts/check-docs.sh "$fixture" 2>&1
)"
status=$?
set -e

attempts="$(<"$retry_state")"
rm -f "$fixture" "$retry_state"

if ((status != 0)); then
  printf 'transient external failure: expected retry to recover, got:\n%s\n' \
    "$output" >&2
  exit 1
fi

if [[ "$attempts" != '3' ]]; then
  printf 'transient external failure: expected 3 requests, got %s\n' \
    "$attempts" >&2
  exit 1
fi

fixture_trigger_count="$(awk '
  $0 == "      - \"scripts/test-fixtures/**\"" { count += 1 }
  END { print count + 0 }
' .github/workflows/docs.yml)"

if [[ "$fixture_trigger_count" != '2' ]]; then
  printf 'workflow: expected test fixtures in both path filters, got %s\n' \
    "$fixture_trigger_count" >&2
  exit 1
fi
