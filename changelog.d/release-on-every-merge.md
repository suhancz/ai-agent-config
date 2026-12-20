## Summary (ELI5)

A merge to the main branch now always means a new release. The agent changes the version number in the same pull request, and it raises the minor part unless you tell it to do something else, such as a patch, a major, a test release, or no release.

## What changed

- Added the section "Every merge is a release" to the versioning rules of the all-agent contract.
- Made the minor bump the default: with the date scheme the agent takes the next unused `N` for the date, and with a semantic scheme it raises the minor number and resets the patch number.
- Changed the line that said a release is a pull request that changes only `VERSION`: a release is now any merge that changes `VERSION`, and a separate version-only pull request stays allowed.
- Raised `VERSION` to 2026.12.20.2 so that this merge publishes a release.

## What you need to do

Nothing
