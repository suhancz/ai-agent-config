#!/usr/bin/env bash
set -euo pipefail
ver="${1:?usage: compile-changelog.sh <version>}"
shopt -s nullglob
frags=(changelog.d/*.md)
frags=("${frags[@]/changelog.d\/TEMPLATE.md/}")
files=(); for f in "${frags[@]}"; do [ -n "$f" ] && files+=("$f"); done
[ "${#files[@]}" -gt 0 ] || { echo "No fragments to compile" >&2; exit 1; }

tmp="$(mktemp)"
{
  echo "## $ver - $(date +%F)"; echo
  for f in "${files[@]}"; do
    sed 's/^## /### /' "$f"; echo
  done
  [ -f CHANGELOG.md ] && cat CHANGELOG.md || echo "# Changelog"
} > "$tmp"
mv "$tmp" CHANGELOG.md
git rm -q "${files[@]}"
