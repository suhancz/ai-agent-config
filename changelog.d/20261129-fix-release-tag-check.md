## Summary (ELI5)

The release robot tried to check whether a release label already existed. When it did not exist, GitHub answered in a way the robot did not expect, so the robot stopped before publishing. Now it understands that answer and carries on.

## What changed

- The release workflow now treats a missing tag as "not there yet" for both 404 and 422 answers from GitHub.
- Nothing else in the release flow changed.

## What you need to do

After this is merged, start the Publish release workflow once by hand to publish 2026.11.29.1.
