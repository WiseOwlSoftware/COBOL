#!/usr/bin/env python3
"""Cases of flow_numbers.py, the four numbers a tooling change is judged against: a note counts as landed only where its
commit turns an open status into landed; a process-only note is not a compiler note; the hours run from the note's filed
date; the planner's printed waiting line is split per note and sorted by its reason; the telemetry and the landing
records give the dollars and gate minutes; and every input that cannot be read prints UNMEASURED with its reason, never a
zero (the bare `--brief` line reads the last full reading and says so when there is none).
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

NOW = dt.datetime(2026, 12, 9, 12, 0, tzinfo=dt.timezone(dt.timedelta(hours=-8)))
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
"""
PLAN = """  group pack cap 8 notes, 12 files: x
=== WAVE 1 PLAN: 1 groups, 1.00 of 5.00 weekly points (DRY RUN: nothing reserved or written) ===
    a opus   x
      notes ['PB10', 'PB11'] (lead PB10); model: m
  awaiting landing (excluded; an `enqueue` unit first): b: PB90
  waiting (a later wave): PB20: examine: attempted 1 time(s): why; more; PB21: same-member collision with in-flight work w: it waits; PB22: examine: attempted 2
  next 0 candidates skipped
"""


def _note(d: Path, nid: str, process_only: str, filed: str | None) -> None:
    head = f"---\nid: {nid}\nstatus: landed\nprocess_only: {process_only}\n" + (f"filed: {filed}\n" if filed else "") + "---\n\nbody\n"
    (d / f"{nid}.md").write_text(head, encoding="utf-8", newline="\n")


def _event(usd: float) -> dict:
    attrs = [{"key": "event.name", "value": {"stringValue": "api_request"}},
             {"key": "cost_usd", "value": {"doubleValue": usd}}]
    return {"body": {"resourceLogs": [{"scopeLogs": [{"logRecords": [{"attributes": attrs}]}]}]}}


def _world(landing_gate: object = 600) -> dict:
    root = scratch_dir("flow-numbers-")
    work, cdir, tele = root / "work", root / "coord", root / "tele"
    for p in (work, cdir, tele):
        p.mkdir()
    _note(work, "PB1", "false", "2026-12-07")
    _note(work, "PB2", "true", "2026-12-01")
    _note(work, "PB5", "false", None)
    (tele / "2026-12-09.jsonl").write_text(json.dumps(_event(40.0)) + "\n" + json.dumps(_event(2.5)) + "\n", encoding="utf-8", newline="\n")
    rec = {"pr": 1, "branch": "b", "changes": 1, "merged": "2026-12-09T09:00:00-08:00", "local_gate_s": landing_gate}
    (cdir / "landing-measurements.jsonl").write_text(json.dumps(rec) + "\n", encoding="utf-8", newline="\n")
    return {"work": work, "cdir": cdir, "tele": tele}


def _run(log: str = LOG, plan: str = PLAN, plan_rc: int = 0):
    def run(argv):
        return (0, log) if argv[0] == "git" else (plan_rc, plan)
    return run


def case_010_a_note_lands_only_where_its_commit_turns_an_open_status_into_landed(expect):
    expect.equal("a retired note, a note created landed and a note landed by a commit are told apart",
                 fn.parse_landings(LOG), [("PB1", "2026-12-09T08:00:00-08:00"), ("PB2", "2026-12-09T08:00:00-08:00"),
                                          ("PB5", "2026-12-08T08:00:00-08:00")])


def case_020_the_first_two_numbers_count_compiler_notes_and_hours_from_the_filed_date(expect):
    w = _world()
    one, two, ids = fn.landed_figures(fn.parse_landings(LOG), w["work"], 7)
    expect.equal("PB2 is process-only and is counted apart; PB1 and PB5 are compiler notes", (ids, one["process_only_landed"]),
                 (["PB1", "PB5"], 1))
    expect.equal("landed per day is the count over the window", round(one["per_day"], 4), round(2 / 7, 4))
    expect.equal("PB1 filed 12-07 00:00 and merged 12-09 08:00 is 56 hours; PB5 has no filed date and is counted apart",
                 (two["n"], two["median_h"], two["unfiled"]), (1, 56.0, 1))


