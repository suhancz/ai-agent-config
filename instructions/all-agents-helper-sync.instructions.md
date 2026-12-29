# All-agent contract: helper sync and duplicate code

Part of the all-agent contract in [all-agents.instructions.md](all-agents.instructions.md). Read it on every request together with that file.

## Syncing the shared helpers to every repository

- The shared helpers, workflows and templates of this repository reach the other non-work repositories through the helper sync. `scripts/sync-helpers.sh` lists them, and every future shared helper joins the list in the change that introduces it. Agent-local helpers stay out of it. The log rules in [all-agents-ci-logging.instructions.md](all-agents-ci-logging.instructions.md) name the log helpers that are on the list.
- The list holds every file that a synced workflow or script calls or reads, so a synced workflow never lacks a helper: the changelog check, the executable-bit check, the duplicate-code check and the commit message check, with their scripts, templates and configs.
- The sync exists for every system. `scripts/sync-helpers.sh` runs the same on Linux and macOS (no GNU-only options, `shasum` and not `sha256sum`, Bash 3.2 syntax), and `scripts/sync-helpers.ps1` does the same on Windows. Both list the same files, `tests/test-sync-helpers.sh` fails when the lists differ, and the sync test runs on `ubuntu-latest` and `macos-latest` and on Windows (`tests/test-sync-helpers.ps1`, with the PowerShell setup test), all through `tests-category.yml`.
- Every future shared helper has a form for Linux and macOS and a form for Windows, or a written reason why it needs only one, and joins both lists in the change that introduces it. Agents run the script of their own system in the next task that touches a repository, and report what the sync changed.
- A comment in a synced file that points to another file of the source repository gives the full link on GitHub, for example `https://github.com/suhancz/ai-agent-config/blob/main/scripts/sync-helpers.sh`, and not only the local path, because the copy lives in a repository that may not have that file.

## The duplicate-code check

- The workflow `.github/workflows/duplicates.yml` runs `jscpd` with a limit of 5 percent for the whole repository and for every folder and parent folder, on every file type that `jscpd` supports (more than 220 formats, PowerShell included). It publishes `workflows/duplicates.log` on `ci-results`.
- The workflow is an included file and has no triggers of its own, apart from a manual start. The lint workflow of a repository includes it as a job, `uses: ./.github/workflows/duplicates.yml` with `permissions: contents: write` for the report, as `super-linter.yml` does here, so the loop exists once and the check shows in the lint run.
- The workflow is on the helper sync list. Every agent includes it in the sync of each non-work repository that has code or workflows, and adds the job to that repository's lint workflow. A repository whose lint workflow already has an equivalent per-folder step keeps that step and does not add the workflow a second time.
- The workflow reads `.github/linters/.jscpd.json`, and that config is on the sync list too, so every synced repository checks the same formats and paths and the sync replaces a local copy of it. A repository config does not list formats to leave file types out.
- A finding is never answered with a higher limit, an ignore entry or a shorter list of formats. The repeated block becomes one shared copy, as in [memory/lessons-ci-and-lint.md](../memory/lessons-ci-and-lint.md).
- This applies to work in every repository and project, including those whose own instructions do not mention it.
