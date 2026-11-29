#!/usr/bin/env python3
import os
import tempfile
import unittest

import check_links

ROOT = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))


def write(root, name, text):
    path = os.path.join(root, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as stream:
        stream.write(text)


class CheckLinksTest(unittest.TestCase):
    def test_valid_links_pass(self):
        with tempfile.TemporaryDirectory() as root:
            write(root, "a.md", "[b](sub/b.md#some-heading) [s](#top)\n# Top\n")
            write(root, "sub/b.md", "# Some `Heading`\n[a](../a.md#top)\n")
            self.assertEqual(check_links.check(root), [])

    def test_missing_file_and_anchor_fail(self):
        with tempfile.TemporaryDirectory() as root:
            write(root, "a.md", "[x](gone.md) [y](b.md#nope)\n")
            write(root, "b.md", "# Real\n")
            self.assertEqual(len(check_links.check(root)), 2)

    def test_code_and_urls_are_ignored(self):
        with tempfile.TemporaryDirectory() as root:
            lines = ["`[x](gone.md)`", "```", "[y](gone.md)", "```"]
            lines.append("[z](https://example.com/q)")
            write(root, "a.md", "\n".join(lines) + "\n")
            self.assertEqual(check_links.check(root), [])

    def test_symlink_resolves_from_real_directory(self):
        with tempfile.TemporaryDirectory() as root:
            write(root, "src/a.md", "[b](b.md)\n")
            write(root, "src/b.md", "# B\n")
            live = os.path.join(root, "live")
            os.makedirs(live)
            os.symlink(os.path.join(root, "src", "a.md"), os.path.join(live, "a.md"))
            self.assertEqual(check_links.check(root), [])

    def test_repository_links_resolve(self):
        self.assertEqual(check_links.check(ROOT), [])


if __name__ == "__main__":
    unittest.main()
