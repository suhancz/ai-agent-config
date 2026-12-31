# Changelog

## 2026.12.31.1 - 2026-12-31

### ci-progress-logs

#### Summary (ELI5)

A CI run that prints nothing for a minute looks like it hangs. From now on every agent makes the workflows and scripts it writes say what they are doing before each step, and print a short "still running" line every 10 seconds while a slow step such as a package install runs.

#### What changed

- New section "Print progress as it runs" in `instructions/all-agents-ci-logging.instructions.md`: announce every step with the time, print the command and its result, add a heartbeat to quiet steps, keep those lines in the log excerpts, and test it.

#### What you need to do

Nothing

## 2026.12.29.1 - 2026-12-29

### linter-lessons

#### Summary (ELI5)

The agents now know the lessons of the latest lint runs: how to write commit messages that pass
commitlint, how to remove duplicate code instead of raising a limit, and how to merge branches
without losing work. A new check looks for duplicate code in every folder and in every file type
that jscpd supports, and the helper sync, now for Linux, macOS and Windows, hands that check to
the other repositories.

#### What changed

- New `memory/lessons-ci-and-lint.md` with the generic lessons from commitlint, jscpd, formatters,
  merges and tests.
- `instructions/all-agents-commit-messages.instructions.md` explains that a body paragraph that
  starts with a word and a colon is a footer, that squash messages follow the same rules, and that
  an old message is never excused with a weaker rule.
- New workflow `.github/workflows/duplicates.yml` with `.github/linters/.jscpd.json`: jscpd limits
  the duplicates of the repository and of every folder and parent folder to 5 percent, on every
  supported file type (PowerShell included), and its masked log goes to `workflows/duplicates.log`
  on `ci-results`. Other repositories can call it as a reusable workflow.
- `scripts/sync-helpers.sh` lists the duplicates workflow and the new Windows script, so the helper
  sync copies them to the other repositories. The workflow uses the jscpd config of the repository
  when it exists.
- New `scripts/sync-helpers.ps1` does the same sync on Windows. `tests/test-sync-helpers.sh` fails
  when the two lists differ, and `tests/test-sync-helpers.ps1` tests the Windows script.
- The sync test now runs on Linux and macOS (`shasum` replaces `sha256sum`), and the Windows test
  runs in the PowerShell category of `tests/categories.txt`.
- New `instructions/all-agents-helper-sync.instructions.md` tells every agent to include the
  workflow in the helper sync of each non-work repository, to keep a form of each shared helper for
  Linux and macOS and one for Windows, and never to answer a finding with a higher limit, an ignore
  entry or a shorter list of formats.

#### What you need to do

Nothing

## 2026.12.26.2 - 2026-12-26

### conventional-commits

#### Summary (ELI5)

Every commit message now follows one simple format, `type: what changed`, for example `fix: handle an empty file`. All agents write their commits this way in every repository, and a new check in this repository rejects pull requests with other messages.

#### What changed

- Added `instructions/all-agents-commit-messages.instructions.md`: the Conventional Commits rule for every repository and every agent.
- Listed the new file in the load list and the rules list of `AGENTS.md`.
- Added `.commitlintrc.yml` and the `Commit messages` workflow, which checks the commits of a pull request.
- Set `VERSION` to `2026.12.26.2`, so that merging this pull request publishes a release.

#### What you need to do

Nothing

## 2026.12.26.1 - 2026-12-26

### ci-approval-lesson

#### Summary (ELI5)

Some test workflows do not start on their own: they wait for a person to approve them, or a commit pushed by a bot does not start them at all. An agent once waited more than an hour for tests that were never running. This release adds a lesson to the shared memory so that every agent notices it at once.

#### What changed

- Added a bullet to the lessons from mistakes in `memory/MEMORY.md`: compare the expected workflows with the checks listed for the head commit at the start of every CI check, and report missing test workflows at once.
- Set `VERSION` to `2026.12.26.1`, so that merging this pull request publishes a release.

#### What you need to do

Nothing

## 2026.12.22.1 - 2026-12-22

### exec-permissions-race

#### Summary (ELI5)

The check that sets the executable bit on scripts could turn red for no real reason. If somebody, or another run of the same check, pushed to the branch a moment earlier, its own push was refused. The check now looks at the branch again just before it commits and treats a lost race as fine, because the check of the newer commit runs next.

#### What changed

