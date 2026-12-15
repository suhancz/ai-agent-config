## Summary (ELI5)

Before an agent hands work over in a TODO file, it now checks that everything matches reality. It reads the docs and the code, removes what nobody uses, and fixes the docs.

## What changed

- Added a reality-check rule before every WIP/TODO handover: read the TODO and README files and the whole code base, delete unused files and variables, and update documents to match reality.
- The rule applies to every repository an agent touches.
- Bumped VERSION to 2026.12.15.1.

## What you need to do

Nothing
