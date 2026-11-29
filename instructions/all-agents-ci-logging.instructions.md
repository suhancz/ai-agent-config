# All-agent contract: CI logging

Part of the all-agent contract in [all-agents.instructions.md](all-agents.instructions.md). Read it on every request together with that file.

## Log every automated action

- Every current and successor agent makes every workflow, pipeline, and scheduled job of a non-work repository publish a masked log on `ci-results` with `helpers/publish-ci-log.sh`, as a standing user preference. This covers lint, tests, checks, releases, deployments, repair or auto-commit jobs, and scheduled runs, and the log is published on success, failure, and cancellation.
- A job that writes something, such as a commit, a tag, a release, or a workflow dispatch, logs what it did, including the commit, tag, or release that it created. Releases keep `releases/<version>.log`, the lint and test logs keep `lint.log` and `test.log`, and every other workflow publishes `workflows/<workflow-name>.log`.
- Publishing follows the rules of the [masked CI log branch section](all-agents-ci-and-suggestions.instructions.md#masked-ci-log-branch): only masked output, the whole log withheld when masking fails, a write token only for the publishing job, and no publishing for pull requests from forks. A failure to publish never changes the result of the job that it logs.
- A new or changed workflow without this logging is incomplete. Every repository with workflows has a check in CI that fails when a workflow file has no step that calls the publishing helper. An exemption needs a written reason in the repository, and the CodeQL default setup is exempt because the hosting platform manages it. Never loosen or skip the check to turn a run green.
- Agents apply this to every non-work repository that they touch and to every workflow that they create. This repository holds the canonical helper, check, and workflow snippet; other repositories copy them from here under the [generic pipelines section](all-agents-ci-and-suggestions.instructions.md#generic-pipelines-in-non-work-repositories). Reloading these instructions does not change a repository: each one gets its logging steps in the next task that touches it, or in a catch-up pull request that is proposed per repository.
- The shared log helpers, `helpers/mask-log.sh` and `helpers/publish-ci-log.sh`, are listed in `scripts/sync-helpers.sh`, which is how other repositories receive them. Every future shared helper joins that list in the change that introduces it, and agent-local helpers stay out of it.
- Actions that an agent takes outside CI are not covered by this section. Do not add the log branch to a work repository.
- This applies to work in every repository and project, including those whose own instructions do not mention it.
