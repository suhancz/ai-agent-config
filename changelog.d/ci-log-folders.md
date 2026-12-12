## Summary (ELI5)

The test logs on the log branch now go into one folder per kind of test instead of one flat pile, and the instructions say so for every repository. The instructions also say clearly that setting the executable bit is the agent's job and the automatic repair is only the fallback.

## What changed

- The three test workflows (`changelog`, `exec-perms`, `sync`) mask the log of every test and upload it. A new composite action `.github/actions/test-log` does this.
- A new job `report` in `tests.yml` publishes these logs to `ci-results` as `<category>/<test>.log` with `helpers/publish-ci-log.sh`, only for pull requests from this repository.
- The CI logging instructions describe the folder layout for test logs, the retired flat names, and how to move a repository to it: publish the new layout first, then remove the flat leftovers once.
- The script instructions say that the CI repair of executable modes is only a fallback and that the agent reports when a file still needed it.

## What you need to do

Nothing
