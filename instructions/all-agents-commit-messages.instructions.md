# Commit messages

Default for every repository, for all current and successor agents. It does not apply when the user instructs otherwise, or when the repository already documents another format.

- Write every commit message as a Conventional Commit: `type: subject` or `type(scope): subject`.
- The type is one of `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style` or `test`.
- The subject is a lower-case imperative phrase without a full stop. The first line has at most 100 characters.
- A body starts after an empty line. Its lines have at most 100 characters.
- A body paragraph that starts with a word and a colon (`Result: ...`) is read as a footer. It follows the same limit of 100 characters per line, so wrap it, or do not start prose with a word and a colon.
- Mark a breaking change with `!` after the type or with a `BREAKING CHANGE:` footer.
- The same applies to commits that workflows and scripts make, and to the final message of a squash merge. That message is the title and the description of the pull request, so write the description by these rules before the merge.
- A repository without a commit message check gets one in the next task that touches it: a `.commitlintrc.yml` that extends `@commitlint/config-conventional`, and a CI check (the Super-Linter commitlint validator with `ENFORCE_COMMITLINT_CONFIGURATION_CHECK`, or the workflow `.github/workflows/commit-messages.yml` of this repository).
- When the check fails, fix the message. Never switch the check off to turn a run green.
- Never rewrite pushed history only to make old messages conform, unless the user asks. A bad message that is already on the default branch fails one run of each branch that merges it; the next push checks only new commits.
- More lessons from lint runs are in [memory/lessons-ci-and-lint.md](../memory/lessons-ci-and-lint.md). Read them before writing.
- An existing documented format wins over this file. An explicit user instruction overrides it within its stated scope.
