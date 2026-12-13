#!/usr/bin/env python3
"""Cases of ready.py stamp (DESIGN-landing-pipeline.md section 5.1): two GREEN verdicts at the report's clean HEAD write one `ready-check` line
that Report.stamped reads, a later stamp replaces it; a red check, a run that printed no verdict, a dirty tree, a head
that is not the report's, or a report that is not READY writes nothing; a commit after the stamp leaves the report
unstamped. The checks are planted runners, so no gate or preflight runs.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/ready/test_ready.py"""
from __future__ import annotations

import sys

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

rd = selftest_cases.subject(__file__)   # scripts/orchestrator/ready.py

AUDITS_GREEN = "...\n=== GATE AUDITS: GREEN - 41 audit(s) ===\n"
PREFLIGHT_GREEN = "preflight: ...\n=== PREFLIGHT: GREEN - 812 class(es) of 6 target(s) passed (the declared ones) ===\n"


def _world(name: str, status: str = "READY"):
    """A worktree whose head the report names, and the report."""
    isolate()
    root = scratch_dir(f"ready-{name}-")
    repo = ScratchRepo.init(root / "worktrees" / "w9990a")
    repo.commit("work", {"a.txt": "a\n"})
    head = repo.git("rev-parse", "HEAD")
    report = root / "w9990a-PB9990-report.md"
    report.write_text(f"# {status}\n\n**Status:** {status}\n**branch:** `w9990a-x` · **worktree:** `{repo.path}`\n"
                      f"**base:** `{'0' * 12}` · **HEAD:** `{head[:12]}`\n\n## PB9990\n\nbody\n", encoding="utf-8", newline="\n")
    return repo, report


def _runner(audits: str = AUDITS_GREEN, preflight: str = PREFLIGHT_GREEN, ran=None):
    def run(wt, argv):
        if ran is not None:
            ran.append((wt, tuple(argv)))
        return audits if "--audits-only" in argv else preflight
    return run


def case_a_two_greens_stamp_the_head(expect):
    repo, report = _world("green")
    ran = []
    line = rd.stamp(report, runner=_runner(ran=ran), say=lambda s: None)
    head = repo.git("rev-parse", "HEAD")
    expect.equal("the stamp line", line, f"**ready-check:** `{head[:12]}` · audits GREEN · preflight GREEN (812 classes)")
    expect("both checks ran, in the report's worktree",
           [a for _, a in ran] == [("scripts/gate.py", "--audits-only"), ("scripts/preflight.py",)]
           and all(w == repo.path for w, _ in ran), ran)
    r = rd.reports.parse_report(report)
    expect("Report.stamped reads it, and the status is still READY", r.stamped and r.status == "READY", r)
    lines = report.read_text(encoding="utf-8").splitlines()
    expect("it sits right under the status line", lines[3].startswith("**ready-check:**"), lines)
    rd.stamp(report, runner=_runner(preflight=PREFLIGHT_GREEN.replace("812", "813")), say=lambda s: None)
    text = report.read_text(encoding="utf-8")
    expect("a second stamp replaces the first", text.count("**ready-check:**") == 1 and "(813 classes)" in text, text)


def case_b_a_red_or_missing_verdict_writes_nothing(expect):
    for name, runner in (("red-audits", _runner(audits="=== GATE AUDITS: RED - work.py check ===\n")),
                         ("red-preflight", _runner(preflight="=== PREFLIGHT: RED - 1 of 9 class(es) red: X ===\n")),
                         ("died", _runner(preflight="Traceback (most recent call last):\n"))):
        repo, report = _world(name)
        before = report.read_text(encoding="utf-8")
        try:
            rd.stamp(report, runner=runner, say=lambda s: None)
            expect(f"{name}: refused", False)
        except rd.Refused as e:
            expect(f"{name}: refused, naming the red", "not stamped" in str(e), str(e))
        expect(f"{name}: the report is unchanged", report.read_text(encoding="utf-8") == before)


def case_c_only_a_clean_committed_ready_head_is_stamped(expect):
    repo, report = _world("dirty")
    (repo.path / "b.txt").write_text("uncommitted\n", encoding="utf-8", newline="\n")
    ran = []
    try:
        rd.stamp(report, runner=_runner(ran=ran), say=lambda s: None)
        expect("a dirty tree is refused", False)
    except rd.Refused as e:
        expect("a dirty tree is refused before any check runs", "not clean" in str(e) and not ran, str(e))

    repo, report = _world("moved")
    repo.commit("after the report", {"c.txt": "c\n"})
    try:
        rd.stamp(report, runner=_runner(), say=lambda s: None)
        expect("a head that is not the report's is refused", False)
    except rd.Refused as e:
        expect("a head that is not the report's is refused", "is not the worktree's head" in str(e), str(e))

    repo, report = _world("split", status="SPLIT")
    try:
        rd.stamp(report, runner=_runner(), say=lambda s: None)
        expect("a SPLIT report is refused", False)
    except rd.Refused as e:
        expect("a SPLIT report is refused", "not READY" in str(e), str(e))


def case_d_a_commit_after_the_stamp_unstamps_the_report(expect):
    repo, report = _world("later")
    rd.stamp(report, runner=_runner(), say=lambda s: None)
    repo.commit("after the stamp", {"d.txt": "d\n"})
    text = report.read_text(encoding="utf-8").replace(
        rd.reports.parse_report(report).head, repo.git("rev-parse", "HEAD")[:12], 1)
    report.write_text(text, encoding="utf-8", newline="\n")
    r = rd.reports.parse_report(report)
    expect("the report's new HEAD is not the stamp's: unstamped", not r.stamped and r.ready_check is not None, r)


def case_e_the_tree_moving_during_the_checks_writes_nothing(expect):
    repo, report = _world("racing")

    def runner(wt, argv):
        if "--audits-only" not in argv:
            (repo.path / "late.txt").write_text("written while the preflight ran\n", encoding="utf-8", newline="\n")
        return AUDITS_GREEN if "--audits-only" in argv else PREFLIGHT_GREEN
    before = report.read_text(encoding="utf-8")
    try:
        rd.stamp(report, runner=runner, say=lambda s: None)
        expect("a tree that changed while the checks ran is refused", False)
    except rd.Refused as e:
        expect("a tree that changed while the checks ran is refused", "changed while" in str(e), str(e))
    expect("and the report is unchanged", report.read_text(encoding="utf-8") == before)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
