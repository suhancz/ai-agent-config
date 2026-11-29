#!/usr/bin/env bash
set -uo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
shopt -s nullglob
tests=("$dir"/test-*.sh)
[ "${#tests[@]}" -gt 0 ] || { echo "::error::no tests found in $dir"; exit 1; }

failed=()
for t in "${tests[@]}"; do
  name="$(basename "$t")"
  echo "::group::$name"
  if bash "$t"; then
    echo "PASS $name"
  else
    echo "::error file=tests/$name::$name failed"
    failed+=("$name")
  fi
  echo "::endgroup::"
done

echo "ran=${#tests[@]} failed=${#failed[@]}"
[ "${#failed[@]}" -eq 0 ] || { printf 'FAILED: %s\n' "${failed[@]}"; exit 1; }
