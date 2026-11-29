## Summary (ELI5)

Change notes no longer pile up in the `changelog.d/` folder. A robot now moves every note into `CHANGELOG.md` the moment a pull request is merged, and it deletes the note file. A release is now a pull request that only changes `VERSION`: the robot turns the waiting notes into the version section first and publishes the release from that result. All agents are told to work this way in every repository that uses this toolset.

## What changed

- New script `scripts/fold-changelog.sh` and test `tests/test-fold-changelog.sh`. The script puts the notes under `## Unreleased`, turns that section into the version section when asked, never adds a note twice and refuses a version that already exists.
- New script `scripts/fold-and-push.sh` and test `tests/test-fold-and-push.sh`. The script decides whether a push is a release, folds the notes, commits as the bot, pushes, and reports the commit to release.
- New workflow `fold-changelog.yml` runs that script on every merge to the default branch that changes `changelog.d/` or `VERSION`. When `VERSION` changed, it then calls Publish release on the folded commit.
- `release.yml` no longer starts on its own when `VERSION` changes. It takes a commit to release from the caller, so the notes are always the folded ones.
- The changelog check lets a pull request that only changes `VERSION` pass.
- `RELEASING.md` describes the new way, and the versioning instructions for all agents describe it for every repository that uses this toolset.

## What you need to do

Nothing
