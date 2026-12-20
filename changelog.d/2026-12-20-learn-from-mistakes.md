## Summary (ELI5)

When an AI agent notices that it made a mistake, such as a wrong guess or a typo, it now says so, fixes it, and writes down a short lesson in the shared memory file, so that it does not repeat the mistake. Agents also write down lessons from CI runs and linter output. This applies to every agent and every repository that uses this configuration. If an agent cannot save to the shared memory, it tells you and keeps the note in a private local file until it can.

## What changed

- Added the section "Mistakes and self-improvement" to the environment and assumptions rules of the all-agent contract.
- Made `memory/MEMORY.md` the default home of generic lessons, with the new sections "Local fallback memory" and "Lessons from mistakes".
- Agents read the real output of every CI run and lint run and record the lessons: linter lessons in the linter section, other lessons in "Lessons from mistakes".
- Linked the new rule from the list of rules in `AGENTS.md`.
- Raised `VERSION` to 2026.12.20.1 so the merge publishes a release.

## What you need to do

Nothing