def case_030_a_window_without_a_compiler_note_is_unmeasured_with_the_reason(expect):
    w = _world()
    one, two, ids = fn.landed_figures([], w["work"], 7)
    expect.equal("no landing: the hours are UNMEASURED, not 0", (ids, one["landed"], fn.UNMEASURED in two), ([], 0, True))
    r = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=_run(log=""), no_plan=True)
    expect("no compiler note landed: the per-note dollars and gate minutes are UNMEASURED",
           fn.UNMEASURED in r["per_landed_note"]["usd"] and fn.UNMEASURED in r["per_landed_note"]["gate_min"])


def case_040_the_planners_waiting_line_is_split_per_note_and_sorted_by_reason(expect):
    plan = fn.parse_plan(PLAN)
    expect.equal("two planned notes; three waiting notes; the awaiting-landing note is not actionable",
                 (plan["planned"], sorted(plan["waiting"])), (2, ["PB20", "PB21", "PB22"]))
    fig = fn.waiting_figures(plan)
    expect.equal("3 of 5 wait, two for an examination and one for a same-member collision",
                 (fig["waiting"], fig["actionable"], fig["why"]), (3, 5, {"examine": 2, "same-member collision": 1}))
    expect("text that is no plan is not a plan", fn.parse_plan("⛔ stale checkout") is None)


def case_050_the_full_reading_runs_the_planner_and_keeps_it_for_the_brief_line(expect):
    w = _world()
    brief0 = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=_run(), brief=True)
    expect("before a full reading the waiting share is UNMEASURED and says to run the command",
           "run `python scripts/orchestrator/flow_numbers.py`" in brief0["waiting"][fn.UNMEASURED])
    full = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=_run())
    expect.equal("the full reading is 3 of 5 waiting", (full["waiting"]["waiting"], full["waiting"]["actionable"]), (3, 5))
    brief = fn.measure(7, NOW + dt.timedelta(hours=2), w["cdir"], w["work"], w["tele"], run=_run(plan="x"), brief=True)
    expect.equal("the brief reading is the kept one, two hours old, and ran no planner",
                 (brief["waiting"]["waiting"], brief["waiting"]["age_h"]), (3, 2.0))
    expect("the brief line carries all five figures", fn.brief_line(brief).count("·") == 4)


def case_060_the_planner_failing_is_unmeasured_with_its_last_line(expect):
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=_run(plan="⛔ stale checkout\n", plan_rc=2))
    expect("a refusing planner: UNMEASURED naming the exit code and its last line",
           "exit 2" in r["waiting"][fn.UNMEASURED] and "stale checkout" in r["waiting"][fn.UNMEASURED])
    no_git = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=lambda argv: (128, "fatal: bad ref") if argv[0] == "git" else (0, PLAN))
    expect("git failing: numbers 1 and 2 are UNMEASURED naming git",
           "git log" in no_git["landed_per_day"][fn.UNMEASURED] and fn.UNMEASURED in no_git["actionable_to_merged"])


def case_070_dollars_and_gate_minutes_per_landed_note_come_from_telemetry_and_the_landing_records(expect):
    w = _world()
    r = fn.measure(7, NOW, w["cdir"], w["work"], w["tele"], run=_run(), no_plan=True)
    usd, gate = r["per_landed_note"]["usd"], r["per_landed_note"]["gate_min"]
    expect.equal("42.50 dollars over two compiler notes; the one telemetry day of the window's eight", (usd["per_note"], usd["days_read"]),
                 (21.25, 1))
    expect.equal("a 600 second gate is 10 minutes over two compiler notes", gate["per_note"], 5.0)
    empty = scratch_dir("flow-numbers-empty-")
    expect("a window with no telemetry file is UNMEASURED", fn.UNMEASURED in fn.telemetry_cost(NOW - dt.timedelta(days=1), NOW, empty))
    w2 = _world(landing_gate=None)
    r2 = fn.measure(7, NOW, w2["cdir"], w2["work"], w2["tele"], run=_run(), no_plan=True)
    expect("landings with no gate figure are UNMEASURED, not 0 minutes", fn.UNMEASURED in r2["per_landed_note"]["gate_min"])
    expect("the text report prints the UNMEASURED reason", any("UNMEASURED (none of the 1" in l for l in fn.render(r2)))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
