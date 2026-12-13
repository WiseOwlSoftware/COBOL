#!/usr/bin/env python3
"""Cases of lane_health.py over planted train journals: a healthy lane prints one plain line; each figure past its
threshold prints ⛔ with the subject behind it, and MAIN RED and a held release (its case and evidence) always do; the two figures flow_numbers.py owns are read from its reading, never
computed; a branch being stamped is counted and is no stall, a stamp parked in the window is a stop, and the stamps'
faults are faults; a hand event is journaled only without the driver's actor mark.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_health/test_lane_health.py"""
from __future__ import annotations

import json
import os
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

lh = selftest_cases.subject(__file__)   # scripts/orchestrator/lane_health.py
import train_lane as tl  # noqa: E402
import train_state as ts  # noqa: E402

NOW = 1_797_000_000.0
RULES = {"red_rate_pct": 15, "wasted_pct": 20, "faults_24h": 0, "stalled_min": 30, "hand_24h": 2, "drift_stage_min": 6}


def _train(lane, tid, t, outcome="green", gate_class="GREEN", minutes=60.0, extra=()):
    jp = ts.journal_path(lane, tid)
    ts.append(jp, t, "planned", train=tid, members=[["b", "1" * 12]], base="b")
    ts.append(jp, t + 1, "built", subject=tid, branch=f"train-{tid}", worktree="w", head="h", base="b", merged=["b"], dropped={})
    ts.append(jp, t + 2, "gate-launched", subject=tid, **{"try": 1}, pid=1, launched=t + 2, worktree="w", head="h", members=["b"])
    ts.append(jp, t + 3, "gate-read", subject=tid, **{"class": gate_class}, detail="d", minutes=minutes, members=["b"])
    for k, (ev, fields) in enumerate(extra):
        ts.append(jp, t + 4 + k, ev, **fields)
    if outcome:
        ts.append(jp, t + 50, "finished", outcome=outcome, bisect_gates=0, red=None)


def _world(driver_age_s=60.0):
    cdir = scratch_dir("lane-health-")
    lane = cdir / "train-lane" / "mythos"
    (cdir / "landing-driver").mkdir(parents=True)
    (cdir / "landing-driver" / "run.json").write_text(
        json.dumps({"at": ts.now_iso(NOW - driver_age_s).replace("Z", "+00:00")}), encoding="utf-8", newline="\n")
    return cdir, lane


def case_010_a_healthy_lane_prints_one_plain_line(expect):
    cdir, lane = _world()
    for k in range(10):
        _train(lane, f"T{k}", NOW - 3600 * (k + 2))
    got = lh.lines(cdir, NOW, RULES)
    expect.equal("ten green trains: one line, no ⛔, its figures read from the journals",
                 (len(got), got[0].startswith("mythos 7d: 10 trains, 0 red (0 %) · wasted 0.0 of 10.0 gate-h"), "⛔" in got[0],
                  "driver ACT" in got[0]), (1, True, False, True))
    expect("the two figures flow_numbers.py owns print UNMEASURED with no reading of them, never a computed 0",
           "UNMEASURED trains with no outcome per 100 built" in got[0], got[0])
    (cdir / lh.FLOW_CACHE).write_text(json.dumps({"trains_no_outcome": {"per_100_built": 3.0}, "duplicate_work": {"notes": 0}}), encoding="utf-8", newline="\n")
    expect("with flow_numbers.py's reading they print its values",
           "3.0 trains with no outcome per 100 built · 0 notes on two branches" in lh.lines(cdir, NOW, RULES)[0])


