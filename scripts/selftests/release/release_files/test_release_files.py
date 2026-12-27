#!/usr/bin/env python3
"""Cases of release_files.py: the version and commit a release's files state, the texts they must not hold, and the zip bytes.
Run: PYTHONPATH=scripts python scripts/selftests/release/release_files/test_release_files.py"""
from __future__ import annotations

import sys
import zipfile
from datetime import datetime, timezone

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

rf = selftest_cases.subject(__file__)   # scripts/release/release_files.py


def _refusal(action) -> str:
    try:
        action()
    except rf.ReleaseError as e:
        return str(e)
    return ""


def case_01_the_version_is_the_props_files(expect):
    root = scratch_dir("release-version-")
    props = root / "Directory.Build.props"
    for suffix, want in (("<VersionSuffix>preview.2</VersionSuffix>", "3.4.5-preview.2"), ("<VersionSuffix></VersionSuffix>", "3.4.5"),
                         ("", "3.4.5")):
        props.write_text(f"<Project>\n  <VersionPrefix>3.4.5</VersionPrefix>\n  {suffix}\n</Project>\n", encoding="utf-8", newline="\n")
        expect.equal(f"the version with {suffix or 'no suffix element'}", rf.product_version(root), want)
    props.write_text("<Project />\n", encoding="utf-8", newline="\n")
    expect("a file that states no version is refused", "states 0 versions" in _refusal(lambda: rf.product_version(root)))


def case_02_a_file_is_made_of_a_commit(expect):
    repo = ScratchRepo.init(scratch_dir("release-commit-") / "repo")
    repo.commit("base", {"docs/a.md": "a\n", "other/b.md": "b\n"})
    head = repo.git("rev-parse", "HEAD")
    (repo.path / "other" / "b.md").write_text("changed\n", encoding="utf-8", newline="\n")
    expect.equal("a change outside the sources does not matter", rf.commit(repo.path, ["docs"]).sha, head)
    (repo.path / "docs" / "new.md").write_text("n\n", encoding="utf-8", newline="\n")
    expect("an untracked file among the sources is refused, by its name", "docs/new.md" in _refusal(lambda: rf.commit(repo.path, ["docs"])))
    (repo.path / "docs" / "new.md").unlink()
    (repo.path / "docs" / "a.md").write_text("changed\n", encoding="utf-8", newline="\n")
    expect("a changed source is refused, by its name", "docs/a.md" in _refusal(lambda: rf.commit(repo.path, ["docs"])))


def case_03_a_submodule_is_no_file_of_the_commit(expect):
    repo = ScratchRepo.init(scratch_dir("release-tracked-") / "repo")
    repo.commit("base", {"docs/a.md": "a\n"})
    repo.git("update-index", "--add", "--cacheinfo", f"160000,{repo.git('rev-parse', 'HEAD')},docs/licensed")
    expect.equal("the submodule's entry is left out", rf.tracked(repo.path, "docs"), {"docs/a.md"})


def case_04_private_texts_are_found(expect):
    held = {"a.md": b"one\nwrite to someone@example.com\n", "b.md": rb"in C:\Users\x or \"D:\\work\\y\" or E:/repo",
            "c.md": b"/home/someone/x and /mnt/e/COBOL",
            "d.md": rb"https://example.com/home/page, a:b, '[A-Z]:\d', PIC X(3)., //home/x, name@tag"}
    texts = {name: [f.split(": ", 1)[1] for f in rf.private({name: content})] for name, content in held.items()}
    expect.equal("a finding names its file and line", rf.private(held)[0], "a.md:2: someone@example.com")
    expect.equal("a Windows path in each spelling", texts["b.md"], ["C:\\Users", "D:\\\\work", "E:/repo"])
    expect.equal("a home directory and a mounted drive", texts["c.md"], ["/home/someone", "/mnt/e/COBOL"])
    expect.equal("an address of the web, a pattern and a COBOL picture are not private", texts["d.md"], [])
    expect.equal("an allowed text is no finding", rf.private({"a.md": held["a.md"]}, ["someone@example.com"]), [])


def case_05_a_program_is_read_for_paths_only(expect):
    path = "C:\\work\\cobol\\obj\\a.pdb"
    for label, content in (("in ASCII", b"\0\1" + path.encode() + b"\0"), ("in UTF-16", b"\1\0" + path.encode("utf-16-le") + b"\0\0"),
                           ("of a home directory", b"\0/home/someone/cobol/a.pdb\0")):
        expect.equal(f"a build path {label}", len(rf.private({"a.dll": content})), 1)
    expect.equal("letters that stand together by chance are none", rf.private({"a.dll": b"\0E:\\bj\0q:/eV A.B@C.D.Emitter /_/src/a.cs\0"}), [])


def case_06_the_same_files_are_the_same_bytes(expect):
    root, when = scratch_dir("release-zip-"), datetime(2026, 5, 4, 3, 2, 0, tzinfo=timezone.utc)
    files = {"x/b.txt": b"b" * 1000, "x/a.txt": b"a"}
    rf.write_zip(root / "one.zip", files, when)
    rf.write_zip(root / "deep" / "two.zip", dict(reversed(files.items())), when)
    expect("in whichever order they are given", (root / "one.zip").read_bytes() == (root / "deep" / "two.zip").read_bytes())
    with zipfile.ZipFile(root / "one.zip") as z:
        expect.equal("the names in order", z.namelist(), ["x/a.txt", "x/b.txt"])
        expect.equal("the content", {n: z.read(n) for n in z.namelist()}, files)
        expect.equal("the commit's time", {i.date_time for i in z.infolist()}, {(2026, 5, 4, 3, 2, 0)})


def case_07_the_digest_of_the_files(expect):
    root = scratch_dir("release-digest-")
    (root / "p").mkdir()
    expect("a directory with no file is refused", "holds no file" in _refusal(lambda: rf.digest(root)))
    (root / "p" / "a").write_bytes(b"1")
    (root / "b").write_bytes(b"2")
    made, listed = rf.digest(root)
    expect.equal("a line for each file, in order", [ln.split("  ")[1] for ln in listed], ["b", "p/a"])
    expect.equal("the same files have the same digest", rf.digest(root)[0], made)
    for label, change, undo in (("a changed file", lambda: (root / "b").write_bytes(b"3"), lambda: (root / "b").write_bytes(b"2")),
                                ("a file too many", lambda: (root / "c").write_bytes(b""), lambda: (root / "c").unlink()),
                                ("a renamed file", lambda: (root / "b").rename(root / "d"), lambda: (root / "d").rename(root / "b"))):
        change()
        expect(f"{label} changes it", rf.digest(root)[0] != made)
        undo()


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
