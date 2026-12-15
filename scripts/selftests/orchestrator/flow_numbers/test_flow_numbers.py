#!/usr/bin/env python3
"""Cases of flow_numbers.py, the four numbers a tooling change is judged against: a note counts as landed only where its
commit turns an open status into landed; each note is read at its landing commit, never in the running checkout, and an
unreadable one is counted and named UNMEASURED; a process-only note is not a compiler note; the hours run from the note's
filed date; the waiting share is read from the record plan_wave's own `plan_record` writes (planned, skipped and waiting
notes); the telemetry is summed over exactly the window; and every input that cannot be read prints UNMEASURED with its
reason, never a zero (the `--brief` line reads the last full reading and shows its age).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/flow_numbers/test_flow_numbers.py"""
from __future__ import annotations

import datetime as dt
import json
import os
import subprocess
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

fn = selftest_cases.subject(__file__)   # scripts/orchestrator/flow_numbers.py
import coord  # noqa: E402
import plan_wave as pw  # noqa: E402
from groups import Group  # noqa: E402

NOW = dt.datetime(2026, 12, 9, 12, 0, tzinfo=dt.timezone(dt.timedelta(hours=-8)))   # 20:00 UTC
LOG = """@@aaa 2026-12-09T08:00:00-08:00
diff --git a/kb/Work/PB1.md b/kb/Work/PB1.md
-status: open
+status: landed
diff --git a/kb/Work/PB2.md b/kb/Work/PB2.md
-status: half
+status: landed
diff --git a/kb/Work/PB3.md b/kb/Work/PB3.md
-status: open
+status: retired
@@bbb 2026-12-08T08:00:00-08:00
diff --git a/kb/Work/PB4.md b/kb/Work/PB4.md
@@ -0,0 +1,3 @@
+status: landed
diff --git a/kb/Work/PB5.md b/kb/Work/PB5.md
-status: open
+status: landed
diff --git a/kb/Work/PB6.md b/kb/Work/PB6.md
-status: open
+status: landed
"""
#: each note's frontmatter as the landing commit holds it; PB6 has no file there
NOTES = {("PB1", "aaa"): ("false", "2026-12-07"), ("PB2", "aaa"): ("true", "2026-12-01"), ("PB5", "bbb"): ("false", None)}


def _event(usd: float, at: str) -> dict:
    attrs = [{"key": "event.name", "value": {"stringValue": "api_request"}},
             {"key": "event.timestamp", "value": {"stringValue": at}},
             {"key": "cost_usd", "value": {"doubleValue": usd}}]
    return {"body": {"resourceLogs": [{"scopeLogs": [{"logRecords": [{"attributes": attrs}]}]}]}}


def _world(landing_gate: object = 600) -> dict:
    root = scratch_dir("flow-numbers-")
    cdir, tele = root / "coord", root / "tele"
    for p in (cdir, tele):
        p.mkdir()
    events = [_event(40.0, "2026-12-09T10:00:00.000Z"), _event(2.5, "2026-12-09T11:00:00Z"),
              _event(900.0, "2026-12-02T10:00:00Z")]   # the last is before the window: the same UTC day file, not the window
    (tele / "2026-12-09.jsonl").write_text("\n".join(json.dumps(e) for e in events[:2]) + "\n", encoding="utf-8", newline="\n")
    (tele / "2026-12-02.jsonl").write_text(json.dumps(events[2]) + "\n", encoding="utf-8", newline="\n")
    rec = {"pr": 1, "branch": "b", "changes": 1, "merged": "2026-12-09T09:00:00-08:00", "local_gate_s": landing_gate}
    (cdir / "landing-measurements.jsonl").write_text(json.dumps(rec) + "\n", encoding="utf-8", newline="\n")
    return {"cdir": cdir, "tele": tele}


def _done(args, rc: int, out: str = "", err: str = "") -> subprocess.CompletedProcess:
    return subprocess.CompletedProcess(list(args), rc, out, err)


