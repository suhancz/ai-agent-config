## Summary (ELI5)

The tests used to run one after another in one place. Now they are sorted into three groups, each with its own file, and every test runs at the same time as the others, so the answer comes sooner. A new check makes sure no test is left out, and every agent is told to keep tests organised and parallel this way.

## What changed

- The tests workflow now calls three reusable workflows: changelog, exec-perms and sync. Each runs one job per test script, all in parallel.
- tests/categories.txt puts every test script in exactly one group. tests/run-all.sh can print the plan, run one test, run one group, or check the list.
- A plan job builds the job lists and fails if a test is missing from the list, listed twice, or if a group has no workflow.
- The check named tests stays, as a gate that needs the plan and all three groups.
- The all-agent CI instructions have a new section, Split CI test workflows by category, including the rule to run independent tests in parallel.

## What you need to do

Nothing, unless a branch rule requires a check other than tests: the checks of the single tests now have names like changelog / test-fold-changelog.sh.
