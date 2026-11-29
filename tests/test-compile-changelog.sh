#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/scripts/compile-changelog.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q; git config user.name test; git config user.email test@example.com

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
check() { local good="$1" msg="$2"; shift 2; if "$@"; then ok "$good"; else bad "$msg"; fi; }
line_of() { grep -nF -- "$1" CHANGELOG.md | head -n1 | cut -d: -f1; }
ordered() { [ -n "$a" ] && [ -n "$b" ] && [ "$a" -lt "$b" ]; }

mkdir changelog.d
printf '## Summary (ELI5)\nTODO-FILL\n' > changelog.d/TEMPLATE.md
printf '## Summary (ELI5)\nFirst thing.\n\n## What changed\n- A\n' > changelog.d/20261101-a.md
git add -A; git commit -qm init

bash "$script" 1.0.0 >/dev/null
check "title on first line after run 1" "title not first after run 1" test "$(head -n1 CHANGELOG.md)" = "# Changelog"
check "version heading written" "version heading missing" grep -q '^## 1.0.0 - ' CHANGELOG.md
check "fragment headings demoted" "headings not demoted" grep -qF '### Summary (ELI5)' CHANGELOG.md
check "fragment text included" "fragment text missing" grep -qF 'First thing.' CHANGELOG.md
check "compiled fragment removed" "fragment still present" test ! -e changelog.d/20261101-a.md
check "template kept" "template removed" test -e changelog.d/TEMPLATE.md
if grep -qF 'TODO-FILL' CHANGELOG.md; then bad "template leaked into changelog"; else ok "template not compiled"; fi

git add -A; git commit -qm "release 1.0.0"
printf '## Summary (ELI5)\nSecond thing.\n\n## What changed\n- B\n' > changelog.d/20261115-b.md
git add -A; git commit -qm "more"

bash "$script" 1.1.0 >/dev/null
check "title still first after run 2" "title moved after run 2" test "$(head -n1 CHANGELOG.md)" = "# Changelog"
check "exactly one title" "title duplicated" test "$(grep -c '^# Changelog$' CHANGELOG.md)" = 1
a="$(line_of '## 1.1.0 - ')"; b="$(line_of '## 1.0.0 - ')"
check "newest version listed first" "version order wrong ($a vs $b)" ordered

git add -A; git commit -qm "release 1.1.0"
printf '## Summary (ELI5)\nThird.\n' > changelog.d/20261120-c.md
git add -A; git commit -qm "third"
before="$(sha256sum CHANGELOG.md)"
rc=0; bash "$script" 1.1.0 >/dev/null 2>&1 || rc=$?
check "duplicate version refused" "duplicate version accepted" test "$rc" -ne 0
check "changelog unchanged after refusal" "changelog changed after refusal" test "$before" = "$(sha256sum CHANGELOG.md)"
check "fragment kept after refusal" "fragment removed after refusal" test -e changelog.d/20261120-c.md

git rm -q changelog.d/20261120-c.md; git commit -qm cleanup
rc=0; bash "$script" 2.0.0 >/dev/null 2>&1 || rc=$?
check "no fragments makes script fail" "script succeeded with no fragments" test "$rc" -ne 0

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