def _failing_git(says: str):
    """A git that answers every question with exit 128 and `says` on its standard error."""
    return lambda *args: _done(args, 128, err=says)


def _run(log: str = LOG):
    """The git of the world, in the door's shape: git's arguments -> the finished process."""
    def run(*args):
        if args[0] == "log":
            return _done(args, 0, log)
        if args[0] == "show":   # git show <sha>:kb/Work/<id>.md
            sha, _, path = args[1].partition(":")
            nid = Path(path).stem
            if (nid, sha) not in NOTES:
                return _done(args, 128, err="fatal: path does not exist")
            po, filed = NOTES[(nid, sha)]
            return _done(args, 0, f"---\nid: {nid}\nstatus: landed\nprocess_only: {po}\n" + (f"filed: {filed}\n" if filed else "") + "---\nbody\n")
        return _done(args, 128, err=f"this world's git has no answer for {args}")
    return run


def _plan(plan: dict | None = None, plan_rc: int = 0, plan_out: str = ""):
    """The planner of the world: its argv -> (exit code, its output)."""
    def run(argv):
        if plan is not None and plan_rc == 0:   # plan_wave.py ... --json-out <path>
            Path(argv[argv.index("--json-out") + 1]).write_text(json.dumps(plan), encoding="utf-8", newline="\n")
        return plan_rc, plan_out
    return run


def _plan_record() -> dict:
    """plan_wave's own record of a plan with one planned group, two skipped for the budget and the cap, three waiting."""
    p = pw.plan({}, [], [], [], lambda b: "ABSENT", {}, coord.rules(), budget_points=1)
    p["groups"] = [Group("cluster", ["PB10", "PB11"], "f", ["f"], letter="a")]
    p["skipped"] = [Group("cluster", ["PB12", "PB13"], "g", ["g"], letter="b"), Group("cluster", ["PB14"], "h", ["h"], letter="c")]
    p["skipped_why"] = {"b": "the budget", "c": "the group cap"}
    p["awaiting_landing"] = {"br": ["PB90"]}
    waiting = {"PB20": "examine: attempted 1 time(s): why; more", "PB21": "same-member collision with in-flight work w: it waits",
               "PB22": "examine: attempted 2"}
    return pw.plan_record(p, waiting)


def case_010_a_note_lands_only_where_its_commit_turns_an_open_status_into_landed(expect):
    expect.equal("a retired note, a note created landed and a note landed by a commit are told apart",
                 fn.parse_landings(LOG), [("PB1", "2026-12-09T08:00:00-08:00", "aaa"), ("PB2", "2026-12-09T08:00:00-08:00", "aaa"),
                                          ("PB5", "2026-12-08T08:00:00-08:00", "bbb"), ("PB6", "2026-12-08T08:00:00-08:00", "bbb")])
    expect.equal("the open statuses are the register's non-terminal ones", fn.OPEN_STATUSES, ("blocked", "half", "open", "owner"))


def case_020_the_first_two_numbers_count_compiler_notes_and_hours_from_the_filed_date(expect):
    reader = fn.git_note_reader(_run())
    one, two, ids = fn.landed_figures(fn.parse_landings(LOG), reader, 7)
    expect.equal("PB2 is process-only and is counted apart; PB1 and PB5 are compiler notes; PB6 is unreadable",
                 (ids, one["process_only_landed"], one["unreadable"]), (["PB1", "PB5"], 1, 1))
    expect.equal("landed per day is the count over the window", round(one["per_day"], 4), round(2 / 7, 4))
    expect.equal("PB1 filed 12-07 00:00 and merged 12-09 08:00 is 56 hours; PB5 has no filed date and is counted apart",
                 (two["n"], two["median_h"], two["unfiled"]), (1, 56.0, 1))
    r = fn.measure(7, NOW, _world()["cdir"], _world()["tele"], run=_run(), no_plan=True)
    expect("a note git cannot show at its landing commit prints UNMEASURED with its count, not a silent skip",
           any("UNMEASURED for 1 landed note(s)" in l for l in fn.render(r)))


