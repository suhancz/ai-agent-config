#!/usr/bin/env bash
set -euo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/scripts/fix-exec-perms.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q
git config user.name test; git config user.email test@example.com

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
expect() {
  local name="$1" want="$2"; shift 2
  local got=0; "$@" >/dev/null 2>&1 || got=$?
  if [ "$got" -eq "$want" ]; then ok "$name"; else bad "$name (exit $got, wanted $want)"; fi
}
mode_of() { git ls-files -s -- "$1" | cut -d' ' -f1; }
expect_mode() {
  if [ "$(mode_of "$1")" = "$2" ]; then ok "$3"; else bad "$3 (got $(mode_of "$1"), wanted $2)"; fi
}
set_x()   { git rm -q --cached -- "$1"; git add --chmod=+x -- "$1"; }
unset_x() { git update-index --chmod=-x -- "$1"; }

shebang_files=(
  "with-shebang.sh"
  "sub/nested.sh"
  "sub/deeper/very/deep.sh"
  "dir with space/spaced script.sh"
)

mkdir -p sub/deeper/very "dir with space"
for f in "${shebang_files[@]}"; do printf '#!/usr/bin/env bash\necho hi\n' > "$f"; chmod 644 "$f"; done
printf 'echo hi\n' > no-shebang.sh
printf 'echo hi\n' > no-shebang-exec.sh
printf 'echo hi\n' > sub/no-shebang.sh
printf '#!/usr/bin/env bash\necho hi\n' > already-exec.sh
chmod 644 no-shebang.sh sub/no-shebang.sh
chmod 755 already-exec.sh no-shebang-exec.sh
ln -s with-shebang.sh link-to-shebang.sh
ln -s no-shebang.sh link-to-plain.sh
ln -s does-not-exist.sh dangling.sh
git add -A; git commit -qm init

for f in "${shebang_files[@]}"; do unset_x "$f"; done
expect "check fails: shebang without exec bit" 1 bash "$script" check

out="$(bash "$script" check 2>&1 || true)"
if echo "$out" | grep -qE 'link-to-shebang|link-to-plain|dangling'; then
  bad "symlinks must not be reported"
else
  ok "only the target is reported, not symlinks"
fi
for f in "sub/nested.sh" "sub/deeper/very/deep.sh" "dir with space/spaced script.sh"; do
  if echo "$out" | grep -qF -- "$f"; then ok "reported: $f"; else bad "not reported: $f"; fi
done
if echo "$out" | grep -qF "sub/no-shebang.sh"; then bad "sub/no-shebang.sh must not be reported"; else ok "sub/no-shebang.sh not reported"; fi

for f in "with-shebang.sh" "sub/nested.sh"; do set_x "$f"; done
expect "check still fails while deeper files lack the bit" 1 bash "$script" check

for f in "sub/deeper/very/deep.sh" "dir with space/spaced script.sh"; do set_x "$f"; done
expect "check passes: all shebang files executable" 0 bash "$script" check

for f in "${shebang_files[@]}"; do unset_x "$f"; done
expect "fix mode exits 0" 0 bash "$script" fix
for f in "${shebang_files[@]}"; do expect_mode "$f" 100755 "fix sets 100755: $f"; done

expect_mode no-shebang.sh      100644 "no-shebang 644 file not auto-fixed"
expect_mode sub/no-shebang.sh  100644 "subdirectory no-shebang file not auto-fixed"
expect_mode no-shebang-exec.sh 100755 "no-shebang 755 file not stripped"
expect_mode already-exec.sh    100755 "already-executable shebang file unchanged"

expect_mode link-to-shebang.sh 120000 "symlink to shebang file stays a symlink"
expect_mode link-to-plain.sh   120000 "symlink to plain file stays a symlink"
expect_mode dangling.sh        120000 "dangling symlink stays a symlink"
if [ -L link-to-shebang.sh ] && [ "$(readlink link-to-shebang.sh)" = "with-shebang.sh" ]; then
  ok "symlink target unchanged on disk"
else
  bad "symlink changed on disk"
fi

if git status --porcelain --untracked-files=no | grep -qE 'no-shebang|link-to|dangling'; then
  bad "unexpected changes to no-shebang files or symlinks"
else
  ok "no-shebang files and symlinks not modified"
fi

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
