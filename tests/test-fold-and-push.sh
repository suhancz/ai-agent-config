#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
script="$repo_root/scripts/fold-and-push.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL="$tmp/gitconfig" GIT_CONFIG_SYSTEM=/dev/null
git config --global user.name test
git config --global user.email test@example.com
git config --global init.defaultBranch main

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
check() { local good="$1" msg="$2"; shift 2; if "$@"; then ok "$good"; else bad "$msg"; fi; }

remote="$tmp/remote.git"
git init -q --bare "$remote"
work="$tmp/work"
git init -q "$work"
cd "$work"
mkdir changelog.d
printf '## Summary (ELI5)\nTODO-FILL\n' > changelog.d/TEMPLATE.md
echo 2026.11.29.2 > VERSION
git add -A; git commit -qm base
git push -q "$remote" HEAD:refs/heads/main

push_commit() {
  git add -A; git commit -qm "$1"
  git push -q "$remote" HEAD:refs/heads/main
}

run_fold() {
  local before="$1" pushed="$2"
  rm -rf "$tmp/checkout"; git clone -q "$remote" "$tmp/checkout"
  : > "$tmp/output"
  ( cd "$tmp/checkout" && BRANCH=main BEFORE="$before" PUSHED_SHA="$pushed" \
      PUSH_URL="$remote" GITHUB_TOKEN=dummy GITHUB_OUTPUT="$tmp/output" \
      bash "$script" >"$tmp/log" 2>&1 )
}
out() { grep "^$1=" "$tmp/output" | cut -d= -f2-; }
remote_head() { git --git-dir="$remote" rev-parse main; }

before="$(git rev-parse HEAD)"
printf '## Summary (ELI5)\nFirst note.\n' > changelog.d/20261129-a.md
push_commit "note a"
pushed="$(git rev-parse HEAD)"
run_fold "$before" "$pushed"
check "a note push folds without a release" "release flag wrong" test "$(out release)" = false
check "notes land under Unreleased" "no Unreleased section" bash -c "git --git-dir='$remote' show main:CHANGELOG.md | grep -qx '## Unreleased'"
check "the note file is removed on the remote" "note file still on the remote" bash -c "! git --git-dir='$remote' cat-file -e main:changelog.d/20261129-a.md 2>/dev/null"
check "the bot made the commit" "wrong author" test "$(git --git-dir="$remote" log -1 --format=%an main)" = "github-actions[bot]"
check "sha output is the remote head" "sha output wrong" test "$(out sha)" = "$(remote_head)"

git pull -q "$remote" main
before="$(git rev-parse HEAD)"
printf '## Summary (ELI5)\nSecond note.\n' > changelog.d/20261129-b.md
echo 2026.11.29.3 > VERSION
push_commit "release"
pushed="$(git rev-parse HEAD)"
run_fold "$before" "$pushed"
check "a VERSION change asks for a release" "release flag wrong" test "$(out release)" = true
check "version output is set" "version output wrong" test "$(out version)" = 2026.11.29.3
check "versioned section exists" "no versioned section" bash -c "git --git-dir='$remote' show main:CHANGELOG.md | grep -q '^## 2026.11.29.3 - '"
check "no Unreleased section is left" "Unreleased left" bash -c "! git --git-dir='$remote' show main:CHANGELOG.md | grep -qx '## Unreleased'"
check "both notes are in the version section" "a note is missing" bash -c "[ \"\$(git --git-dir='$remote' show main:CHANGELOG.md | grep -c 'First note\.\|Second note\.')\" = 2 ]"
check "release sha is the remote head" "sha output wrong" test "$(out sha)" = "$(remote_head)"

git pull -q "$remote" main
before="$(git rev-parse HEAD)"
printf '## Summary (ELI5)\nThird note.\n' > changelog.d/20261129-c.md
echo 2026.11.29.4-rc.1 > VERSION
push_commit "test release"
pushed="$(git rev-parse HEAD)"
run_fold "$before" "$pushed"
check "a test release is requested" "release flag wrong" test "$(out release)" = true
check "a test release keeps notes in Unreleased" "notes not under Unreleased" bash -c "git --git-dir='$remote' show main:CHANGELOG.md | grep -qx '## Unreleased' && ! git --git-dir='$remote' show main:CHANGELOG.md | grep -q 'rc.1 - '"

git pull -q "$remote" main
before="$(git rev-parse HEAD)"
echo "edit" >> changelog.d/TEMPLATE.md
push_commit "template"
pushed="$(git rev-parse HEAD)"
head_before="$(remote_head)"
run_fold "$before" "$pushed"
check "nothing to fold makes no commit" "unexpected commit" test "$(remote_head)" = "$head_before"
check "no release without a VERSION change" "release flag wrong" test "$(out release)" = false

git pull -q "$remote" main
before="$(git rev-parse HEAD)"
printf '## Summary (ELI5)\nFourth note.\n' > changelog.d/20261129-d.md
echo 2026.11.29.3 > VERSION
push_commit "duplicate version"
pushed="$(git rev-parse HEAD)"
head_before="$(remote_head)"
rc=0; run_fold "$before" "$pushed" || rc=$?
check "an already used version fails" "duplicate version accepted" test "$rc" -ne 0
check "a failed fold pushes nothing" "remote changed after failure" test "$(remote_head)" = "$head_before"

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
