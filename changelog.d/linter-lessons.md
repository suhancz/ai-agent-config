## Summary (ELI5)

The agents now know the lessons of the latest lint runs: how to write commit messages that pass
commitlint, how to remove duplicate code instead of raising a limit, and how to merge branches
without losing work. A new check looks for duplicate code in every folder and in every file type
that jscpd supports, and the helper sync, now for Linux, macOS and Windows, hands that check to
the other repositories.

## What changed

- New `memory/lessons-ci-and-lint.md` with the generic lessons from commitlint, jscpd, formatters,
  merges and tests.
- `instructions/all-agents-commit-messages.instructions.md` explains that a body paragraph that
  starts with a word and a colon is a footer, that squash messages follow the same rules, and that
  an old message is never excused with a weaker rule.
- New workflow `.github/workflows/duplicates.yml` with `.github/linters/.jscpd.json`: jscpd limits
  the duplicates of the repository and of every folder and parent folder to 5 percent, on every
  supported file type (PowerShell included), and its masked log goes to `workflows/duplicates.log`
  on `ci-results`. Other repositories can call it as a reusable workflow.
- `scripts/sync-helpers.sh` lists the duplicates workflow and the new Windows script, so the helper
  sync copies them to the other repositories. The workflow uses the jscpd config of the repository
  when it exists.
- New `scripts/sync-helpers.ps1` does the same sync on Windows. `tests/test-sync-helpers.sh` fails
  when the two lists differ, and `tests/test-sync-helpers.ps1` tests the Windows script.
- The sync test now runs on Linux and macOS (`shasum` replaces `sha256sum`), and the Windows test
  runs in the PowerShell category of `tests/categories.txt`.
- New `instructions/all-agents-helper-sync.instructions.md` tells every agent to include the
  workflow in the helper sync of each non-work repository, to keep a form of each shared helper for
  Linux and macOS and one for Windows, and never to answer a finding with a higher limit, an ignore
  entry or a shorter list of formats.

## What you need to do

Nothing
