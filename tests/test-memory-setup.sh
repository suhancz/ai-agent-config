#!/usr/bin/env bash
# What this checks: the memory step of setup.sh. Setup links the shared memory file into the
# private memory folder, creates the private local memory file once, and never overwrites it.
# Every case runs setup.sh with its own temporary home and an empty list of agents, so that
# nothing outside the temporary folder changes. It runs on Linux and on macOS.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
pass=0
fail=0
ok() { pass=$((pass + 1)); echo "ok   - $1"; }
bad() { fail=$((fail + 1)); echo "FAIL - $1"; }
check() {
  local good="$1" msg="$2"
  shift 2
  if "$@"; then ok "$good"; else bad "$msg"; fi
}

for tool in python3.12 git; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    if [ -n "${CI:-}" ]; then
      echo "FAIL - $tool is missing in CI"
      exit 1
    fi
    echo "skip - $tool is missing on this machine"
    exit 0
  fi
done

tmp="$(mktemp -d)"
tmp="$(cd "$tmp" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT

mode_of() { stat -c '%a' "$1" 2>/dev/null || stat -f '%Lp' "$1"; }

new_home() {
  local h="$tmp/$1"
  mkdir -p "$h/.config/ai-agent-config"
  : > "$h/.config/ai-agent-config/agents"
  printf '%s\n' "$h"
}

run_setup() {
  local h="$1"
  shift
  env HOME="$h" XDG_CONFIG_HOME="$h/.config" AI_AGENT_CONFIG_NO_WIN_CALLBACK=1 \
    GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 \
    bash "$root/setup.sh" "$@" > "$h/setup.out" 2>&1
}

link_target() { readlink "$1" 2>/dev/null || true; }

# A first run in an empty home.
h="$(new_home first)"
mem="$h/.config/ai-agent-config/memory"
rc=0
run_setup "$h" || rc=$?
check "Setup with no agent selected still finishes" "setup exited $rc" test "$rc" -eq 0
check "The shared memory is linked into the private memory folder" "no link at $mem/MEMORY.md" test -L "$mem/MEMORY.md"
check "The link leads to the memory file of this checkout" "the link leads to $(link_target "$mem/MEMORY.md")" test "$(link_target "$mem/MEMORY.md")" = "$root/memory/MEMORY.md"
check "A private local memory file is created" "no local memory file" test -f "$mem/LOCAL-MEMORY.md"
check "The local memory file can be read and written by its owner only" "the mode is $(mode_of "$mem/LOCAL-MEMORY.md")" test "$(mode_of "$mem/LOCAL-MEMORY.md")" = 600

# A second run keeps what the first run and the user left behind.
printf '2026-12-20 pending a test entry\n' >> "$mem/LOCAL-MEMORY.md"
before="$(cat "$mem/LOCAL-MEMORY.md")"
rc=0
run_setup "$h" || rc=$?
check "A second setup run finishes" "the second run exited $rc" test "$rc" -eq 0
check "A second setup run keeps the entries of the local memory file" "the local memory file changed" test "$(cat "$mem/LOCAL-MEMORY.md")" = "$before"
check "A second setup run keeps the link" "the link changed" test "$(link_target "$mem/MEMORY.md")" = "$root/memory/MEMORY.md"

# The request mode links the memory too.
h="$(new_home request)"
mem="$h/.config/ai-agent-config/memory"
rc=0
run_setup "$h" --request || rc=$?
check "Setup in request mode finishes" "request mode exited $rc" test "$rc" -eq 0
check "Setup in request mode links the shared memory" "no link at $mem/MEMORY.md" test -L "$mem/MEMORY.md"

# A local memory file that already exists is not touched.
h="$(new_home existing)"
mem="$h/.config/ai-agent-config/memory"
mkdir -p "$mem"
printf 'an old entry\n' > "$mem/LOCAL-MEMORY.md"
chmod 640 "$mem/LOCAL-MEMORY.md"
rc=0
run_setup "$h" || rc=$?
check "Setup finishes when a local memory file exists" "setup exited $rc" test "$rc" -eq 0
check "An existing local memory file keeps its text" "the text changed" test "$(cat "$mem/LOCAL-MEMORY.md")" = 'an old entry'
check "An existing local memory file keeps its mode" "the mode changed to $(mode_of "$mem/LOCAL-MEMORY.md")" test "$(mode_of "$mem/LOCAL-MEMORY.md")" = 640

# A different file where the link belongs is refused, and replaced only on request.
h="$(new_home conflict)"
mem="$h/.config/ai-agent-config/memory"
mkdir -p "$mem"
printf 'my own notes\n' > "$mem/MEMORY.md"
rc=0
run_setup "$h" || rc=$?
check "A different file in place of the link stops setup" "setup finished although a different file was in the way" test "$rc" -ne 0
check "A different file in place of the link is kept" "the different file changed" test "$(cat "$mem/MEMORY.md")" = 'my own notes'
check "A different file in place of the link is not turned into a link" "the different file became a link" test ! -L "$mem/MEMORY.md"
rc=0
run_setup "$h" --backup-existing || rc=$?
check "Setup with --backup-existing finishes" "setup exited $rc" test "$rc" -eq 0
check "Setup with --backup-existing puts the link in place" "no link at $mem/MEMORY.md" test -L "$mem/MEMORY.md"
set -- "$mem"/MEMORY.md.backup.*
check "Setup with --backup-existing keeps the different file as a backup" "no backup was made" test -f "$1"
check "The backup has the old text" "the backup text is wrong" test "$(cat "$1" 2>/dev/null || true)" = 'my own notes'

echo "passed=$pass failed=$fail"
if [ "$fail" -ne 0 ]; then
  for f in "$tmp"/*/setup.out; do
    echo "== $f"
    cat "$f"
  done
  exit 1
fi
