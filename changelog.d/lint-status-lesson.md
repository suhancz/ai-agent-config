## Summary (ELI5)

An agent once blamed the wrong linter for a failed check, because it could not read the job log. The shared memory now tells agents to look at the result of each linter on the commit before naming a cause.

## What changed

- Add a lesson to the shared memory: when a job log cannot be read, read the per-linter commit statuses first, and call an unconfirmed cause a suspicion.

## What you need to do

Nothing
