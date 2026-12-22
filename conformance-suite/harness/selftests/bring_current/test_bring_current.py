#!/usr/bin/env python3
"""What a change of the suite's cases leaves out of date, as `bring_current.py` finds it (kb/Work PB7511): the editions
whose status readings must be read again and the tests each compiler's measurement owes a verdict."""
import subprocess
import sys
import threading
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

T = selftest_cases.subject(__file__)   # conformance-suite/harness/bring_current.py
CS = T.critical_status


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


def case_02_a_complete_edition_owes_the_verdict_of_each_new_test_and_drops_each_gone(expect):
    pops = {"85": {"t1", "t2"}, "2002": {"t1"}, "2014": {"t3"}}
    raw = {"editions": {"85": {"verdicts": {"t1": "PASS"}, "complete": True},
                        "2002": {"verdicts": {"t1": "PASS", "gone": "FAIL"}, "complete": True},
                        "2014": {"verdicts": {}, "complete": False}}}
    owed = T.unmeasured({"gnucobol": (raw, []), "wiseowl": ({"editions": {"85": {"verdicts": {}}}}, [])}, pops)
    expect.equal("the new test of a complete edition is owed; a stale entry is an empty run; an incomplete edition owes "
                 "nothing; a failures-only compiler is not measured here",
                 owed, {"gnucobol": {"85": {"t2"}, "2002": set()}})
    owed = T.unmeasured({"gnucobol": (raw, [])}, pops, changed={"t1", "t3"})
    expect.equal("a changed test of a complete edition is measured again; a changed test of an incomplete edition with no "
                 "verdict is not owed", owed, {"gnucobol": {"85": {"t1", "t2"}, "2002": {"t1"}}})
    if sys.platform == "win32":
        expect.equal("a Windows path as WSL mounts it", T.wsl_path(Path("E:/COBOL/x")), "/mnt/e/COBOL/x")


def case_03_the_editions_run_at_the_same_time_within_one_budget_of_jobs(expect):
    together = threading.Barrier(2, timeout=30)   # broken, and so an error, if one edition waits for the other
    ran = T.side_by_side(["85", "2002"], 9, lambda edition, jobs: (together.wait() >= 0, edition, jobs))
    expect.equal("each edition's result is its own, with its share of the jobs", ran, {"85": (True, "85", 4), "2002": (True, "2002", 4)})
    expect.equal("an edition has a job even when there are more editions than jobs",
                 T.side_by_side(["85", "2002"], 1, lambda _, jobs: jobs), {"85": 1, "2002": 1})
    expect.equal("no edition: nothing runs", T.side_by_side([], 8, lambda *_: 1 / 0), {})
    ended = []

    def one_fails(edition, _):
        if edition == "85":
            raise SystemExit("the run at 85 failed")
        ended.append(edition)

    try:
        T.side_by_side(["85", "2002"], 2, one_fails)
        raised = None
    except SystemExit as e:
        raised = str(e)
    expect.equal("a failed run is raised after the others ended", (raised, ended), ("the run at 85 failed", ["2002"]))


def case_04_a_changed_test_is_told_against_the_commit_named(expect):
    root = scratch_dir("bring-current-since")
    kept, merged, written, new = cases = [_Case(n) for n in ("kept", "merged", "written", "new")]
    for c in cases:
        c.path = Path("cases/c") / f"{c.test_id}.cob"
    suite = root / "conformance-suite"

    def git(*args):
        return subprocess.run(["git", "-C", str(root), "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args],
                              check=True, capture_output=True, text=True).stdout.strip()

    git("init", "-q")
    for c in (kept, merged, written):
        _write(suite, c, "1")
    git("add", "-A"), git("commit", "-q", "-m", "one")
    before = git("rev-parse", "HEAD")
    _write(suite, merged, "2")
    git("add", "-A"), git("commit", "-q", "-m", "two")
    _write(suite, written, "2")
    _write(suite, new, "1")
    expect.equal("against HEAD: what the working tree holds", T.changed_tests(cases, root), {"written", "new"})
    expect.equal("against the commit before a merge: what it brought too", T.changed_tests(cases, root, before),
                 {"merged", "written", "new"})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