def case_030_a_window_without_a_compiler_note_is_unmeasured_with_the_reason(expect):
    one, two, ids = fn.landed_figures([], fn.git_note_reader(_run()), 7)
    expect.equal("no landing: the hours are UNMEASURED, not 0", (ids, one["landed"], fn.UNMEASURED in two), ([], 0, True))
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(log=""), no_plan=True)
    expect("no compiler note landed: the per-note dollars and gate minutes are UNMEASURED",
           fn.UNMEASURED in r["per_landed_note"]["usd"] and fn.UNMEASURED in r["per_landed_note"]["gate_min"])


def case_040_the_waiting_share_counts_planned_skipped_and_waiting_notes_from_the_planners_own_record(expect):
    rec = _plan_record()
    expect.equal("the real record names the planned group, the skipped groups with their reasons and the waiting notes",
                 (rec["planned"], [(g["notes"], g["reason"]) for g in rec["skipped"]], sorted(rec["waiting"])),
                 ([{"letter": "a", "notes": ["PB10", "PB11"]}], [(["PB12", "PB13"], "the budget"), (["PB14"], "the group cap")],
                  ["PB20", "PB21", "PB22"]))
    fig = fn.waiting_figures(rec)
    expect.equal("2 planned notes; 3 skipped and 3 waiting notes wait: 6 of 8; the awaiting-landing note is not actionable",
                 (fig["waiting"], fig["actionable"]), (6, 8))
    expect.equal("the reasons name the budget and the cap beside the planner's waiting reasons", fig["why"],
                 {"examine": 2, "skipped: the budget": 2, "same-member collision": 1, "skipped: the group cap": 1})
    expect("a record with no note at all is UNMEASURED, not 0%",
           fn.UNMEASURED in fn.waiting_figures({"planned": [], "skipped": [], "waiting": {}}))


def case_050_the_full_reading_runs_the_planner_and_keeps_it_for_the_brief_line(expect):
    w = _world()
    brief0 = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(), brief=True)
    expect("before a full reading the waiting share is UNMEASURED and says to run the command",
           "run `python scripts/orchestrator/flow_numbers.py`" in brief0["waiting"][fn.UNMEASURED])
    full = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(), plan=_plan(plan=_plan_record()))
    expect.equal("the full reading is 6 of 8 waiting", (full["waiting"]["waiting"], full["waiting"]["actionable"]), (6, 8))
    brief = fn.measure(7, NOW + dt.timedelta(hours=2), w["cdir"], w["tele"], run=_run(), brief=True)
    expect.equal("the brief reading is the kept one, two hours old, and ran no planner",
                 (brief["waiting"]["waiting"], brief["waiting"]["age_h"]), (6, 2.0))
    line = fn.brief_line(brief)
    expect("the brief line carries all seven figures and the reading's age", line.count("·") == 6 and "(2 h old)" in line)


def case_060_the_planner_failing_is_unmeasured_with_its_last_line(expect):
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(), plan=_plan(plan_rc=2, plan_out="⛔ stale checkout\n"))
    expect("a refusing planner: UNMEASURED naming the exit code and its last line",
           "exit 2" in r["waiting"][fn.UNMEASURED] and "stale checkout" in r["waiting"][fn.UNMEASURED])
    no_git = fn.measure(7, NOW, w["cdir"], w["tele"], run=_failing_git("fatal: bad ref"), plan=_plan(plan=_plan_record()))
    expect("git failing: numbers 1 and 2 are UNMEASURED naming git",
           "git log" in no_git["landed_per_day"][fn.UNMEASURED] and fn.UNMEASURED in no_git["actionable_to_merged"])


