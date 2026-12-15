#!/usr/bin/env python3
"""Cases of lane_health.py over planted train journals: a healthy lane prints one plain line; each figure past its
threshold prints ⛔ with the subject behind it, and MAIN RED (with who has it: the lane's finisher job for main, its
state and its age against its deadline, or the turn-back rule that parked its fix) and a held release (its case and
evidence) always do; the
two figures flow_numbers.py owns are asked of it over what its writers write (the train journals, the duplicate-work
reading its `duplicate_reading` keeps) and never computed here, and one it cannot measure prints its reason; a branch
being stamped is counted and is no stall, a stamp parked in the window is a stop, and the stamps' faults are faults;
the drift stage's median is a figure and a stop past its threshold; a hand event is journaled only without the
driver's actor mark; the driver figure is each lane's own, and a lane nobody drives stops the line while it has work,
a stamp that runs among it, one subject with its branch's survey row (the fix of `main` among them, beside the MAIN
RED stop that names who has it); the line names the one command that registers
the host's task while it is not registered; a train the driver's OBSERVE holds prints as held, never as stalled or a
fault, and a held release under that hold still prints ⛔ with its case; a lease stolen in the last 24 hours prints a
line of its own, with its holder and its taker, and a hand take of a lease is counted; beside an OBSERVE hold, a stamp
parked, a stamp that runs and a stolen lease, every figure and every stop prints once; the owner's grant in force
ends a lane's line, read from its record with no driver running, and a grants file that cannot be read stops the
line.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/lane_health/test_lane_health.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import json
import os
import subprocess
import sys

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

lh = selftest_cases.subject(__file__)   # scripts/orchestrator/lane_health.py
import flow_numbers as fn  # noqa: E402
import jobs  # noqa: E402
from pipeline import quota  # noqa: E402  (the words of an OBSERVE for the quota)
import train_lane as tl  # noqa: E402
import train_state as ts  # noqa: E402

NOW = 1_797_000_000.0
END = dt.datetime.fromtimestamp(NOW, dt.timezone.utc)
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
        ts.append(jp, t + 50, "finished", outcome=outcome, red=None)


#: No process has this id (detached.py's own self-test reads it dead).
DEAD_PID = 2 ** 22 + 12345


def _run(cdir, age_s=60.0, pid=None, lanes=None, older=False):
    """The landing driver's run record (landing_driver.write_run) of a driver that is this test's process (`pid`
    None), last written `age_s` before NOW, with each lane's plan (`lanes`; default the mythos lane acting), or none at
    all (`older`: a driver older than this code). Its start comes from the process's own start time, never the wall
    clock (the gate shifts the clock: self_test_clock.py)."""
    born = lh.coord.process_start_time(os.getpid()) or dt.datetime.now(dt.timezone.utc)
    rec = {"pid": os.getpid() if pid is None else pid, "started": (born + dt.timedelta(seconds=1)).isoformat(),
           "at": ts.now_iso(NOW - age_s).replace("Z", "+00:00"), "lane": None, "step": None,
           **({} if older else {"lanes": {"mythos": {"mode": "ACT"}} if lanes is None else lanes})}
    (cdir / "landing-driver").mkdir(parents=True, exist_ok=True)
    (cdir / "landing-driver" / "run.json").write_text(json.dumps(rec), encoding="utf-8", newline="\n")


def _world(driver_age_s=60.0):
    cdir = scratch_dir("lane-health-")
    lane = cdir / "train-lane" / "mythos"
    _run(cdir, driver_age_s)
    return cdir, lane


def _no_git(argv):
    raise AssertionError(f"this world asks no git: {argv}")


def _unmerged(branch, head):
    """The merge time `duplicate_reading` is handed in place of git's: no branch of this world has merged."""
    return None


def _keep_duplicates(cdir, at, reports=()):
    """The duplicate-work reading kept the way its owner keeps it: `flow_numbers.duplicate_reading` over the DONE
    fix-lane reports planted in the reports directory (`reports`: file name, branch, write time; the note a report
    carries is the lead its name gives), taken at `at`, with no git."""
    root = lh.coord.reports_dir(str(cdir))
    root.mkdir(parents=True, exist_ok=True)
    for name, branch, written in reports:
        path = root / name
        path.write_text(f"DONE\n**Status:** DONE.\n**account:** `operator`\n**Branch:** {branch} (pushed). **Head:** {'a' * 40}\n\n"
                        f"## {name.split('-')[1]} (landed)\n", encoding="utf-8", newline="\n")
        os.utime(path, (written, written))
    when = dt.datetime.fromtimestamp(at, dt.timezone.utc)
    return fn.duplicate_reading(cdir, when - dt.timedelta(days=7), when, ["PB1", "PB2"], _no_git, _unmerged, False)