- The exec-permissions workflow checks out the exact commit of the pull request event and not the tip of the branch.
- It fetches the branch again just before it commits, and ends without a failure when the branch has moved.
- A push that is refused because the branch moved ends without a failure too; any other refused push still fails the check.

#### What you need to do

Nothing

## 2026.12.20.3 - 2026-12-20

### lint-status-lesson

#### Summary (ELI5)

An agent once blamed the wrong linter for a failed check, because it could not read the job log. The shared memory now tells agents to look at the result of each linter on the commit before naming a cause.

#### What changed

- Add a lesson to the shared memory: when a job log cannot be read, read the per-linter commit statuses first, and call an unconfirmed cause a suspicion.

#### What you need to do

Nothing

## 2026.12.20.2 - 2026-12-20

### memory-ci-lint-lessons

#### Summary (ELI5)

The shared memory now remembers a few more things that went wrong in CI runs: a Markdown line that was too long, a word that the wording checker wants in capitals, and a long build that was cancelled by a quick second push. Agents read these notes first, so they make the same mistakes less often.

#### What changed

- Added three lessons from linter outputs to the shared memory: the Markdown line limit, the capital `OK`, and the difference between a push lint and a pull request lint.
- Added four lessons from mistakes to the shared memory: read the real output before guessing, batch fixes before a push so the long build can finish, read large CI logs in slices, and record lessons in the same commit as the fix.

#### What you need to do

Nothing

### release-on-every-merge

#### Summary (ELI5)

A merge to the main branch now always means a new release. The agent changes the version number in the same pull request, and it raises the minor part unless you tell it to do something else, such as a patch, a major, a test release, or no release.

#### What changed

- Added the section "Every merge is a release" to the versioning rules of the all-agent contract.
- Made the minor bump the default: with the date scheme the agent takes the next unused `N` for the date, and with a semantic scheme it raises the minor number and resets the patch number.
- Changed the line that said a release is a pull request that changes only `VERSION`: a release is now any merge that changes `VERSION`, and a separate version-only pull request stays allowed.
- Raised `VERSION` to 2026.12.20.2 so that this merge publishes a release.

#### What you need to do

Nothing

## 2026.12.20.1 - 2026-12-20

### 12-20-learn-from-mistakes

#### Summary (ELI5)

When an AI agent notices that it made a mistake, such as a wrong guess or a typo, it now says so, fixes it, and writes down a short lesson in the shared memory file, so that it does not repeat the mistake. Agents also write down lessons from CI runs and linter output. This applies to every agent and every repository that uses this configuration. If an agent cannot save to the shared memory, it tells you and keeps the note in a private local file until it can. Setup now creates that private file and links the shared memory next to it. Agents also set up tests for every piece of code they write, in any language, make CI run them, and run each test on the operating system that the code is made for. The script that hides secrets in CI logs now also works on macOS.

#### What changed

- Added the section "Mistakes and self-improvement" to the environment and assumptions rules of the all-agent contract.
- Made `memory/MEMORY.md` the default home of generic lessons, with the new sections "Local fallback memory" and "Lessons from mistakes".
- Agents read the real output of every CI run and lint run and record the lessons: linter lessons in the linter section, other lessons in "Lessons from mistakes".
- `setup.sh` and `setup.ps1` link the shared memory as `MEMORY.md` into the `memory` folder of the private configuration directory and create `LOCAL-MEMORY.md` there once, with mode 0600 on Linux and macOS. Setup never overwrites that file, and `SETUP.md` describes the step.
- `setup.ps1` now also recognizes its own link on a second run, because `Resolve-Path` does not follow links.
- Added the tests `tests/test-memory-setup.sh` and `tests/test-memory-setup.ps1`. The first runs on Linux and macOS, the second on Windows, each in a category workflow of its own. `tests/run-all.sh` runs `test-*.ps1` files with `pwsh`, and the test log action accepts them.
- `helpers/mask-log.sh` no longer uses the GNU-only case-insensitive flag of `sed` or a here-document inside a process substitution, which the `sed` and Bash 3.2 of macOS reject. It spells out both letter cases and writes the `sed` script to a temporary file first. The new test `tests/test-mask-log.sh` checks the masking on Linux and macOS in the category `masking`.
- Added the section "Tests for all code, run in CI" to the test design rules: tests come with the code in the same pull request, in any language, and CI runs them.
- Added the section "Test on the fitting operating system": Linux tools run on the fitting distribution, macOS tools on macOS, and Windows tools on Windows.
- Listed the mistakes rule and the tests rule in the all-agent contract and linked the mistakes rule from `AGENTS.md`.
- Raised `VERSION` to 2026.12.20.1 so the merge publishes a release.

