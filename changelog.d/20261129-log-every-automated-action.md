## Summary (ELI5)

Every robot job in your repositories must now leave a cleaned-up log on the ci-results branch, so you can read what it did without opening Actions. The shared log helpers also travel with the helper sync, so other repositories get the same tools. Work repositories stay out of this.

## What changed

- Agent instructions: new section file `all-agents-ci-logging.instructions.md` with the rule "Log every automated action", linked from the CI file and from the index in `all-agents.instructions.md`. It includes the rule that every future shared helper joins the helper sync.
- `scripts/sync-helpers.sh`: now also syncs `helpers/mask-log.sh` and `helpers/publish-ci-log.sh` and sets their executable mode.

## What you need to do

Nothing
