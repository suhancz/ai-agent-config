#!/usr/bin/env bash
set -euo pipefail

# Folds the changelog notes of the checked-out default branch and pushes the result.
# Called by the Fold changelog workflow; run it in the checkout, with full history.
# Environment:
#   BRANCH        branch to push to
#   BEFORE        commit before the push that started the run
#   PUSHED_SHA    commit of the push that started the run
#   REPO          owner/name, used for the default push URL
#   GITHUB_TOKEN  token for the push
#   PUSH_URL      optional, replaces the GitHub URL (used by the tests)
#   GITHUB_OUTPUT optional, receives release, version and sha

: "${BRANCH:?BRANCH is required}"
: "${PUSHED_SHA:?PUSHED_SHA is required}"
BEFORE="${BEFORE:-}"
push_url="${PUSH_URL:-https://github.com/${REPO:?REPO is required}.git}"
output="${GITHUB_OUTPUT:-/dev/null}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

version="$(git show "${PUSHED_SHA}:VERSION" 2>/dev/null | tr -d '[:space:]')" || version=""

changed=false
if names="$(git diff --name-only "$BEFORE" "$PUSHED_SHA" -- VERSION 2>/dev/null)" && grep -qx VERSION <<< "$names"; then
  changed=true
fi

release=false
if [ "$changed" = true ] && [ -n "$version" ]; then
  release=true
fi
echo "VERSION changed in this push: ${changed} (${version:-none})"

if [ "$release" = true ] && [[ "$version" != *-rc.* ]]; then
  bash "$here/fold-changelog.sh" "$version"
else
  bash "$here/fold-changelog.sh"
fi

git add -A CHANGELOG.md changelog.d
if git diff --cached --quiet; then
  echo "Nothing to commit"
else
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  if [ "$release" = true ]; then
    git commit -q -m "Fold the changelog for ${version}"
  else
    git commit -q -m "Fold changelog fragments into CHANGELOG.md"
  fi
  auth="$(printf 'x-access-token:%s' "${GITHUB_TOKEN:-}" | base64 | tr -d '\n')"
  git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic ${auth}" \
    push "$push_url" "HEAD:refs/heads/${BRANCH}"
  echo "Pushed $(git rev-parse HEAD)"
fi

{
  echo "release=${release}"
  echo "version=${version}"
  echo "sha=$(git rev-parse HEAD)"
} >> "$output"