def case_070_dollars_and_gate_minutes_per_landed_note_come_from_the_window_and_the_landing_records(expect):
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(), no_plan=True)
    usd, gate = r["per_landed_note"]["usd"], r["per_landed_note"]["gate_min"]
    expect.equal("42.50 dollars inside the window over two compiler notes; the 900 dollars of 12-02 10:00 UTC, before it, are out",
                 (usd["per_note"], usd["days_read"]), (21.25, 2))
    expect.equal("a 600 second gate is 10 minutes over two compiler notes", gate["per_note"], 5.0)
    empty = scratch_dir("flow-numbers-empty-")
    expect("a window with no telemetry file is UNMEASURED", fn.UNMEASURED in fn.telemetry_cost(NOW - dt.timedelta(days=1), NOW, empty))
    w2 = _world(landing_gate=None)
    r2 = fn.measure(7, NOW, w2["cdir"], w2["tele"], run=_run(), no_plan=True)
    expect("landings with no gate figure are UNMEASURED, not 0 minutes", fn.UNMEASURED in r2["per_landed_note"]["gate_min"])
    expect("the text report prints the UNMEASURED reason", any("UNMEASURED (none of the 1" in l for l in fn.render(r2)))


def _report(root: Path, name: str, branch: str, status: str, head: str, mtime: float, sections: str = "") -> None:
    p = root / "scratch" / "reports" / name
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(f"{status}\n**Status:** {status}.\n**account:** `operator`\n**Branch:** {branch} (pushed). **Head:** {head}\n\n"
                 f"## {name.split('-')[1]} (landed)\n{sections}", encoding="utf-8", newline="\n")
    os.utime(p, (mtime, mtime))


def _never(branch: str, head: str | None) -> None:
    return None


T0 = NOW.timestamp() - 3 * 86400   # three days into the seven-day window
HOUR = 3600
SINCE = NOW - dt.timedelta(days=7)


def _dup(root: Path, landed_at=_never) -> dict:
    return fn.duplicate_figures(root / "scratch" / "reports", root, SINCE, ["PB1", "PB2", "PB3", "PB4"], fn.run_cmd, landed_at)


def case_080_two_live_branches_on_one_note_are_duplicate_work_per_100_landed(expect):
    root = scratch_dir("flow-dup-")
    _report(root, "w20261211op8g-PB4683-report.md", "worktree-agent-afc4e6dd76d48f49d", "BLOCKED", "a" * 40, T0)
    _report(root, "w20261212opf1-PB4683-report.md", "worktree-wf_b3f54030-54e-1", "DONE", "b" * 40, T0 + HOUR)
    _report(root, "w20261212op2-PB4700-report.md", "solo", "DONE", "c" * 40, T0)
    fig = _dup(root)
    expect.equal("the PB4683 pair is one duplicate note of four landed: 25 per 100; the lone branch is not",
                 (fig["notes"], fig["per_100_landed"], list(fig["branches"])), (1, 25.0, ["PB4683"]))
    expect.equal("the later branch is the duplicate", fig["branches"]["PB4683"], ["worktree-wf_b3f54030-54e-1"])


