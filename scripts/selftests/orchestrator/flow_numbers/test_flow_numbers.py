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


def _run(log: str = LOG, plan: dict | None = None, plan_rc: int = 0, plan_out: str = ""):
    def run(argv):
        if argv[0] == "git" and argv[1] == "log":
            return 0, log
        if argv[0] == "git":   # git show <sha>:kb/Work/<id>.md
            sha, _, path = argv[2].partition(":")
            nid = Path(path).stem
            if (nid, sha) not in NOTES:
                return 128, "fatal: path does not exist"
            po, filed = NOTES[(nid, sha)]
            return 0, f"---\nid: {nid}\nstatus: landed\nprocess_only: {po}\n" + (f"filed: {filed}\n" if filed else "") + "---\nbody\n"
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
    full = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(plan=_plan_record()))
    expect.equal("the full reading is 6 of 8 waiting", (full["waiting"]["waiting"], full["waiting"]["actionable"]), (6, 8))
    brief = fn.measure(7, NOW + dt.timedelta(hours=2), w["cdir"], w["tele"], run=_run(), brief=True)
    expect.equal("the brief reading is the kept one, two hours old, and ran no planner",
                 (brief["waiting"]["waiting"], brief["waiting"]["age_h"]), (6, 2.0))
    line = fn.brief_line(brief)
    expect("the brief line carries all five figures and the reading's age", line.count("·") == 4 and "(2 h old)" in line)


def case_060_the_planner_failing_is_unmeasured_with_its_last_line(expect):
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["tele"], run=_run(plan_rc=2, plan_out="⛔ stale checkout\n"))
    expect("a refusing planner: UNMEASURED naming the exit code and its last line",
           "exit 2" in r["waiting"][fn.UNMEASURED] and "stale checkout" in r["waiting"][fn.UNMEASURED])
    ok = _run(plan=_plan_record())
    no_git = fn.measure(7, NOW, w["cdir"], w["tele"],
                        run=lambda argv: (128, "fatal: bad ref") if argv[0] == "git" else ok(argv))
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