#### What you need to do

Run setup again on each host, in request mode, so that the private memory folder is created. Repositories that carry a copy of `helpers/mask-log.sh` get the new version when they sync the shared helpers.

## 2026.12.19.1 - 2026-12-19

### log-commit-run-branch

#### Summary (ELI5)

Several branches of a project can publish their logs to the same files on the log branch, so the newest run covers the older one. Now the title of every log commit names the branch that the run tested, so you can tell the runs apart in the history.

#### What changed

- New rule in `instructions/all-agents-ci-logging.instructions.md`: the header of every commit on a log branch ends with the tested branch in parentheses.
- `helpers/publish-ci-log.sh` adds the branch to the header from `CI_LOG_RUN_BRANCH`, `GITHUB_HEAD_REF` or `GITHUB_REF_NAME`, and never adds it twice.
- Four new tests in `helpers/test_publish_ci_log.py`; the existing tests no longer depend on the branch variables of the runner.

#### What you need to do

Nothing. Repositories get the new helper with the next helper sync.

## 2026.12.16.1 - 2026-12-16

### other-agents

#### Summary (ELI5)

More AI coding tools now read the shared instructions of this repository. Setup links a short bootstrap file for each of them, the same way it already did for Codex, Copilot and the others. Setup also runs cleanly on macOS now.

#### What changed

- New adapters for Claude Code, Gemini CLI, Junie CLI, Goose, Windsurf and Cline, each with a bootstrap file that reads every shared policy and the private overrides.
- `setup.sh` selects, detects and links the new adapters; `setup.ps1` does the same on Windows, except Goose.
- `setup.sh` no longer fails on macOS: the pip step is skipped when `requirements.txt` lists no package, and a comment no longer names a GNU-only command.
- The setup status summary (`helpers/setup_status.py`) lists the new agents, with the same quota and connection notes as the other agents without a quota adapter.
- New page `other-agents/README.md` with the paths, selectors and the agents that cannot be linked (Cursor, Devin, Aider, Amp, Factory droid).
- New tests `helpers/test_other_agents.py` and `helpers/test_setup_status_agents.py` for the adapters, the setup scripts, the status summary, the Windsurf limit and GNU-only constructs.

#### What you need to do

Nothing. To use a new adapter, run `bash setup.sh` again; agents that are installed and configured are selected on their own, or add their selector to the private `agents` file.

## 2026.12.15.1 - 2026-12-15

### reality-check-before-handover

#### Summary (ELI5)

Before an agent hands work over in a TODO file, it now checks that everything matches reality. It reads the docs and the code, removes what nobody uses, and fixes the docs.

#### What changed

- Added a reality-check rule before every WIP/TODO handover: read the TODO and README files and the whole code base, delete unused files and variables, and update documents to match reality.
- The rule applies to every repository an agent touches.
- Bumped VERSION to 2026.12.15.1.

#### What you need to do

Nothing

## 2026.12.14.2 - 2026-12-14

### automation-shell-scripts

#### Summary (ELI5)

When an agent needs shell commands in Ansible or a similar tool, it now writes them as a real script file and runs that file. Before, the commands sat inside the tool's own text, where the shell checkers could not read them. Now shellcheck and shfmt check every one of them.

#### What changed

- A new section file, `instructions/all-agents-automation-shell.instructions.md`, holds the rule for Ansible, Puppet, Chef, Salt, Terraform, Packer, cloud-init and similar tools: no shell logic inside their tasks, resources, handlers or unit templates; use a script file or a script template and run it the way the tool runs files.
- The rule says what a script needs: a shebang, strict mode, quoted variables, values as arguments, and Git mode 100755 set by the agent in the same task.
- A script template is linted after it is rendered. A single call of one program with plain arguments stays a command task.
- The all-agent contract lists the new section file and requires the behavior.
- `VERSION` is `2026.12.14.2`.

#### What you need to do

Nothing

## 2026.12.14.1 - 2026-12-14

### test-design-rules

#### Summary (ELI5)

Every agent now follows four simple rules for tests: do not test the same thing twice, name a test after what it checks in plain words, remove everything that a one-time investigation created once you say the investigation is over, and keep every other clearly named test for later. The tests of this repository follow them now.