def case_081_a_note_continued_after_a_split_a_landing_or_a_declared_chain_is_not_duplicate(expect):
    root = scratch_dir("flow-dup-cont-")
    _report(root, "w20261211a-PB4701-report.md", "first", "SPLIT", "a" * 40, T0)
    _report(root, "w20261211b-PB4701-report.md", "second", "DONE", "b" * 40, T0 + 2 * HOUR)
    _report(root, "w20261211c-PB4702-report.md", "early", "DONE", "c" * 40, T0)
    _report(root, "w20261211d-PB4702-report.md", "late", "DONE", "d" * 40, T0 + 2 * HOUR)
    when = dt.datetime.fromtimestamp(T0 + HOUR, dt.timezone.utc)
    landed = lambda branch, head: when if branch == "early" else None
    _report(root, "w20261211e-PB4703-report.md", "old", "DONE", "e" * 40, T0)
    _report(root, "w20261211f-PB4703-report.md", "new", "DONE", "f" * 40, T0 + 2 * HOUR)
    coord.write_json(root / "inflight-groups.json", {"groups": [
        {"wave": "20261211", "letter": "F", "slug": "w20261211f", "notes": ["PB4703"], "at": T0 + HOUR, "continues": ["old"]}]})
    fig = _dup(root, landed)
    expect.equal("a SPLIT predecessor, a predecessor merged before the new branch began, and a `continues` chain are continuation",
                 (fig["notes"], fig["branches"]), (0, {}))
    expect.equal("a predecessor merged AFTER the new branch began was live: duplicate",
                 _dup(root, lambda b, h: dt.datetime.fromtimestamp(T0 + 3 * HOUR, dt.timezone.utc) if b == "early" else None)["notes"], 1)


def case_082_a_group_listed_note_is_not_carried_and_a_section_is(expect):
    root = scratch_dir("flow-dup-sec-")
    _report(root, "w20261211g-PB4710-report.md", "one", "DONE", "a" * 40, T0, "## PB4711 (landed)\n## PB4712: not started\n")
    _report(root, "w20261211h-PB4711-report.md", "two", "DONE", "b" * 40, T0 + HOUR)
    _report(root, "w20261211i-PB4712-report.md", "three", "DONE", "c" * 40, T0 + HOUR)
    expect.equal("PB4711 has a section on branch one and is the lead of two: duplicate; PB4712 was not started on one: not",
                 list(_dup(root)["branches"]), ["PB4711"])
    expect("no reports directory is UNMEASURED with its reason, not 0",
           fn.UNMEASURED in fn.duplicate_figures(root / "none", root, SINCE, [], _no_git))
    expect.equal("no landed note: the count stands, the per-100 figure says why it is absent",
                 fn.duplicate_figures(root / "scratch" / "reports", root, SINCE, [], _no_git, _never)["per_100_reason"],
                 "no note landed in the window")


def _hist(root: Path, lane: str, events: list[dict], cycle: dict | None = None) -> None:
    d = root / "train-lane" / lane
    d.mkdir(parents=True, exist_ok=True)
    (d / "history.jsonl").write_text("\n".join(json.dumps(e) for e in events) + "\n", encoding="utf-8", newline="\n")
    if cycle:
        (d / "cycle.json").write_text(json.dumps(cycle), encoding="utf-8", newline="\n")


def case_090_trains_with_no_outcome_are_counted_from_both_lanes_histories(expect):
    root = scratch_dir("flow-trains-")
    ev = lambda at, event, train, **kw: {"at": f"2026-12-{at}Z", "event": event, "train": train, **kw}
    _hist(root, "mythos", [
        ev("08T10:00:00", "built", "T1", members=["m"]), ev("08T10:20:00", "released", "T1"), ev("08T10:20:00", "finished", "T1", outcome="green"),
        ev("08T11:00:00", "built", "T2", members=["m"]), ev("08T11:20:00", "red", "T2"), ev("08T11:21:00", "bisect", "T2", subset="T2-b1", members=["m"]),
        ev("08T11:30:00", "finished", "T2", outcome="red"),
        ev("08T12:00:00", "build-failed", "T3", why="no member merged: nothing to build"),
        ev("08T13:00:00", "built", "T4", members=["m"]), ev("08T13:05:00", "no-verdict", "T4", why="NOT RUN"),
        ev("09T19:00:00", "built", "T5", members=["m"]),
        ev("01T10:00:00", "built", "OLD", members=["m"])],
        cycle={"train": "T5"})
    _hist(root, "operator", [ev("08T14:00:00", "built", "U1", members=["m"]), ev("08T14:30:00", "finished", "U1", outcome="green")])
    fig = fn.train_figures(root, SINCE, NOW)
    expect.equal("five trains in the window (OLD is before it; T5 is in flight): T3 built nothing and T4 has no verdict",
                 (fig["built"], fig["no_outcome"], fig["build_failed"], fig["in_flight"]), (5, 2, 1, 1))
    expect.equal("2 of 5 is 40 per 100; both lanes are read", (fig["per_100_built"], fig["lanes"]), (40.0, {"mythos": 4, "operator": 1}))
    late = fn.train_figures(root, SINCE, NOW + dt.timedelta(hours=fn.IN_FLIGHT_MAX_H + 1))
    expect.equal("the same train past IN_FLIGHT_MAX_H is a wedge: a train with no outcome", (late["no_outcome"], late["in_flight"]), (3, 0))
    expect("no train-lane directory is UNMEASURED with its reason", fn.UNMEASURED in fn.train_figures(scratch_dir("flow-trains-none-"), SINCE, NOW))
    (root / "train-lane" / "mythos" / "history.jsonl").write_text("{not json\n", encoding="utf-8", newline="\n")
    expect("an unreadable history is UNMEASURED, not a zero", "unreadable" in fn.train_figures(root, SINCE, NOW)[fn.UNMEASURED])


