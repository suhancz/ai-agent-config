"""Tests that the setup status summary knows every selectable agent."""

import unittest

import setup_status

NEW_AGENTS = ("claude", "gemini", "junie", "goose", "windsurf", "cline")
OLD_AGENTS = ("codex", "copilot", "opencode", "qwen", "kilo", "rovo", "pplx", "vscode", "twg", "perplexity")


class SetupStatusAgentsTest(unittest.TestCase):
    """An agent that setup can select is also reported."""

    def test_every_agent_is_reported(self):
        """Old and new selectors are in the set that report() keeps."""
        reported = setup_status.CLIS | setup_status.SURFACES
        for agent in OLD_AGENTS + NEW_AGENTS:
            with self.subTest(agent=agent):
                self.assertIn(agent, reported)

    def test_new_agents_have_no_quota_adapter(self):
        """Only Codex and Copilot have quota scripts; the others say so."""
        for agent in NEW_AGENTS:
            with self.subTest(agent=agent):
                text = setup_status.quota(None, agent, False)
                self.assertIn("unavailable", text)

    def test_surfaces_have_no_registry(self):
        """Editors without a CLI report an unverified connection."""
        for agent in ("windsurf", "cline"):
            with self.subTest(agent=agent):
                self.assertIn("unverified", setup_status.registry(agent))


if __name__ == "__main__":
    unittest.main()