def case_020_each_threshold_prints_its_stop_and_subject(expect):
    cdir, lane = _world()
    for k in range(4):
        _train(lane, f"G{k}", NOW - 3600 * (k + 2))
    _train(lane, "R1", NOW - 600 * 60, outcome="red", gate_class="RED", minutes=90)
    _train(lane, "R2", NOW - 500 * 60, outcome="red", gate_class="RED", minutes=90)
    _train(lane, "P1", NOW - 300 * 60, outcome=None, extra=[("fault", {"phase": "GREEN", "type": "TrainError", "text": "x"})] * 3
           + [("parked", {"phase": "GREEN", "type": "TrainError", "text": "x", "errors": []})])
    _train(lane, "H1", NOW - 200 * 60, outcome=None, gate_class="NONE",
           extra=[("held", {"until": NOW, "why": "w"}), ("gate-launched", {"subject": "H1", "try": 1, "pid": 1, "launched": NOW,
                                                                          "worktree": "w", "head": "h", "members": ["b"]}),
                  ("gate-read", {"subject": "H1", "class": "NONE", "detail": "d", "minutes": 1, "members": ["b"]}),
                  ("held", {"until": NOW + 3600, "why": "w"})])
    jp = ts.journal_path(lane, "S1")                                     # an open train sitting in GREEN for 90 min
    ts.append(jp, NOW - 100 * 60, "planned", train="S1", members=[["b", "1" * 12]], base="b")
    ts.append(jp, NOW - 90 * 60, "gate-read", subject="S1", **{"class": "GREEN"}, detail="d", minutes=0, members=["b"])
    for _ in range(3):
        lh.hand_event(cdir, "train.py release T", NOW - 60)
    line = lh.lines(cdir, NOW, RULES)[0]
    for label, part in (("red rate", "red rate 22 % > 15 %"), ("wasted share", "gate-hours not green"), ("faults", "3 fault(s) in 24 h"),
                        ("a parked train", "parked: P1"), ("a train held twice", "held twice: H1"),
                        ("a stalled train", "stalled 90 min: S1 in GREEN"), ("hand events", "3 hand events in 24 h")):
        expect(f"{label} past its threshold is named after the ⛔", line.startswith("⛔ ") and part in line, line)
    cdir2, lane2 = _world(driver_age_s=3600)
    jp = ts.journal_path(lane2, "S2")
    ts.append(jp, NOW - 100 * 60, "planned", train="S2", members=[["b", "1" * 12]], base="b")
    expect("a stopped driver while a train sits in a phase that acts is a stop",
           "driver STOPPED" in lh.lines(cdir2, NOW, RULES)[0] and "while S2 in PLANNED" in lh.lines(cdir2, NOW, RULES)[0])
    cdir3, lane3 = _world()
    _train(lane3, "G9", NOW - 7200)
    lh.coord.write_json(lane3 / lh.MAIN_RED, {"base": "abcdef123456789", "checks": ["Unit::T.Main"], "train": "R9"})
    line = lh.lines(cdir3, NOW, RULES)[0]
    expect("MAIN RED (the lane's main-red.json) is always a stop, named with its base and checks",
           line.startswith("⛔ ") and "MAIN RED at abcdef123456: Unit::T.Main" in line, line)


def case_025_the_planners_faults_and_an_unshelved_park_are_counted(expect):
    cdir, lane = _world()
    _train(lane, "G0", NOW - 3600)
    _train(lane, "P2", NOW - 9 * DAYS, outcome=None, extra=[("parked", {"phase": "RED", "type": "OSError", "text": "x",
                                                                       "errors": ["shelve: OSError: x"]})])
    for k in range(3):                                                  # the planner's faults, a day after the park
        ts.lane_event(lane, NOW - 60 * (k + 1), "reshelve-fault", train="P2", type="OSError", text="x")
    ts.lane_event(lane, NOW - 30, "plan-fault", type="TrainError", text="y")
    ts.lane_event(lane, NOW - 2 * 86400, "plan-fault", type="TrainError", text="old")
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("the lane journal's plan-fault and reshelve-fault events of the last 24 hours are faults, an older one is not",
           line.startswith("⛔ ") and "4 fault(s) in 24 h" in line, line)
    expect("a parked train whose report the planner still cannot shelve is named, however old its park",
           "parked and unshelved (its members stay carried): P2" in line, line)


DAYS = 86400.0


def _stamping(path, t, head, k):
    ts.append(path, t, "stamping", head=head, pid=7, answer=f"a-{k}.json", launched=t, report="r.md", **{"try": k})


