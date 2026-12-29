#!/usr/bin/env bash
set -Eeuo pipefail
# A silent stop shows its line in the log
trap 'echo "FAIL - the test stopped at line ${LINENO}"' ERR

root="$(cd "$(dirname "$0")/.." && pwd)"
real="$root/scripts/sync-helpers.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

files=(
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
scripts=(scripts/check-changelog.sh scripts/compile-changelog.sh scripts/fix-exec-perms.sh scripts/sync-helpers.sh scripts/sync-helpers.ps1 helpers/mask-log.sh helpers/publish-ci-log.sh)

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "ok   - $1"; }
bad() { fail=$((fail+1)); echo "FAIL - $1"; }
check() { local good="$1" msg="$2"; shift 2; if "$@"; then ok "$good"; else bad "$msg"; fi; }

# The bash script, the Windows script and this test list the same files. The .ps1 file has CRLF
# line endings in the working tree (.gitattributes), so carriage returns are removed.
list_sh="$(sed -n '/local files=(/,/^  )/p' "$real" | grep -E '^    [^ ]' | tr -d ' ' | sort)"
list_ps="$(sed -n '/^[$]files = @(/,/^)/p' "$root/scripts/sync-helpers.ps1" | tr -d '\r' | grep -E "^  '" | tr -d " '" | sort)"
list_test="$(printf '%s\n' "${files[@]}" | sort)"
check "sync-helpers.sh and this test list the same files" "the list of sync-helpers.sh differs from the test" test "$list_sh" = "$list_test"
check "sync-helpers.ps1 and sync-helpers.sh list the same files" "the lists of sync-helpers.ps1 and sync-helpers.sh differ" test "$list_ps" = "$list_sh"

bin="$tmp/bin"; mkdir -p "$bin"
cat > "$bin/gh" <<'EOF'
#!/usr/bin/env bash
path="${@: -1}"
path="${path#repos/suhancz/ai-agent-config/contents/}"
f="$UPSTREAM/$path"
[ -f "$f" ] || { echo "gh: Not Found: $path" >&2; exit 1; }
cat "$f"
EOF
chmod +x "$bin/gh"

make_upstream() {
  local d="$1" f
  for f in "${files[@]}"; do
    mkdir -p "$d/$(dirname "$f")"
    printf 'upstream content of %s\n' "$f" > "$d/$f"
  done
  { cat "$real"; printf '\n# upstream-marker\n'; } > "$d/scripts/sync-helpers.sh"
}

make_local() {
  local d="$1" old="$2" f
  mkdir -p "$d/scripts"; cd "$d"
  git init -q; git config user.name test; git config user.email test@example.com
  cp "$real" scripts/sync-helpers.sh; chmod +x scripts/sync-helpers.sh
  if [ "$old" = 1 ]; then
    for f in "${files[@]}"; do
      [ "$f" = scripts/sync-helpers.sh ] && continue
      mkdir -p "$(dirname "$f")"; printf 'old content of %s\n' "$f" > "$f"
    done
  fi
  git add -A; git commit -qm init
  cd "$tmp"
}

run_sync() { (cd "$1" && PATH="$bin:$PATH" UPSTREAM="$2" bash scripts/sync-helpers.sh); }
# shasum exists on Linux and macOS; sha256sum does not exist on macOS
sums() { (cd "$1" && find scripts helpers changelog.d .github .commitlintrc.yml -type f 2>/dev/null | sort | xargs shasum -a 256); }

up="$tmp/upstream"; make_upstream "$up"

loc="$tmp/local1"; make_local "$loc" 0
rc=0; run_sync "$loc" "$up" >/dev/null 2>&1 || rc=$?
check "sync exits 0 on success" "sync exited $rc" test "$rc" -eq 0

for f in "${files[@]}"; do
  [ "$f" = scripts/sync-helpers.sh ] && continue
  if cmp -s "$loc/$f" "$up/$f"; then ok "fetched: $f"; else bad "missing or different: $f"; fi
done

check "script updated itself" "script did not update itself" grep -q 'upstream-marker' "$loc/scripts/sync-helpers.sh"

for f in "${scripts[@]}"; do
  check "executable on disk: $f" "not executable on disk: $f" test -x "$loc/$f"
  m="$(git -C "$loc" ls-files -s -- "$f" | cut -d' ' -f1)"
  check "index mode 100755: $f" "index mode $m: $f" test "$m" = 100755
done
for f in changelog.d/TEMPLATE.md .github/workflows/changelog-check.yml .github/workflows/exec-permissions.yml .github/workflows/duplicates.yml .github/workflows/commit-messages.yml .github/linters/.jscpd.json .commitlintrc.yml helpers/split_lint_log.py; do
  check "not executable: $f" "wrongly executable: $f" test ! -x "$loc/$f"
done

if find "$loc" -name '*.new' -not -path '*/.git/*' | grep -q .; then bad "leftover .new files"; else ok "no leftover .new files"; fi

rc=0; run_sync "$loc" "$up" >/dev/null 2>&1 || rc=$?
check "second run (using the updated script) exits 0" "second run exited $rc" test "$rc" -eq 0

up2="$tmp/upstream-incomplete"; make_upstream "$up2"
rm "$up2/.github/workflows/exec-permissions.yml"
loc2="$tmp/local2"; make_local "$loc2" 1
before="$(sums "$loc2")"
rc=0; run_sync "$loc2" "$up2" >/dev/null 2>&1 || rc=$?
check "failed download makes sync exit non-zero" "sync succeeded despite failed download" test "$rc" -ne 0
check "failed download leaves repo unchanged" "repo changed after failed download" test "$before" = "$(sums "$loc2")"
if find "$loc2" -name '*.new' -not -path '*/.git/*' | grep -q .; then bad "leftover .new after failure"; else ok "no .new files after failure"; fi

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
