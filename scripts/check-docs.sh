#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

npx --yes markdownlint-cli2@0.18.1 '**/*.md' '#archive/**'

check_local_links() {
  local file="$1"
  local output=''

  if output="$(npx --yes markdown-link-check@3.13.7 \
    -q -c .markdown-link-check.json "$file" 2>&1)" && \
    ! grep -Eq 'ERROR: [1-9][0-9]* dead links' <<<"$output"; then
    return 0
  fi

  printf '%s\n' "$output" >&2
  return 1
}

check_external_url() {
  local url="$1"
  local output=''

  if output="$(curl \
    --fail \
    --location \
    --silent \
    --show-error \
    --output /dev/null \
    --write-out 'HTTP %{http_code}' \
    --retry 2 \
    --retry-all-errors \
    --retry-delay 1 \
    --connect-timeout 15 \
    --max-time 45 \
    --user-agent 'wiki-doc-check/1.0' \
    "$url" 2>&1)"; then
    return 0
  fi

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
    -not -path './archive/*' \
    -not -path './node_modules/*' \
    -print0 | sort -z
}

mapfile -d '' -t markdown_files < <(list_markdown_files "$@")

link_status=0
for file in "${markdown_files[@]}"; do
  if ! check_local_links "$file"; then
    link_status=1
  fi
done

mapfile -t external_urls < <(
  rg -o --no-filename '\(https?://[^ )]+\)' "${markdown_files[@]}" |
    sed -E 's/^\((.*)\)$/\1/' |
    sort -u
)

for url in "${external_urls[@]}"; do
  if ! check_external_url "$url"; then
    link_status=1
  fi
done

exit "$link_status"
