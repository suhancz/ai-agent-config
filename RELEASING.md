# How to make a release

A release is a named snapshot of this project. The `VERSION` file holds its label. GitHub publishes it.

## Version format

`YYYY.MM.DD.N`, for example `2026.11.29.1`. Month and day have two digits. `N` is the next unused release number for that date, starting at 1.

For a test release, add `-rc.N`, such as `2026.11.29.1-rc.1`. GitHub marks it as a prerelease.

Older dates and skipped numbers are allowed, so earlier lines can get patch releases.

## The normal way

1. Run `scripts/compile-changelog.sh <version>`. Use the version without a leading `v`. It writes the release section into `CHANGELOG.md` and removes the compiled fragments.
2. Put the new version in `VERSION`, one line.
3. Commit both changes in the pull request you want to release.
4. Wait for the required checks, then merge into the default branch.
5. Open Actions, find Publish release, and check it succeeded.
6. Open Releases and check the new version and its notes.

A merge that does not change `VERSION` publishes nothing.

## What the workflow does

- Reads `VERSION` from the merged commit and checks its format.
- Uses the matching `## <version> - <date>` section of `CHANGELOG.md` as the notes. If the section is missing, GitHub writes the notes.
- Stops if the notes still contain `TODO-FILL`.
- Leaves an existing release unchanged.
- Stops if the tag already points to different code.

## Publish by hand

1. Open Actions and select Publish release.
2. Click Run workflow and choose the branch or tag to release.
3. Leave version empty to use that code's `VERSION`, or enter a version.
4. Run it and check Releases.

## If it does not work

- Read the error in the failed run.
- Check that `VERSION` has one line in the format above.
- Check that Actions may write repository contents.
- Check whether the release or tag already exists.

The workflow does not wait for other checks. Make them required before merging.
