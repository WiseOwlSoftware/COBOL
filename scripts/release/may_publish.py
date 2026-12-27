#!/usr/bin/env python3
"""may_publish.py — whether a release may be published, and the pages for the first one
(DESIGN-USER-DOCUMENTATION.md section 6).

    python scripts/release/may_publish.py --tag v1.2.3 --commit SHA            before anything is made
    python scripts/release/may_publish.py --packages DIR                       when the packages are made
    python scripts/release/may_publish.py --tag v1.2.3 --commit SHA --still    just before the push
    python scripts/release/may_publish.py --write-first-release

.github/workflows/publish.yml asks it for the tag of the GitHub release that was published. It reads GitHub through `gh api`, and
nuget.org, and changes nothing there. It refuses

  * a tag that is not `v` and the version in Directory.Build.props, or that names another commit than the one the run is of;
  * a commit that is not on main;
  * a version that nuget.org holds a package of from another commit: a version is made of one commit, and a second attempt only
    completes what the first one of the same commit began;
  * while the license is not decided: kb/Work/PB3159.md, the owner's decision, is not closed, or the file LICENSE is not the
    approved text (packages.py holds the decision); and, with --packages, a package that does not carry the license decided for it;
  * while a page says that no release exists: it holds a `before the first release` block;
  * while docs/manual/release-notes.md has no section of the version;
  * unless GitHub's environment `nuget` asks a person to approve each run and lets only the tags `v*` in. GitHub makes an
    environment that a workflow names and that does not exist, without any protection, so its absence is refused here;
  * a release that GitHub made immutable without the docs bundle: nothing can be attached to it any more (attach.py).

A question GitHub or nuget.org does not answer is refused. --still asks again what can change while the run waits: the tag and
nuget.org.

THE PAGES FOR THE FIRST RELEASE (the manual, README.md and each package's PACKAGE.md) hold the text for that day beside the text
that is true today. A block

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
import urllib.error
import urllib.request
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Callable

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE)]
from packages import LICENSE_FILE, PACKAGES, nuspec, undecided, wrong_license  # noqa: E402
from release_files import REPO, product_version  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

ENVIRONMENT, TAGS = "nuget", "v*"
LICENSE_NOTE = "kb/Work/PB3159.md"
MANUAL, NOTES = "docs/manual", "docs/manual/release-notes.md"
_STATUS = re.compile(r"\A---\n.*?^status: (?P<status>\S+)$.*?^---$", re.S | re.M)
_BEFORE = re.compile(r"<!-- before the first release -->\n.*?<!-- end -->\n", re.S)
_FROM = re.compile(r"<!-- from the first release\n(?P<text>.*?)-->\n", re.S)


def pages(repo: Path) -> list[Path]:
    """The pages a user reads: the manual, the repository's README and the README of each package."""
    return [*sorted((repo / MANUAL).rglob("*.md")), repo / "README.md", *sorted((repo / "src").glob("*/PACKAGE.md"))]


def released(text: str) -> str:
    """A page as it is from the first release on."""
    return _FROM.sub(lambda m: m["text"], _BEFORE.sub("", text))


def gh(repository: str, path: str) -> dict[str, Any]:
    """GitHub's answer about the repository; a question it did not answer is an empty answer."""
    done = subprocess.run(["gh", "api", f"repos/{repository}/{path}"], capture_output=True, text=True, encoding="utf-8")
    if done.returncode != 0:
        print(f"  GitHub did not answer {path}: {done.stderr.strip()}")
        return {}
    return json.loads(done.stdout)


def on_nuget(package: str, version: str) -> bytes | None:
    """The nuspec of the package's version on nuget.org, or None when it holds none. Any other answer is an error."""
    name = package.lower()
    try:
        with urllib.request.urlopen(f"https://api.nuget.org/v3-flatcontainer/{name}/{version.lower()}/{name}.nuspec", timeout=60) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise


@dataclass(frozen=True)
class GitHub:
    """What GitHub answers about a release, its commit and the environment."""
    tag: dict[str, Any]                                        # the commit the tag names
    release: dict[str, Any] = field(default_factory=dict)
    environment: dict[str, Any] = field(default_factory=dict)
    policies: dict[str, Any] = field(default_factory=dict)       # which branches and tags may use the environment
    against_main: dict[str, Any] = field(default_factory=dict)   # the comparison of the commit with main


