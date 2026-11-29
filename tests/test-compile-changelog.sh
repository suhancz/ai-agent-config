#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/scripts/compile-changelog.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q; git config user.name test; git config user.email test@example.com

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
line_of() { grep -nF -- "$1" CHANGELOG.md | head -n1 | cut -d: -f1; }

mkdir changelog.d
printf '## Summary (ELI5)\nTODO-FILL\n' > changelog.d/TEMPLATE.md
printf '## Summary (ELI5)\nFirst thing.\n\n## What changed\n- A\n' > changelog.d/20261101-a.md
git add -A; git commit -qm init

bash "$script" 1.0.0 >/dev/null
[ "$(head -n1 CHANGELOG.md)" = "# Changelog" ] && ok "title on first line after run 1" || bad "title not first after run 1"
grep -q '^## 1.0.0 - ' CHANGELOG.md && ok "version heading written" || bad "version heading missing"
grep -qF '### Summary (ELI5)' CHANGELOG.md && ok "fragment headings demoted" || bad "headings not demoted"
grep -qF 'First thing.' CHANGELOG.md && ok "fragment text included" || bad "fragment text missing"
[ ! -e changelog.d/20261101-a.md ] && ok "compiled fragment removed" || bad "fragment still present"
[ -e changelog.d/TEMPLATE.md ] && ok "template kept" || bad "template removed"
grep -qF 'TODO-FILL' CHANGELOG.md && bad "template leaked into changelog" || ok "template not compiled"

git add -A; git commit -qm "release 1.0.0"
printf '## Summary (ELI5)\nSecond thing.\n\n## What changed\n- B\n' > changelog.d/20261115-b.md
git add -A; git commit -qm "more"

bash "$script" 1.1.0 >/dev/null
[ "$(head -n1 CHANGELOG.md)" = "# Changelog" ] && ok "title still first after run 2" || bad "title moved after run 2"
[ "$(grep -c '^# Changelog$' CHANGELOG.md)" = 1 ] && ok "exactly one title" || bad "title duplicated"
a="$(line_of '## 1.1.0 - ')"; b="$(line_of '## 1.0.0 - ')"
[ -n "$a" ] && [ -n "$b" ] && [ "$a" -lt "$b" ] && ok "newest version listed first" || bad "version order wrong ($a vs $b)"

git add -A; git commit -qm "release 1.1.0"
printf '## Summary (ELI5)\nThird.\n' > changelog.d/20261120-c.md
git add -A; git commit -qm "third"
before="$(sha256sum CHANGELOG.md)"
rc=0; bash "$script" 1.1.0 >/dev/null 2>&1 || rc=$?
[ "$rc" -ne 0 ] && ok "duplicate version refused" || bad "duplicate version accepted"
[ "$before" = "$(sha256sum CHANGELOG.md)" ] && ok "changelog unchanged after refusal" || bad "changelog changed after refusal"
[ -e changelog.d/20261120-c.md ] && ok "fragment kept after refusal" || bad "fragment removed after refusal"

git rm -q changelog.d/20261120-c.md; git commit -qm cleanup
rc=0; bash "$script" 2.0.0 >/dev/null 2>&1 || rc=$?
[ "$rc" -ne 0 ] && ok "no fragments makes script fail" || bad "script succeeded with no fragments"

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
