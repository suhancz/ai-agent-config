## Summary (ELI5)

The shared memory now remembers a few more things that went wrong in CI runs: a Markdown line that was too long, a word that the wording checker wants in capitals, and a long build that was cancelled by a quick second push. Agents read these notes first, so they make the same mistakes less often.

## What changed

- Added three lessons from linter outputs to the shared memory: the Markdown line limit, the capital `OK`, and the difference between a push lint and a pull request lint.
- Added four lessons from mistakes to the shared memory: read the real output before guessing, batch fixes before a push so the long build can finish, read large CI logs in slices, and record lessons in the same commit as the fix.

## What you need to do

Nothing
