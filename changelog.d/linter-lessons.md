## Summary (ELI5)

The agents now know the lessons of the latest lint runs: how to write commit messages that pass
commitlint, how to remove duplicate code instead of raising a limit, and how to merge branches
without losing work. A new check also looks for duplicate code in every folder.

## What changed

- New `memory/lessons-ci-and-lint.md` with the generic lessons from commitlint, jscpd, formatters,
  merges and tests.
- `instructions/all-agents-commit-messages.instructions.md` explains that a body paragraph that
  starts with a word and a colon is a footer, that squash messages follow the same rules, and that
  an old message is never excused with a weaker rule.
- New workflow `.github/workflows/duplicates.yml` with `.github/linters/.jscpd.json`: `jscpd` limits
  the duplicates of the repository and of every folder and parent folder to 5 percent. Other
  repositories can call it as a reusable workflow.

## What you need to do

Nothing
