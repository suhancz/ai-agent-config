#!/usr/bin/env python3
import os
import subprocess
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.realpath(__file__)), "mask-log.sh")


def mask(text):
    result = subprocess.run(
        ["bash", SCRIPT], input=text, capture_output=True, text=True, check=True
    )
    return result.stdout


class MaskLogTest(unittest.TestCase):
    def test_secrets_are_masked(self):
        token = "gh" + "p_" + "A1b2C3d4E5"
        samples = [
            "password: hunter2",
            "api_key=abc123",
            "Authorization: Bearer abc.def",
            "https://user:pw@example.org/path",
            "token " + token,
            "mail someone@example.org now",
        ]
        for sample in samples:
            masked = mask(sample + "\n")
            for secret in ("hunter2", "abc123", "abc.def", "pw@", token, "someone"):
                self.assertNotIn(secret, masked, sample)

    def test_plain_text_is_kept(self):
        self.assertEqual(mask("Ran 5 tests\nOK\n"), "Ran 5 tests\nOK\n")


if __name__ == "__main__":
    unittest.main()
