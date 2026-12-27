#!/usr/bin/env python3
"""may_publish.py — whether a release may be published, and the pages of the manual for the first one
(DESIGN-USER-DOCUMENTATION.md section 6).

    gh api repos/<owner>/<repository>/environments/release | python scripts/release/may_publish.py --environment -
    python scripts/release/may_publish.py --write-first-release

The release workflow asks it before the job that publishes (.github/workflows/release.yml). It refuses

  * while the license is not decided: kb/Work/PB3159.md, the owner's decision, is not closed;
  * while the manual says that no release exists: a page holds a `before the first release` block;
  * while docs/manual/release-notes.md has no section of the version;
  * unless GitHub's environment `release` asks a person to approve each run. GitHub makes an environment that a workflow names and
    that does not exist, without any protection, so its absence is refused here.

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
import re
import sys
from pathlib import Path
from typing import Any

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from release_files import REPO, product_version  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

LICENSE_NOTE = "kb/Work/PB3159.md"
MANUAL, NOTES = "docs/manual", "docs/manual/release-notes.md"
_STATUS = re.compile(r"\A---\n.*?^status: (?P<status>\S+)$.*?^---$", re.S | re.M)
_BEFORE = re.compile(r"<!-- before the first release -->\n.*?<!-- end -->\n", re.S)
_FROM = re.compile(r"<!-- from the first release\n(?P<text>.*?)-->\n", re.S)


def released(text: str) -> str:
    """A page of the manual as it is from the first release on."""
    return _FROM.sub(lambda m: m["text"], _BEFORE.sub("", text))


def refusals(repo: Path, environment: dict[str, Any]) -> list[str]:
    """Why the release of `repo`'s version may not be published, `environment` being GitHub's answer about the environment."""
    why = []
    status = _STATUS.search((repo / LICENSE_NOTE).read_text(encoding="utf-8"))
    if status is None or status["status"] != "landed":
        why.append(f"the license is not decided: {LICENSE_NOTE} is {status['status'] if status else 'without a status'}, not landed")
    for page in sorted((repo / MANUAL).rglob("*.md")):
        text = page.read_text(encoding="utf-8")
        if released(text) != text:
            why.append(f"{page.relative_to(repo).as_posix()} says that no release exists (may_publish.py --write-first-release)")
    version = product_version(repo)
    if not re.search(rf"^## {re.escape(version)}(?: |$)", re.sub(r"<!--.*?-->", "", (repo / NOTES).read_text(encoding="utf-8"), flags=re.S), re.M):
        why.append(f"{NOTES} has no section `## {version}`")
    rules = environment.get("protection_rules")
    if not any(r.get("type") == "required_reviewers" and r.get("reviewers") for r in rules if isinstance(r, dict)) if isinstance(rules, list) else True:
        why.append("the environment `release` does not exist, or asks nobody to approve a run (repository settings, Environments, Required reviewers)")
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
    what.add_argument("--environment", metavar="FILE", help="GitHub's answer about the environment `release`, as JSON (- is standard input)")
    what.add_argument("--write-first-release", action="store_true", help="switch the manual's pages to their text for the first release")
    a = ap.parse_args()
    if a.write_first_release:
        for page in write_first_release(REPO):
            print(f"  written: {page.relative_to(REPO).as_posix()}")
        return 0
    text = sys.stdin.read() if a.environment == "-" else Path(a.environment).read_text(encoding="utf-8")
    try:
        answer = json.loads(text)
    except ValueError:
        answer = {}   # no answer is no protection
    why = refusals(REPO, answer if isinstance(answer, dict) else {})
    for reason in why:
        print(f"  {reason}")
    print(f"=== PUBLISH {product_version()}: {'REFUSED' if why else 'MAY BE PUBLISHED'} ===")
    return 1 if why else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