def case_027_a_branch_being_stamped_is_no_stall_and_a_parked_stamp_is_a_stop(expect):
    cdir, lane = _world()
    _train(lane, "G0", NOW - 3600)
    _stamping(ts.stamp_path(lane, "b-stamping"), NOW - 300 * 60, "1" * 12, 1)
    line = lh.lines(cdir, NOW, RULES)[0]
    expect.equal("a branch whose stamp has run 300 minutes is counted stamping: no stall and no stop",
                 (line.startswith("⛔"), "· 1 stamping ·" in line, "stalled max 0 min" in line), (False, True, True))
    expect.equal("its figures name it with its try and its age", lh.account_health(cdir, "mythos", NOW).stamping,
                 ["b-stamping (try 1, 300 min)"])
    parked = ts.stamp_path(lane, "b/parked")
    for k in (1, 2):
        _stamping(parked, NOW - 900 + k, "2" * 12, k)
        ts.append(parked, NOW - 800 + k, "stamp-died", head="2" * 12, why="the stamp ended with no answer")
    ts.append(parked, NOW - 700, "fault", head="2" * 12, phase="stamp", type="OSError", text="x")
    ts.append(parked, NOW - 600, "parked", head="2" * 12, why="2 stamps started and none left it stamped", tries=2)
    old = ts.stamp_path(lane, "b-old")
    _stamping(old, NOW - 9 * DAYS, "3" * 12, 1)
    ts.append(old, NOW - 9 * DAYS + 60, "parked", head="3" * 12, why="x", tries=1)
    ts.lane_event(lane, NOW - 60, "stamp-fault", type="OSError", text="the reports could not be read")
    line = lh.lines(cdir, NOW, RULES)[0]
    expect.equal("a stamp the lane parked in the window is a stop naming its branch, one parked before it is not; a stamp "
                 "journal's fault and the lane journal's stamp-fault are faults of the 24 hours",
                 (line.startswith("⛔ "), "stamp parked: b/parked" in line, "b-old" in line, "2 fault(s) in 24 h" in line),
                 (True, True, False, True))
    cdir2, lane2 = _world(driver_age_s=3600)
    _stamping(ts.stamp_path(lane2, "b"), NOW - 120, "4" * 12, 1)
    line = lh.lines(cdir2, NOW, RULES)[0]
    expect("a stopped driver while a stamp runs is a stop: nobody reads the stamp back",
           line.startswith("⛔ ") and "driver STOPPED" in line and "while 1 stamping" in line, line)


def case_027_a_held_release_prints_its_case_and_evidence_and_is_no_stall(expect):
    """DESIGN-landing-pipeline.md sections 3.1 and 10: an open train waiting in GREEN for a defect that names a case its
    gate observed only the second time prints ⛔ with the case, both runs with their host readings and the members, and
    is not a stall however long it waits; the `unobserved` events of the window are counted on the line. A GREEN the
    lane has not held (no notice under `train_lane.held_key`: the base's control, or a case already filed) is no
    hold, and a stall when it sits."""
    cdir, lane = _world()
    _train(lane, "G1", NOW - 3600)
    _train(lane, "U1", NOW - 6 * 3600, extra=[("unobserved", {
        "subject": "U1", "case": "Old.Case", "members": ["b"], "lost": [{"run": "000001-x", "host": "no resource signature"}],
        "observed": {"run": "000002-x", "host": "no resource signature"}}), ("released", {"subject": "U1", "report": "r"})])
    jp = ts.journal_path(lane, "H2")                                     # open, GREEN for four hours, held
    ts.append(jp, NOW - 300 * 60, "planned", train="H2", members=[["b-a", "1" * 12], ["b-b", "2" * 12]], base="b")
    ts.append(jp, NOW - 300 * 60, "gate-read", subject="H2", **{"class": "NONE"}, detail="d", minutes=50, members=["b-a", "b-b"],
              run="000001-20261213T000000Z", host="no resource signature")
    ts.append(jp, NOW - 240 * 60, "gate-read", subject="H2", **{"class": "GREEN"}, detail="d", minutes=20, members=["b-a", "b-b"],
              run="000002-20261213T010000Z", host="no resource signature; peak commit 41.0 GiB", again=["N.Flaky.A"])
    ts.append(jp, NOW - 239 * 60, "unobserved", subject="H2", case="N.Flaky.A", members=["b-a", "b-b"],
              lost=[{"run": "000001-20261213T000000Z", "host": "no resource signature"}],
              observed={"run": "000002-20261213T010000Z", "host": "no resource signature; peak commit 41.0 GiB"})
    ts.append(jp, NOW - 239 * 60, "notified", key=lh.held_key(ts.fold(ts.read(jp))))
    jg = ts.journal_path(cdir / "train-lane" / "operator", "G2")         # GREEN for two hours, journaled, never held
    ts.append(jg, NOW - 121 * 60, "planned", train="G2", members=[["b-c", "3" * 12]], base="b")
    ts.append(jg, NOW - 120 * 60, "gate-read", subject="G2", **{"class": "GREEN"}, detail="d", minutes=20,
              members=["b-c"], run="000002-x", host="no resource signature", again=["N.Flaky.B"])
    ts.append(jg, NOW - 119 * 60, "unobserved", subject="G2", case="N.Flaky.B", members=["b-c"], lost=[],
              observed={"run": "000002-x", "host": "no resource signature"})
    line, other = lh.lines(cdir, NOW, RULES)
    expect("the held release is a stop naming the case, both runs with their host readings and the members",
           line.startswith("⛔ ") and "release HELD until a kb/Work defect names in `flaky_cases` H2: N.Flaky.A: not judged "
           "in 000001-20261213T000000Z (no resource signature); observed and passed in 000002-20261213T010000Z (no "
           "resource signature; peak commit 41.0 GiB); members b-a, b-b" in line, line)
    expect("four hours in GREEN waiting for its defect is no stall", "stalled" not in line.split(" — ")[1], line)
    expect("the window's `unobserved` events are counted: the held one and the released one", "· 2 unobserved ·" in line,
           line)
    expect("a GREEN the lane never held prints no hold, and two hours in GREEN unreleased is a stall",
           "release HELD" not in other and "stalled" in other and "G2 in GREEN" in other, other)