#### What changed

- A new section file, `instructions/all-agents-test-design.instructions.md`, holds the four rules. The all-agent contract lists it and requires the behavior.
- `tests/test-fold-and-push.sh` no longer checks again what `tests/test-fold-changelog.sh` already checks in the changelog. It keeps the checks of the push, the release flag and the outputs.
- The other tests of this repository were read against the rules and need no change.
- `VERSION` is `2026.12.14.1`.

#### What you need to do

Nothing

## 2026.12.12.2 - 2026-12-12

### template-render-lint-test

#### Summary (ELI5)

Agents now add a test whenever they touch code that has template files. The test fills the templates in and checks the finished files with the linters. If a general linter only fails because a file is a template, the agent ignores that one rule inline and relies on the check of the finished file. Linters made for that kind of template are never ignored.

#### What changed

- The all-agent contract has a new rule, Template test: if any template file is in code an agent touches, the agent adds a test workflow that renders the templates and lints the rendered files.
- The all-agent contract has a new rule, Template lint exception: a generic linter that fails on a raw template only because of its placeholders gets an inline ignore for that exact rule. A template-aware linter is run and never ignored.
- The lint-writing instructions point to this exception in their no-ignore rule.
- This repository has no renderable templates (the changelog note stub is plain text that is never rendered), so no test workflow was added here.

#### What you need to do

Nothing

## 2026.12.12.1 - 2026-12-12

### ci-log-folders

#### Summary (ELI5)

The test logs on the log branch now go into one folder per kind of test instead of one flat pile, and the instructions say so for every repository. The instructions also say clearly that setting the executable bit is the agent's job and the automatic repair is only the fallback, and that agents fix code scanning alerts on their own. Two open code scanning alerts of the lint workflow are fixed.

#### What changed

- The three test workflows (`changelog`, `exec-perms`, `sync`) mask the log of every test and upload it. A new composite action `.github/actions/test-log` does this.
- A new job `report` in `tests.yml` publishes these logs to `ci-results` as `<category>/<test>.log` with `helpers/publish-ci-log.sh`, only for pull requests from this repository.
- The Super-Linter workflow publishes the regression suite of the helpers as `unit/helpers.log` instead of `test.log` in the root of the branch.
- The Super-Linter workflow no longer checks out the lint, regression test and report commits from a job output. A pull request uses its head commit and a push or manual run uses the default checkout. This resolves the CodeQL alerts `actions/cache-poisoning/poisonable-step` #2 and #3.
- The CI logging instructions describe the folder layout for test logs, the retired flat names, and how to move a repository to it: publish the new layout first, then remove the flat leftovers once. The CI instructions no longer name `test.log` as an example of a log file.
- The script instructions say that the CI repair of executable modes is only a fallback and that the agent reports when a file still needed it.
- The CI instructions have a new section, Resolve code scanning alerts: agents read the open alerts, fix their root causes through a pull request, and wait for the rescan. They never dismiss or suppress an alert, and decisions about permissions, triggers or false positives stay with the user.

#### What you need to do

Nothing

## 2026.12.07.2 - 2026-12-07

### split-test-workflows

#### Summary (ELI5)

The tests used to run one after another in one place. Now they are sorted into three groups, each with its own file, and every test runs at the same time as the others, so the answer comes sooner. A new check makes sure no test is left out, and every agent is told to keep tests organised and parallel this way.

#### What changed

- The tests workflow now calls three reusable workflows: changelog, exec-perms and sync. Each runs one job per test script, all in parallel.
- tests/categories.txt puts every test script in exactly one group. tests/run-all.sh can print the plan, run one test, run one group, or check the list.
- A plan job builds the job lists and fails if a test is missing from the list, listed twice, or if a group has no workflow.
- The check named tests stays, as a gate that needs the plan and all three groups.
- The all-agent CI instructions have a new section, Split CI test workflows by category, including the rule to run independent tests in parallel.

#### What you need to do

Nothing, unless a branch rule requires a check other than tests: the checks of the single tests now have names like changelog / test-fold-changelog.sh.

## 2026.12.07.1 - 2026-12-07

### ci-cancel-superseded-runs

#### Summary (ELI5)

When you push again, the old CI run is now stopped, so only the newest run keeps going. All agents are told to set this up in CI.

#### What changed

