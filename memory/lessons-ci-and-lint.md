# Lessons from CI and linter runs

Generic, non-sensitive lessons from real linter outputs and from mistakes. Read them before writing
and apply them to every change. Check the bullets first and do not duplicate them.

## Commit messages (`commitlint`)

- `commitlint` (`@commitlint/config-conventional`, run by `Super-Linter`) checks every commit that
  a push brings in, including a squash commit that came from the base branch through a sync merge.
  One bad message on the base branch fails the lint job of every branch that merges it. The merge
  commit itself passes, because `Merge ... into ...` is ignored by default.
- `footer-max-line-length` (100): a body paragraph that starts with a word and a colon (for example
  `Result: ...`) is read as a footer, and a long paragraph fails. Wrap every body line at 100
  characters and do not start a prose paragraph with a word and a colon.
- The message of a squash merge is the title and the description of the pull request. Wrap the
  description before the merge, because the message cannot be corrected afterwards.
- A bad message that is already on the base branch is not rewritten and not excused with a weaker
  rule. Branches that merge it show one failed run, and the next push checks only new commits.
- Read the findings of the failed linter in the published lint log first. The log named one rule and
  one commit, and that was enough to find the cause.

## Duplicate code (`jscpd`)

- A limit of 5 percent is checked for the whole repository and for every folder and parent folder.
  One folder over the limit fails even when the repository as a whole passes.
- Remove a repeated block with one shared copy: an Apache `Include` file, a Jinja macro, a shared
  task file, a reusable workflow, a composite action or a matrix job. Never raise the threshold and
  never add an ignore entry.
- Check the folders with templates, defaults and workflows first. They repeat most.
- A test that fails on a block of five identical lines in the templates keeps the result.

## Formatters and static checks

- `Prettier` formats Markdown and YAML of documentation files, and `pylint` (C0114, C0115, C0116)
  wants a docstring in every module, class and method of the tests. Both failed lint jobs after
  small edits.
- `shfmt` and `shellcheck` read a shell template only when no Jinja tag stands on a line of its own
  (use quoted assignments) and the file is indented the way `shfmt` wants (tabs).
- `Checkov` CKV_GHA_7: a manual workflow trigger must not take inputs. Read the version from the
  checked-out file instead.

## Merges

- A merge with a preferred side (`-X theirs`, `-X ours`) also takes every hunk without a conflict
  from that side, and taking a side of a path that has no conflict does nothing. A changelog and the
  workflow structure of the branch were replaced this way, and only failing tests showed it. After
  such a merge, read the staged diff of every changed file against both parents, restore what must
  stay from the branch, and prefer a plain merge with conflicts resolved by hand.
- Compare the whole tree of two branches that should be equal (for example a maintenance branch and
  the default branch) with one diff. An empty diff proves the alignment.

## Tests and tools

- Tests that read workflow files by name fail, or pass without testing, when a job moves to another
  file. Search the tests for the file name and the job name before moving a job, and keep an
  assertion on the count of a list that a test loops over, so that an emptied list does not stay
  green.
- An edit and the test run of the edited file were started in parallel, and the test ran on the old
  file. Run the edit first and the test after it has finished.
- A full unit test run exceeded the time limit of the tool. Run the modules that read the changed
  files one by one, and say which modules were not run.
