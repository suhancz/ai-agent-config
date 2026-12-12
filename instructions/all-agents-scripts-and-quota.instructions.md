# All-agent contract: scripts and quota

Part of the all-agent contract in [all-agents.instructions.md](all-agents.instructions.md). Read it on every request together with that file.

## Executable intent and all-agent script maintenance

Every current and successor agent makes sure that every file that might be executed individually has a shebang and executable permissions. The shebang is the signal of executable intent, for the agent and for CI.

- Every file that might be executed individually has a shebang with the matching interpreter and Git mode 100755, set in the same commit that adds the file. This covers files that a user, CI, a hook, a scheduler, or another script may start by path or through an explicit interpreter, and files with a main guard. When in doubt whether a file might be executed, treat it as executable.
- Files that cannot run on their own have neither a shebang nor the executable bit: imported modules and libraries without a main guard, sourced-only shell helpers, plugin modules, documentation, and configuration. Preserve symlinks as 120000 and do not follow them for permission changes; do not alter submodule modes.
- With Git-capable host access, apply `chmod +x` and `git update-index --chmod=+x -- <path>` for such files. Use `git update-index --chmod=-x -- <path>` for a regular file that no longer has a shebang. Verify `git ls-files --stage` and the staged diff, and verify committed modes after publication. Preserve unrelated dirty or staged work.
- CI handles the mode whenever a tracked regular file starts with a shebang: it sets Git mode 100755 and commits the repair on same-repository branches. That repair is only the fallback for tools that cannot set a mode, not the plan: the agent sets the mode itself before the commit whenever its tools allow it, never defers it to CI, and says in its report when a file still needed the bot commit. CI fails on a regular file that has the executable bit and no shebang and never strips the bit, so that the agent decides whether the file needs a shebang or a mode change.
- Never mass-chmod by extension or add a shebang to a file only to silence a check. If the current connector cannot set modes, disclose that boundary and verify the mode-only bot repair at the resulting commit before claiming success. Keep actual lint and test failures visible.

## Generic quota and forecast interface

helpers/track_agent_usage.py accepts any validated agent slug. Codex/Copilot built-in labels remain unchanged. Other agents use repeated --metric options or AI_AGENT_QUOTA_METRICS, with fresh real status on stdin in the form `<metric> <percentage>% remaining`. Retain supported reset/renewal text in that status. No provider API, credentials, sampler, or renewal value is invented.

Use stable non-identifying provider-and-window-specific labels; do not mix accounts/providers/windows under one label or reuse another agent's samples. Run once per actual snapshot. The existing private mode-0600 log, same-day trend, five-minute minimum, replenishment detection, and warning behavior are reused. No configured labels or parseable real percentage means no sample and no fabricated forecast. Earlier adapter text limiting tracker identifiers to two agents is superseded by this interface, not by a claim that every provider exposes quotas.

```sh
python3.12 helpers/track_agent_usage.py --agent opencode --metric provider-daily
```

The existing setup already symlinks this tracker and the shared SMTP report helper for selected agent surfaces. Use the canonical helper from the resolved checkout on surfaces without host symlinks. Cloud-only agents must report unavailable host execution. The agent still resolves and invokes authorized mail/Jira tools; the tracker does not send email or query tickets.
