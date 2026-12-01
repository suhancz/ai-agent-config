## Summary (ELI5)

The lint result used to be one long log. Now every linter has its own masked log and JSON file on the `ci-results` branch, and a short `lint.log` tells which linters failed and where to read them.

## What changed

- New helper `helpers/split_lint_log.py` splits the Super-Linter worker results into one masked `.log` and `.json` file per linter run, plus `lint/index.json` and a short `lint.log` summary. It has a test.
- `helpers/publish-ci-log.sh` has a new option `CI_LOG_CLEAN` that removes the files of an earlier run before it copies the new ones. It has a test.
- The Super-Linter workflow publishes `lint.log`, `lint/index.json`, `lint/linters/` and `lint/super-linter.log`.
- The instructions describe the new layout, require the splitter in every non-work repository with the lint workflow, and list it in the helper sync.

## What you need to do

Nothing
