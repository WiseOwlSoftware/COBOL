#!/usr/bin/env python3
"""What a change of the suite's cases leaves out of date, as `bring_current.py` finds it (kb/Work PB7511): the editions
whose status readings must be read again, what each version of the second compiler is measured on, and on which build."""
import subprocess
import sys
import threading
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/bring_current.py
CS = T.critical_status
DEV, TRUNK = "3.3-dev r5751", "4.0-early-dev r5800"


class _Case:
    def __init__(self, test_id, accept=("85",)):
        self.test_id, self.accept, self.words, self.in_suite = test_id, list(accept), frozenset({"SELECT"}), True
        self.path, self.files, self.stdin = Path("cases/c") / f"{test_id}.cob", (), None


def _write(root, case, text):
    (root / case.path).parent.mkdir(parents=True, exist_ok=True)
    (root / case.path).write_text(text, encoding="utf-8", newline="\n")


def _read(root, edition, cases):
    CS.config.write_sidecars(CS.path_of(root, edition), {c.test_id: CS.entry_of(CS.case_inputs(root, c), CS.reading(), CS.NONE)
                                                         for c in cases})


def case_01_an_edition_is_read_again_when_a_test_of_it_changed_left_or_was_never_read(expect):
    root = scratch_dir("bring-current-readings")
    a, b = _Case("a", accept=("85", "2002")), _Case("b", accept=("85",))
    for c in (a, b):
        _write(root, c, f"       PROGRAM-ID. {c.test_id}.\n")
    _read(root, "85", [a, b])
    _read(root, "2002", [a])
    expect.equal("every reading current: nothing to read", T.stale_readings([a, b], ["85", "2002"], root), [])
    _write(root, a, "       PROGRAM-ID. changed.\n")
    expect.equal("a changed test is read again at every edition it runs at", T.stale_readings([a, b], ["85", "2002"], root),
                 ["85", "2002"])
    _read(root, "85", [a, b])
    _read(root, "2002", [a])
    b.accept = ["85", "2002"]
    expect.equal("a test widened to an edition is read there", T.stale_readings([a, b], ["85", "2002"], root), ["2002"])
    _read(root, "2002", [a, b])
    b.accept = ["85"]
    expect.equal("a test that left an edition's population is dropped by reading it again",
                 T.stale_readings([a, b], ["85", "2002"], root), ["2002"])
    expect.equal("an edition with no record and no population reads nothing", T.stale_readings([a, b], ["2014"], root), [])
    a.accept.append("2014")
    expect.equal("an edition with no record and a population is read", T.stale_readings([a, b], ["2014"], root), ["2014"])


def case_02_a_version_is_measured_whole_in_parts_that_go_on_where_they_stopped(expect):
    def body(tests, **more):
        return {"verdicts": dict.fromkeys(tests, "PASS"), "failures": {}, "programs": dict.fromkeys(tests, "p"), **more}

    raw = {"version": "stub 3.2.0", "editions": {"85": body("abc"), "2002": body("xy")}, "versions": {DEV: {"85": body("a")}}}
    programs = {"85": dict.fromkeys("abcn", "p"), "2002": dict.fromkeys("xy", "p"), "2014": {"z": "p"}}
    both = ["85", "2002"]
    for what, args, want in (
            ("the tests with no verdict of it, of those the record holds", (DEV, both), {(DEV, "85"): {"b", "c"}, (DEV, "2002"): {"x", "y"}}),
            ("the next tests", (DEV, both, 3), {(DEV, "85"): {"b", "c"}, (DEV, "2002"): {"x"}}),
            ("a part that one edition fills", (DEV, both, 2), {(DEV, "85"): {"b", "c"}}),
            ("every test again", (DEV, ["85"], None, True), {(DEV, "85"): {"a", "b", "c"}}),
            ("a version never measured", ("3.3.0", ["85"]), {("3.3.0", "85"): {"a", "b", "c"}}),
            ("the record's own version at an edition it has no record of", ("", ["2014"]), {("", "2014"): {"z"}})):
        expect.equal(what, T.first_measurement(raw, programs, {}, *args), want)
    expect.equal("a verdict it owes again is run with them", T.first_measurement(raw, programs, {(DEV, "85"): {"a": "why"}}, DEV, ["85"]),
                 {(DEV, "85"): {"a", "b", "c"}})


def case_03_the_runs_go_side_by_side_within_one_budget_of_jobs(expect):
    together = threading.Barrier(2, timeout=30)   # broken, and so an error, if one edition waits for the other
    ran = T.side_by_side({"85": 1, "2002": 1}, 9, lambda edition, jobs: (together.wait() >= 0, edition, jobs))
    expect.equal("each run's result is its own, with its share of the jobs", ran, {"85": (True, "85", 4), "2002": (True, "2002", 4)})
    expect.equal("the share is in proportion to the work, so that the runs end together",
                 T.side_by_side({"85": 100, "2002": 300}, 8, lambda _, jobs: jobs), {"85": 2, "2002": 6})
    expect.equal("a run has a job even when there are more runs than jobs",
                 T.side_by_side({"85": 1, "2002": 1}, 1, lambda _, jobs: jobs), {"85": 1, "2002": 1})
    expect.equal("no run: nothing is started", T.side_by_side({}, 8, lambda *_: 1 / 0), {})
    ended = []

    def one_fails(edition, _):
        if edition == "85":
            raise SystemExit("the run at 85 failed")
        ended.append(edition)

    try:
        T.side_by_side({"85": 1, "2002": 1}, 2, one_fails)
        raised = None
    except SystemExit as e:
        raised = str(e)
    expect.equal("a failed run is raised after the others ended", (raised, ended), ("the run at 85 failed", ["2002"]))