def case_010_a_healthy_lane_prints_one_plain_line(expect):
    cdir, lane = _world()
    for k in range(10):
        _train(lane, f"T{k}", NOW - 3600 * (k + 2))
    got = lh.lines(cdir, NOW, RULES)
    expect.equal("ten green trains: one line, no ⛔, its figures read from the journals",
                 (len(got), got[0].startswith("mythos 7d: 10 trains, 0 red (0 %) · wasted 0.0 of 10.0 gate-h"), "⛔" in got[0],
                  "driver ACT" in got[0]), (1, True, False, True))
    expect("the trains with no outcome are asked of flow_numbers.py over the same journals: ten finished trains are 0.0 per 100 built",
           "· 0.0 trains with no outcome per 100 built ·" in got[0], got[0])
    why = fn.kept_duplicates(cdir, END)[fn.UNMEASURED]
    expect("a duplicate-work reading nobody has kept prints its owner's reason, never a bare UNMEASURED and never a computed 0",
           f"notes on two branches UNMEASURED ({why}) · driver ACT" in got[0], got[0])
    _keep_duplicates(cdir, NOW - 3 * 3600)
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("the reading its owner kept prints its count and its age, and the line stays plain",
           "· 0.0 trains with no outcome per 100 built · 0 notes on two branches (3 h old) · driver ACT" in line
           and "⛔" not in line, line)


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
    saved = os.environ.pop(lh.ACTOR_ENV, None)      # the loop's own sessions run with the driver's mark: a hand event is one without it
    try:
        for _ in range(3):
            lh.hand_event(cdir, "train.py release T", NOW - 60)
    finally:
        if saved is not None:
            os.environ[lh.ACTOR_ENV] = saved
    line = lh.lines(cdir, NOW, RULES)[0]
    for label, part in (("red rate", "red rate 22 % > 15 %"), ("wasted share", "gate-hours not green"), ("faults", "3 fault(s) in 24 h"),
                        ("a parked train", "parked: P1"), ("a train held twice", "held twice: H1"),
                        ("a stalled train", "stalled 90 min: S1 in GREEN"), ("hand events", "3 hand events in 24 h")):
        expect(f"{label} past its threshold is named after the ⛔", line.startswith("⛔ ") and part in line, line)
    expect("the flow figure beside the stops is its owner's count over the same journals: the parked train is the one of "
           "seven built without an outcome (the held one is in flight, the one never built is no train built)",
           "14.3 trains with no outcome per 100 built" in line, line)
    cdir2, lane2 = _world(driver_age_s=3600)
    jp = ts.journal_path(lane2, "S2")
    ts.append(jp, NOW - 100 * 60, "planned", train="S2", members=[["b", "1" * 12]], base="b")
    line = lh.lines(cdir2, NOW, RULES)[0]
    expect("a live driver that has written no record for longer than its longest silence is not running, a stop while "
           "a train of the lane is open", line.startswith("⛔ ") and "has written no run record for 60 min) while 1 "
           "subject(s) of this lane are not terminal: train S2 in PLANNED" in line, line)
    cdir3, lane3 = _world()
    _train(lane3, "G9", NOW - 7200)
    lh.coord.write_json(lane3 / lh.MAIN_RED, {"base": "abcdef123456789", "checks": ["Unit::T.Main"], "train": "R9"})
    line = lh.lines(cdir3, NOW, RULES)[0]
    expect("MAIN RED (the lane's main-red.json) is always a stop, named with its base and checks",
           line.startswith("⛔ ") and "MAIN RED at abcdef123456: Unit::T.Main" in line, line)


def case_022_main_red_names_the_job_that_has_it_its_state_and_its_age(expect):
    cdir, lane = _world()
    _train(lane, "G9", NOW - 7200)
    base = "abcdef123456789"
    lh.coord.write_json(lane / lh.MAIN_RED, {"base": base, "checks": ["Unit::T.Main"], "train": "R9"})
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("no job has it yet: the stop says the fix is the one train, and that the review lane starts its job",
           "MAIN RED at abcdef123456: Unit::T.Main (no train is planned but its fix; START: no job has it" in line, line)
    jid, branch = jobs.main_id(base), jobs.main_branch(base)
    # The job's runner stands (jobs.runner_stands): a running Python whose command line names the job.
    runner = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(600)", jid])
    try:
        job = jobs.Job(jid, branch, jobs.MAIN, NOW - 1800, NOW - 60, worktree="wt", branch=branch, pid=runner.pid,
                       argv=["claude"], deadline_min=240, account="mythos")
        jobs.save(cdir, job)
        line = lh.lines(cdir, NOW, RULES)[0]
        expect("its job alive: the stop names the job, its state and its age against its deadline (the job record's)",
               f"WAIT: job {jid} (main) is alive, 30 min old, its deadline 240 min a start" in line, line)
        jobs.save(cdir, dataclasses.replace(job, outcome="BLOCKED", why="the check needs a decision"))
        line = lh.lines(cdir, NOW, RULES)[0]
        expect("its job parked: the stop names the parked job, and the red is the account's again",
               line.startswith("⛔ ") and f"PARKED: job {jid} (main) ended BLOCKED (the check needs a decision): the red is "
               "the account's again" in line, line)
        jobs.save(cdir, dataclasses.replace(job, account="operator"))
        line = lh.lines(cdir, NOW, RULES)[0]
        expect("the other account's job: the stop names it as theirs, and this lane starts none",
               f"THEIRS: account operator's job has it: job {jid} (main) is alive" in line, line)
        import land_lane
        import reports
        tip = "c" * 40
        jobs.save(cdir, dataclasses.replace(job, outcome="DONE", closed=tip))
        jobs.save(cdir, jobs.Job(jobs.turn_back_id(branch, tip, 1), branch, jobs.TURN_BACK, NOW - 900, NOW - 600,
                                 worktree="wt", branch=branch, pid=1, outcome="DONE", closed=tip, argv=["claude"],
                                 account="mythos"))
        land_lane.lane_dir(cdir).mkdir(parents=True, exist_ok=True)
        lh.coord.write_json(land_lane.survey_path(cdir, "mythos"), {"at": "2026-12-01T10:00:00+00:00", "rows": [
            {"name": branch, "state": "DECISION", "foreign": "", "turned_back": reports.GATE_RED, "report_head": tip,
             "turn_backs": 2}]})
        line = lh.lines(cdir, NOW, RULES)[0]
        expect("its fix's turn-back finisher returned DONE at the same head and a train turned it back again: the stop reads "
               "the turn-back rule's PARKED from the lane's survey, the red the account's again, never RIDES",
               f"PARKED: {branch} was turned back under `{reports.GATE_RED}`" in line
               and "the red is the account's again" in line, line)
    finally:
        runner.kill()
        runner.wait()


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
    expect.equal("its figures name it, by its branch, with its try and its age",
                 lh.account_health(cdir, "mythos", NOW).stamping, {"b-stamping": "b-stamping (try 1, 300 min)"})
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
    retired = ts.stamp_path(lane, "b-retired")
    raw = [("stamping", {"pid": 7, "answer": "r-1.json", "launched": NOW - 500, "report": "r.md", "try": 1}),
           ("stamp-unattributed", {"verdict": "UNATTRIBUTED", "why": "not shown to be the branch's"}),
           ("parked", {"why": "the red is not shown to be the branch's", "tries": 1}), ("notified", {"key": "parked"})]
    retired.write_text("".join(json.dumps({"seq": i, "at": "2026-01-01T00:00:00Z", "t": NOW - 500 + 100 * i,
                                           "event": e, "head": "5" * 40, **f}) + "\n"
                               for i, (e, f) in enumerate(raw)), encoding="utf-8", newline="\n")
    h = lh.account_health(cdir, "mythos", NOW)
    expect.equal("a round parked in the window on a RETIRED answer (train_state.RETIRED) is reopened, the lane's work "
                 "again: no stop and no stamp running; the round parked beside it still is one",
                 ("b-retired" in h.stamp_parked, "b-retired" in h.stamping, "b/parked" in h.stamp_parked,
                  "b-retired" in lh.lines(cdir, NOW, RULES)[0]),
                 (False, False, True, False))
    cdir2, lane2 = _world(driver_age_s=3600)
    _stamping(ts.stamp_path(lane2, "b"), NOW - 120, "4" * 12, 1)
    line = lh.lines(cdir2, NOW, RULES)[0]
    expect("a driver not running while a stamp runs is a stop naming the stamp: nobody reads it back",
           line.startswith("⛔ ") and f"driver NOT RUNNING (pid {os.getpid()} has written no run record for 60 min) while 1 "
           "subject(s) of this lane are not terminal: stamp b (try 1, 2 min)" in line, line)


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
    ts.append(jp, t + 50, "finished", outcome="green", red=None)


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
    """Plant the lane's retired record and nothing else, each line stamped `at` as the retired lane wrote it: a `built`
    line per (id, outcome, gate class, minutes), its `finished` line when it has an outcome, and its gate log, written
    `minutes` after the run's stamp."""
    lm = lh.lane_measure
    lane.mkdir(parents=True, exist_ok=True)
    logs = cdir / lm.LOGS
    logs.mkdir(exist_ok=True)
    history = [{"at": ts.now_iso(NOW - 7200), "event": "build-failed", "train": _stamp(NOW - 7200),
                "why": "no member merged: nothing to build"}]
    for tid, outcome, cls, minutes in rows:
        history.append({"at": ts.now_iso(lm.stamp(tid)), "event": "built", "train": tid, "members": ["b"]})
        if outcome:
            history.append({"at": ts.now_iso(lm.stamp(tid) + minutes * 60), "event": "finished", "train": tid,
                            "outcome": outcome})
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


