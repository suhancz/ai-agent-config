## Summary (ELI5)

Several branches of a project can publish their logs to the same files on the log branch, so the newest run covers the older one. Now the title of every log commit names the branch that the run tested, so you can tell the runs apart in the history.

## What changed

- New rule in `instructions/all-agents-ci-logging.instructions.md`: the header of every commit on a log branch ends with the tested branch in parentheses.
- `helpers/publish-ci-log.sh` adds the branch to the header from `CI_LOG_RUN_BRANCH`, `GITHUB_HEAD_REF` or `GITHUB_REF_NAME`, and never adds it twice.
- Four new tests in `helpers/test_publish_ci_log.py`; the existing tests no longer depend on the branch variables of the runner.

## What you need to do

Nothing. Repositories get the new helper with the next helper sync.