def case_04_a_version_runs_on_the_build_that_is_that_version(expect):
    for line, version, want in (("cobc (GnuCOBOL) 3.3-dev.0", DEV, True), ("cobc (GnuCOBOL) 4.0-early-dev.0", TRUNK, True),
                                ("cobc (GnuCOBOL) 3.2.0", "3.2.0", True), ("cobc (GnuCOBOL) 3.2.0", DEV, False),
                                ("cobc (GnuCOBOL) 3.3-dev.0", "3.3.0", False), ("cobc (GnuCOBOL) 4.0-early-dev.0", DEV, False),
                                ("not found", "3.2.0", False)):
        expect.equal(f"{line!r} as {version}", T.is_version(line, version), want)
    dev, trunk = "cobc (GnuCOBOL) 3.3-dev.0", "cobc (GnuCOBOL) 4.0-early-dev.0"
    builds = [("", "cobc (GnuCOBOL) 3.2.0"), ("/opt/g-3.3-dev", dev), ("/opt/g-3.3-dev-r57", dev), ("/opt/g-3.3-dev-r5751/", dev),
              ("/opt/g-trunk-r5800", trunk), ("/opt/patched", "cobc (GnuCOBOL) 3.2.0")]
    for version, want in (("3.2.0", ""), (DEV, "/opt/g-3.3-dev-r5751/"), (TRUNK, "/opt/g-trunk-r5800"), ("3.3-dev r5999", None), ("3.3.0", None)):
        expect.equal(f"{version}: a release by what it prints, a development line by its folder's revision too", T.build_of(version, builds), want)
    if sys.platform == "win32":
        expect.equal("a Windows path as WSL mounts it", T.wsl_path(Path("E:/COBOL/x")), "/mnt/e/COBOL/x")


def case_05_a_merge_owes_the_tests_whose_program_and_record_came_from_different_parents(expect):
    """A program and its record that came from one parent, or from a branch that measured what it changed, are owed nothing: the record
    names the program that ran (kb/Work PB9079)."""
    M = T.measurements
    root = scratch_dir("bring-current-merge")
    record = M.path_of(root, "stub")
    tests = ("kept", "ours", "theirs", "changed-only", "judged-elsewhere")

    def git(*args):
        subprocess.run(["git", "-C", str(root), "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "core.autocrlf=false", *args],
                       check=True,
                       capture_output=True, text=True)

    def program(test):
        entry = {"id": test, "source": f"cases/c/{test}.cob", "source-format": "fixed", "files": [], "rules": [], "requires": [], "words": [],
                 "expect": "accept", "expected-output": {"": f"cases/c/{test}.out"}}
        return T.generate.program_digest(root, entry, None, {})

    def write(test, text):
        _write(root, _Case(test), text)

    def measure(test, **judgement):
        verdict = {"verdict": "FAIL", "bucket": "output: c", "cause": "unclassified", **judgement}
        T.config.write_entry(record / "85" / f"{test}.json", {**verdict, "program": program(test),
                                                              "versions": {DEV: {"verdict": "FAIL", "bucket": "output: c"}}})

    git("init", "-q", "-b", "main")
    (record / "85").mkdir(parents=True)
    state = {"complete": ["85"], "owed": {"85": 9}}
    T.config.write_entry(record / M.HEADER, {"version": "stub 1", **state, "versions": {DEV: state}})
    for t in tests:
        write(t, "one\n")
        (root / "cases/c" / f"{t}.out").write_text("x\n", encoding="utf-8", newline="\n")
        measure(t)
    git("add", "-A"), git("commit", "-q", "-m", "base")
    git("checkout", "-q", "-b", "theirs")
    for t in ("theirs", "changed-only", "judged-elsewhere"):
        write(t, "two\n")
    measure("theirs")
    git("add", "-A"), git("commit", "-q", "-m", "theirs")
    git("checkout", "-q", "main")
    write("ours", "two\n")
    measure("ours")
    measure("judged-elsewhere", cause="non-portable-test")
    git("add", "-A"), git("commit", "-q", "-m", "ours")
    git("merge", "-q", "--no-edit", "theirs")
    owed = M.owed_runs(M.load_all(root), {"85": {t: program(t) for t in tests}}, {}, {}, {})
    expect.equal("only a program whose record did not come with it is owed, on every version", {k: sorted(v) for k, v in owed["stub"].items()},
                 {(v, "85"): ["changed-only", "judged-elsewhere"] for v in ("", DEV)})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
