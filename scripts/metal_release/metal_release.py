# SPDX-FileCopyrightText: 2026-Present METAL Men LLC
#
# SPDX-License-Identifier: AGPL-3.0-or-later

"""Helpers for the METAL upstream watch and Tag METAL release workflows.

  newest-stable <releases.json>   newest stable upstream tag (vX.Y.Z) from a GitHub releases API page
  next-tag <upstream> <tags.txt>  next v<upstream>-metal.<n> given existing tag names, one per line
  pr-body <tag>                   body for the upstream merge PR
  issue-title <tag>               title for the merge-conflict Issue
  issue-body <tag> <files.txt>    body for the merge-conflict Issue (conflicting files, one per line)

Stdlib only, so it runs unchanged on any runner and on a developer's machine.
"""
import json
import re
import sys

_UPSTREAM = re.compile(r"^v(\d+)\.(\d+)\.(\d+)$")


def parse_upstream(tag):
    match = _UPSTREAM.match(tag)
    return tuple(int(part) for part in match.groups()) if match else None


def newest_stable_release(releases):
    stable = [r["tag_name"] for r in releases
              if not r.get("draft") and not r.get("prerelease") and parse_upstream(r.get("tag_name", ""))]
    return max(stable, key=parse_upstream) if stable else None


def next_metal_tag(upstream, tags):
    pattern = re.compile(rf"^v{re.escape(upstream)}-metal\.(\d+)$")
    numbers = [int(m.group(1)) for m in (pattern.match(tag) for tag in tags) if m]
    return f"v{upstream}-metal.{max(numbers, default=0) + 1}"


def pr_body(tag):
    return f"""Merges upstream FluffyChat {tag} into `dev`. Opened by the METAL upstream watch.

METAL CI and integrate run on this PR. Review the changes and the checks before merging.

Merge with **Create a merge commit**, not squash or rebase: Tag METAL release needs {tag} in
`dev`'s history to number the next tag.

Known reds that are not new breakage: upstream code_tests' sweeper step (two unused l10n keys) and
the upstream ChatList golden tests are red on the fork by choice.

After merging, run **Tag METAL release** (Actions tab) to tag the new `dev`, then **Prepare
release** in the app repo. If this release moves to a new Flutter version (`.fvmrc`), the app needs
a toolchain PR first.
"""


def conflict_issue_title(tag):
    return f"Upstream {tag} has merge conflicts"


def conflict_issue_body(tag, files):
    listed = "\n".join(f"- {name}" for name in files) or "- (git reported no file names)"
    return f"""The METAL upstream watch could not merge FluffyChat {tag} into `dev` cleanly.

Conflicting files:
{listed}

A person does this merge: branch `upstream/{tag}` from `dev`, `git merge --no-ff {tag}` (fetch the
tag from https://github.com/krille-chan/fluffychat.git first), resolve, push and open a PR into
`dev`. Close this Issue once that PR is merged.
"""


def _read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def main(argv):
    if len(argv) < 2:
        print(__doc__, file=sys.stderr)
        return 2
    command, args = argv[0], argv[1:]
    if command == "newest-stable" and len(args) == 1:
        tag = newest_stable_release(json.loads(_read(args[0])))
        if tag is None:
            print("no stable upstream release found", file=sys.stderr)
            return 1
        print(tag)
    elif command == "next-tag" and len(args) == 2:
        print(next_metal_tag(args[0], _read(args[1]).split()))
    elif command == "pr-body" and len(args) == 1:
        print(pr_body(args[0]))
    elif command == "issue-title" and len(args) == 1:
        print(conflict_issue_title(args[0]))
    elif command == "issue-body" and len(args) == 2:
        print(conflict_issue_body(args[0], _read(args[1]).split()))
    else:
        print(__doc__, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
