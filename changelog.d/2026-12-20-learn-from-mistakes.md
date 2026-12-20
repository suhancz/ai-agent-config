## Summary (ELI5)

When an AI agent notices that it made a mistake, such as a wrong guess or a typo, it now says so, fixes it, and writes down a short lesson in the shared memory file, so that it does not repeat the mistake. Agents also write down lessons from CI runs and linter output. This applies to every agent and every repository that uses this configuration. If an agent cannot save to the shared memory, it tells you and keeps the note in a private local file until it can. Setup now creates that private file and links the shared memory next to it. Agents also set up tests for every piece of code they write, in any language, make CI run them, and run each test on the operating system that the code is made for. The script that hides secrets in CI logs now also works on macOS.

## What changed

- Added the section "Mistakes and self-improvement" to the environment and assumptions rules of the all-agent contract.
- Made `memory/MEMORY.md` the default home of generic lessons, with the new sections "Local fallback memory" and "Lessons from mistakes".
- Agents read the real output of every CI run and lint run and record the lessons: linter lessons in the linter section, other lessons in "Lessons from mistakes".
- `setup.sh` and `setup.ps1` link the shared memory as `MEMORY.md` into the `memory` folder of the private configuration directory and create `LOCAL-MEMORY.md` there once, with mode 0600 on Linux and macOS. Setup never overwrites that file, and `SETUP.md` describes the step.
- `setup.ps1` now also recognizes its own link on a second run, because `Resolve-Path` does not follow links.
- Added the tests `tests/test-memory-setup.sh` and `tests/test-memory-setup.ps1`. The first runs on Linux and macOS, the second on Windows, each in a category workflow of its own. `tests/run-all.sh` runs `test-*.ps1` files with `pwsh`, and the test log action accepts them.
- `helpers/mask-log.sh` no longer uses the GNU-only case-insensitive flag of `sed` or a here-document inside a process substitution, which the `sed` and Bash 3.2 of macOS reject. It spells out both letter cases and writes the `sed` script to a temporary file first. The new test `tests/test-mask-log.sh` checks the masking on Linux and macOS in the category `masking`.
- Added the section "Tests for all code, run in CI" to the test design rules: tests come with the code in the same pull request, in any language, and CI runs them.
- Added the section "Test on the fitting operating system": Linux tools run on the fitting distribution, macOS tools on macOS, and Windows tools on Windows.
- Listed the mistakes rule and the tests rule in the all-agent contract and linked the mistakes rule from `AGENTS.md`.
- Raised `VERSION` to 2026.12.20.1 so the merge publishes a release.

## What you need to do

Run setup again on each host, in request mode, so that the private memory folder is created. Repositories that carry a copy of `helpers/mask-log.sh` get the new version when they sync the shared helpers.