def _journal(root: Path, lane: str, tid: str, events: list[tuple[str, str, dict]]) -> None:
    """One train's journal (train_state.py): [(day and time, event, fields)]."""
    import train_state as ts  # noqa: PLC0415
    jp = ts.journal_path(root / "train-lane" / lane, tid)
    for at, event, fields in events:
        t = dt.datetime.fromisoformat(f"2026-12-{at}+00:00").timestamp()
        ts.append(jp, t, event, **fields)


def case_090b_trains_are_counted_from_their_journals_and_older_ones_from_the_retired_history(expect):
    root = scratch_dir("flow-trains-journal-")
    built = lambda tid, merged: ("built", {"subject": tid, "branch": f"train-{tid}", "worktree": "w", "head": "h",  # noqa: E731
                                           "base": "b", "merged": merged, "dropped": {}})
    planned = lambda tid: ("planned", {"train": tid, "members": [["m", "1" * 12]], "base": "b"})  # noqa: E731
    _journal(root, "mythos", "J1", [("08T10:00:00", *planned("J1")), ("08T10:01:00", *built("J1", ["m"])),
                                    ("08T10:30:00", "finished", {"outcome": "green", "bisect_gates": 0, "red": None})])
    _journal(root, "mythos", "J2", [("08T11:00:00", *planned("J2")),
                                    ("08T11:01:00", "build-failed", {"kind": "GIT", "why": "nothing to build"}),
                                    ("08T11:02:00", "finished", {"outcome": "none", "bisect_gates": 0, "red": None})])
    _journal(root, "mythos", "J3", [("08T12:00:00", *planned("J3")), ("08T12:01:00", *built("J3", ["m"])),
                                    ("08T12:05:00", "parked", {"phase": "GREEN", "type": "TrainError", "text": "x", "errors": []})])
    _journal(root, "mythos", "J4", [("09T19:00:00", *planned("J4")), ("09T19:01:00", *built("J4", ["m"]))])
    _journal(root, "mythos", "J5", [("09T19:30:00", *planned("J5"))])
    _journal(root, "operator", "J6", [("01T10:00:00", *planned("J6")), ("01T10:01:00", *built("J6", ["m"]))])
    ev = lambda at, event, train, **kw: {"at": f"2026-12-{at}Z", "event": event, "train": train, **kw}  # noqa: E731
    _hist(root, "mythos", [ev("07T10:00:00", "built", "H1", members=["m"]), ev("07T10:20:00", "finished", "H1", outcome="green"),
                           ev("07T11:00:00", "built", "J1", members=["m"])])
    fig = fn.train_figures(root, SINCE, NOW)
    expect.equal("journals: J1 green, J2 built nothing, J3 parked, J4 open and young (in flight), J5 never built, J6 before "
                 "the window; the retired history adds H1, and its record of J1 yields to the journal's",
                 (fig["built"], fig["no_outcome"], fig["build_failed"], fig["in_flight"], fig["lanes"]),
                 (4, 2, 1, 1, {"mythos": 4}))
    late = fn.train_figures(root, SINCE, NOW + dt.timedelta(hours=fn.IN_FLIGHT_MAX_H + 1))
    expect.equal("an open journal past IN_FLIGHT_MAX_H is a wedge: no outcome", (late["no_outcome"], late["in_flight"]), (3, 0))
    only = scratch_dir("flow-trains-journal-only-")
    _journal(only, "mythos", "K1", [("08T10:00:00", *planned("K1")), ("08T10:01:00", *built("K1", ["m"])),
                                    ("08T10:30:00", "finished", {"outcome": "red", "bisect_gates": 1, "red": "m"})])
    expect.equal("a lane with journals and no retired history is measured, not UNMEASURED",
                 fn.train_figures(only, SINCE, NOW).get("per_100_built"), 0.0)
    _journal(only, "mythos", "K2", [("08T10:00:00", *planned("K2")), ("08T10:01:00", *built("K2-b1", ["a"]))])
    _journal(only, "mythos", "K2", [("08T10:02:00", *built("K2", ["a", "b"]))])
    (only / "landing-measurements.jsonl").write_text(json.dumps({"branch": "train-K2-b1", "merged": "2026-12-08T12:00:00Z"})
                                                     + "\n", encoding="utf-8", newline="\n")
    expect.equal("a journal's `built` gives a train branch's members to the merge times",
                 {k: v.hour for k, v in fn.merge_times(only).items()}, {"a": 12, "train-K2-b1": 12})


