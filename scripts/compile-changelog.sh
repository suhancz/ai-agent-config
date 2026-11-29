#!/usr/bin/env bash
set -euo pipefail

ver="${1:?usage: compile-changelog.sh <version>}"
title="# Changelog"

files=()
for f in changelog.d/*.md; do
  [ -e "$f" ] || continue
  [ "$f" = "changelog.d/TEMPLATE.md" ] && continue
  files+=("$f")
done
[ "${#files[@]}" -gt 0 ] || { echo "No fragments to compile" >&2; exit 1; }

if [ -f CHANGELOG.md ] && grep -qF -- "## $ver - " CHANGELOG.md; then
  echo "Version $ver already in CHANGELOG.md" >&2
  exit 1
fi

section="$(mktemp)"; out="$(mktemp)"
trap 'rm -f "$section" "$out"' EXIT

{
  echo "## $ver - $(date +%F)"; echo
  for f in "${files[@]}"; do
    sed 's/^## /### /' "$f"; echo
  done
} > "$section"

{
  echo "$title"; echo
  cat "$section"
  if [ -f CHANGELOG.md ]; then
    if [ "$(head -n1 CHANGELOG.md)" = "$title" ]; then
      tail -n +2 CHANGELOG.md | sed '/./,$!d'
    else
      cat CHANGELOG.md
    fi
  fi
} > "$out"

mv -f "$out" CHANGELOG.md
git rm -q -- "${files[@]}"