- Super-Linter, tests and exec-permissions now cancel an older run of the same branch or pull request when a new one starts.
- Super-Linter keeps push and pull request runs apart, so they do not cancel each other.
- Cancelled Super-Linter runs no longer publish logs on ci-results.
- The agent CI rules now require this setting and treat a run cancelled by a newer run as superseded, not failed.
- Fold changelog and Publish release never cancel, because they write commits and releases.

#### What you need to do

Nothing

## 2026.12.06.1 - 2026-12-06

### macos-linux-compat

#### Summary (ELI5)

The setup script used a few Linux-only tricks, so it broke on a Mac. Now it works on both Linux and macOS. A new `.gitattributes` file also makes sure PowerShell files keep Windows line endings and shell scripts keep Linux line endings.

#### What changed

- `setup.sh` has a new `resolve_path` function that replaces both uses of `readlink -f`, which macOS does not fully support.
- `setup.sh` uses `gtimeout` from Homebrew coreutils when `timeout` is missing on macOS.
- `setup.sh` no longer fails on an empty `active` list under bash 3.2, the bash that macOS ships.
- `setup.sh` finds the VS Code user folder in `~/Library/Application Support/Code/User` on macOS, through the new `vscode_user_dir` function.
- New `.gitattributes` sets CRLF for `*.ps1`, `*.psm1`, `*.psd1`, `*.ps1xml`, `*.bat` and `*.cmd`, and LF for shell, Python and other text files.

#### What you need to do

Nothing

## 2026.12.01.1 - 2026-12-01

### 12-01-lint-log-split

#### Summary (ELI5)

The lint result used to be one long log. Now every linter has its own masked log and JSON file on the `ci-results` branch, and a short `lint.log` tells which linters failed and where to read them. This pull request also sets the new version, so merging it makes the release.

#### What changed

- New helper `helpers/split_lint_log.py` splits the Super-Linter worker results into one masked `.log` and `.json` file per linter run, plus `lint/index.json` and a short `lint.log` summary. It has a test.
- `helpers/publish-ci-log.sh` has a new option `CI_LOG_CLEAN` that removes the files of an earlier run before it copies the new ones. It has a test.
- The Super-Linter workflow publishes `lint.log`, `lint/index.json`, `lint/linters/` and `lint/super-linter.log`.
- The instructions describe the new layout, require the splitter in every non-work repository with the lint workflow, and list it in the helper sync.
- `RELEASING.md` now says that a pull request may change `VERSION` together with its note, and that the release runs when it is merged.
- `VERSION` is now 2026.12.01.1.

#### What you need to do

Nothing

## 2026.11.29.3 - 2026-11-29

### fold-changelog-on-merge

#### Summary (ELI5)

Change notes no longer pile up in the `changelog.d/` folder. A robot now moves every note into `CHANGELOG.md` the moment a pull request is merged, and it deletes the note file. A release is now a pull request that only changes `VERSION`: the robot turns the waiting notes into the version section first and publishes the release from that result. All agents are told to work this way in every repository that uses this toolset.

#### What changed

- New script `scripts/fold-changelog.sh` and test `tests/test-fold-changelog.sh`. The script puts the notes under `## Unreleased`, turns that section into the version section when asked, never adds a note twice and refuses a version that already exists.
- New script `scripts/fold-and-push.sh` and test `tests/test-fold-and-push.sh`. The script decides whether a push is a release, folds the notes, commits as the bot, pushes, and reports the commit to release.
- New workflow `fold-changelog.yml` runs that script on every merge to the default branch that changes `changelog.d/` or `VERSION`. When `VERSION` changed, it then calls Publish release on the folded commit.
- `release.yml` no longer starts on its own when `VERSION` changes. It takes a commit to release from the caller, so the notes are always the folded ones.
- The changelog check lets a pull request that only changes `VERSION` pass.
- `RELEASING.md` describes the new way, and the versioning instructions for all agents describe it for every repository that uses this toolset.

#### What you need to do

Nothing

## 2026.11.29.2 - 2026-11-29

This is the first published release of the shared AI-agent configuration. It covers pull requests #1 to #31, merged between 2026-11-26 and 2026-11-29.

### Summary of changes since the first pull request