def _survey(cdir, lane, *rows, foreign=""):
    """The lane's own survey (land_lane.survey_path): one row per (branch, state)."""
    import land_lane
    land_lane.lane_dir(cdir).mkdir(parents=True, exist_ok=True)
    rec = lh.coord.read_json(land_lane.survey_path(cdir, lane), None) or {"at": "2026-12-01T10:00:00+00:00", "rows": []}
    rec["rows"] += [{"name": n, "state": s, "foreign": foreign} for n, s in rows]
    lh.coord.write_json(land_lane.survey_path(cdir, lane), rec)


def _line(cdir, lane):
    return next(x for x in lh.lines(cdir, NOW, RULES) if x.lstrip("⛔ ").startswith(f"{lane} 7d:"))


def case_050_the_driver_figure_is_per_lane_and_stops_the_line_while_a_lane_nobody_drives_has_work(expect):
    """Section 9.4 decision 6: each lane's line names the driver as that lane sees it (ACT, OBSERVE with its cause and
    why, or NOT RUNNING and why); a driver that is not running, or a lane that observes for any cause but a stop, prints
    ⛔ while any subject of the lane is not terminal (an open train, or a row of its own survey in a state that is not)."""
    import landing_driver as ld
    cdir = scratch_dir("lane-health-driver-")
    _survey(cdir, "operator", ("o1", "WAITING FOR REVIEW"), ("o2", "LANDED"))
    _survey(cdir, "operator", ("x1", "IN FLIGHT"), foreign="OTHER ACCOUNT")
    _survey(cdir, "mythos", ("m1", "LANDED"))
    expect.equal("a lane with a survey and no train journal has a line; with no run record both lanes read NOT RUNNING",
                 [(x.startswith("⛔ "), x.lstrip("⛔ ").split(" 7d:")[0], "driver NOT RUNNING (no run record)" in x)
                  for x in lh.lines(cdir, NOW, RULES)], [(False, "mythos", True), (True, "operator", True)])
    expect.equal("the lane with a waiting row of its own stops on it; the other account's row and a landed one are no "
                 "subjects (the subject list is compared whole: the line also names the scratch directory, whose random "
                 "name can hold any branch's letters)",
                 _line(cdir, "operator").split("are not terminal: ", 1)[-1], "o1 WAITING FOR REVIEW")
    held = {"mode": ld.OBSERVE, "cause": ld.QUOTA,
             "why": f"account2's quota is above the line (hold-day; {quota.NO_GRANT})"}
    _run(cdir, lanes={"operator": held, "mythos": {"mode": ld.ACT}})
    expect("a lane that observes on its quota stops on its waiting row, naming the cause and why",
           _line(cdir, "operator").startswith("⛔ ") and "driver OBSERVE (quota: account2's quota is above the line "
           "(hold-day; no owner's grant in force)) while 1 subject(s)" in _line(cdir, "operator"), _line(cdir, "operator"))
    expect("the lane that acts prints a plain line", _line(cdir, "mythos").startswith("mythos 7d:")
           and _line(cdir, "mythos").endswith("driver ACT"), _line(cdir, "mythos"))
    _run(cdir, lanes={"operator": {"mode": ld.OBSERVE, "cause": ld.STOP, "why": "STOP (the owner)"}, "mythos": {"mode": ld.ACT}})
    expect("a lane stopped on purpose is no alarm, however much waits", not _line(cdir, "operator").startswith("⛔")
           and _line(cdir, "operator").endswith("driver OBSERVE (stop: STOP (the owner))"), _line(cdir, "operator"))
    _run(cdir, lanes={"mythos": {"mode": ld.ACT}})
    expect("a driver that does not serve the lane is not running for it",
           "driver NOT RUNNING (the driver, pid" in _line(cdir, "operator") and "does not serve this lane) while" in
           _line(cdir, "operator"), _line(cdir, "operator"))
    _run(cdir, older=True)
    expect("a live driver older than this code (its run record names no lanes) is named, with what ends it",
           f"driver NOT RUNNING (pid {os.getpid()} is a driver older than this code" in _line(cdir, "operator")
           and f"ending pid {os.getpid()} ends it now" in _line(cdir, "operator"), _line(cdir, "operator"))
    _run(cdir, pid=DEAD_PID, lanes={"operator": {"mode": ld.ACT}, "mythos": {"mode": ld.ACT}})
    expect("a run record whose process has ended is a driver not running, read from the process, never the record's age",
           f"driver NOT RUNNING (its process, pid {DEAD_PID}, has ended) while" in _line(cdir, "operator"),
           _line(cdir, "operator"))
    for age, want in ((lh.driver_stale_s() - 60, "driver ACT"), (lh.driver_stale_s() + 60, "has written no run record")):
        _run(cdir, age_s=age, lanes={"operator": {"mode": ld.ACT}, "mythos": {"mode": ld.ACT}})
        expect(f"a live driver silent for {age} s: {want} (its longest silence is a step, an idle wait and a hand-over)",
               want in _line(cdir, "operator"), _line(cdir, "operator"))
    _survey(cdir, "operator", *((f"w{k}", "IN FLIGHT") for k in range(4)))
    _run(cdir, pid=DEAD_PID)
    expect("more waiting subjects than it names are counted",
           "while 5 subject(s) of this lane are not terminal: o1 WAITING FOR REVIEW, w0 IN FLIGHT, w1 IN FLIGHT and 2 more"
           in _line(cdir, "operator"), _line(cdir, "operator"))
    expect("a lane whose subjects are all terminal prints no ⛔ even with no driver",
           not _line(cdir, "mythos").startswith("⛔") and "driver NOT RUNNING" in _line(cdir, "mythos"), _line(cdir, "mythos"))
    lane = cdir / "train-lane" / "mythos"
    ts.append(ts.journal_path(lane, "S9"), NOW - 9 * DAYS, "planned", train="S9", members=[["b", "1" * 12]], base="b")
    expect("an open train is a subject however old", "while 1 subject(s) of this lane are not terminal: train S9 in "
           "PLANNED" in _line(cdir, "mythos"), _line(cdir, "mythos"))