def _gated(lane, tid, t, timings):
    """A green train whose gate wrote a record with `timings`, read back into its gate-read as the train lane reads a
    record (train_lane.gate_checks)."""
    evidence = tl.gate_checks({"verdict": "GREEN — planted", "reasons": [], "timings": timings})
    jp = ts.journal_path(lane, tid)
    ts.append(jp, t, "planned", train=tid, members=[["b", "1" * 12]], base="b")
    ts.append(jp, t + 3, "gate-read", subject=tid, **{"class": "GREEN"}, detail="d", minutes=30.0, members=["b"],
              drift_stage_s=evidence["drift_stage_s"])
    ts.append(jp, t + 50, "finished", outcome="green", bisect_gates=0, red=None)


def case_028_the_drift_stage_s_median_wall_time_is_a_figure_and_a_stop_past_six_minutes(expect):
    """DESIGN-landing-pipeline.md sections 5.1 and 10: the median, over each account's window, of the drift stage's
    seconds its gates' records hold; ⛔ past `drift_stage_min` naming the gates past it; UNMEASURED with the reason."""
    cdir, lane = _world()
    for k, s in enumerate((280.0, 300.0, 335.0)):                       # median 300 s: 5.0 min
        _gated(lane, f"D{k}", NOW - 3600 * (k + 2), {"preflight_s": s + 2, "drift_stage_s": s})
    _gated(lane, "D9", NOW - 9 * DAYS, {"drift_stage_s": 900.0})       # before the window
    slow = cdir / "train-lane" / "operator"
    for k, s in enumerate((340.0, 400.0, 450.0)):                       # median 400 s: 6.7 min
        _gated(slow, f"E{k}", NOW - 3600 * (k + 2), {"drift_stage_s": s})
    spare = cdir / "train-lane" / "spare"
    _gated(spare, "F0", NOW - 7200, {"preflight_s": 3.1})               # its gate ran no drift stage
    _train(spare, "F1", NOW - 3600)                                     # a gate-read that carries no stage figure at all
    (cdir / "train-lane" / "quiet").mkdir()
    got = {ln.removeprefix("⛔ ").split(" ", 1)[0]: ln for ln in lh.lines(cdir, NOW, RULES)}
    expect.equal("a median at or under 6 minutes is a figure of the line and stops nothing; a gate before the window is "
                 "not one of its gates",
                 (got["mythos"].startswith("⛔"), "· drift stage median 5.0 min (3 gate(s)) ·" in got["mythos"]), (False, True))
    expect("a median past 6 minutes is a stop naming the gates past it, the slowest first, and no gate under it",
           got["operator"].startswith("⛔ ") and "drift stage median 6.7 min > 6 min: E2 7.5 min, E1 6.7 min" in got["operator"]
           and "E0" not in got["operator"], got["operator"])
    expect.equal("a window whose gates recorded no drift stage, and one with no gate, print it UNMEASURED with the reason "
                 "and stop nothing",
                 ("drift stage UNMEASURED (none of the window's 2 gate(s) recorded the stage)" in got["spare"],
                  "drift stage UNMEASURED (no gate in the window)" in got["quiet"], got["spare"][0], got["quiet"][0]),
                 (True, True, "s", "q"))
    many = lh.DriftStage(7, [(f"G{k}", 420.0 + 10 * k) for k in range(7)], 7.5)
    expect.equal("the stop names at most DRIFT_NAMED gates and counts the rest",
                 many.past(6), "drift stage median 7.5 min > 6 min: G6 8.0 min, G5 7.8 min, G4 7.7 min, G3 7.5 min, "
                               "G2 7.3 min and 2 more")
    expect.equal("the figures carry it", lh.drift_stage(cdir, "operator", NOW),
                 lh.DriftStage(3, [("E0", 340.0), ("E1", 400.0), ("E2", 450.0)], 6.7))


