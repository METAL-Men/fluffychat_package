# SPDX-FileCopyrightText: 2026-Present METAL Men LLC
#
# SPDX-License-Identifier: AGPL-3.0-or-later

import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import metal_release as mr  # noqa: E402


def release(tag, prerelease=False, draft=False):
    return {"tag_name": tag, "prerelease": prerelease, "draft": draft}


class MetalReleaseTest(unittest.TestCase):
    def test_parse_upstream(self):
        self.assertEqual(mr.parse_upstream("v2.11.6"), (2, 11, 6))
        for bad in ("rc2.12.0-8", "v2.11.6-metal.6", "2.11.6", "v2.11"):
            self.assertIsNone(mr.parse_upstream(bad))

    def test_newest_stable_release_sorts_semver_and_skips_rc(self):
        releases = [
            release("v2.9.5"),
            release("rc2.12.0-8", prerelease=True),
            release("v2.11.0"),
            release("v2.13.0", draft=True),
            release("v2.12.0"),
        ]
        self.assertEqual(mr.newest_stable_release(releases), "v2.12.0")
        self.assertIsNone(mr.newest_stable_release([]))

    def test_next_metal_tag(self):
        tags = ["v2.11.6-metal.5", "v2.11.6-metal.6", "v2.11.5-metal.9", "v2.11.6"]
        self.assertEqual(mr.next_metal_tag("2.11.6", tags), "v2.11.6-metal.7")
        self.assertEqual(mr.next_metal_tag("2.12.0", tags), "v2.12.0-metal.1")
        self.assertEqual(mr.next_metal_tag("2.11.6", ["v2.11.6-metal.10", "v2.11.6-metal.9"]),
                         "v2.11.6-metal.11")

    def test_pr_body_mentions_known_reds(self):
        body = mr.pr_body("v2.12.0")
        self.assertIn("v2.12.0", body)
        self.assertIn("sweeper", body)
        self.assertIn("ChatList golden", body)
        self.assertIn("Tag METAL release", body)
        self.assertIn("Create a merge commit", body)

    def test_conflict_issue(self):
        self.assertEqual(mr.conflict_issue_title("v2.12.0"), "Upstream v2.12.0 has merge conflicts")
        body = mr.conflict_issue_body("v2.12.0", ["lib/a.dart", "pubspec.yaml"])
        self.assertIn("v2.12.0", body)
        lines = body.splitlines()
        self.assertTrue(any(line.endswith("lib/a.dart") for line in lines))
        self.assertTrue(any(line.endswith("pubspec.yaml") for line in lines))
        self.assertFalse(any("lib/a.dart" in line and "pubspec.yaml" in line for line in lines))

    def test_cli(self):
        with tempfile.TemporaryDirectory() as tmp:
            releases = os.path.join(tmp, "releases.json")
            with open(releases, "w", encoding="utf-8") as f:
                f.write('[{"tag_name": "v2.11.6", "prerelease": false, "draft": false},'
                        ' {"tag_name": "rc2.12.0-8", "prerelease": true, "draft": false}]')
            tags = os.path.join(tmp, "tags.txt")
            with open(tags, "w", encoding="utf-8") as f:
                f.write("v2.11.6-metal.6\nv2.11.6\n")

            def cli(*args):
                result = subprocess.run([sys.executable, os.path.join(HERE, "metal_release.py"), *args],
                                        capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout.strip()

            self.assertEqual(cli("newest-stable", releases), "v2.11.6")
            self.assertEqual(cli("next-tag", "2.11.6", tags), "v2.11.6-metal.7")
            self.assertEqual(cli("issue-title", "v2.12.0"), "Upstream v2.12.0 has merge conflicts")
            self.assertIn("sweeper", cli("pr-body", "v2.12.0"))


if __name__ == "__main__":
    unittest.main()
