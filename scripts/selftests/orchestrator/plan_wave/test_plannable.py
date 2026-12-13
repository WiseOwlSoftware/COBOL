#!/usr/bin/env python3
"""Cases of plan_wave.plannability, the one predicate of plannable work that next_unit.py's campaign rule reads: a plan
that places a group has plannable notes; a plan that places none says what holds them. The two shapes of record replay:
a cluster whose every ready note sits on an unlanded branch (awaiting landing), and ready notes that collide with running
work. The planner's own run (`plannable_cluster`) is held to its refusal path.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/plan_wave/test_plannable.py"""
from __future__ import annotations

import pathlib
import subprocess
import sys

import selftest_cases
from standard_streams import ensure_utf8

pw = selftest_cases.subject(__file__)   # scripts/orchestrator/plan_wave.py
import fixtures  # noqa: E402
import coord  # noqa: E402
from clusters import Note  # noqa: E402
from reports import Report  # noqa: E402
from fixtures import cl  # noqa: E402


def _awaiting_record() -> dict:
    """Every ready note of a campaign is the lead or a commit-named note of one finished report on an unlanded branch."""
    ids = ("PB9601", "PB9602")
    notes = {n: Note(n, "open", "tooling", f"{n} - a defect in tooling", [], "", 8) for n in ids}
    clusters = [cl("docs/a.md", "PB9601"), cl("docs/b.md", "PB9602")]
    rep = Report(pathlib.Path("w20262482a-PB9601-report.md"), 20262482, "w20262482a", "PB9601", "READY", list(ids),
                 "worktree-wf_unlanded-1", None, "9" * 12)
    rules = fixtures.rules_capped(coord.rules(), 6)
    p = pw.plan(notes, clusters, [], [rep], lambda b: "UNLANDED", {"worktree-wf_unlanded-1": list(ids)}, rules,
                budget_points=pw.PLANNABLE_POINTS)
    return pw.plan_record(p, p["waiting"])


def case_000_every_ready_note_awaiting_landing_is_not_plannable(expect):
    record = _awaiting_record()
    expect.equal("the plan places no group and both notes await landing",
                 (record["planned"], record["skipped"], record["awaiting_landing"]),
                 ([], [], {"worktree-wf_unlanded-1": ["PB9601", "PB9602"]}))
    got = pw.plannability(record)
    expect.equal("no plannable note", (got.ok, got.notes), (False, ()))
    expect("the reason says 2 notes await landing on 1 branch and names it",
           "2 note(s) await landing on 1 unlanded branch(es) (worktree-wf_unlanded-1)" in got.why, got.why)


def case_010_ready_notes_that_collide_with_running_work_are_not_plannable(expect):
    hits = [("train-20261201T122519Z", "OoBinder.cs#Bind")]
    waiting = {f"PB{n}": pw.collision_wait(hits) for n in (5580, 5610, 5686, 6614)}
    got = pw.plannability({"planned": [], "skipped": [], "awaiting_landing": {}, "waiting": waiting})
    expect.equal("every note waits on a same-member collision: nothing plannable", (got.ok, got.notes), (False, ()))
    expect("the reason counts the waiting notes and names the first ones",
           "4 note(s) wait (PB5580: " in got.why and "; ..." in got.why, got.why)


def case_020_one_planned_group_makes_the_cluster_plannable(expect):
    record = {"planned": [{"letter": "A", "notes": ["PB1", "PB2"]}], "skipped": [{"letter": "B", "notes": ["PB3"]}],
              "awaiting_landing": {"b": ["PB4"]}, "waiting": {"PB5": "waiting on PB1"}}
    got = pw.plannability(record)
    expect.equal("the notes of every placed group, planned or skipped", (got.ok, got.notes), (True, ("PB1", "PB2", "PB3")))


def case_030_a_group_skipped_for_the_cap_still_counts_as_plannable(expect):
    got = pw.plannability({"planned": [], "skipped": [{"letter": "A", "notes": ["PB1"]}], "awaiting_landing": {},
                           "waiting": {}})
    expect.equal("work the plan could place in a later wave is plannable", (got.ok, got.notes), (True, ("PB1",)))


def case_040_a_plan_with_nothing_at_all_says_no_note_is_ready(expect):
    got = pw.plannability({"planned": [], "skipped": [], "awaiting_landing": {}, "waiting": {}})
    expect.equal("an empty plan is not plannable and says so", (got.ok, got.why),
                 (False, "the plan places no group: no note is ready"))


def case_050_a_planner_run_that_fails_raises_plan_unavailable(expect):
    real = pw.subprocess.run
    try:
        pw.subprocess.run = lambda *a, **k: subprocess.CompletedProcess(a, 2, "⛔ this checkout is behind the commit\n", "")
        try:
            pw.plannable_cluster("PB9600", pathlib.Path("E:/coord-x"))
            raised = None
        except pw.PlanUnavailable as e:
            raised = str(e)
    finally:
        pw.subprocess.run = real
    expect("a failed run is a PlanUnavailable naming the exit code and the planner's last line, never an empty plan",
           raised is not None and "exited 2" in raised and "behind the commit" in raised, repr(raised))


def case_060_the_planner_run_reads_the_callers_coordination_directory(expect):
    real, seen = pw.subprocess.run, []
    try:
        def fake(argv, **k):
            seen.append(argv)
            return subprocess.CompletedProcess(argv, 2, "no plan\n", "")
        pw.subprocess.run = fake
        try:
            pw.plannable_cluster("PB9600", pathlib.Path("E:/coord-x"))
        except pw.PlanUnavailable:
            pass
    finally:
        pw.subprocess.run = real
    argv = [str(x) for x in seen[0]] if seen else []
    expect("the planner run is given the chooser's --coord, so both read one dispatch ledger and one set of reports",
           "--coord" in argv and argv[argv.index("--coord") + 1] == str(pathlib.Path("E:/coord-x")), repr(argv))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
