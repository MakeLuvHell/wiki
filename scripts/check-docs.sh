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
  '#node_modules/**'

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
  node ./scripts/extract-external-links.mjs "${markdown_files[@]}"
)

for url in "${external_urls[@]}"; do
  if ! check_external_url "$url"; then
    link_status=1
  fi
done

exit "$link_status"
