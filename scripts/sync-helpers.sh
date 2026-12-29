#!/usr/bin/env bash
set -euo pipefail

main() {
  local repo="suhancz/ai-agent-config"
  # Keep this list explicit: add every new shared repository helper in the
  # same change that introduces it. Do not distribute agent-local helpers.
  # The Windows form lists the same files:
  # https://github.com/suhancz/ai-agent-config/blob/main/scripts/sync-helpers.ps1
  local files=(
    scripts/check-changelog.sh
    scripts/compile-changelog.sh
    scripts/fix-exec-perms.sh
    scripts/sync-helpers.sh
    scripts/sync-helpers.ps1
    helpers/mask-log.sh
    helpers/publish-ci-log.sh
    helpers/split_lint_log.py
    changelog.d/TEMPLATE.md
    .github/workflows/changelog-check.yml
    .github/workflows/exec-permissions.yml
    .github/workflows/duplicates.yml
    .github/workflows/commit-messages.yml
    .github/linters/.jscpd.json
    .commitlintrc.yml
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
    case "$f" in scripts/*.sh|scripts/*.ps1|helpers/*.sh) chmod +x "$f.new";; esac
    mv -f -- "$f.new" "$f"
    case "$f" in scripts/*.sh|scripts/*.ps1|helpers/*.sh) git update-index --add --chmod=+x -- "$f";; esac
  done

  git status --short -- scripts helpers changelog.d .github .commitlintrc.yml
  exit 0
}

main "$@"
