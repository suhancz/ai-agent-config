## Summary (ELI5)

More AI coding tools now read the shared instructions of this repository. Setup links a short bootstrap file for each of them, the same way it already did for Codex, Copilot and the others. Setup also runs cleanly on macOS now.

## What changed

- New adapters for Claude Code, Gemini CLI, Junie CLI, Goose, Windsurf and Cline, each with a bootstrap file that reads every shared policy and the private overrides.
- `setup.sh` selects, detects and links the new adapters; `setup.ps1` does the same on Windows, except Goose.
- `setup.sh` no longer fails on macOS: the pip step is skipped when `requirements.txt` lists no package, and a comment no longer names a GNU-only command.
- The setup status summary (`helpers/setup_status.py`) lists the new agents, with the same quota and connection notes as the other agents without a quota adapter.
- New page `other-agents/README.md` with the paths, selectors and the agents that cannot be linked (Cursor, Devin, Aider, Amp, Factory droid).
- New tests `helpers/test_other_agents.py` and `helpers/test_setup_status_agents.py` for the adapters, the setup scripts, the status summary, the Windsurf limit and GNU-only constructs.

## What you need to do

Nothing. To use a new adapter, run `bash setup.sh` again; agents that are installed and configured are selected on their own, or add their selector to the private `agents` file.
