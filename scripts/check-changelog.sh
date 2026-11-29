#!/usr/bin/env bash
set -euo pipefail

template="changelog.d/TEMPLATE.md"
placeholder="TODO-FILL"

[ -f "$template" ] || { echo "::error::$template is missing"; exit 1; }

mapfile -t required < <(grep -E '^## ' "$template")
[ "${#required[@]}" -gt 0 ] || { echo "::error::$template has no '## ' headings"; exit 1; }

base="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || true)"
if [ -z "$base" ]; then
  if git rev-parse --verify -q origin/main >/dev/null; then base=origin/main; else base=origin/master; fi
fi
mb="$(git merge-base HEAD "$base")"

frag='changelog.d/*.md'
skip=':!changelog.d/TEMPLATE.md'
added="$(git diff --name-only --diff-filter=AM "$mb"...HEAD -- "$frag" "$skip")"
deleted="$(git diff --name-only --diff-filter=D "$mb"...HEAD -- "$frag" "$skip")"
changed_cl="$(git diff --name-only "$mb"...HEAD -- CHANGELOG.md)"

if [ -z "$added" ] && [ -n "$deleted" ] && [ -n "$changed_cl" ]; then
  echo "Release commit: exempt"
  exit 0
fi

changed_all="$(git diff --name-only "$mb"...HEAD)"
if [ "$changed_all" = "VERSION" ]; then
  echo "Version-only commit: exempt"
  exit 0
fi

[ -n "$added" ] || { echo "::error::No changelog fragment added/changed vs $base"; exit 1; }

fail=0
while IFS= read -r f; do
  for h in "${required[@]}"; do
    grep -qxF -- "$h" "$f" || { echo "::error file=$f::missing heading from $template: $h"; fail=1; }
  done
  if grep -qF -- "$placeholder" "$f"; then
    echo "::error file=$f::still contains $placeholder"; fail=1
  fi
done <<< "$added"

[ "$fail" -eq 0 ] || exit 1
echo "Changelog OK: $(echo "$added" | tr '\n' ' ')"
