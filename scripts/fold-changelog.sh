#!/usr/bin/env bash
set -euo pipefail

# Folds every changelog fragment into CHANGELOG.md and removes the fragment.
# Each fragment becomes "### <name>" with its own headings one level lower, so equal
# headings of different fragments are not siblings (markdownlint MD024 siblings_only).
# A fragment whose text is already in CHANGELOG.md is only removed, never added twice.
# Usage: fold-changelog.sh [version]
#   no version: the notes go into the "## Unreleased" section
#   version:    the "## Unreleased" section (if any) becomes "## <version> - <date>"

ver="${1:-}"
title="# Changelog"

shifted() { sed 's/^## /#### /' "$1"; }

already_in_changelog() {
  [ -f CHANGELOG.md ] || return 1
  FRAGMENT="$(shifted "$1")" \
    awk 'BEGIN { RS = "\001" } index($0, ENVIRON["FRAGMENT"]) { found = 1 } END { exit !found }' CHANGELOG.md
}

new=(); known=()
for f in changelog.d/*.md; do
  [ -e "$f" ] || continue
  [ "$f" = "changelog.d/TEMPLATE.md" ] && continue
  if already_in_changelog "$f"; then known+=("$f"); else new+=("$f"); fi
done

if [ -n "$ver" ] && [ -f CHANGELOG.md ] && grep -qF -- "## $ver - " CHANGELOG.md; then
  echo "Version $ver already in CHANGELOG.md" >&2
  exit 1
fi

if [ "${#new[@]}" -eq 0 ] && ! grep -qx '## Unreleased' CHANGELOG.md 2>/dev/null; then
  [ "${#known[@]}" -eq 0 ] || git rm -q -- "${known[@]}"
  echo "Nothing to fold; removed ${#known[@]} fragment(s) that are already in CHANGELOG.md"
  exit 0
fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
block="$tmp/block"; out="$tmp/out"
: > "$block"
for f in "${new[@]}"; do
  name="$(basename "$f" .md | sed 's/^[0-9]*-//')"
  { echo "### $name"; echo; shifted "$f"; echo; } >> "$block"
done

if [ -n "$ver" ]; then heading="## $ver - $(date +%F)"; else heading="## Unreleased"; fi

{
  echo "$title"; echo
  if [ -f CHANGELOG.md ]; then
    if [ "$(head -n1 CHANGELOG.md)" = "$title" ]; then
      tail -n +2 CHANGELOG.md | sed '/./,$!d'
    else
      cat CHANGELOG.md
    fi
  fi
} > "$tmp/base"

if grep -qx '## Unreleased' "$tmp/base"; then
  awk -v heading="$heading" -v blockfile="$block" '
    BEGIN { while ((getline l < blockfile) > 0) text = text l "\n" }
    /^## Unreleased$/ && !seen { seen = 1; inside = 1; print heading; next }
    inside && /^## / { printf "%s", text; inside = 0 }
    { print }
    END { if (inside) printf "%s", text }
  ' "$tmp/base" > "$out"
else
  awk -v heading="$heading" -v blockfile="$block" '
    BEGIN { while ((getline l < blockfile) > 0) text = text l "\n" }
    /^## / && !placed { print heading; print ""; printf "%s", text; placed = 1 }
    { print }
    END { if (!placed) { print heading; print ""; printf "%s", text } }
  ' "$tmp/base" > "$out"
fi

sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$out" > "$tmp/final"
mv -f "$tmp/final" CHANGELOG.md
all=("${new[@]}" "${known[@]}")
[ "${#all[@]}" -eq 0 ] || git rm -q -- "${all[@]}"
echo "Folded ${#new[@]} fragment(s), removed ${#known[@]} already present, under: $heading"