def case_051_a_branch_being_stamped_is_one_subject_of_the_drivers_stop(expect):
    """Section 10: a subject is one branch. While the driver does not run, a branch whose stamp runs is a subject of the
    stop, and the survey reads the same branch READY: the stamp's entry stands for its row (it says more), so the stop
    counts and names the branch once beside the lane's other waiting row. A driver that reads the stamp back makes the
    stamp no subject, and the branch is named by its row."""
    import landing_driver as ld
    cdir = scratch_dir("lane-health-one-subject-")
    _stamping(ts.stamp_path(cdir / "train-lane" / "mythos", "b"), NOW - 120, "4" * 12, 1)
    _survey(cdir, "mythos", ("b", "READY"), ("o1", "WAITING FOR REVIEW"))
    window = fn.train_figures(cdir, END - dt.timedelta(days=lh.WINDOW_DAYS), END)
    flow = (f"trains with no outcome per 100 built {fn.why_unmeasured(window)} · notes on two branches "
            f"{fn.why_unmeasured(fn.kept_duplicates(cdir, END))}")
    figures = ("mythos 7d: 0 trains, 0 red (0 %) · wasted 0.0 of 0.0 gate-h (0 %) · 0 unobserved · 0 faults 24h, 0 parked · "
               "drift stage UNMEASURED (no gate in the window) · 0 hand · stalled max 0 min · 0 bounce(s) open · 1 stamping · "
               f"{flow} · driver ")
    expect.equal("no driver runs: b, being stamped and READY in the survey, is one subject, named by its stamp; the stop "
                 "names 2 subjects", lh.lines(cdir, NOW, RULES),
                 [f"⛔ {figures}NOT RUNNING (no run record) — driver NOT RUNNING (no run record) while 2 subject(s) of this "
                  "lane are not terminal: stamp b (try 1, 2 min), o1 WAITING FOR REVIEW"])
    held = {"mode": ld.OBSERVE, "cause": ld.QUOTA, "why": "the quota is above the line"}
    _run(cdir, lanes={"mythos": held})
    expect.equal("a driver that observes on its quota reads the stamp back: the stamp is no subject, and b is named by its "
                 "survey row", lh.lines(cdir, NOW, RULES),
                 [f"⛔ {figures}OBSERVE (quota: the quota is above the line) — driver OBSERVE (quota: the quota is above the "
                  "line) while 2 subject(s) of this lane are not terminal: b READY, o1 WAITING FOR REVIEW"])


def case_052_main_red_and_the_drivers_stop_each_name_the_fix_once(expect):
    """Sections 4.1 and 10 together: while no driver runs, the fix of `main`, closed by its job, READY in the survey and
    being stamped, is one subject of the driver's stop, named once by its stamp; the MAIN RED stop beside it is a stop
    of its own, which names who has the red: the job and the branch its fix rides."""
    cdir = scratch_dir("lane-health-main-red-one-subject-")
    lane = cdir / "train-lane" / "mythos"
    base, tip = "abcdef123456789", "c" * 40
    jid, branch = jobs.main_id(base), jobs.main_branch(base)
    _stamping(ts.stamp_path(lane, branch), NOW - 120, "4" * 12, 1)
    _survey(cdir, "mythos", (branch, "READY"))
    lh.coord.write_json(lane / lh.MAIN_RED, {"base": base, "checks": ["Unit::T.Main"], "train": "R9"})
    jobs.save(cdir, jobs.Job(jid, branch, jobs.MAIN, NOW - 3600, NOW - 1800, worktree="wt", branch=branch, pid=1,
                             outcome="DONE", closed=tip, argv=["claude"], account="mythos"))
    window = fn.train_figures(cdir, END - dt.timedelta(days=lh.WINDOW_DAYS), END)
    flow = (f"trains with no outcome per 100 built {fn.why_unmeasured(window)} · notes on two branches "
            f"{fn.why_unmeasured(fn.kept_duplicates(cdir, END))}")
    figures = ("mythos 7d: 0 trains, 0 red (0 %) · wasted 0.0 of 0.0 gate-h (0 %) · 0 unobserved · 0 faults 24h, 0 parked · "
               "drift stage UNMEASURED (no gate in the window) · 0 hand · stalled max 0 min · 0 bounce(s) open · 1 stamping · "
               f"{flow} · driver ")
    expect.equal("the MAIN RED stop names the job and the branch its fix rides; the driver's stop counts the fix being "
                 "stamped and READY as one subject and names it once, by its stamp", lh.lines(cdir, NOW, RULES),
                 [f"⛔ {figures}NOT RUNNING (no run record) — MAIN RED at abcdef123456: Unit::T.Main (no train is planned "
                  f"but its fix; RIDES: job {jid} (main) is closed at cccccccccccc: {branch} rides the train the lane plans "
                  f"for it alone); driver NOT RUNNING (no run record) while 1 subject(s) of this lane are not terminal: "
                  f"stamp {branch} (try 1, 2 min)"])


