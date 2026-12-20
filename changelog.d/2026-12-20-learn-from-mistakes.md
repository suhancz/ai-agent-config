## Summary (ELI5)

When an AI agent notices that it made a mistake, such as a wrong guess or a typo, it now says so, fixes it, and writes down a short lesson so that it does not repeat the mistake. Agents also write down lessons from CI runs and linter output. This applies to every agent that uses this repository.

## What changed

- Added the section "Mistakes and self-improvement" to the environment and assumptions rules of the all-agent contract.
- Agents now read the real output of every CI run and lint run and record the lessons: linter lessons in the existing linter section of the shared memory, other CI lessons in "Lessons from mistakes".
- Linked the new rule from the list of rules in `AGENTS.md`.
- Added the first lesson: read the publishing workflow or list the tree instead of guessing a report path.
- Raised `VERSION` to 2026.12.20.1 so the merge publishes a release.

## What you need to do

Nothing