def case_091_the_merge_of_a_train_member_is_read_from_the_train_lanes_history(expect):
    root = scratch_dir("flow-merge-")
    _hist(root, "mythos", [{"at": "2026-12-08T10:00:00Z", "event": "built", "train": "T1", "members": ["m1", "m2"]},
                           {"at": "2026-12-08T10:10:00Z", "event": "bisect", "train": "T1", "subset": "T1-b1", "members": ["m1"]}])
    (root / "landing-measurements.jsonl").write_text(
        json.dumps({"branch": "train-T1-b1", "merged": "2026-12-08T12:00:00Z"}) + "\n"
        + json.dumps({"branch": "train-T1", "merged": "2026-12-08T13:00:00Z"}) + "\n"
        + json.dumps({"branch": "solo", "merged": "2026-12-08T14:00:00Z"}) + "\n", encoding="utf-8", newline="\n")
    m = fn.merge_times(root)
    expect.equal("m1 merged with the earlier subset, m2 with the whole train, solo under its own name",
                 {k: v.hour for k, v in m.items()}, {"m1": 12, "m2": 13, "solo": 14, "train-T1-b1": 12, "train-T1": 13})


def _no_git(*args):
    raise AssertionError(f"this world asks no git: {args}")


def case_092_the_kept_duplicate_reading_is_read_one_way_by_the_brief_line_and_the_health_line(expect):
    """`kept_duplicates` is the one reader of the full reading `duplicate_reading` keeps: `measure`'s brief reading and the
    lanes' health line (lane_health.py) both ask it, so they cannot print two answers for one directory."""
    root = scratch_dir("flow-dup-kept-")
    why = fn.kept_duplicates(root, NOW)[fn.UNMEASURED]
    expect("no full reading kept yet: UNMEASURED, saying to run the command", "run `python scripts/orchestrator/flow_numbers.py`" in why, why)
    _report(root, "w20261211a-PB1-report.md", "first", "DONE", "a" * 40, T0)
    _report(root, "w20261211b-PB1-report.md", "second", "DONE", "b" * 40, T0 + HOUR)
    taken = NOW - dt.timedelta(hours=3)
    full = fn.duplicate_reading(root, SINCE, taken, ["PB1", "PB2"], _no_git, _never, False)
    kept = fn.kept_duplicates(root, NOW)
    expect.equal("the full reading is one note on two branches; the kept reading carries it with its time and its age",
                 (full["notes"], kept["notes"], kept["read_at"], kept["age_h"]), (1, 1, taken.isoformat(timespec="seconds"), 3.0))
    expect.equal("`duplicate_reading` asked for the kept reading is `kept_duplicates`, so `--brief` and the health line agree",
                 fn.duplicate_reading(root, SINCE, NOW, None, _no_git, None, True), kept)
    brief = fn.measure(7, NOW, root, scratch_dir("flow-dup-kept-tele-"), run=_failing_git("no git here"), brief=True)
    expect.equal("`measure`'s brief reading is the same figure", brief["duplicate_work"], kept)
    path = root / fn.DUPLICATES_CACHE
    for text in ("{not json", json.dumps({"at": "2026-12-09T09:00:00-08:00"}), json.dumps({"at": "yesterday", "duplicate_work": {}}),
                 json.dumps(["not", "a", "reading"])):
        path.write_text(text, encoding="utf-8", newline="\n")
        why = fn.kept_duplicates(root, NOW).get(fn.UNMEASURED, "")
        expect(f"a kept reading of {text[:24]!r} cannot be read: UNMEASURED naming the file, never a crash or a default",
               why.startswith("the last full reading, ") and str(path) in why and "unreadable" in why, why)


