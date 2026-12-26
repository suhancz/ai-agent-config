## Summary (ELI5)

Some test workflows do not start on their own: they wait for a person to approve them, or a commit pushed by a bot does not start them at all. An agent once waited more than an hour for tests that were never running. This release adds a lesson to the shared memory so that every agent notices it at once.

## What changed

- Added a bullet to the lessons from mistakes in `memory/MEMORY.md`: compare the expected workflows with the checks listed for the head commit at the start of every CI check, and report missing test workflows at once.
- Set `VERSION` to `2026.12.26.1`, so that merging this pull request publishes a release.

## What you need to do

Nothing
