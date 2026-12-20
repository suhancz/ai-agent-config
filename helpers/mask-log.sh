#!/usr/bin/env bash
# Reads a log on stdin and writes it to stdout with sensitive values masked:
# passwords, secrets, tokens and keys given as `name: value` or `name=value`,
# bearer/basic credentials, credentials inside URLs, GitHub tokens and email addresses.
# The patterns spell out upper and lower case, because the case-insensitive flag of
# the sed substitute command exists only in GNU sed, and the sed of macOS rejects it.
# The sed script is written to a temporary file first, because Bash 3.2 of macOS
# parses a here-document inside a process substitution wrongly.
set -euo pipefail

script="$(mktemp)"
trap 'rm -f "$script"' EXIT

cat > "$script" <<'EOF'
s#([Bb][Ee][Aa][Rr][Ee][Rr]|[Bb][Aa][Ss][Ii][Cc])[[:space:]]+[A-Za-z0-9._~+/=-]+#\1 ***#g
s#("?([A-Za-z_]*([Pp][Aa][Ss][Ss]([Ww][Oo][Rr][Dd]|[Ww][Dd]|[Pp][Hh][Rr][Aa][Ss][Ee])?|[Ss][Ee][Cc][Rr][Ee][Tt]|[Tt][Oo][Kk][Ee][Nn]|[Aa][Pp][Ii][_-]?[Kk][Ee][Yy]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee][_-]?[Kk][Ee][Yy]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee][Kk][Ee][Yy]|[Pp][Ss][Kk]|[Aa][Uu][Tt][Hh][Oo][Rr][Ii][Zz][Aa][Tt][Ii][Oo][Nn]|[Cc][Rr][Ee][Dd][Ee][Nn][Tt][Ii][Aa][Ll][Ss]?|[Bb][Ii][Nn][Dd]_[Pp][Ww]))"?[[:space:]]*[:=][[:space:]]*)("[^"]*"|'[^']*'|[^[:space:],}]+)#\1"***"#g
s#(://)[^/@[:space:]]+@#\1***@#g
s#(gh[pousr]_|github_pat_)[A-Za-z0-9_]+#***#g
s#[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}#***@***#g
EOF

sed -E -f "$script"