#: The lease journal's recorded steal (`<coord>/landing/leases.jsonl`, 2026-12-13T06:35:19Z): in the worktree of train
#: 20261213T002418Z, a gate took over the lease of the gate before it, whose process had died holding it.
STOLEN = {"at": "2026-12-13T06:35:19+00:00", "event": "lease-stolen",
          "worktree": "E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z", "lease": "L-2e363db45aa2", "kind": "gate",
          "holder": "gate E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z (pid 136800, since 2026-12-12 22:35:19, run "
                    "E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z\\TestResults\\build-local\\000005-20261213T063518Z)",
          "stale": "a gate lease L-4f77bc62204b held by gate E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z (pid 65260, "
                   "since 2026-12-12 22:34:22, run E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z\\TestResults\\"
                   "build-local\\000004-20261213T063419Z) since 2026-12-13T06:34:22+00:00 (a gate run)"}


def case_060_a_stolen_lease_prints_its_holder_and_its_taker(expect):
    """Section 10: the lease journal's steals of the last 24 hours print one line of their own after the accounts', ⛔,
    each with its holder (the stale lease) and its taker, the hand takes counted; none stolen, no line. Beside a train
    the driver's OBSERVE holds, a stamp that runs, a stamp parked and the drift stage's median, every figure and every
    stop mark prints once: the stamp that runs is a plain figure while the driver observes (it reads the stamp back), and
    beside a driver that is not running at all it joins the held train in the driver's one stop."""
    import landing_driver as ld
    at = lh.event_time(STOLEN)
    now = at + 3600
    cdir, lane = _world()
    _run(cdir, age_s=NOW - (now - 60), lanes={"mythos": {"mode": ld.OBSERVE, "cause": ld.STOP, "why": "the loop's STOP"}})
    _train(lane, "G0", now - 7200)
    _gated(lane, "D0", now - 3 * 3600, {"preflight_s": 302.0, "drift_stage_s": 300.0})
    jp = ts.journal_path(lane, "O3")      # its gate launched 70 min ago, held by OBSERVE for the last 50
    ts.append(jp, now - 80 * 60, "planned", train="O3", members=[["c", "3" * 12]], base="b")
    ts.append(jp, now - 70 * 60, "gate-launched", subject="O3", **{"try": 1}, pid=1, launched=now - 70 * 60, worktree="w",
              head="h", members=["c"])
    ts.append(jp, now - 50 * 60, "held", cause=ts.OBSERVE, why="the loop's STOP")
    _stamping(ts.stamp_path(lane, "b-stamping"), now - 20 * 60, "4" * 12, 1)
    parked = ts.stamp_path(lane, "b/parked")
    for k in (1, 2):
        _stamping(parked, now - 900 + 2 * k, "2" * 12, k)
        ts.append(parked, now - 899 + 2 * k, "stamp-died", head="2" * 12, why="the stamp ended with no answer")
    ts.append(parked, now - 600, "parked", head="2" * 12, why="2 stamps started and none left it stamped", tries=2)
    unkept = fn.why_unmeasured(fn.kept_duplicates(cdir, dt.datetime.fromtimestamp(now, dt.timezone.utc)))
    figures = ("mythos 7d: 3 trains, 0 red (0 %) · wasted 0.0 of 1.5 gate-h (0 %) · 0 unobserved · 0 faults 24h, 0 parked · "
               "drift stage median 5.0 min (1 gate(s)) · 0 hand · stalled max 0 min · held O3 in GATING 50 min (the loop's "
               "STOP) · 0 bounce(s) open · 1 stamping · 0.0 trains with no outcome per 100 built · notes on two branches "
               f"{unkept} · driver ")
    account = f"⛔ {figures}OBSERVE (stop: the loop's STOP) — stamp parked: b/parked"
    expect.equal("no lease journal: the account's line alone", lh.lines(cdir, now, RULES), [account])
    hand = {"at": "2026-12-13T07:00:00+00:00", "event": "hand", "worktree": "E:\\COBOL\\.claude\\worktrees\\x",
            "hand": True, "verb": "worktree_lease.py take", "lease": "L-1", "why": "a look"}
    (cdir / lh.LEASES).parent.mkdir(parents=True, exist_ok=True)
    (cdir / lh.LEASES).write_text(json.dumps(hand) + "\n", encoding="utf-8", newline="\n")
    expect.equal("hand takes and nothing stolen: no lease line", lh.lines(cdir, now, RULES), [account])
    (cdir / lh.LEASES).write_text(json.dumps(STOLEN) + "\n" + json.dumps(hand) + "\n", encoding="utf-8", newline="\n")
    expect.equal("the recorded steal: one more line, ⛔, counting it and the hand take, naming the worktree, the dead "
                 "gate's lease it took over and the gate that took it",
                 lh.lines(cdir, now, RULES),
                 [account, "⛔ leases 24h: 1 stolen, 1 hand take(s) — train-20261213T002418Z: a gate lease L-4f77bc62204b "
                           "held by gate E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z (pid 65260, since 2026-12-12 "
                           "22:34:22, run E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z\\TestResults\\build-local\\"
                           "000004-20261213T063419Z) since 2026-12-13T06:34:22+00:00 (a gate run) → taken by a gate lease "
                           "L-2e363db45aa2 held by gate E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z (pid 136800, "
                           "since 2026-12-12 22:35:19, run E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z\\TestResults"
                           "\\build-local\\000005-20261213T063518Z)"])
    expect.equal("a day later it is out of the window: no lease line", len(lh.lines(cdir, at + 2 * DAYS, RULES)), 1)
    _run(cdir, age_s=NOW - (now - 3600), lanes={"mythos": {"mode": ld.ACT}})
    stopped = f"NOT RUNNING (pid {os.getpid()} has written no run record for 60 min)"
    expect.equal("a driver not running at all: the held train and the stamp that runs make its one stop",
                 lh.lines(cdir, now, RULES)[0],
                 f"⛔ {figures}{stopped} — stamp parked: b/parked; driver {stopped} while 2 subject(s) of this lane are "
                 "not terminal: train O3 in HELD, stamp b-stamping (try 1, 20 min)")
    (cdir / lh.HAND).write_text(json.dumps(hand) + "\n", encoding="utf-8", newline="\n")
    expect.equal("a hand take the lease journal writes (its time in `at` alone) is a hand event of the last 24 hours",
                 lh.hand_count(cdir, lh.event_time(hand) + 60), 1)


