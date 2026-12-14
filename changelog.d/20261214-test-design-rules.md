## Summary (ELI5)

Every agent now follows four simple rules for tests: do not test the same thing twice, name a test after what it checks in plain words, delete a test that only existed to look into one problem once, and keep every other clearly named test for later. The tests of this repository follow them now.

## What changed

- A new section file, `instructions/all-agents-test-design.instructions.md`, holds the four rules. The all-agent contract lists it and requires the behavior.
- `tests/test-fold-and-push.sh` no longer checks again what `tests/test-fold-changelog.sh` already checks in the changelog. It keeps the checks of the push, the release flag and the outputs.
- `tests/test-fix-exec-perms.sh` no longer has a closing check that repeated the mode checks before it.
- `VERSION` is `2026.12.14.1`.

## What you need to do

Nothing