def case_030_a_hand_event_is_journaled_only_without_the_drivers_mark(expect):
    cdir = scratch_dir("lane-health-hand-")
    saved = os.environ.pop(lh.ACTOR_ENV, None)
    try:
        lh.hand_event(cdir, "land_lane.py rearm b", NOW)
        os.environ[lh.ACTOR_ENV] = "landing-driver"
        lh.hand_event(cdir, "train.py record T", NOW)
    finally:
        os.environ.pop(lh.ACTOR_ENV, None)
        if saved is not None:
            os.environ[lh.ACTOR_ENV] = saved
    rows = [json.loads(x) for x in (cdir / lh.HAND).read_text(encoding="utf-8").splitlines()]
    expect.equal("the hand verb is journaled; the driver's own run of a verb is not",
                 [r["command"] for r in rows], ["land_lane.py rearm b"])
    expect.equal("and counted in the last 24 hours", lh.hand_count(cdir, NOW + 60), 1)


def _stamp(t):
    """The id the retired lane gave a train built at `t`: the stamp of its build."""
    return ts.now_iso(t).replace("-", "").replace(":", "")


def _retired(cdir, lane, rows):
    """Plant the lane's retired record and nothing else: a `built` line per (id, outcome, gate class, minutes), its
    `finished` line when it has an outcome, and its gate log, written `minutes` after the run's stamp."""
    lm = lh.lane_measure
    lane.mkdir(parents=True, exist_ok=True)
    logs = cdir / lm.LOGS
    logs.mkdir(exist_ok=True)
    history = [{"event": "build-failed", "train": _stamp(NOW - 7200), "why": "no member merged: nothing to build"}]
    for tid, outcome, cls, minutes in rows:
        history.append({"event": "built", "train": tid, "members": ["b"]})
        if outcome:
            history.append({"event": "finished", "train": tid, "outcome": outcome})
        log = logs / f"train-lane-{tid}-gate1.log"
        log.write_text(f"run directory w/TestResults/build-local/000001-{tid}\n{lm.VERDICT} {cls} — x ===\n",
                       encoding="utf-8", newline="\n")
        os.utime(log, (lm.stamp(tid) + minutes * 60, lm.stamp(tid) + minutes * 60))
    (lane / lm.LEGACY_HISTORY).write_text("".join(json.dumps(r) + "\n" for r in history), encoding="utf-8", newline="\n")


def case_040_the_trains_older_than_the_journals_are_trains_of_the_window(expect):
    cdir, lane = _world()
    green1, red, green2 = (_stamp(NOW - 3600 * k) for k in (30, 20, 10))
    _retired(cdir, lane, [(green1, "green", "GREEN", 60.0), (red, "red", "RED", 30.0), (green2, "green", "GREEN", 60.0),
                          (_stamp(NOW - 9 * DAYS), "red", "RED", 90.0)])
    expect("the replayed lane has no journal: its trains are named by its retired record alone", not ts.journals(lane))
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("a lane that ran three trains in the window, one red, prints them and stops on its red rate, never 0 trains; "
           "the train older than the window and the record that built nothing are not counted",
           line.startswith("⛔ mythos 7d: 3 trains, 1 red (33 %) · wasted 0.5 of 2.5 gate-h (20 %)")
           and "red rate 33 % > 15 %" in line, line)
    _train(lane, red, lh.lane_measure.stamp(red))                        # the same train, with a journal that ends green
    _train(lane, "J1", NOW - 3600)
    h = lh.account_health(cdir, "mythos", NOW)
    expect.equal("a train with a journal is read from its journal alone, and the two forms add up: no train is counted twice",
                 (h.trains, h.red, round(h.gate_min), round(h.wasted_min)), (4, 0, 240, 0))
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("and the lane inside every threshold prints one plain line",
           line.startswith("mythos 7d: 4 trains, 0 red (0 %) · wasted 0.0 of 4.0 gate-h"), line)
    cdir2, lane2 = _world()
    _retired(cdir2, lane2, [(_stamp(NOW - 9 * DAYS), "red", "RED", 90.0)])
    os.utime(lane2 / lh.lane_measure.LEGACY_HISTORY, (NOW - 8 * DAYS, NOW - 8 * DAYS))
    reads, real = [], lh.lane_measure.trains
    lh.lane_measure.trains = lambda *a: reads.append(a) or real(*a)
    try:
        got = lh.retired_trains(cdir2, "mythos", NOW - 7 * DAYS)
    finally:
        lh.lane_measure.trains = real
    expect.equal("a retired record last written before the window names no train of it, and no log is read to learn so",
                 (got, reads), ([], []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
