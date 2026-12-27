#!/usr/bin/env python3
"""Cases of may_publish.py: every reason that keeps a release from being published, and the manual's pages for the first one.
Run: PYTHONPATH=scripts python scripts/selftests/release/may_publish/test_may_publish.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

mp = selftest_cases.subject(__file__)   # scripts/release/may_publish.py

PAGE = ("# Install\n\n<!-- before the first release -->\nNot released.\n<!-- end -->\n<!-- from the first release\nRun this.\n-->\n\n"
        "More.\n")
TAG = "v2.0.0-preview.1"
ENVIRONMENT = {"name": "nuget", "protection_rules": [{"type": "branch_policy"}, {"type": "required_reviewers", "reviewers": [{"type": "User"}]}]}
POLICIES = {"total_count": 1, "branch_policies": [{"id": 1, "name": "v*", "type": "tag"}]}
ON_MAIN = {"status": "behind", "ahead_by": 0}


def _github(environment=ENVIRONMENT, policies=POLICIES, against_main=ON_MAIN):
    return mp.GitHub(environment, policies, against_main)


APPROVED = _github()


def _tree(status: str = "landed", notes: str = "# Notes\n\n## 2.0.0-preview.1 (a date)\n", install: str = "# Install\n\nRun this.\n") -> Path:
    root = scratch_dir("may-publish-")
    for name, text in {"kb/Work/PB3159.md": f"---\nid: PB3159\nstatus: {status}\n---\nstatus: landed\n",
                       "docs/manual/release-notes.md": notes, "docs/manual/guide/install.md": install,
                       "Directory.Build.props": "<VersionPrefix>2.0.0</VersionPrefix><VersionSuffix>preview.1</VersionSuffix>\n"}.items():
        (root / name).parent.mkdir(parents=True, exist_ok=True)
        (root / name).write_text(text, encoding="utf-8", newline="\n")
    return root


def case_01_a_release_that_is_ready(expect):
    expect.equal("no reason against it", mp.refusals(_tree(), TAG, APPROVED), [])


def case_02_the_license_note(expect):
    for status in ("owner", "open", "half", "retired"):
        why = mp.refusals(_tree(status), TAG, APPROVED)
        expect(f"PB3159 at `{status}` keeps it back, whatever its text says", len(why) == 1 and "license" in why[0] and status in why[0], str(why))


def case_03_the_environment(expect):
    for label, answer in (("no environment", {}), ("GitHub's own unprotected one", {"name": "nuget", "protection_rules": []}),
                          ("a wait but no reviewer", {"protection_rules": [{"type": "wait_timer"}]}),
                          ("a rule that names nobody", {"protection_rules": [{"type": "required_reviewers", "reviewers": []}]})):
        why = mp.refusals(_tree(), TAG, _github(environment=answer))
        expect(f"{label} is refused", len(why) == 1 and "approve" in why[0], str(why))
    for label, listed in (("any branch and tag", []), ("a branch", [{"name": "v*", "type": "branch"}]),
                          ("main beside the tags", [*POLICIES["branch_policies"], {"name": "main", "type": "branch"}])):
        why = mp.refusals(_tree(), TAG, _github(policies={"branch_policies": listed}))
        expect(f"an environment open to {label} is refused", len(why) == 1 and "v*" in why[0], str(why))


def case_04_the_manual(expect):
    why = mp.refusals(_tree(install=PAGE), TAG, APPROVED)
    expect("a page that says no release exists keeps it back", len(why) == 1 and "guide/install.md" in why[0], str(why))
    for label, notes in (("no section", "# Notes\n"), ("another version's section", "## 2.0.0-preview.10\n"),
                         ("a section in a comment", "<!--\n## 2.0.0-preview.1\n-->\n")):
        why = mp.refusals(_tree(notes=notes), TAG, APPROVED)
        expect(f"release notes with {label} keep it back", len(why) == 1 and "2.0.0-preview.1" in why[0], str(why))


def case_05_the_pages_of_the_first_release(expect):
    root = _tree(install=PAGE)
    changed = mp.write_first_release(root)
    expect.equal("only the page with a block changes", [p.name for p in changed], ["install.md"])
    expect.equal("its text is the release's", (root / "docs/manual/guide/install.md").read_text(encoding="utf-8"),
                 "# Install\n\nRun this.\n\nMore.\n")
    expect.equal("and it no longer keeps the release back", mp.refusals(root, TAG, APPROVED), [])


def case_06_the_tag(expect):
    for tag in ("2.0.0-preview.1", "v2.0.0", "v2.0.0-preview.10", "v2.0.0-preview.1 ", ""):
        why = mp.refusals(_tree(), tag, APPROVED)
        expect(f"the tag `{tag}` is not the version's", len(why) == 1 and "must be v2.0.0-preview.1" in why[0], str(why))


def case_07_the_commit(expect):
    expect.equal("main itself is on main", mp.refusals(_tree(), TAG, _github(against_main={"status": "identical"})), [])
    for label, answer in (("a commit ahead of main", {"status": "ahead"}), ("a commit of a branch", {"status": "diverged"}), ("no answer", {})):
        why = mp.refusals(_tree(), TAG, _github(against_main=answer))
        expect(f"{label} is refused", len(why) == 1 and "not on main" in why[0], str(why))


def case_08_this_repository(expect):
    after = mp.released((mp.REPO / "docs/manual/install.md").read_text(encoding="utf-8"))
    expect("the install page's release text gives the install command and says nothing of a release to come",
           "dotnet tool install" in after and "not released yet" not in after)
    halves = [p.name for p in (mp.REPO / mp.MANUAL).rglob("*.md") for ln in mp.released(p.read_text(encoding="utf-8")).splitlines()
              if ln.startswith("<!--") and ("the first release" in ln or ln == "<!-- end -->")]
    expect.equal("no half of a block is left on any page", halves, [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