def case_060_the_line_prints_the_one_install_command_while_the_host_s_task_is_not_registered(expect):
    """Section 9.4: after the lanes' lines, while the host's scheduled task is not registered, the health line prints the
    one command that registers it (landing_driver.task_line); registered, or not to be asked, it prints nothing more.
    The task is asked through a planted answer here, never of the host."""
    import contextlib
    import io
    import landing_driver as ld
    cdir, lane = _world()
    _train(lane, "G1", NOW - 3600)
    real = ld.task_registered
    out = {}
    try:
        for registered in (False, True, None):
            ld.task_registered = lambda r=registered: r
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                lh.main(["--coord", str(cdir)])
            out[registered] = buf.getvalue().splitlines()
    finally:
        ld.task_registered = real
    expect.equal("not registered: the lane's line, then the task's line with the command", out[False][-1], ld.task_line(False))
    expect(f"... which is {ld.INSTALL_COMMAND!r}", ld.INSTALL_COMMAND in out[False][-1], out[False])
    expect.equal("registered, or not to be asked: the lane's line alone", (len(out[True]), len(out[None])), (1, 1))

def case_070_a_train_held_by_observe_is_held_never_stalled_and_never_a_fault(expect):
    """Section 9.2: a train the driver's OBSERVE holds prints as held, plainly. The time under a hold is no time in its
    phase (no deadline runs), so it is never stalled; an OBSERVE hold is not the gate's, so two are not `held twice`;
    it counts no fault. Only a driver that is not running beside a held train is a stop (THE DRIVER FIGURE: a lane
    stopped on purpose is no alarm)."""
    import landing_driver as ld
    why = "the landing driver observes (the loop's STOP)"
    stopped = {"mythos": {"mode": ld.OBSERVE, "cause": ld.STOP, "why": "the loop's STOP"}}
    cdir, lane = _world()
    _train(lane, "G1", NOW - 7200)
    jp = ts.journal_path(lane, "O1")      # in RED 100 min, 85 of them in two holds: 15 min of acting time
    ts.append(jp, NOW - 110 * 60, "planned", train="O1", members=[["b", "1" * 12]], base="b")
    ts.append(jp, NOW - 100 * 60, "gate-read", subject="O1", **{"class": "RED"}, detail="d", minutes=10, members=["b"])
    for start, end in ((95, 60), (55, 5)):
        ts.append(jp, NOW - start * 60, "held", cause=ts.OBSERVE, why=why)
        ts.append(jp, NOW - end * 60, ts.HOLD_ENDED, cause=ts.OBSERVE, why=why, phase=ts.RED, held_min=start - end)
    h = lh.account_health(cdir, "mythos", NOW)
    expect.equal("a train in RED 100 min, 85 of them held, has sat 15 min in RED; two OBSERVE holds are not held twice; "
                 "no fault", (round(h.stalled_min), h.stalled, h.held_twice, h.faults_24h, h.held),
                 (15, "O1 in RED", [], 0, ""))
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("inside every threshold: one plain line", not line.startswith("⛔") and "stalled max 15 min" in line, line)
    cdir, lane = _world()
    _run(cdir, lanes=stopped)
    _train(lane, "G2", NOW - 7200)
    jp = ts.journal_path(lane, "O2")      # its gate launched 70 min ago, held for the last 50
    ts.append(jp, NOW - 80 * 60, "planned", train="O2", members=[["c", "2" * 12]], base="b")
    ts.append(jp, NOW - 70 * 60, "gate-launched", subject="O2", **{"try": 1}, pid=1, launched=NOW - 70 * 60, worktree="w",
              head="h", members=["c"])
    ts.append(jp, NOW - 50 * 60, "held", cause=ts.OBSERVE, why=why)
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("the open hold prints as held, with the phase under it, how long and why, and no ⛔: not stalled, no fault",
           not line.startswith("⛔") and f"stalled max 0 min · held O2 in GATING 50 min ({why}) · " in line
           and "0 faults 24h" in line and "driver OBSERVE (stop: the loop's STOP)" in line, line)
    _run(cdir, pid=DEAD_PID, lanes=stopped)
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("a driver not running while a train is held is a stop, naming the held train",
           line.startswith("⛔ mythos") and f"held O2 in GATING 50 min ({why}) · " in line
           and f"driver NOT RUNNING (its process, pid {DEAD_PID}, has ended) while 1 subject(s) of this lane are not "
           f"terminal: train O2 in {ts.HELD}" in line, line)


