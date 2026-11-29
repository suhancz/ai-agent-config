#!/usr/bin/env bash
set -euo pipefail
mode="${1:-check}"

bad=()
while IFS= read -r -d '' rec; do
  m="${rec%% *}"
  f="${rec#*$'\t'}"
  [ "$m" = "100644" ] || continue
  if [ ! -f "$f" ] || [ -L "$f" ]; then continue; fi
  if [ "$(head -c2 -- "$f" 2>/dev/null || true)" = '#!' ]; then
    bad+=("$f")
  fi
done < <(git ls-files -s -z)

if [ "${#bad[@]}" -eq 0 ]; then
  echo "All shebang files are executable"
  exit 0
fi

printf 'Missing executable bit: %s\n' "${bad[@]}"

if [ "$mode" = "fix" ]; then
  chmod +x -- "${bad[@]}"
  git update-index --chmod=+x -- "${bad[@]}"
  exit 0
fi

for f in "${bad[@]}"; do echo "::error file=$f::has shebang but is not executable"; done
exit 1
