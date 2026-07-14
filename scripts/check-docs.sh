#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

npx --yes markdownlint-cli2@0.18.1 '**/*.md' '#archive/**'

check_links() {
  local file="$1"
  local output=''
  local attempt=1

  while ((attempt <= 2)); do
    if output="$(npx --yes markdown-link-check@3.13.7 \
      -q -c .markdown-link-check.json "$file" 2>&1)" && \
      ! grep -Eq 'ERROR: [1-9][0-9]* dead links' <<<"$output"; then
      return 0
    fi

    ((attempt += 1))
  done

  printf '%s\n' "$output" >&2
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

link_status=0
while IFS= read -r -d '' file; do
  if ! check_links "$file"; then
    link_status=1
  fi
done < <(list_markdown_files "$@")

exit "$link_status"
