## Summary (ELI5)

The check that sets the executable bit on scripts could turn red for no real reason. If somebody, or another run of the same check, pushed to the branch a moment earlier, its own push was refused. The check now looks at the branch again just before it commits and treats a lost race as fine, because the check of the newer commit runs next.

## What changed

- The exec-permissions workflow checks out the exact commit of the pull request event and not the tip of the branch.
- It fetches the branch again just before it commits, and ends without a failure when the branch has moved.
- A push that is refused because the branch moved ends without a failure too; any other refused push still fails the check.

## What you need to do

Nothing
