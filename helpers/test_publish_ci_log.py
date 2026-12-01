#!/usr/bin/env python3
import os
import subprocess
import tempfile
import unittest

HERE = os.path.dirname(os.path.realpath(__file__))
SCRIPT = os.path.join(HERE, "publish-ci-log.sh")


def git(*args, cwd):
    result = subprocess.run(
        ["git", *args], cwd=cwd, capture_output=True, text=True, check=True
    )
    return result.stdout.strip()


class PublishCiLogTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = tmp.name
        self.remote = os.path.join(self.root, "remote.git")
        git("init", "-q", "--bare", self.remote, cwd=self.root)

    def publish(self, files, message, clean=None):
        source = tempfile.mkdtemp(dir=self.root)
        for name, text in files.items():
            path = os.path.join(source, name)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as stream:
                stream.write(text)
        env = dict(os.environ, CI_LOG_REMOTE=self.remote)
        if clean:
            env["CI_LOG_CLEAN"] = clean
        return subprocess.run(
            ["bash", SCRIPT, source, message], env=env, capture_output=True, text=True
        )

    def messages(self):
        out = git("log", "--format=%s", "ci-results", cwd=self.remote)
        return out.splitlines()

    def show(self, spec):
        return git("show", spec, cwd=self.remote)

    def test_first_run_creates_the_branch(self):
        result = self.publish({"lint.log": "a\n"}, "first")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.messages(), ["first"])
        self.assertEqual(self.show("ci-results:lint.log"), "a")

    def test_history_is_kept_and_nothing_is_forced(self):
        self.publish({"lint.log": "a\n"}, "first")
        before = git("rev-parse", "ci-results", cwd=self.remote)
        result = self.publish(
            {"lint.log": "b\n", "releases/2026.11.29.2.log": "r\n"}, "second"
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.messages(), ["second", "first"])
        self.assertEqual(self.show("ci-results:lint.log"), "b")
        self.assertEqual(self.show("ci-results~1:lint.log"), "a")
        self.assertEqual(self.show("ci-results:releases/2026.11.29.2.log"), "r")
        git("merge-base", "--is-ancestor", before, "ci-results", cwd=self.remote)

    def test_files_of_other_runs_survive(self):
        self.publish({"lint.log": "a\n"}, "lint")
        self.publish({"test.log": "t\n"}, "tests")
        self.assertEqual(self.show("ci-results:lint.log"), "a")
        self.assertEqual(self.show("ci-results:test.log"), "t")

    def test_unchanged_files_make_no_commit(self):
        self.publish({"lint.log": "a\n"}, "first")
        result = self.publish({"lint.log": "a\n"}, "again")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.messages(), ["first"])

    def test_clean_removes_files_of_earlier_runs(self):
        self.publish({"lint/old.log": "o\n", "test.log": "t\n"}, "first")
        result = self.publish({"lint/new.log": "n\n"}, "second", clean="lint")
        self.assertEqual(result.returncode, 0, result.stderr)
        names = git("ls-tree", "-r", "--name-only", "ci-results", cwd=self.remote)
        self.assertIn("lint/new.log", names.splitlines())
        self.assertNotIn("lint/old.log", names.splitlines())
        self.assertIn("test.log", names.splitlines())

    def test_missing_arguments_fail(self):
        result = subprocess.run(["bash", SCRIPT], capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)


if __name__ == "__main__":
    unittest.main()
