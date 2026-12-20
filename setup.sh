#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: bash %s [--backup-existing | --request]\n' "$0"
}
backup_existing=0
request=0
if (($# > 1)); then usage >&2; exit 2; fi
case "${1:-}" in
  '') ;;
  --backup-existing) backup_existing=1 ;;
  --request) request=1 ;;
  --help|-h) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

# Linux/macOS portability helpers (macOS ships bash 3.2 and BSD userland).
if [[ "$(uname -s)" == Darwin ]]; then
  # GNU timeout is provided as gtimeout by Homebrew coreutils.
  if ! command -v timeout >/dev/null 2>&1 && command -v gtimeout >/dev/null 2>&1; then
    timeout() { gtimeout "$@"; }
  fi
fi

# Resolves a symlink chain without the GNU-only readlink option (BSD/macOS lack it).
resolve_path() {
  local p="$1" dir
  while [[ -L "$p" ]]; do
    dir="$(cd -P -- "$(dirname -- "$p")" && pwd)"
    p="$(readlink -- "$p")"
    [[ "$p" == /* ]] || p="$dir/$p"
  done
  dir="$(cd -P -- "$(dirname -- "$p")" 2>/dev/null && pwd)" || return 1
  printf '%s/%s\n' "${dir%/}" "$(basename -- "$p")"
}

# VS Code user data dir: remote/WSL server on Linux, desktop app on macOS.
vscode_user_dir() {
  local d="$HOME/.vscode-server/data/User"
  if [[ ! -d "$d" && "$(uname -s)" == Darwin && -d "$HOME/Library/Application Support/Code/User" ]]; then
    d="$HOME/Library/Application Support/Code/User"
  fi
  printf '%s\n' "$d"
}

# Check executable availability only; dependency installation is user-managed.
missing_dependencies=()
active=()
required_missing=0
check_dependency() {
  local executable="$1" purpose="$2" required="${3:-0}"
  if ! command -v "$executable" >/dev/null 2>&1; then
    missing_dependencies+=("$executable: $purpose")
    if ((required)); then required_missing=1; fi
  fi
}
report_dependencies() {
  local status=$? item
  if ((${#missing_dependencies[@]})); then
    printf '\nMissing external dependencies (install manually if needed):\n' >&2
    for item in "${missing_dependencies[@]}"; do printf '  - %s\n' "$item" >&2; done
    printf 'Optional tools are listed even for unselected integrations. No external binaries were installed.\n' >&2
  else
    printf '\nExternal dependency check: all listed executables are available.\n' >&2
  fi
  if [[ -n "${repo:-}" && "$required_missing" == 0 ]]; then
    python3.12 -c 'import sys; sys.path.insert(0, sys.argv.pop(1)); import setup_status; setup_status.report()' \
      "$repo/helpers" "$repo" "$request" "$status" ${active[@]+"${active[@]}"} >&2 ||
      printf 'Status collection failed; original setup exit status preserved.\n' >&2
  fi
  return "$status"
}
trap report_dependencies EXIT
for utility in dirname cat grep readlink date mv mkdir ln uname basename; do
  check_dependency "$utility" 'required by setup and instruction/backup management' 1
done
check_dependency python3.12 'required for Python helpers and instruction setup' 1
check_dependency bash 'shell-based setup, request hooks and wrappers' 1
check_dependency git 'backup-loader tracked-file safety checks and repository operations' 1
check_dependency timeout 'bounded jq-family compatibility probes (macOS: brew install coreutils)'
check_dependency node 'Copilot quota SDK helper'
check_dependency npm 'optional fallback for locating the Copilot SDK'
for utility in find sort cut tail awk; do
  check_dependency "$utility" 'Codex quota history lookup or percentage formatting'
done
check_dependency /usr/sbin/sendmail 'local HTML completion-report submission; connector mail may be used instead'
for agent in codex copilot opencode qwen kilo rovo pplx claude gemini junie goose; do
  check_dependency "$agent" "$agent CLI integration (only needed when selected)"
done
if ((required_missing)); then
  printf 'Setup blocked by missing required executables; no setup changes made.\n' >&2
  exit 1
fi

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
# shellcheck source=helpers/jq-family.sh
source "$repo/helpers/jq-family.sh"
if json_query_init; then
  printf 'JSON backend: %s (required behavior probes passed).\n' "$(json_query_backend)" >&2
else
  missing_dependencies+=('compatible jq/gojq/jaq: JSON parsing unavailable or probes failed')
fi
config="${XDG_CONFIG_HOME:-$HOME/.config}/ai-agent-config"
if [[ -f "$config/twg-bin" ]]; then
  twg_dependency="$(cat -- "$config/twg-bin")"
  if [[ "$twg_dependency" != /* || "$twg_dependency" == *$'\n'* || ! -f "$twg_dependency" || ! -x "$twg_dependency" ]]; then
    missing_dependencies+=('configured standalone TWG executable: Teamwork Graph CLI integration; review the private twg-bin setting')
  fi
fi

# Keep the caller's working directory for task-repository identity resolution.
[[ -f "$repo/MAIL-ROUTING.md" ]] || { printf 'Missing shared mail policy.\n' >&2; exit 1; }
printf 'Calling agent: apply this policy during setup; client configuration remains pending until verified.\n' >&2
cat -- "$repo/MAIL-ROUTING.md" >&2
cat -- "$repo/GIT-CONFIG-SAFETY.md" >&2

selected() {
  local agent="$1"
  if [[ -f "$config/agents" ]]; then
    grep -Fxq -- "$agent" "$config/agents"
    return
  fi
  case "$agent" in
    codex) command -v codex >/dev/null 2>&1 && [[ -f "${CODEX_HOME:-$HOME/.codex}/config.toml" ]] ;;
    copilot) command -v copilot >/dev/null 2>&1 && [[ -f "${COPILOT_HOME:-$HOME/.copilot}/config.json" ]] ;;
    opencode) command -v opencode >/dev/null 2>&1 && [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/opencode.json" || -f "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/opencode.jsonc" ]] ;;
    qwen) command -v qwen >/dev/null 2>&1 && [[ -f "$HOME/.qwen/settings.json" ]] ;;
    kilo) command -v kilo >/dev/null 2>&1 || [[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/kilo/kilo.json" || -f "${XDG_CONFIG_HOME:-$HOME/.config}/kilo/kilo.jsonc" ]] ;;
    rovo) command -v rovo >/dev/null 2>&1 && [[ -f "$HOME/.rovo/config.yml" ]] ;;
    twg) [[ -f "$config/twg-bin" ]] ;;
    vscode) [[ -d "$(vscode_user_dir)" ]] ;;
    claude) command -v claude >/dev/null 2>&1 && [[ -d "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ]] ;;
    gemini) command -v gemini >/dev/null 2>&1 && [[ -d "$HOME/.gemini" ]] ;;
    junie) command -v junie >/dev/null 2>&1 && [[ -d "$HOME/.junie" ]] ;;
    goose) command -v goose >/dev/null 2>&1 && [[ -d "${XDG_CONFIG_HOME:-$HOME/.config}/goose" ]] ;;
    windsurf) [[ -d "$HOME/.codeium/windsurf" ]] ;;
    cline) [[ -d "$HOME/Documents/Cline" || -d "$HOME/.cline" ]] ;;
    *) return 1 ;;
  esac
}

link_file() {
  local source="$1" target="$2" backup suffix
  [[ -f "$source" ]] || { printf 'Missing source: %s\n' "$source" >&2; return 1; }
  if [[ -L "$target" && "$(resolve_path "$target" || true)" == "$source" ]]; then return; fi
  if [[ -e "$target" || -L "$target" ]]; then
    if ((backup_existing == 0)); then
      printf 'Refusing to replace %s; review it and use --backup-existing if appropriate.\n' "$target" >&2
      return 1
    fi
    backup="${target}.backup.$(date '+%Y%m%d%H%M%S')"
    suffix=0
    while [[ -e "$backup.$suffix" || -L "$backup.$suffix" ]]; do ((suffix += 1)); done
    mv -- "$target" "$backup.$suffix"
  fi
  mkdir -p -- "$(dirname -- "$target")"
  ln -s -- "$source" "$target"
}

link_instruction() {
  link_file "$1" "$2"
  python3.12 "$repo/helpers/write-backup-loader.py" --source "$1" --target "$2"
  printf 'Calling agent: whenever reading %s, read its adjacent .local-overrides.md loader and listed private instruction backups; apply the backup policy in memory/MEMORY.md. Client loading is not verified by setup.\n' "$2" >&2
}

# Private memory folder of the configuration directory: the shared memory is linked as
# MEMORY.md, and LOCAL-MEMORY.md is created once and is never overwritten.
link_memory() {
  local dir="$config/memory" local_memory="$config/memory/LOCAL-MEMORY.md"
  (umask 077 && mkdir -p -- "$dir")
  link_file "$repo/memory/MEMORY.md" "$dir/MEMORY.md"
  if [[ ! -e "$local_memory" && ! -L "$local_memory" ]]; then
    (umask 077 && printf '%s\n' '# Private pending memory entries. One line per entry: date, status, text. Never commit this file or store credentials in it.' > "$local_memory")
    printf 'Created the private local memory file %s.\n' "$local_memory" >&2
  fi
}
link_memory

for agent in codex copilot opencode qwen kilo rovo twg vscode perplexity pplx claude gemini junie goose windsurf cline; do
  if selected "$agent"; then active+=("$agent"); fi
done
if ((${#active[@]} == 0)); then
  printf 'No configured agents detected; no managed links changed; status summary follows.\n' >&2
  exit 0
fi

if ((request == 0)); then
  command -v python3.12 >/dev/null 2>&1 || { printf 'Python 3.12 required.\n' >&2; exit 1; }
  # Install only when a package is listed: Homebrew Python on macOS refuses user installs (PEP 668).
  if grep -Eqv '^[[:space:]]*(#|$)' "$repo/requirements.txt"; then
    python3.12 -m pip install --user --disable-pip-version-check --requirement "$repo/requirements.txt" ||
      { printf 'pip install failed; on macOS with Homebrew Python use a virtual environment.\n' >&2; exit 1; }
  fi
fi

for agent in "${active[@]}"; do
  case "$agent" in
    codex|copilot|opencode|qwen|kilo|rovo|pplx|claude|gemini|junie|goose)
      command -v "$agent" >/dev/null 2>&1 || {
        printf 'Selected agent %s has no executable; skipping.\n' "$agent" >&2
        continue
      }
      ;;
  esac
  case "$agent" in
    codex)
      link_instruction "$repo/codex/AGENTS.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
      link_file "$repo/helpers/codex-credit-status.sh" "$HOME/code/.codex-tools/codex-credit-status.sh"
      ;;
    copilot)
      link_instruction "$repo/copilot/copilot-instructions.md" "${COPILOT_HOME:-$HOME/.copilot}/copilot-instructions.md"
      link_file "$repo/helpers/copilot-credit-status.sh" "$HOME/code/.codex-tools/copilot-credit-status.sh"
      link_file "$repo/helpers/copilot-credit-status.mjs" "$HOME/code/.codex-tools/copilot-credit-status.mjs"
      ;;
    opencode)
      # shellcheck source=helpers/opencode-setup.sh
      source "$repo/helpers/opencode-setup.sh"
      setup_opencode "$repo" "$request"
      ;;
    qwen)
      link_instruction "$repo/qwen/QWEN.md" "$HOME/.qwen/QWEN.md"
      ;;
    kilo)
      link_instruction "$repo/kilo/AGENTS.md" "${XDG_CONFIG_HOME:-$HOME/.config}/kilo/AGENTS.md"
      ;;
    rovo)
      cat -- "$repo/ATLASSIAN.md" >&2
      link_instruction "$repo/rovo/AGENTS.md" "$HOME/.rovo/AGENTS.md"
      link_file "$repo/helpers/rovo-request.sh" "$HOME/code/.codex-tools/rovo-request.sh"
      ;;
    twg)
      cat -- "$repo/ATLASSIAN.md" >&2
      mode=request
      if ((request == 0)); then mode=initial; fi
      bash "$repo/helpers/twg-setup.sh" "$mode"
      ;;
    vscode)
      legacy="$(vscode_user_dir)/instructions/global-codex-preferences.instructions.md"
      if [[ -L "$legacy" && "$(resolve_path "$legacy" || true)" == "$repo/vscode/global-codex-preferences.instructions.md" ]]; then
        ln -sfn -- "$repo/instructions/global-preferences.instructions.md" "$legacy"
      fi
      link_instruction "$repo/instructions/global-preferences.instructions.md" "$legacy"
      ;;
    perplexity)
      link_instruction "$repo/perplexity/AGENTS.md" "$config/perplexity/AGENTS.md"
      ;;
    pplx)
      link_file "$repo/helpers/perplexity-search.sh" "$HOME/code/.codex-tools/perplexity-search.sh"
      ;;
    claude)
      link_instruction "$repo/claude/CLAUDE.md" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"
      ;;
    gemini)
      link_instruction "$repo/gemini/GEMINI.md" "$HOME/.gemini/GEMINI.md"
      ;;
    junie)
      link_instruction "$repo/junie/AGENTS.md" "$HOME/.junie/AGENTS.md"
      ;;
    goose)
      link_instruction "$repo/goose/goosehints" "${XDG_CONFIG_HOME:-$HOME/.config}/goose/goosehints"
      ;;
    windsurf)
      link_instruction "$repo/windsurf/global_rules.md" "$HOME/.codeium/windsurf/memories/global_rules.md"
      ;;
    cline)
      link_instruction "$repo/cline/ai-agent-config.md" "$HOME/Documents/Cline/Rules/ai-agent-config.md"
      ;;
  esac
  if [[ "$agent" != pplx && "$agent" != twg ]]; then
    for helper in track_agent_usage.py send-completion-report.py test_completion_report.py; do
      link_file "$repo/helpers/$helper" "$HOME/code/.codex-tools/$helper"
    done
  fi
  if ((request == 0)) && [[ "$agent" == codex || "$agent" == copilot || "$agent" == qwen ]]; then
    python3.12 "$repo/helpers/install-request-hooks.py" --agent "$agent" --repo "$repo"
  fi
done

configure_windows_links_if_wsl() {
  # Best-effort: when running inside WSL with Windows interop, create Windows-side
  # links to this canonical WSL checkout (uses detected/default WSL context, not hardcoded distro).
  if [[ "${AI_AGENT_CONFIG_NO_WIN_CALLBACK:-}" == 1 ]]; then
    return 0
  fi
  if [[ -z "${WSL_DISTRO_NAME:-}" ]] && [[ ! -r /proc/sys/fs/binfmt_misc/WSLInterop ]]; then
    return 0
  fi
  command -v wslpath >/dev/null 2>&1 || return 0
  local ps cmd win_repo win_home distro
  ps="$(command -v powershell.exe || true)"
  cmd="$(command -v cmd.exe || true)"
  [[ -n "$ps" || -n "$cmd" ]] || return 0
  distro="${WSL_DISTRO_NAME:-}"
  win_repo="$(wslpath -w -- "$repo" 2>/dev/null || true)"
  [[ -n "$win_repo" ]] || return 0
  if [[ -z "$distro" ]]; then
    distro="$(basename "$(dirname "$(dirname "$win_repo")")" 2>/dev/null || true)"
  fi
  # Resolve Windows user profile/home best-effort
  win_home=""
  if [[ -n "$cmd" ]]; then
    win_home="$($cmd /c "echo %USERPROFILE%" 2>/dev/null | tr -d '\r' || true)"
  fi
  if [[ -z "$win_home" && -n "$ps" ]]; then
    win_home="$($ps -NoProfile -Command "\$env:USERPROFILE" 2>/dev/null | tr -d '\r' || true)"
  fi
  [[ -n "$win_home" ]] || return 0
  printf 'WSL detected (%s); attempting best-effort Windows-side link configuration for %s\n' "${distro:-default}" "$win_home" >&2
  # Actual link creation is delegated to setup.ps1 when available from Windows side.
  # Set guard env to prevent setup.ps1 from calling back into WSL setup.sh.
  if [[ -n "$ps" && -f "$repo/setup.ps1" ]]; then
    "$ps" -NoProfile -ExecutionPolicy Bypass -Command "\$env:AI_AGENT_CONFIG_NO_WSL_CALLBACK='1'; & '$win_repo\\setup.ps1' -Request" >/dev/null 2>&1 || \
      printf 'Windows-side setup.ps1 delegation skipped/failed; configure Windows links manually if needed.\n' >&2
  fi
}

configure_windows_links_if_wsl
printf 'Setup links complete; the calling agent must apply shared policies and verify client configuration separately.\n' >&2
