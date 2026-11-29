#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/scripts/fold-changelog.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q; git config user.name test; git config user.email test@example.com

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
check() { local good="$1" msg="$2"; shift 2; if "$@"; then ok "$good"; else bad "$msg"; fi; }
count() { grep -c -- "$1" CHANGELOG.md || true; }
clean_end() { [ -n "$(tail -c1 CHANGELOG.md)" ] && return 1; [ -n "$(tail -n1 CHANGELOG.md)" ]; }
no_double_blank() { ! awk 'prev == "" && $0 == "" && NR > 1 { found = 1 } { prev = $0 } END { exit !found }' CHANGELOG.md; }

mkdir changelog.d
printf '## Summary (ELI5)\nTODO-FILL\n' > changelog.d/TEMPLATE.md
printf '## Summary (ELI5)\nFirst thing.\n\n## What changed\n- A\n' > changelog.d/20261101-a.md
git add -A; git commit -qm init

bash "$script" >/dev/null
check "title first when the changelog did not exist" "title missing" test "$(head -n1 CHANGELOG.md)" = "# Changelog"
check "unreleased section created" "unreleased section missing" grep -qx '## Unreleased' CHANGELOG.md
check "fragment gets its own heading" "fragment heading missing" grep -qx '### a' CHANGELOG.md
check "fragment headings demoted twice" "headings not demoted" grep -qxF '#### Summary (ELI5)' CHANGELOG.md
check "fragment removed" "fragment still present" test ! -e changelog.d/20261101-a.md
check "template kept" "template removed" test -e changelog.d/TEMPLATE.md
check "template not folded" "template leaked" test "$(count TODO-FILL)" = 0
check "file ends with one newline" "bad end of file" clean_end

git add -A; git commit -qm one
printf '## Summary (ELI5)\nSecond thing.\n' > changelog.d/20261102-b.md
git add -A; git commit -qm two
bash "$script" >/dev/null
check "second fragment joins the same section" "unreleased duplicated" test "$(count '^## Unreleased$')" = 1
check "both fragments present" "a fragment is missing" test "$(count 'First thing\.\|Second thing\.')" = 2
check "equal headings sit under different fragment headings" "equal headings are siblings" test "$(count '^#### Summary (ELI5)$')" = 2
check "no double blank lines" "double blank line" no_double_blank

before="$(sha256sum CHANGELOG.md)"
git add -A; git commit -qm three
bash "$script" >/dev/null
check "no fragments leaves the changelog unchanged" "changelog changed without fragments" test "$before" = "$(sha256sum CHANGELOG.md)"

bash "$script" 1.0.0 >/dev/null
check "unreleased renamed to the version" "version heading missing" grep -q '^## 1.0.0 - ' CHANGELOG.md
check "no unreleased left after the version" "unreleased still present" test "$(count '^## Unreleased$')" = 0
check "notes kept under the version" "notes lost" test "$(count 'First thing\.\|Second thing\.')" = 2
git add -A; git commit -qm release

printf '## Summary (ELI5)\nThird thing.\n' > changelog.d/20261103-c.md
git add -A; git commit -qm four
bash "$script" >/dev/null
a="$(grep -nx '## Unreleased' CHANGELOG.md | head -n1 | cut -d: -f1)"; b="$(grep -n '^## 1.0.0 - ' CHANGELOG.md | head -n1 | cut -d: -f1)"
check "new unreleased section above the last version" "section order wrong ($a vs $b)" test "$a" -lt "$b"
check "exactly one title" "title duplicated" test "$(count '^# Changelog$')" = 1
check "no double blank lines after a second section" "double blank line" no_double_blank
check "file still ends with one newline" "bad end of file" clean_end

git add -A; git commit -qm five
printf '## Summary (ELI5)\nFourth thing.\n' > changelog.d/20261104-d.md
git add -A; git commit -qm six
before="$(sha256sum CHANGELOG.md)"
rc=0; bash "$script" 1.0.0 >/dev/null 2>&1 || rc=$?
check "duplicate version refused" "duplicate version accepted" test "$rc" -ne 0
check "changelog unchanged after refusal" "changelog changed after refusal" test "$before" = "$(sha256sum CHANGELOG.md)"
check "fragment kept after refusal" "fragment removed after refusal" test -e changelog.d/20261104-d.md

git rm -q changelog.d/20261104-d.md; git commit -qm seven
bash "$script" 2.0.0 >/dev/null
check "unreleased notes released without a fragment" "unreleased not renamed" grep -q '^## 2.0.0 - ' CHANGELOG.md
git add -A; git commit -qm eight
before="$(sha256sum CHANGELOG.md)"
bash "$script" 3.0.0 >/dev/null
check "version without any notes changes nothing" "empty section written" test "$before" = "$(sha256sum CHANGELOG.md)"

printf '## Summary (ELI5)\nFirst thing.\n\n## What changed\n- A\n' > changelog.d/20261101-a.md
printf '## Summary (ELI5)\nBrand new.\n' > changelog.d/20261105-e.md
git add -A; git commit -qm ten
bash "$script" >/dev/null
check "fragment already in the changelog is removed" "known fragment kept" test ! -e changelog.d/20261101-a.md
check "known fragment is not added twice" "known fragment duplicated" test "$(count 'First thing\.')" = 1
check "new fragment is added" "new fragment missing" test "$(count 'Brand new\.')" = 1

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