def case_075_a_held_release_the_driver_observes_still_prints_its_case_and_is_no_stall(expect):
    """Sections 3.1 and 9.2: a release held for its defect stays a stop with its case and evidence while the driver
    observes. The OBSERVE hold keeps the phase under it (GREEN) and the read's notice key (`train_lane.held_key`), so it
    neither hides the held release nor turns it into a stall; the train prints as held."""
    import landing_driver as ld
    why = "the landing driver observes (the loop's STOP)"
    cdir, lane = _world()
    _run(cdir, lanes={"mythos": {"mode": ld.OBSERVE, "cause": ld.STOP, "why": "the loop's STOP"}})
    _train(lane, "G1", NOW - 7200)
    jp = ts.journal_path(lane, "H3")       # GREEN for four hours, its release held; held by OBSERVE for the last two
    ts.append(jp, NOW - 300 * 60, "planned", train="H3", members=[["b-a", "1" * 12]], base="b")
    ts.append(jp, NOW - 240 * 60, "gate-read", subject="H3", **{"class": "GREEN"}, detail="d", minutes=20, members=["b-a"],
              run="000002-20261213T010000Z", host="no resource signature", again=["N.Flaky.C"])
    ts.append(jp, NOW - 239 * 60, "unobserved", subject="H3", case="N.Flaky.C", members=["b-a"],
              lost=[{"run": "000001-20261213T000000Z", "host": "no resource signature"}],
              observed={"run": "000002-20261213T010000Z", "host": "no resource signature"})
    ts.append(jp, NOW - 239 * 60, "notified", key=lh.held_key(ts.fold(ts.read(jp))))
    ts.append(jp, NOW - 120 * 60, "held", cause=ts.OBSERVE, why=why)
    st = ts.fold(ts.read(jp))
    expect.equal("under the OBSERVE hold the train is HELD over GREEN, and the read's notice key still names its notice",
                 (st.phase, st.held_phase, lh.held_key(st) in st.notified), (ts.HELD, ts.GREEN, True))
    line = lh.lines(cdir, NOW, RULES)[0]
    expect("the held release is still a stop naming its case and evidence, and the train prints as held, never stalled",
           line.startswith("⛔ ") and "release HELD until a kb/Work defect names in `flaky_cases` H3: N.Flaky.C: not "
           "judged in 000001-20261213T000000Z (no resource signature)" in line and "stalled max 0 min" in line
           and f"held H3 in GREEN 120 min ({why})" in line, line)


def case_080_the_flow_figures_are_asked_of_their_owner_over_what_its_writers_write(expect):
    """Section 10: trains with no outcome per 100 built and the notes on two branches belong to flow_numbers.py, which the
    line asks. The worlds are the ones its writers make (train journals through train_state, the duplicate-work reading
    through `duplicate_reading` over fix-lane reports), never a file of the reader's own shape; a lane with a journal and
    a kept reading prints two numbers, and the brief line of flow_numbers.py reads the same two."""
    cdir, lane = _world()
    _run(cdir, lanes={"mythos": {"mode": "ACT"}, "operator": {"mode": "ACT"}})
    parked = [("parked", {"phase": "GREEN", "type": "TrainError", "text": "x", "errors": []})]
    for k in range(3):
        _train(lane, f"G{k}", NOW - 3600 * (k + 2))
    _train(lane, "P1", NOW - 5 * 3600, outcome=None, extra=parked)
    _train(lane, "P2", NOW - 6.9 * DAYS, outcome=None, extra=parked)      # built inside the line's 7 days
    _train(lane, "P3", NOW - 7.1 * DAYS, outcome=None, extra=parked)      # built outside them
    _train(cdir / "train-lane" / "operator", "Q1", NOW - 3600)            # the figure is over the trains of every lane
    _keep_duplicates(cdir, NOW - 3 * 3600, [("w1a-PB1-report.md", "branch-a", NOW - 5 * 3600),
                                              ("w1b-PB1-report.md", "branch-b", NOW - 4 * 3600)])
    flow = "33.3 trains with no outcome per 100 built · 1 notes on two branches (3 h old)"
    expect.equal("six trains were built in the 7 days (P3 was not), two of them with no outcome; one note is on two branches "
                 "and its reading is 3 hours old: each lane's line prints the two numbers",
                 [flow in x for x in lh.lines(cdir, NOW, RULES)], [True, True])
    m = fn.measure(7, END, cdir, scratch_dir("lane-health-telemetry-"),
                   run=lambda *argv: subprocess.CompletedProcess(argv, 128, "no git here", ""), brief=True)
    expect.equal("flow_numbers.py's brief line reads the same two figures of the same directory",
                 (round(m["trains_no_outcome"]["per_100_built"], 1), m["duplicate_work"]["notes"], m["duplicate_work"]["age_h"]),
                 (33.3, 1, 3.0))


def case_085_a_figure_its_owner_cannot_measure_prints_the_owners_reason_never_a_number(expect):
    """Section 10: a figure its owner cannot measure (no train record, no train built in the window, no reading kept, a
    reading that cannot be read) prints its words, then the owner's own wording of why (`flow_numbers.why_unmeasured`:
    UNMEASURED and the reason), never a bare UNMEASURED and never a computed 0."""
    since = END - dt.timedelta(days=7)
    bare, lane_b = _world()
    lane_b.mkdir(parents=True)
    trains, dups = fn.train_figures(bare, since, END), fn.kept_duplicates(bare, END)
    line = lh.lines(bare, NOW, RULES)[0]
    expect("no train record and no kept reading: each figure's words stand beside its owner's wording of the reason",
           f"trains with no outcome per 100 built {fn.why_unmeasured(trains)} · notes on two branches {fn.why_unmeasured(dups)}"
           in line, line)
    expect("... and that wording is UNMEASURED with the owner's whole reason in parentheses",
           f"UNMEASURED ({trains[fn.UNMEASURED]})" in line and f"UNMEASURED ({dups[fn.UNMEASURED]})" in line, line)
    expect("... and neither figure is a number", "0.0 trains" not in line and "0 notes" not in line, line)
    old, lane_o = _world()
    _train(lane_o, "O1", NOW - 8 * DAYS)
    none_built = fn.train_figures(old, since, END)
    expect("journals that all lie before the window: no train of it was built, so the figure says so, never 0.0",
           none_built == fn.unmeasured("no train was built in the window")
           and f"trains with no outcome per 100 built {fn.why_unmeasured(none_built)}" in lh.lines(old, NOW, RULES)[0], none_built)
    cdir, lane = _world()
    _train(lane, "G1", NOW - 3600)
    _keep_duplicates(cdir, NOW - 3600)
    (cdir / fn.DUPLICATES_CACHE).write_text("{not json", encoding="utf-8", newline="\n")
    unreadable = fn.kept_duplicates(cdir, END)
    expect("a kept reading that cannot be read is its owner's reason, and the line still prints with the trains figure",
           "unreadable" in unreadable[fn.UNMEASURED]
           and f"0.0 trains with no outcome per 100 built · notes on two branches {fn.why_unmeasured(unreadable)}"
           in lh.lines(cdir, NOW, RULES)[0], unreadable)


