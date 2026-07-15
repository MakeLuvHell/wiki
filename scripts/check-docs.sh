#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

if [[ ! -x ./node_modules/.bin/markdownlint-cli2 ]] ||
  [[ ! -x ./node_modules/.bin/markdown-link-check ]]; then
  printf 'documentation dependencies missing; run npm ci\n' >&2
  exit 2
fi

./node_modules/.bin/markdownlint-cli2 \
  '**/*.md' \
  '#archive/**' \
  '#node_modules/**' \
  '#.worktrees/**'

check_local_links() {
  local file="$1"
  local output=''

  if output="$(./node_modules/.bin/markdown-link-check \
    -q -c .markdown-link-check.json "$file" 2>&1)" && \
    ! grep -Eq 'ERROR: [1-9][0-9]* dead links?' <<<"$output"; then
    return 0
  fi

  printf '%s\n' "$output" >&2
  return 1
}

check_external_url() {
  local url="$1"
  local output=''
  local attempt=1

  while ((attempt <= 3)); do
    if output="$(curl \
      --fail \
      --location \
      --silent \
      --show-error \
      --output /dev/null \
      --write-out 'HTTP %{http_code}' \
      --connect-timeout 15 \
      --max-time 45 \
      --user-agent 'wiki-doc-check/1.0' \
      "$url" 2>&1)"; then
      return 0
    fi

    if ((attempt < 3)); then
      sleep "$attempt"
    fi
    ((attempt += 1))
  done

  printf 'ERROR: dead links found\n  [x] %s\n  %s\n' "$url" "$output" >&2
  return 1
}

list_markdown_files() {
  if (($# > 0)); then
    printf '%s\0' "$@"
    return
  fi

  find . -type f -name '*.md' \
    -not -path './.git/*' \
    -not -path './.worktrees/*' \
    -not -path './archive/*' \
    -not -path './node_modules/*' \
    -print0 | sort -z
}

mapfile -d '' -t markdown_files < <(list_markdown_files "$@")

for file in "${markdown_files[@]}"; do
  if [[ ! -f "$file" ]] || [[ ! -r "$file" ]]; then
    printf 'not a readable Markdown file: %s\n' "$file" >&2
    exit 2
  fi
done

link_status=0
for file in "${markdown_files[@]}"; do
  if ! check_local_links "$file"; then
    link_status=1
  fi
done

external_output=''
if ! external_output="$(
  node ./scripts/extract-external-links.mjs "${markdown_files[@]}" 2>&1
)"; then
  printf '%s\n' "$external_output" >&2
  exit 1
fi

external_urls=()
if [[ -n "$external_output" ]]; then
  mapfile -t external_urls <<<"$external_output"
fi

for url in "${external_urls[@]}"; do
  if ! check_external_url "$url"; then
    link_status=1
  fi
done

exit "$link_status"
