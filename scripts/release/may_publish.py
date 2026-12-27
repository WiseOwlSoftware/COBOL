#!/usr/bin/env python3
"""may_publish.py — whether a release may be published, and the pages of the manual for the first one
(DESIGN-USER-DOCUMENTATION.md section 6).

    python scripts/release/may_publish.py --tag v1.2.3 --commit SHA [--repository OWNER/NAME]
    python scripts/release/may_publish.py --write-first-release

The first job of .github/workflows/publish.yml asks it, before anything is packed, for the tag of the GitHub release that was
published. It reads GitHub through `gh api` and changes nothing there. It refuses

  * a tag that is not `v` and the version in Directory.Build.props;
  * a commit that is not on main;
  * while the license is not decided: kb/Work/PB3159.md, the owner's decision, is not closed;
  * while the manual says that no release exists: a page holds a `before the first release` block;
  * while docs/manual/release-notes.md has no section of the version;
  * unless GitHub's environment `nuget` asks a person to approve each run and lets only the tags `v*` in. GitHub makes an
    environment that a workflow names and that does not exist, without any protection, so its absence is refused here.

THE PAGES FOR THE FIRST RELEASE stand in the manual beside the text that is true today. A block

    <!-- before the first release -->
    text a reader sees today
    <!-- end -->
    <!-- from the first release
    text for the day the packages are on nuget.org
    -->

is switched by --write-first-release, in the change that closes PB3159: it deletes the first text and shows the second.

Exit status: 0 it may be published (or the pages are written), 1 it may not (each reason on a line), 2 a usage error.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from release_files import REPO, product_version  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

ENVIRONMENT, TAGS = "nuget", "v*"
LICENSE_NOTE = "kb/Work/PB3159.md"
MANUAL, NOTES = "docs/manual", "docs/manual/release-notes.md"
_STATUS = re.compile(r"\A---\n.*?^status: (?P<status>\S+)$.*?^---$", re.S | re.M)
_BEFORE = re.compile(r"<!-- before the first release -->\n.*?<!-- end -->\n", re.S)
_FROM = re.compile(r"<!-- from the first release\n(?P<text>.*?)-->\n", re.S)


def released(text: str) -> str:
    """A page of the manual as it is from the first release on."""
    return _FROM.sub(lambda m: m["text"], _BEFORE.sub("", text))


@dataclass(frozen=True)
class GitHub:
    """What GitHub answers about the repository; a question it did not answer is an empty answer, and is refused."""
    environment: dict[str, Any]
    policies: dict[str, Any]     # which branches and tags may use the environment
    against_main: dict[str, Any]   # the comparison of the commit with main

    @staticmethod
    def ask(repository: str, commit: str) -> GitHub:
        def answer(path: str) -> dict[str, Any]:
            done = subprocess.run(["gh", "api", f"repos/{repository}/{path}"], capture_output=True, text=True, encoding="utf-8")
            if done.returncode != 0:
                print(f"  GitHub did not answer {path}: {done.stderr.strip()}")
                return {}
            return json.loads(done.stdout)
        at = f"environments/{ENVIRONMENT}"
        return GitHub(answer(at), answer(f"{at}/deployment-branch-policies"), answer(f"compare/main...{commit}?per_page=1"))


def refusals(repo: Path, tag: str, github: GitHub) -> list[str]:
    """Why the release `tag` of `repo` may not be published."""
    why = []
    version = product_version(repo)
    if tag != f"v{version}":
        why.append(f"the release's tag is {tag}, and the version in Directory.Build.props is {version}: the tag must be v{version}")
    if github.against_main.get("status") not in ("behind", "identical"):
        why.append("the release's commit is not on main")
    status = _STATUS.search((repo / LICENSE_NOTE).read_text(encoding="utf-8"))
    if status is None or status["status"] != "landed":
        why.append(f"the license is not decided: {LICENSE_NOTE} is {status['status'] if status else 'without a status'}, not landed")
    for page in sorted((repo / MANUAL).rglob("*.md")):
        text = page.read_text(encoding="utf-8")
        if released(text) != text:
            why.append(f"{page.relative_to(repo).as_posix()} says that no release exists (may_publish.py --write-first-release)")
    if not re.search(rf"^## {re.escape(version)}(?: |$)", re.sub(r"<!--.*?-->", "", (repo / NOTES).read_text(encoding="utf-8"), flags=re.S), re.M):
        why.append(f"{NOTES} has no section `## {version}`")
    if not any(r["type"] == "required_reviewers" and r["reviewers"] for r in github.environment.get("protection_rules", [])):
        why.append(f"the environment `{ENVIRONMENT}` does not exist, or asks nobody to approve a run (repository settings, Environments, "
                   "Required reviewers)")
    if [(p["type"], p["name"]) for p in github.policies.get("branch_policies", [])] != [("tag", TAGS)]:
        why.append(f"the environment `{ENVIRONMENT}` is not open to the tags `{TAGS}` alone (repository settings, Environments, "
                   "Deployment branches and tags)")
    return why


def write_first_release(repo: Path) -> list[Path]:
    """Switches every page of the manual to its text from the first release on; the pages changed."""
    changed = []
    for page in sorted((repo / MANUAL).rglob("*.md")):
        text = page.read_text(encoding="utf-8")
        if (new := released(text)) != text:
            page.write_bytes(new.encode("utf-8"))
            changed.append(page)
    return changed


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    what = ap.add_mutually_exclusive_group(required=True)
    what.add_argument("--tag", help="the tag of the GitHub release to publish")
    what.add_argument("--write-first-release", action="store_true", help="switch the manual's pages to their text for the first release")
    ap.add_argument("--commit", metavar="SHA", help="the commit the tag names")
    ap.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY", "WiseOwlSoftware/COBOL"), metavar="OWNER/NAME")
    a = ap.parse_args()
    if a.write_first_release:
        for page in write_first_release(REPO):
            print(f"  written: {page.relative_to(REPO).as_posix()}")
        return 0
    if not a.commit:
        ap.error("--tag needs --commit")
    why = refusals(REPO, a.tag, GitHub.ask(a.repository, a.commit))
    for reason in why:
        print(f"  {reason}")
    print(f"=== PUBLISH {a.tag}: {'REFUSED' if why else 'MAY BE PUBLISHED'} ===")
    return 1 if why else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
