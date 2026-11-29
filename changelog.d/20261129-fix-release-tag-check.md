## Summary (ELI5)

The release robot tried to check whether a release label already existed. When it did not exist, GitHub answered in a way the robot did not expect, so the robot stopped before publishing. Now it understands that answer and carries on. The version number moves to 2026.11.29.2 so that merging this starts the release by itself. The robot also writes down what it did and leaves a cleaned-up copy, with secrets removed, on the ci-results branch, so a failed release can be read without digging through Actions.

## What changed

- The release workflow now treats a missing tag as "not there yet" for both 404 and 422 answers from GitHub.
- `VERSION` is now 2026.11.29.2. Version 2026.11.29.1 was never published, so that number stays unused.
- The release workflow publishes its masked log as `release.log` on the `ci-results` branch, using the same masking helper as the lint and test logs.

## What you need to do

Nothing