- Agent rules: shared instructions for all agents. They cover re-reading the configuration before every action, waiting for and analysing the CI an agent triggers, applying suggestions from trusted sources, scope discipline, work-status marks, lint-compliant and terse writing, small AI-generated files and learning from linter output. The all-agent contract is split into section files. The newest rule requires masked CI logs for automated actions in non-work repositories.
- Setup: version-aware OpenCode configuration and prompt helpers, Windows and WSL setup, Perplexity Computer usage reporting, and plain-language README and SETUP guides.
- CI and logs: Super-Linter runs with the latest tag. Masked logs are published on the ci-results branch with history kept, failed linters shown first and one log file per release. A link checker, a deduplicated shared memory and a helper sync script are included.
- Releases: date versions (YYYY.MM.DD.N), a workflow that publishes a release when VERSION changes, a test runner, changelog notes with a check that requires them, and a fix for the tag check that stopped the first release attempt.

### ci-log-history

#### Summary (ELI5)

The robot that saves cleaned-up CI logs on the ci-results branch used to throw the old branch away and start again on every run, so only the newest log survived. Now it adds each log on top of what is already there, like adding a page to a notebook, so every older log stays readable. The rules for all repositories now say the same.

#### What changed

- New helper `helpers/publish-ci-log.sh` adds log files to the log branch as a normal commit, never rewrites history, and retries when another run pushed first. It has a regression test.
- The CI instructions no longer say that a newer run may overwrite the branch. They require the helper, forbid force-pushing the log branch, and name release logs `releases/<version>.log`.
- The Super-Linter workflow publishes its logs through the helper.

#### What you need to do

Nothing

### fix-release-tag-check

#### Summary (ELI5)

The release robot tried to check whether a release label already existed. When it did not exist, GitHub answered in a way the robot did not expect, so the robot stopped before publishing. Now it understands that answer and carries on. The version number moves to 2026.11.29.2 so that merging this starts the release by itself. The robot also writes down what it did and leaves a cleaned-up copy, with secrets removed, on the ci-results branch, so a failed release can be read without digging through Actions. Each release gets its own file there, so an old release log is never replaced by a newer one.

#### What changed

- The release workflow now treats a missing tag as "not there yet" for both 404 and 422 answers from GitHub.
- `VERSION` is now 2026.11.29.2. Version 2026.11.29.1 was never published, so that number stays unused.
- The release workflow publishes its masked log as `releases/<version>.log` on the `ci-results` branch, using the same masking helper as the lint and test logs. It adds the file through `helpers/publish-ci-log.sh`, as a normal commit on top of the branch history.

#### What you need to do

Nothing

### log-every-automated-action

#### Summary (ELI5)

Every robot job in your repositories must now leave a cleaned-up log on the ci-results branch, so you can read what it did without opening Actions. The shared log helpers also travel with the helper sync, so other repositories get the same tools. Work repositories stay out of this.

#### What changed

- Agent instructions: new section file `all-agents-ci-logging.instructions.md` with the rule "Log every automated action", linked from the CI file and from the index in `all-agents.instructions.md`. It includes the rule that every future shared helper joins the helper sync.
- `scripts/sync-helpers.sh`: now also syncs `helpers/mask-log.sh` and `helpers/publish-ci-log.sh` and sets their executable mode.

#### What you need to do

Nothing

### shared-helpers-and-tests

#### Summary (ELI5)

Every change to this repository now has to come with a short, plain-language note that explains what changed. If a pull request has no note, an automatic check turns red. This change also adds scripts that fix missing 'run me' permissions, copy the newest helpers into other repositories, tests that check all of these scripts, and a way to publish dated releases.

#### What changed

- Added a note template (changelog.d/TEMPLATE.md) that every change note starts from.
- Added a changelog check script and its workflow, which fails a pull request that has no filled-in note.
- Added a script that gathers all notes into CHANGELOG.md when a release is made, keeping the title on top.
- Added a script and a workflow that find scripts missing their 'run me' permission and fix them on same-repository pull requests.
- Added a sync script that copies the newest helpers from this repository into another one.
- Added a test runner, its workflow, and tests for the permission fixer, the sync script and the changelog compiler.
- Added a release workflow that publishes a GitHub release when VERSION changes, using the matching changelog section as the notes.
- Added VERSION (2026.11.29.1) and RELEASING.md, which explains the release steps.
- Added a shared rule for all agents: use date versions YYYY.MM.DD.N unless the user or the repository says otherwise.

#### What you need to do

Mark the changelog-check, exec-permissions and tests checks as required in branch protection.
