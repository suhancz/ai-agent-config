#!/usr/bin/env bash
set -euo pipefail

main() {
  local repo="suhancz/ai-agent-config"
  local files=(
    scripts/check-changelog.sh
    scripts/compile-changelog.sh
    scripts/fix-exec-perms.sh
    scripts/sync-helpers.sh
    changelog.d/TEMPLATE.md
    .github/workflows/changelog-check.yml
    .github/workflows/exec-permissions.yml
  )
  local tmp; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

  local f
  for f in "${files[@]}"; do
    mkdir -p "$tmp/$(dirname "$f")"
    gh api -H "Accept: application/vnd.github.raw" "repos/$repo/contents/$f" > "$tmp/$f"
  done

  for f in "${files[@]}"; do
    mkdir -p "$(dirname "$f")"
    cp -- "$tmp/$f" "$f.new"
    case "$f" in scripts/*.sh) chmod +x "$f.new";; esac
    mv -f -- "$f.new" "$f"
    case "$f" in scripts/*.sh) git update-index --add --chmod=+x -- "$f";; esac
  done

  git status --short -- scripts changelog.d .github/workflows
  exit 0
}

main "$@"
