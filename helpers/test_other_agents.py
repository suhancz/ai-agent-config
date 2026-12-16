"""Tests of the adapters for the other coding agents."""

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ADAPTERS = {
    "claude": "claude/CLAUDE.md",
    "gemini": "gemini/GEMINI.md",
    "junie": "junie/AGENTS.md",
    "goose": "goose/goosehints",
    "windsurf": "windsurf/global_rules.md",
    "cline": "cline/ai-agent-config.md",
}
POLICIES = (
    "AGENTS.md",
    "instructions/global-preferences.instructions.md",
    "memory/MEMORY.md",
    "SETUP.md",
    "REPORTING.md",
    "MAIL-ROUTING.md",
    "GIT-CONFIG-SAFETY.md",
    "other-agents/README.md",
)
WINDSURF_LIMIT = 6000
GNU_ONLY = (
    "readlink -f",
    "sed -i",
    "mapfile",
    "readarray",
    "declare -A",
    "local -n",
    "date -d",
    "stat -c",
    "grep -P",
    "realpath",
    ",,}",
    "^^}",
)


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


class OtherAgentsTest(unittest.TestCase):
    """Every adapter reads every policy, and setup links every adapter."""

    def test_every_policy_exists(self):
        """The files that the adapters name are in the repository."""
        for policy in POLICIES:
            with self.subTest(policy=policy):
                self.assertTrue((ROOT / policy).is_file())

    def test_every_adapter_reads_every_policy(self):
        """No adapter leaves out a shared policy."""
        for agent, path in ADAPTERS.items():
            text = read(path)
            for policy in POLICIES:
                with self.subTest(agent=agent, policy=policy):
                    self.assertIn(policy, text)

    def test_every_adapter_loads_its_private_overrides(self):
        """The loader beside the live file is named in the adapter."""
        for agent, path in ADAPTERS.items():
            with self.subTest(agent=agent):
                self.assertIn(Path(path).name + ".local-overrides.md", read(path))

    def test_windsurf_fits_its_limit(self):
        """Windsurf cuts global rules after 6000 characters."""
        self.assertLessEqual(len(read(ADAPTERS["windsurf"])), WINDSURF_LIMIT)

    def test_setup_scripts_link_every_adapter(self):
        """Goose has no Windows path, the others are in both scripts."""
        shell = read("setup.sh")
        powershell = read("setup.ps1")
        for agent, path in ADAPTERS.items():
            with self.subTest(agent=agent):
                self.assertIn(path, shell)
                if agent != "goose":
                    self.assertIn(path, powershell)

    def test_every_agent_is_documented(self):
        """The adapter page names each selector and the index links to it."""
        document = read("other-agents/README.md")
        for agent in ADAPTERS:
            with self.subTest(agent=agent):
                self.assertIn("`" + agent + "`", document)
        self.assertIn("other-agents/README.md", read("README.md"))

    def test_setup_sh_avoids_gnu_only_constructs(self):
        """The script has to run with bash 3.2 and BSD tools on macOS."""
        text = read("setup.sh")
        for construct in GNU_ONLY:
            with self.subTest(construct=construct):
                self.assertNotIn(construct, text)

    def test_setup_sh_skips_pip_without_requirements(self):
        """Homebrew Python refuses user installs, and nothing is required."""
        self.assertIn("grep -Eqv", read("setup.sh"))


if __name__ == "__main__":
    unittest.main()
