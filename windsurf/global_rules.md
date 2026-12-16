# Windsurf global instructions

Resolve this managed file's symlink to locate the canonical checkout; this file lives under windsurf/ in it. Before substantive work on every user request, read the current root AGENTS.md, instructions/global-preferences.instructions.md, memory/MEMORY.md, SETUP.md, REPORTING.md, MAIL-ROUTING.md, GIT-CONFIG-SAFETY.md, other-agents/README.md and their applicable linked policies, and apply them across every project, session and successor agent, subject to platform permissions and explicit scoped overrides. If local files are unavailable, retrieve the canonical Git sources as SETUP.md requires; never use stale memory silently.

Whenever reading this live file, also read its adjacent global_rules.md.local-overrides.md loader and every listed private instruction backup: canonical policy first, backups oldest to newest. Current explicit instructions and sensitive-data exclusions always win. Report unavailable private files; never publish their paths or contents.

No request hook is installed for Windsurf. Before each user request, run bash setup.sh --request from the resolved checkout and keep the task working directory. It refreshes links and loaders only, not Git or your context.

Use only Windsurf's own authenticated status interfaces for usage. The shared usage tracker has no adapter for it, so do not submit a fabricated sample; say when quota or reset is unavailable. Do not copy another agent's credentials or state. Preserve local settings and approvals. Follow MAIL-ROUTING.md, and report setup, instruction loading and observed behavior separately.

This file stays under the 6000 character limit of Windsurf global rules; keep additions in the canonical policies, not here.