def case_093_an_unmeasured_figure_is_worded_by_one_function_in_the_report_the_brief_line_and_the_health_line(expect):
    """`why_unmeasured` words a figure that cannot be measured as UNMEASURED and its reason, on one line: the report, `--brief`
    (the session probe's `flow :` line) and the lanes' health line (lane_health.py) all print it, so a reason that spans
    lines (git's own stderr) cannot split a line and no figure is shown as a bare UNMEASURED."""
    expect.equal("the wording: UNMEASURED, then the reason in parentheses, its lines joined",
                 fn.why_unmeasured(fn.unmeasured("git said:\n  fatal: no repo\nhint: init")),
                 "UNMEASURED (git said: fatal: no repo hint: init)")
    root = scratch_dir("flow-why-")
    git_says = "fatal: not a git repository\nhint: run git init"
    r = fn.measure(7, NOW, root, scratch_dir("flow-why-tele-"), run=_failing_git(git_says), brief=True)
    figures = {"landed/day": r["landed_per_day"], "actionable→merged h": r["actionable_to_merged"], "waiting": r["waiting"],
               "$/note": r["per_landed_note"]["usd"], "gate min/note": r["per_landed_note"]["gate_min"],
               "dup notes": r["duplicate_work"], "trains no outcome/100": r["trains_no_outcome"]}
    expect("a coordination directory with no record and a git that fails leaves all seven figures UNMEASURED",
           all(fn.UNMEASURED in d for d in figures.values()), r)
    line = fn.brief_line(r)
    expect("the brief line is one line, though git's reason spans two", "\n" not in line, line)
    expect.equal("each of its figures is its label and the owner's wording of its reason",
                 [f"{label} {fn.why_unmeasured(d)}" in line for label, d in figures.items()], [True] * len(figures))
    expect("no figure of the brief line is a bare UNMEASURED", line.count("UNMEASURED") == line.count("UNMEASURED ("), line)
    expect("git's two lines are one in the reason", "failed (fatal: not a git repository hint: run git init)" in line, line)
    report = "\n".join(fn.render(r))
    expect("the report words the same figures the same way", all(fn.why_unmeasured(d) in report for d in figures.values()), report)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