def moved(repo: Path, tag: str, commit: str, github: GitHub, nuget: Callable[[str, str], bytes | None]) -> list[str]:
    """Why the run of `commit` may not publish `tag`, of what can change while the run waits."""
    why = []
    if github.tag.get("sha") != commit:
        why.append(f"the tag {tag} names the commit {github.tag.get('sha')}, and this run is of {commit}")
    version = product_version(repo)
    for package in PACKAGES:
        try:
            held = nuget(package.id, version)
        except OSError as e:
            why.append(f"nuget.org did not say whether it holds {package.id} {version} ({e})")
            continue
        if held is not None and (of := nuspec(held)["commit"]) != commit:
            why.append(f"nuget.org holds {package.id} {version} of the commit {of}, and this run is of {commit}: raise the version")
    return why


def refusals(repo: Path, tag: str, commit: str, github: GitHub, nuget: Callable[[str, str], bytes | None]) -> list[str]:
    """Why the release `tag` of `repo` may not be published."""
    why = []
    version = product_version(repo)
    if tag != f"v{version}":
        why.append(f"the release's tag is {tag}, and the version in Directory.Build.props is {version}: the tag must be v{version}")
    if github.against_main.get("status") not in ("behind", "identical"):
        why.append("the release's commit is not on main")
    why += moved(repo, tag, commit, github, nuget)
    status = _STATUS.search((repo / LICENSE_NOTE).read_text(encoding="utf-8"))
    if status is None or status["status"] != "landed":
        why.append(f"the license is not decided: {LICENSE_NOTE} is {status['status'] if status else 'without a status'}, not landed")
    if reason := undecided((repo / LICENSE_FILE).read_bytes()):
        why.append(f"the file {LICENSE_FILE} is not the license to publish under: {reason}")
    for page in pages(repo):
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
    if github.release.get("immutable") and not any(a["name"].startswith("docs-bundle-") for a in github.release["assets"]):
        why.append("the release is immutable and has no docs bundle: attach the files of a rehearsal to the draft before it is published")
    return why


def wrong_packages(folder: Path, version: str) -> list[str]:
    """Why the packages in `folder` may not be published under the licenses the owner decided."""
    why = []
    for package in PACKAGES:
        file = folder / f"{package.id}.{version}.nupkg"
        if reason := wrong_license(package, file) if file.is_file() else "it was not made":
            why.append(f"{file.name}: {reason}")
    return why


def write_first_release(repo: Path) -> list[Path]:
    """Switches every page to its text from the first release on; the pages changed."""
    changed = []
    for page in pages(repo):
        text = page.read_text(encoding="utf-8")
        if (new := released(text)) != text:
            page.write_bytes(new.encode("utf-8"))
            changed.append(page)
    return changed


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    what = ap.add_mutually_exclusive_group(required=True)
    what.add_argument("--tag", help="the tag of the GitHub release to publish")
    what.add_argument("--packages", type=Path, metavar="DIR", help="the packages that were made")
    what.add_argument("--write-first-release", action="store_true", help="switch the pages to their text for the first release")
    ap.add_argument("--commit", metavar="SHA", help="the commit the run is of")
    ap.add_argument("--still", action="store_true", help="ask only what can change while the run waits")
    ap.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY", "WiseOwlSoftware/COBOL"), metavar="OWNER/NAME")
    a = ap.parse_args()
    if a.write_first_release:
        for page in write_first_release(REPO):
            print(f"  written: {page.relative_to(REPO).as_posix()}")
        return 0
    if a.packages:
        why = wrong_packages(a.packages, product_version())
    elif not a.commit:
        ap.error("--tag needs --commit")
    else:
        tag = gh(a.repository, f"commits/tags/{a.tag}")
        if a.still:
            why = moved(REPO, a.tag, a.commit, GitHub(tag), on_nuget)
        else:
            at = f"environments/{ENVIRONMENT}"
            why = refusals(REPO, a.tag, a.commit, GitHub(
                tag, gh(a.repository, f"releases/tags/{a.tag}"), gh(a.repository, at), gh(a.repository, f"{at}/deployment-branch-policies"),
                gh(a.repository, f"compare/main...{a.commit}?per_page=1")), on_nuget)
    for reason in why:
        print(f"  {reason}")
    print(f"=== PUBLISH {a.tag or a.packages}: {'REFUSED' if why else 'MAY BE PUBLISHED'} ===")
    return 1 if why else 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
