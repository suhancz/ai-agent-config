## Summary (ELI5)

Every change to this repository now has to come with a short, plain-language note that explains what changed. If a pull request has no note, an automatic check turns red. This change also adds scripts that fix missing 'run me' permissions, copy the newest helpers into other repositories, tests that check all of these scripts, and a way to publish dated releases.

## What changed

- Added a note template (changelog.d/TEMPLATE.md) that every change note starts from.
- Added a changelog check script and its workflow, which fails a pull request that has no filled-in note.
- Added a script that gathers all notes into CHANGELOG.md when a release is made, keeping the title on top.
- Added a script and a workflow that find scripts missing their 'run me' permission and fix them on same-repository pull requests.
- Added a sync script that copies the newest helpers from this repository into another one.
- Added a test runner, its workflow, and tests for the permission fixer, the sync script and the changelog compiler.
- Added a release workflow that publishes a GitHub release when VERSION changes, using the matching changelog section as the notes.
- Added VERSION (2026.11.29.1) and RELEASING.md, which explains the release steps.
- Added a shared rule for all agents: use date versions YYYY.MM.DD.N unless the user or the repository says otherwise.

## What you need to do

Set the executable bit on the scripts in scripts/ and tests/, then mark the changelog-check, exec-permissions and tests checks as required in branch protection.
