## Summary (ELI5)

The robot that saves cleaned-up CI logs on the ci-results branch used to throw the old branch away and start again on every run, so only the newest log survived. Now it adds each log on top of what is already there, like adding a page to a notebook, so every older log stays readable. The rules for all repositories now say the same.

## What changed

- New helper `helpers/publish-ci-log.sh` adds log files to the log branch as a normal commit, never rewrites history, and retries when another run pushed first. It has a regression test.
- The CI instructions no longer say that a newer run may overwrite the branch. They require the helper, forbid force-pushing the log branch, and name release logs `releases/<version>.log`.
- The Super-Linter workflow publishes its logs through the helper.

## What you need to do

Nothing
