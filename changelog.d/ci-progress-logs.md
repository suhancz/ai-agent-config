## Summary (ELI5)

A CI run that prints nothing for a minute looks like it hangs. From now on every agent makes the workflows and scripts it writes say what they are doing before each step, and print a short "still running" line every 10 seconds while a slow step such as a package install runs.

## What changed

- New section "Print progress as it runs" in `instructions/all-agents-ci-logging.instructions.md`: announce every step with the time, print the command and its result, add a heartbeat to quiet steps, keep those lines in the log excerpts, and test it.

## What you need to do

Nothing
