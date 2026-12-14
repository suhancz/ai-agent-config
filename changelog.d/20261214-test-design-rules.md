## Summary (ELI5)

Every agent now follows four simple rules for tests: do not test the same thing twice, name a test after what it checks in plain words, remove everything that a one-time investigation created once you say the investigation is over, and keep every other clearly named test for later. The tests of this repository follow them now.

## What changed

- A new section file, `instructions/all-agents-test-design.instructions.md`, holds the four rules. The all-agent contract lists it and requires the behavior.
- `tests/test-fold-and-push.sh` no longer checks again what `tests/test-fold-changelog.sh` already checks in the changelog. It keeps the checks of the push, the release flag and the outputs.
- The other tests of this repository were read against the rules and need no change.
- `VERSION` is `2026.12.14.1`.

## What you need to do

Nothing
