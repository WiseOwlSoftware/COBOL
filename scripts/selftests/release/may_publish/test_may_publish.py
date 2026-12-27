#!/usr/bin/env python3
"""Cases of may_publish.py: every reason that keeps a release from being published, and the pages for the first one.
Run: PYTHONPATH=scripts python scripts/selftests/release/may_publish/test_may_publish.py"""
from __future__ import annotations

import dataclasses
import sys
import zipfile
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

mp = selftest_cases.subject(__file__)   # scripts/release/may_publish.py
import packages  # noqa: E402  (scripts/release/, which `subject` put on the path: the decided licenses)

PAGE = ("# Install\n\n<!-- before the first release -->\nNot released.\n<!-- end -->\n<!-- from the first release\nRun this.\n-->\n\n"
        "More.\n")
TAG, COMMIT, OTHER = "v2.0.0-preview.1", "a" * 40, "b" * 40
APPROVED = mp.GitHub(
    tag={"sha": COMMIT}, release={"immutable": False, "assets": []},
    environment={"name": "nuget", "protection_rules": [{"type": "branch_policy"}, {"type": "required_reviewers", "reviewers": [{"type": "User"}]}]},
    policies={"total_count": 1, "branch_policies": [{"id": 1, "name": "v*", "type": "tag"}]}, against_main={"status": "behind", "ahead_by": 0})
LICENSE = b"The approved text.\n"


def _tree(status: str = "landed", notes: str = "# Notes\n\n## 2.0.0-preview.1 (a date)\n", install: str = "# Install\n\nRun this.\n",
          readme: str = "# It\n", package: str = "# Package\n", license_: bytes = LICENSE) -> Path:
    root = scratch_dir("may-publish-")
    for name, text in {"kb/Work/PB3159.md": f"---\nid: PB3159\nstatus: {status}\n---\nstatus: landed\n",
                       "docs/manual/release-notes.md": notes, "docs/manual/guide/install.md": install, "README.md": readme,
                       "src/One/PACKAGE.md": package, "LICENSE": license_.decode(),
                       "Directory.Build.props": "<VersionPrefix>2.0.0</VersionPrefix><VersionSuffix>preview.1</VersionSuffix>\n"}.items():
        (root / name).parent.mkdir(parents=True, exist_ok=True)
        (root / name).write_text(text, encoding="utf-8", newline="\n")
    return root


def _nuspec(commit: str = COMMIT, license_: str = '<license type="file">LICENSE</license>') -> bytes:
    return (f'<?xml version="1.0"?><package xmlns="http://example.org/n.xsd"><metadata><id>x</id>{license_}'
            f'<repository type="git" commit="{commit}" /></metadata></package>').encode()


class _Decided:
    """The compiler's license decided to be `text` (None: not yet) while a case runs."""

    def __init__(self, text: bytes | None = LICENSE):
        self.license = packages.License(sha256=None if text is None else packages.text_digest(text))

    def __enter__(self):
        self.was = packages.COMPILER
        packages.COMPILER = self.license

    def __exit__(self, *_):
        packages.COMPILER = self.was


def _why(root: Path | None = None, tag: str = TAG, decided: bytes | None = LICENSE, nuget=lambda package, version: None,
         github_tag: dict | None = None, **github) -> list[str]:
    if github_tag is not None:
        github["tag"] = github_tag
    with _Decided(decided):
        return mp.refusals(root or _tree(), tag, COMMIT, dataclasses.replace(APPROVED, **github), nuget)


def case_01_a_release_that_is_ready(expect):
    expect.equal("no reason against it", _why(), [])


def case_02_the_license_note(expect):
    for status in ("owner", "open", "half", "retired"):
        why = _why(_tree(status))
        expect(f"PB3159 at `{status}` keeps it back, whatever its text says", len(why) == 1 and "license" in why[0] and status in why[0], str(why))


def case_03_the_environment(expect):
    for label, answer in (("no environment", {}), ("GitHub's own unprotected one", {"name": "nuget", "protection_rules": []}),
                          ("a wait but no reviewer", {"protection_rules": [{"type": "wait_timer"}]}),
                          ("a rule that names nobody", {"protection_rules": [{"type": "required_reviewers", "reviewers": []}]})):
        why = _why(environment=answer)
        expect(f"{label} is refused", len(why) == 1 and "approve" in why[0], str(why))
    for label, listed in (("any branch and tag", []), ("a branch", [{"name": "v*", "type": "branch"}]),
                          ("main beside the tags", [*APPROVED.policies["branch_policies"], {"name": "main", "type": "branch"}])):
        why = _why(policies={"branch_policies": listed})
        expect(f"an environment open to {label} is refused", len(why) == 1 and "v*" in why[0], str(why))


def case_04_the_pages(expect):
    for label, root, name in (("the manual", _tree(install=PAGE), "docs/manual/guide/install.md"), ("the README", _tree(readme=PAGE), "README.md"),
                              ("a package's README", _tree(package=PAGE), "src/One/PACKAGE.md")):
        why = _why(root)
        expect(f"{label} that says no release exists keeps it back", len(why) == 1 and why[0].startswith(name), str(why))
    for label, notes in (("no section", "# Notes\n"), ("another version's section", "## 2.0.0-preview.10\n"),
                         ("a section in a comment", "<!--\n## 2.0.0-preview.1\n-->\n")):
        why = _why(_tree(notes=notes))
        expect(f"release notes with {label} keep it back", len(why) == 1 and "2.0.0-preview.1" in why[0], str(why))


