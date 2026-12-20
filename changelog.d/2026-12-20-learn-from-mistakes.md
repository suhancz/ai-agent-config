## Summary (ELI5)

When an AI agent notices that it made a mistake, such as a wrong guess or a typo, it now says so, fixes it, and writes down a short lesson in the shared memory file, so that it does not repeat the mistake. Agents also write down lessons from CI runs and linter output. This applies to every agent and every repository that uses this configuration. If an agent cannot save to the shared memory, it tells you and keeps the note in a private local file until it can. Agents also set up tests for every piece of code they write, in any language, make CI run them, and run each test on the operating system that the code is made for.

## What changed

- Added the section "Mistakes and self-improvement" to the environment and assumptions rules of the all-agent contract.
- Made `memory/MEMORY.md` the default home of generic lessons, with the new sections "Local fallback memory" and "Lessons from mistakes".
- Agents read the real output of every CI run and lint run and record the lessons: linter lessons in the linter section, other lessons in "Lessons from mistakes".
- Added the section "Tests for all code, run in CI" to the test design rules: tests come with the code in the same pull request, in any language, and CI runs them.
- Added the section "Test on the fitting operating system": Linux tools run on the fitting distribution, macOS tools on macOS, and Windows tools on Windows.
- Listed the mistakes rule and the tests rule in the all-agent contract and linked the mistakes rule from `AGENTS.md`.
- Raised `VERSION` to 2026.12.20.1 so the merge publishes a release.

## What you need to do

Nothing
