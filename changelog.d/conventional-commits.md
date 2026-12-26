## Summary (ELI5)

Every commit message now follows one simple format, `type: what changed`, for example `fix: handle an empty file`. All agents write their commits this way in every repository, and a new check in this repository rejects pull requests with other messages.

## What changed

- Added `instructions/all-agents-commit-messages.instructions.md`: the Conventional Commits rule for every repository and every agent.
- Listed the new file in the load list and the rules list of `AGENTS.md`.
- Added `.commitlintrc.yml` and the `Commit messages` workflow, which checks the commits of a pull request.
- Set `VERSION` to `2026.12.26.2`, so that merging this pull request publishes a release.

## What you need to do

Nothing