def case_090_each_lane_s_line_names_the_owner_s_grant_in_force_read_from_the_record(expect):
    """Section 9.5: an account lane's line ends with the owner's grant in force for the account that runs as the lane,
    read from the record (budget.grant_in_force), never from the driver's run record, so it prints with no driver
    running; a grants file that cannot be read is a stop (⛔ GRANT FILE PROBLEM) on the line of every lane whose
    account it leaves with no grant it can read."""
    import contextlib
    import io
    import account
    import budget
    cdir = scratch_dir("lane-health-grant-")
    lh.coord.write_json(cdir / "operator-session.json", {"account": "account2",
                                                         "config_dir": str(account.by_name("account2").config_dir)})
    _survey(cdir, "operator", ("o1", "LANDED"))
    _survey(cdir, "mythos", ("m1", "LANDED"))
    expires = (END + dt.timedelta(hours=8)).isoformat()
    budget.record_grant(cdir, "account1", "the operator session", END - dt.timedelta(hours=1), days=3, expires_at=expires,
                        owner_words="exceed the quota to finish this work")
    words = (f"borrowing 3 days by the owner's grant until {expires}, set by the operator session: "
             "\"exceed the quota to finish this work\"")
    expect("with no driver running, the mythos lane's line ends with the grant in force for its account, and stays plain",
           _line(cdir, "mythos") == _line(cdir, "mythos").lstrip("⛔ ")
           and _line(cdir, "mythos").endswith(f"driver NOT RUNNING (no run record) · {words}"), _line(cdir, "mythos"))
    expect("the operator lane's account has no grant, and its line names none",
           "owner's grant" not in _line(cdir, "operator"), _line(cdir, "operator"))
    expect("past its expiry the grant is in force no more, and the line names none",
           "owner's grant" not in next(x for x in lh.lines(cdir, NOW + 9 * 3600, RULES) if x.startswith("mythos")))
    (cdir / budget.GRANTS).write_text("[{", encoding="utf-8", newline="\n")
    expect.equal("a grants file that cannot be read stops both lanes' lines, saying what is wrong, and names no grant",
                 [(x.startswith("⛔ "), "GRANT FILE PROBLEM: " in x and "is not JSON" in x, "borrowing" in x)
                  for x in lh.lines(cdir, NOW, RULES)], [(True, True, False), (True, True, False)])
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        lh.main(["--coord", str(cdir), "--json"])
    got = json.loads(out.getvalue())
    expect("--json carries each lane's grant and the grants file's problem",
           got["mythos"]["grant"]["in_force"] == "" and got["mythos"]["grant"]["problem"].startswith("GRANT FILE PROBLEM: "),
           got.get("mythos", {}).get("grant"))


def case_095_landings_waiting_for_the_linux_host_print_one_line_with_the_tool_s_cause(expect):
    """The Linux wait (land_lane.py exit 19): while the landing lane's record of it stands, one more line follows the
    accounts', ⛔, naming the tool's answer in its own words and how many landings wait; no record, no line; a record
    that cannot be read is a line saying so."""
    cdir, lane = _world()
    _train(lane, "T0", NOW - 7200)
    account = lh.lines(cdir, NOW, RULES)
    expect.equal("no landing waits for the Linux host: the account's line alone", len(account), 1)
    path = cdir / lh.coord.LAND_LANE_DIR / lh.coord.LAND_LINUX_WAIT
    path.parent.mkdir(parents=True, exist_ok=True)
    cause = "=== LINUX GATE: NOT RUN [toolchain] (this host's tools are not the merged tree's toolchain.env) ==="
    path.write_text(json.dumps({"cause": cause, "since": "2026-12-14T01:00:00+00:00", "at": "2026-12-14T02:00:00+00:00",
                                "waiting": ["b1", "b2"], "asked_last": "b2", "asked": {}, "told": "x"}),
                    encoding="utf-8", newline="\n")
    expect.equal("two landings waiting: one more line, ⛔, with the cause in the tool's own words and the count",
                 lh.lines(cdir, NOW, RULES),
                 account + ["⛔ Linux host: 2 landing(s) wait for it since 2026-12-14T01:00:00+00:00 — NOT RUN "
                            "[toolchain] (this host's tools are not the merged tree's toolchain.env) (the tool's "
                            "question, asked 2026-12-14T02:00:00+00:00; each lands by itself once it answers READY: b1, b2)"])
    path.write_text("{", encoding="utf-8", newline="\n")
    got = lh.lines(cdir, NOW, RULES)
    expect.equal("a record that cannot be read is a line saying so",
                 (len(got), got[-1].startswith(f"⛔ Linux host: the landing lane's wait record {path} cannot be read")),
                 (2, True))


def case_100_a_report_the_lanes_cannot_read_prints_a_line_naming_its_file_and_the_name_they_need(expect):
    """A survey row with no report that a refused-name file names (`refused`, prune_worktrees.survey) is one ⛔ line
    after the accounts', naming the file, the form coord.REPORT_NAME needs and the branch; a row without one prints none."""
    import land_lane  # noqa: PLC0415
    cdir, lane = _world()
    _train(lane, "T0", NOW - 7200)
    survey = land_lane.survey_path(cdir, "mythos")
    survey.parent.mkdir(parents=True, exist_ok=True)
    refused = lh.coord.refused_report_message("w1op25-suite85-pins-report.md")
    rows = [{"name": "pb-op25-pins", "state": "DECISION", "refused": refused}, {"name": "b2", "state": "DECISION", "refused": ""}]
    survey.write_text(json.dumps({"rows": rows[1:]}), encoding="utf-8", newline="\n")
    account = lh.lines(cdir, NOW, RULES)
    expect.equal("no row names a refused file: the accounts' lines alone", [l for l in account if "report name refused" in l], [])
    survey.write_text(json.dumps({"rows": rows}), encoding="utf-8", newline="\n")
    got = lh.lines(cdir, NOW, RULES)
    expect.equal("one more line, ⛔, naming the file, the name the lanes need and the branch",
                 (len(got) - len(account), got[-1].startswith("⛔ report name refused: w1op25-suite85-pins-report.md looks like"),
                  "w<wave><letter>-PB<lead note>-report.md" in got[-1], got[-1].endswith("(branch pb-op25-pins)")),
                 (1, True, True, True))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
