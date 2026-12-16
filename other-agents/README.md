# Other coding agents

Adapters for coding agents that read a user-level instruction file. Each adapter is a short bootstrap file in its own folder. It tells the agent to read the shared policies and the private overrides before every request. `setup.sh` (and `setup.ps1` on Windows) links it to the path that the product reads. Only selected agents are linked; see [the setup guide](../SETUP.md) for the allowlist and the modes.

## Linked adapters

| Agent | Selector | Canonical file | Live path | Selected when |
| --- | --- | --- | --- | --- |
| Claude Code | `claude` | `claude/CLAUDE.md` | `${CLAUDE_CONFIG_DIR:-~/.claude}/CLAUDE.md` | `claude` is installed and its config folder exists |
| Gemini CLI | `gemini` | `gemini/GEMINI.md` | `~/.gemini/GEMINI.md` | `gemini` is installed and `~/.gemini` exists |
| Junie CLI | `junie` | `junie/AGENTS.md` | `~/.junie/AGENTS.md` | `junie` is installed and `~/.junie` exists |
| Goose | `goose` | `goose/goosehints` | `${XDG_CONFIG_HOME:-~/.config}/goose/goosehints` | `goose` is installed and its config folder exists; Linux, macOS and WSL only |
| Windsurf | `windsurf` | `windsurf/global_rules.md` | `~/.codeium/windsurf/memories/global_rules.md` | `~/.codeium/windsurf` exists |
| Cline | `cline` | `cline/ai-agent-config.md` | `~/Documents/Cline/Rules/ai-agent-config.md` | `~/Documents/Cline` or `~/.cline` exists |

An entry in the private allowlist (`agents` file) replaces the detection. Every linked file also gets its `.local-overrides.md` loader, like the older adapters. The Windsurf file stays under the 6000 character limit of its global rules; a test checks it.

Setup links files. It does not prove that a product loads them. Check a new session of the product, and treat the bootstrap text as policy, not enforcement.

## Not linked

- Cursor and Devin keep their user rules in their settings, so there is no file to link. Paste a short pointer to the canonical `AGENTS.md` there, and keep the policies in this repository.
- Aider reads no instruction file by itself. Add a `read:` entry for the canonical `AGENTS.md` to your own `~/.aider.conf.yml`; setup does not edit an existing Aider configuration.
- Amp and Factory droid have no vendor-documented global instruction path that this repository could confirm, so they are not linked. Add them here when their paths are documented.
- Agents that read a project `AGENTS.md` need nothing from this repository: put the pointer in the project, as the project files of each repository do.

## Platforms

`setup.sh` runs on Linux and macOS. It uses only bash 3.2 syntax and tools that exist in BSD and GNU form, and a test rejects GNU-only constructs. The pip step runs only when `requirements.txt` lists a package, because Homebrew Python refuses user installs (PEP 668) and the helpers use only the standard library. On Windows, `setup.ps1` hands over to WSL when it can and links the native Windows paths of the adapters above, except Goose.