def case_05_the_pages_of_the_first_release(expect):
    root = _tree(install=PAGE, readme=PAGE, package=PAGE)
    changed = mp.write_first_release(root)
    expect.equal("only the pages with a block change", [p.name for p in changed], ["install.md", "README.md", "PACKAGE.md"])
    for page in changed:
        expect.equal(f"the text of {page.name} is the release's", page.read_text(encoding="utf-8"), "# Install\n\nRun this.\n\nMore.\n")
    expect.equal("and they no longer keep the release back", _why(root), [])


def case_06_the_tag(expect):
    for tag in ("2.0.0-preview.1", "v2.0.0", "v2.0.0-preview.10", "v2.0.0-preview.1 ", ""):
        why = _why(tag=tag)
        expect(f"the tag `{tag}` is not the version's", len(why) == 1 and "must be v2.0.0-preview.1" in why[0], str(why))
    for label, answer in (("a tag moved to another commit", {"sha": OTHER}), ("a tag GitHub does not know", {})):
        why = _why(github_tag=answer)
        expect(f"{label} is refused", len(why) == 1 and COMMIT in why[0], str(why))


def case_07_the_commit(expect):
    expect.equal("main itself is on main", _why(against_main={"status": "identical"}), [])
    for label, answer in (("a commit ahead of main", {"status": "ahead"}), ("a commit of a branch", {"status": "diverged"}), ("no answer", {})):
        why = _why(against_main=answer)
        expect(f"{label} is refused", len(why) == 1 and "not on main" in why[0], str(why))


def case_08_this_repository(expect):
    after = mp.released((mp.REPO / "docs/manual/install.md").read_text(encoding="utf-8"))
    expect("the install page's release text gives the install command and says nothing of a release to come",
           "dotnet tool install" in after and "not released yet" not in after)
    late = [p.relative_to(mp.REPO).as_posix() for p in mp.pages(mp.REPO) if "not on NuGet yet" in mp.released(p.read_text(encoding="utf-8"))]
    expect.equal("no page says after the first release that the packages are not on NuGet", late, [])
    halves = [p.name for p in mp.pages(mp.REPO) for ln in mp.released(p.read_text(encoding="utf-8")).splitlines()
              if ln.startswith("<!--") and ("the first release" in ln or ln == "<!-- end -->")]
    expect.equal("no half of a block is left on any page", halves, [])


def case_09_a_version_is_of_one_commit(expect):
    ids = [p.id for p in packages.PACKAGES]
    expect.equal("what an attempt of the same commit pushed is completed", _why(nuget=lambda p, v: _nuspec() if p == ids[0] else None), [])
    why = _why(nuget=lambda p, v: _nuspec(OTHER) if p == ids[-1] else None)
    expect("one package of another commit refuses the version", len(why) == 1 and OTHER in why[0] and ids[-1] in why[0], str(why))

    def silent(package: str, version: str) -> bytes | None:
        raise OSError("no route")
    expect("nuget.org not answering refuses it, for each package", len(_why(nuget=silent)) == len(ids))


def case_10_the_license_text(expect):
    why = _why(decided=None)
    expect("while no text is approved, no text will do", len(why) == 1 and "no license text is approved" in why[0], str(why))
    why = _why(_tree(license_=b"Another text.\n"))
    expect("a text that is not the approved one is refused", len(why) == 1 and "not the approved text" in why[0], str(why))
    expect("line ends do not matter", packages.text_digest(b"a\r\nb\r\n") == packages.text_digest(b"a\nb\n"))
    today = (mp.REPO / "LICENSE").read_bytes()
    if packages.text_digest(today) == packages.REPLACED:   # until the license is decided
        with _Decided(today):
            expect("the text the owner decided to replace is refused, even when it is entered as the approved one",
                   "decided to replace" in (packages.undecided(today) or ""))


def case_11_the_license_of_a_package(expect):
    root = scratch_dir("license-")
    compiler = packages.Package("Compiler", packages.License(sha256=packages.text_digest(LICENSE)))
    runtime = packages.Package("Runtime", packages.License(expression="Apache-2.0"))
    apache, file = '<license type="expression">Apache-2.0</license>', '<license type="file">LICENSE</license>'

    def wrong(package, license_: str, text: bytes | None) -> str | None:
        at = root / f"{package.id}.nupkg"
        with zipfile.ZipFile(at, "w") as z:
            z.writestr(f"{package.id}.nuspec", _nuspec(license_=license_))
            if text is not None:
                z.writestr("LICENSE", text)
        with _Decided():
            return packages.wrong_license(package, at)
    expect.equal("the compiler under the approved text", wrong(compiler, file, LICENSE), None)
    expect.equal("the runtime under Apache-2.0", wrong(runtime, apache, None), None)
    expect("the compiler under another text", "not the approved" in (wrong(compiler, file, b"x") or ""))
    expect("the compiler without its text", "not the file" in (wrong(compiler, file, None) or ""))
    expect("the compiler under Apache-2.0", "not the file" in (wrong(compiler, apache, LICENSE) or ""))
    expect("the runtime under the compiler's file", "not the expression" in (wrong(runtime, file, LICENSE) or ""))
    expect("the runtime under Apache-2.0 with the compiler's text beside it", "compiler's license" in (wrong(runtime, apache, LICENSE) or ""))
    expect.equal("a package that was not made", len(mp.wrong_packages(root / "none", "1.0.0")), len(packages.PACKAGES))


def case_12_an_immutable_release(expect):
    why = _why(release={"immutable": True, "assets": []})
    expect("without the docs bundle it is refused before anything is made", len(why) == 1 and "immutable" in why[0], str(why))
    expect.equal("with it, it may be published", _why(release={"immutable": True, "assets": [{"name": "docs-bundle-2.0.0-preview.1.zip"}]}), [])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
