# How to make a release

A release is a named snapshot of this project. The `VERSION` file holds its label. GitHub publishes it.

## Version format

`YYYY.MM.DD.N`, for example `2026.11.29.1`. Month and day have two digits. `N` is the next unused release number for that date, starting at 1.

For a test release, add `-rc.N`, such as `2026.11.29.1-rc.1`. GitHub marks it as a prerelease.

Older dates and skipped numbers are allowed, so earlier lines can get patch releases.

## The normal way

1. Every pull request adds a note file in `changelog.d/`, started from `changelog.d/TEMPLATE.md`. The changelog-check workflow requires it.
2. When the pull request is merged, the Fold changelog workflow moves the note into the `## Unreleased` section of `CHANGELOG.md`, deletes the note file and commits the result. Nobody does this by hand.
3. To release, change `VERSION` to the new version, one line. Do it in one of two ways:
   - in the pull request that should be released, next to its own note, or
   - in a separate pull request that changes only `VERSION`. The changelog check lets a pull request that changes only `VERSION` pass.
4. When the pull request is merged, the Fold changelog workflow folds every note, including the note of that pull request, into `## <version> - <date>`, commits, and then calls Publish release on that commit.
5. Open Actions and check that Fold changelog and Publish release succeeded.
6. Open Releases and check the new version and its notes.

A merge that changes neither `changelog.d/` nor `VERSION` publishes nothing and folds nothing. A merge that changes `VERSION` always starts a release, so change `VERSION` only in a pull request that is meant to release. Use a new version that no earlier release has used.

## What the workflows do

Fold changelog:

- Runs on every push to the default branch that changes `changelog.d/` or `VERSION`.
- Folds the notes with `scripts/fold-changelog.sh`. A note whose text is already in `CHANGELOG.md` is only deleted, never added twice.
- For a test release (`-rc.N`) the notes stay in `## Unreleased`.
- Publishes its masked log as `workflows/fold-changelog.log` on `ci-results`.

Publish release:

- Reads `VERSION` from the commit it releases and checks its format.
- Uses the matching `## <version> - <date>` section of `CHANGELOG.md` as the notes. If the section is missing, GitHub writes the notes.
- Stops if the notes still contain `TODO-FILL`.
- Leaves an existing release unchanged.
- Stops if the tag already points to different code.

`scripts/compile-changelog.sh` still works for a manual compile into a version section, but the normal way does not need it.

## Publish by hand

1. Open Actions and select Publish release.
2. Click Run workflow and choose the branch or tag to release.
3. Leave version empty to use that code's `VERSION`, or enter a version.
4. Run it and check Releases.

## If it does not work

- Read the error in the failed run, or `workflows/fold-changelog.log` and `releases/<version>.log` on `ci-results`.
- Check that `VERSION` has one line in the format above.
- Check that Actions may write repository contents and push to the default branch.
- Check whether the release or tag already exists.

The workflows do not wait for other checks. The release runs after the merge, so make the checks required before merging a pull request that changes `VERSION`.
