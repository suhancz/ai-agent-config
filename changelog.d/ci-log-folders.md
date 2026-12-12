## Summary (ELI5)

The test logs on the log branch now go into one folder per kind of test instead of one flat pile, and the instructions say so for every repository. The instructions also say clearly that setting the executable bit is the agent's job and the automatic repair is only the fallback, and that agents fix code scanning alerts on their own. Two open code scanning alerts of the lint workflow are fixed.

## What changed

- The three test workflows (`changelog`, `exec-perms`, `sync`) mask the log of every test and upload it. A new composite action `.github/actions/test-log` does this.
- A new job `report` in `tests.yml` publishes these logs to `ci-results` as `<category>/<test>.log` with `helpers/publish-ci-log.sh`, only for pull requests from this repository.
- The Super-Linter workflow publishes the regression suite of the helpers as `unit/helpers.log` instead of `test.log` in the root of the branch.
- The Super-Linter workflow no longer checks out the lint, regression test and report commits from a job output. A pull request uses its head commit and a push or manual run uses the default checkout. This resolves the CodeQL alerts `actions/cache-poisoning/poisonable-step` #2 and #3.
- The CI logging instructions describe the folder layout for test logs, the retired flat names, and how to move a repository to it: publish the new layout first, then remove the flat leftovers once. The CI instructions no longer name `test.log` as an example of a log file.
- The script instructions say that the CI repair of executable modes is only a fallback and that the agent reports when a file still needed it.
- The CI instructions have a new section, Resolve code scanning alerts: agents read the open alerts, fix their root causes through a pull request, and wait for the rescan. They never dismiss or suppress an alert, and decisions about permissions, triggers or false positives stay with the user.

## What you need to do

Nothing
