# Versioning

Default for every repository. It does not apply when the user instructs otherwise, or when the repository already uses another versioning scheme.

- Use date versions: `YYYY.MM.DD.N`. Month and day are zero-padded. `N` is the next unused release number for that date, starting at 1. Example: `2026.11.29.2`.
- Keep the version as one line in a root `VERSION` file. Changing it on the default branch makes the release.
- Mark test releases with `-rc.N`, such as `2026.11.29.1-rc.1`. Increment an explicitly configured `-rc` version when a grouped or long-term item completes.
- Never reject an older date or a skipped counter. Patch releases of earlier lines are allowed.
- An existing scheme wins. If the repository already has releases, tags, a version file or a documented policy that uses another scheme, keep it. Migrate only when the user asks.
- An explicit user instruction overrides this file within its stated scope.

## Every merge is a release

- Every merge to the default branch is a release. Put the `VERSION` change in the same pull request, next to its changelog note, so that the merge publishes it. A separate pull request that changes only `VERSION` stays allowed, to release work that was merged earlier.
- Unless the user instructs otherwise, bump the minor part of the version with the merge. With the date scheme `YYYY.MM.DD.N`, the minor part is `N`: use the next unused `N` for the date of the merge, and `1` on a new date. With a semantic scheme, raise the minor number and reset the patch number to 0. With another existing scheme, raise the part that corresponds to a minor release.
- An explicit user instruction wins within its scope. Examples are a patch or a major bump, a release candidate, a given version, or no release.
- Never merge a pull request that leaves `VERSION` unchanged unless the user said so. Use a version that no earlier release has used.

## Changelog fragments

- Every change adds a note file in `changelog.d/`, started from `changelog.d/TEMPLATE.md`. Never edit `CHANGELOG.md` by hand for a normal change, and never delete note files by hand.
- In a repository that uses this toolset, the Fold changelog workflow moves the notes into the `## Unreleased` section of `CHANGELOG.md` on every merge to the default branch and deletes the note files. When `VERSION` changes, it turns that section into the version section, commits, and the release runs on that commit.
- A release is a merge that changes `VERSION`. The section above says when and how to change it.
- A repository with this toolset that lacks `scripts/fold-changelog.sh` or `.github/workflows/fold-changelog.yml` gets both from this repository, with the `ref` input of `.github/workflows/release.yml`, in the next task that touches it or in a catch-up pull request per repository. Reloading these instructions does not change a repository.
- When the workflow fails, read `workflows/fold-changelog.log` on `ci-results`, fix the cause, and never skip or loosen the check to turn a run green.
- This applies to work in every repository that uses this toolset, including those whose own instructions do not mention it.
