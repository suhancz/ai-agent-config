# Agent instructions and helpers

[![Super-Linter](https://github.com/suhancz/ai-agent-config/actions/workflows/super-linter.yml/badge.svg)](https://github.com/suhancz/ai-agent-config/actions/workflows/super-linter.yml) [![Dependency Graph](https://github.com/suhancz/ai-agent-config/actions/workflows/dependabot/update-graph/badge.svg)](https://github.com/suhancz/ai-agent-config/actions/workflows/dependabot/update-graph) [![CodeQL](https://github.com/suhancz/ai-agent-config/actions/workflows/github-code-scanning/codeql/badge.svg)](https://github.com/suhancz/ai-agent-config/actions/workflows/github-code-scanning/codeql)

This repository is the main place for shared AI agent instructions and setup helpers. Keep shared filenames and docs agent-neutral. Put product-specific behavior in linked adapter docs.

No credentials, private addresses, account identities, endpoints, user info, runtime state, or third-party skill packages belong here. Original content is MIT licensed; referenced tools keep their own licenses.

## Shared policies

| File | Purpose |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Load list, instruction-loading rules, and pointers to the instructions directory |
| [Global preferences](instructions/global-preferences.instructions.md) | Shared preferences entry point |
| [All-agent contract](instructions/all-agents.instructions.md) | Entry file with the required behavior: reporting, quota, budget checks, work-status marks, lint-compliant writing, fetch first, instruction placement, Git, CI wait, trusted suggestions, and the links to its section files |
| [CI and trusted suggestions](instructions/all-agents-ci-and-suggestions.instructions.md) | Section of the all-agent contract: waiting for CI runs, masked CI log branch, generic pipelines in non-work repositories, Markdown link check, suggestions from trusted sources |
| [Budget and work status](instructions/all-agents-budget-and-status.instructions.md) | Section of the all-agent contract: budget checks, unfinished-work handoff, work-status marks, README link to the status index |
| [Lint-compliant writing](instructions/all-agents-lint-writing.instructions.md) | Section of the all-agent contract: writing to the linters in advance |
| [Fetch and placement](instructions/all-agents-fetch-and-placement.instructions.md) | Section of the all-agent contract: fetching origin first, where instructions live |
| [Scripts and quota](instructions/all-agents-scripts-and-quota.instructions.md) | Section of the all-agent contract: executable intent through shebangs, generic quota and forecast interface |
| [Environment and assumptions](instructions/all-agents-environment-and-assumptions.instructions.md) | Section of the all-agent contract: environment settings and private configuration, untestable environments |
| [Operating policies](instructions/operating-policies.instructions.md) | Preference application, timestamps, mail routing, memory and sensitive data, managed files, Git changes, small files and split status files |
| [Shared memory](memory/MEMORY.md) | Durable non-private preferences and backup-loader policy |
| [Setup](SETUP.md) | Host selection, installation, request-time refresh, compatibility |
| [Reporting](REPORTING.md) | Completion reports, mail config, quota handling |
| [Mail routing](MAIL-ROUTING.md) | Identity resolution and connector-first routing |
| [Git safety](GIT-CONFIG-SAFETY.md) | Latest-config comparison and executable script requirements |

Read root instructions, shared memory, applicable policies, and the agent's entry instructions at each task boundary. Private local backups override repository preferences as documented in shared memory, subject to current explicit instructions and platform permissions.

## Setup

```sh
# Linux/WSL/macOS
bash setup.sh
bash setup.sh --request

# Windows (PowerShell; prefers WSL-shared checkout when WSL is installed)
pwsh ./setup.ps1
pwsh ./setup.ps1 -Request
```

See [the setup guide](SETUP.md) before running. Setup only operates on selected configured surfaces. It does not install agent CLIs, silently authenticate accounts, fetch upstream, or guarantee native instruction loading.

## Adapter documentation

Product names below identify the relevant adapter; product-specific paths and commands live in those documents.

- [Codex](codex/README.md)
- [Copilot](copilot/README.md)
- [Editor integration](vscode/README.md)
- [Kilo Code (CLI and VS Code extension)](kilo/README.md)
- [OpenCode](opencode/README.md)
- [Other coding agents (Claude Code, Gemini CLI, Junie, Goose, Windsurf, Cline)](other-agents/README.md)
- [Perplexity and its search CLI](perplexity/README.md)
- [Firecrawl tools and delegated agent tasks](firecrawl/README.md)
- [Qwen Code](qwen/README.md)
- [Rovo](rovo/README.md)
- [Standalone Teamwork Graph CLI](twg/README.md)

## Validation and automation

```sh
python3.12 -m unittest discover -s helpers -p 'test_*.py'
```

The CI flow is permission-first. A read-only job checks the modes of the tracked regular files of the submitted commit: a file that starts with a shebang must have Git mode 100755, and an executable file without a shebang fails the run.

Permission checks and repairs use a lightweight python:3.12-alpine image with only Git. Each job builds its own image. Super-Linter is not pulled by these jobs.

If permissions are wrong, CI automatically repairs only the modes of files that start with a shebang, commits and pushes the mode-only changes, and dispatches a new workflow run. The repair job needs contents: write and actions: write; branch protections can still block writes and must be reported.

If permissions are correct, the lint job runs only Super-Linter. Repository-owned validator configs remain supported. Super-Linter covers Bash, GitHub Actions, JavaScript, Markdown, Python Ruff, and YAML.

Every file that might be executed individually has a shebang and Git mode 100755; CI sets the mode when the shebang exists and never strips an executable bit. Files that cannot run on their own, such as imported libraries, sourced shell helpers, documentation, and configuration, have neither. Symlink and submodule modes are preserved. All agents must add the shebang and stage the intended Git mode when adding such a file.

Fork PRs remain read-only. Correct fork modes permit Super-Linter and tests; incorrect modes fail with a contributor-action message. No pull_request_target or privileged fork-code execution. Same-repository branches are the write-enabled repair boundary.

Local checks, configured policy, and live CI results are different evidence. The lightweight container path is assumed-compatible until a real build verifies it. Report unrun checks and unsupported capabilities; don't suppress real lint errors. See [Git safety](GIT-CONFIG-SAFETY.md) before publishing. Extend Super-Linter validators when introducing a tracked format.

## License

Original files are covered by the [MIT License](LICENSE). Third-party tools and packages retain their own licenses.
