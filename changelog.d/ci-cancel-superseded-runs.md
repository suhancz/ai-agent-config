## Summary (ELI5)

When you push again, the old CI run is now stopped, so only the newest run keeps going. All agents are told to set this up in CI.

## What changed

- Super-Linter, tests and exec-permissions now cancel an older run of the same branch or pull request when a new one starts.
- Super-Linter keeps push and pull request runs apart, so they do not cancel each other.
- Cancelled Super-Linter runs no longer publish logs on ci-results.
- The agent CI rules now require this setting and treat a run cancelled by a newer run as superseded, not failed.
- Fold changelog and Publish release never cancel, because they write commits and releases.

## What you need to do

Nothing
