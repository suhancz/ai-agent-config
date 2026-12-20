#!/usr/bin/env bash
# What this checks: helpers/mask-log.sh hides passwords, tokens, keys, credentials inside links
# and email addresses in a log, in lower and in upper case, and leaves other text alone. It
# runs on Linux and on macOS, because the sed command of the two systems is a different one.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
mask="$root/helpers/mask-log.sh"
pass=0
fail=0
ok() { pass=$((pass + 1)); echo "ok   - $1"; }
bad() { fail=$((fail + 1)); echo "FAIL - $1"; }

masked() { printf '%s\n' "$1" | bash "$mask"; }

# hides TEXT SECRET MESSAGE: the secret must be gone and the mask must be there.
hides() {
  local out
  out="$(masked "$1")" || { bad "$3 (the script failed)"; return; }
  case "$out" in
    *"$2"*) bad "$3 (the secret is still there: $out)" ;;
    *'***'*) ok "$3" ;;
    *) bad "$3 (nothing was masked: $out)" ;;
  esac
}

hides 'password: hunter2' hunter2 'A password in lower case is hidden'
hides 'PASSWORD=Hunter2' Hunter2 'A password in capital letters is hidden'
hides 'db_Token = abc123xyz' abc123xyz 'A token with mixed letters is hidden'
hides 'Authorization: Bearer abc.def.ghi' abc.def.ghi 'A bearer credential is hidden'
hides 'BEARER abc123def' abc123def 'A bearer credential in capital letters is hidden'
hides 'Basic dXNlcjpwYXNz' dXNlcjpwYXNz 'A basic credential is hidden'
hides 'API_KEY="abcdef123"' abcdef123 'An API key in quotes is hidden'
hides 'curl https://user:pw123@example.org/x' pw123 'A password inside a link is hidden'
hides 'token ghp_ABCdef123456' ABCdef123456 'A GitHub token is hidden'
hides 'mail to jane.doe@example.org now' jane.doe 'An email address is hidden'

plain='build 42 finished in 3 seconds'
out="$(masked "$plain")"
if [ "$out" = "$plain" ]; then ok 'Ordinary text is not changed'; else bad "Ordinary text changed to: $out"; fi

echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
