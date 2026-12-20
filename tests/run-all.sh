#!/usr/bin/env bash
# Usage: run-all.sh                     run every tests/test-*.sh and tests/test-*.ps1 one after another
#        run-all.sh --category NAME     run the tests of one category
#        run-all.sh --only TEST         run one test script (a CI matrix job)
#        run-all.sh --plan              check tests/categories.txt and print
#                                       {category: [tests]} as JSON
#        run-all.sh --check-categories  check tests/categories.txt only
# A PowerShell test (test-*.ps1) runs with pwsh.
set -uo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
map="$dir/categories.txt"
shopt -s nullglob
all=("$dir"/test-*.sh "$dir"/test-*.ps1)
[ "${#all[@]}" -gt 0 ] || { echo "::error::no tests found in $dir"; exit 1; }

check_categories() {
  local status=0 t name count category
  [ -f "$map" ] || { echo "::error::$map is missing"; return 1; }
  for t in "${all[@]}"; do
    name="$(basename "$t")"
    count="$(awk -v n="$name" '$1 !~ /^#/ && $2 == n' "$map" | wc -l)"
    if [ "$count" -ne 1 ]; then
      echo "::error file=tests/categories.txt::$name is listed $count times, expected once"
      status=1
    fi
  done
  while read -r category name; do
    case "$category" in '' | '#'*) continue ;; esac
    if [ ! -f "$dir/$name" ]; then
      echo "::error file=tests/categories.txt::$name is listed but does not exist"
      status=1
    fi
  done < "$map"
  return "$status"
}

run_test() {
  local t="$1" script
  case "$t" in
    *.ps1)
      script="$t"
      if command -v cygpath >/dev/null 2>&1; then script="$(cygpath -w "$t")"; fi
      pwsh -NoProfile -File "$script"
      ;;
    *) bash "$t" ;;
  esac
}

tests=("${all[@]}")
case "${1:-}" in
  --check-categories)
    check_categories
    exit $?
    ;;
  --plan)
    check_categories || exit 1
    jq -Rnc '[inputs | select(test("^[[:space:]]*(#|$)") | not) | [splits("[[:space:]]+") | select(length > 0)]] | reduce .[] as $r ({}; .[$r[0]] += [$r[1]])' "$map"
    exit $?
    ;;
  --only)
    [ -n "${2:-}" ] || { echo "::error::--only needs a test script name"; exit 1; }
    case "$2" in
      */*) echo "::error::--only takes a file name, not a path: $2"; exit 1 ;;
      test-*.sh | test-*.ps1) ;;
      *) echo "::error::not a test script name: $2"; exit 1 ;;
    esac
    [ -f "$dir/$2" ] || { echo "::error::no such test: $2"; exit 1; }
    tests=("$dir/$2")
    ;;
  --category)
    [ -n "${2:-}" ] || { echo "::error::--category needs a name"; exit 1; }
    check_categories || exit 1
    mapfile -t names < <(awk -v c="$2" '$1 == c { print $2 }' "$map")
    [ "${#names[@]}" -gt 0 ] || { echo "::error::no tests in category $2"; exit 1; }
    tests=()
    for n in "${names[@]}"; do tests+=("$dir/$n"); done
    ;;
  "") ;;
  *)
    echo "::error::unknown argument: $1"
    exit 1
    ;;
esac

failed=()
for t in "${tests[@]}"; do
  name="$(basename "$t")"
  echo "::group::$name"
  if run_test "$t"; then
    echo "PASS $name"
  else
    echo "::error file=tests/$name::$name failed"
    failed+=("$name")
  fi
  echo "::endgroup::"
done

echo "ran=${#tests[@]} failed=${#failed[@]}"
[ "${#failed[@]}" -eq 0 ] || { printf 'FAILED: %s\n' "${failed[@]}"; exit 1; }
