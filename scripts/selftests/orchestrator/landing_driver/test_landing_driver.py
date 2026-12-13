#!/usr/bin/env python3
"""Cases of landing_driver.py: the driver's cycle runs the landing step and the review step back to back
(the run record names the step BEFORE it runs), waits FAST_S while a path is in flight and IDLE_S when none is, observes under a
stop, is ONE per coordination directory (an OS lock a dead process releases, so `ensure` resumes a dead driver and never
starts a second), measures a wait between steps as a defect, names every path in flight with the step that moves it next
(`paths`, from the lanes' own records), takes each step transition of a path within one cycle or one FAST_S, and is the
only thing that runs the lanes for the supervisor (which only ensures it).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_driver/test_landing_driver.py"""
from __future__ import annotations

import datetime as dt
import json
import os
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ld = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_driver.py
import coord  # noqa: E402
import land_lane  # noqa: E402
import landing_measure  # noqa: E402
import owner  # noqa: E402
import review_findings  # noqa: E402

ORCH = Path(ld.__file__).resolve().parent


def _cdir(supervised: bool = True) -> Path:
    """A coordination directory; `supervised` plants the loop lock of a live supervisor (this test process)."""
    c = scratch_dir("landing-driver-") / "coord"
    c.mkdir()
    if supervised:
        _lock(c, os.getpid())
    return c


def _lock(c: Path, pid: int) -> dict:
    """The loop lock orchestrate.ps1 Take-Lock writes, naming `pid`. Its started_at comes from the process's own start
    time, never the wall clock (the gate shifts the clock: self_test_clock.py), as coord's own self-test does."""
    born = coord.process_start_time(pid) or dt.datetime.now(dt.timezone.utc)
    held = {"pid": pid, "started_at": (born + dt.timedelta(seconds=1)).isoformat(), "host": "h"}
    (c / coord.LOOP_LOCK).write_text(json.dumps(held), encoding="utf-8", newline="\n")
    return held


def _sup(c: Path) -> dict:
    sup = ld.supervisor_of(c)
    assert sup is not None, "the planted loop lock must read as a live supervisor"
    return sup


class Runner:
    """A planted process runner: records each step's argv and the run record as the step starts."""

    def __init__(self, cdir: Path, rc: int = 0):
        self.cdir, self.rc, self.seen = cdir, rc, []

    def __call__(self, argv: list[str], timeout: int) -> tuple[int, str]:
        run = coord.read_json(ld.driver_dir(self.cdir) / ld.RUN, None)
        self.seen.append((Path(argv[1]).name, run["step"] if run else None))
        return self.rc, f"ran {Path(argv[1]).name}"


def case_010_a_cycle_runs_land_then_review_and_names_each_step_before_it_runs(expect):
    c = _cdir()
    r, said = Runner(c), []
    wait = ld.cycle(c, Path("repo"), ["--max-agents", "1"], "t0", _sup(c), said.append, r)
    expect.equal("the landing tick, then the review tick, each with the run record already naming its step",
                 r.seen, [("land_lane.py", "land"), ("review_lane.py", "review")])
    steps = [(s["step"], s["event"]) for s in landing_measure.read_steps(c)]
    expect.equal("each step's start and end are recorded in order",
                 steps, [("land", "start"), ("land", "end"), ("review", "start"), ("review", "end")])
    expect.equal("nothing in flight: the idle wait", wait, ld.IDLE_S)
    expect("the run record ends the cycle with no step", coord.read_json(ld.driver_dir(c) / ld.RUN, {})["step"] is None)


def _train_lane(c: Path) -> Path:
    """The train lane's state of the account this process runs as (train_lane.lane_dir): the driver reads only its own."""
    d = c / "train-lane" / owner.mine(c)
    d.mkdir(parents=True)
    return d


def case_020_a_path_in_flight_makes_the_driver_cycle_again_within_the_fast_wait(expect):
    c = _cdir()
    import train_state  # noqa: PLC0415  (the train's journal: its open train is a path in flight)
    train_state.append(train_state.journal_path(_train_lane(c), "t"), 0.0, "planned", train="t", members=[["m", "1" * 40]])
    wait = ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, Runner(c))
    expect.equal("a train cycle in flight: the fast wait, not the supervisor's period", wait, ld.FAST_S)
    expect("the fast wait is far under the lane period the supervisor ticked at", ld.FAST_S * 4 <= ld.IDLE_S)


def case_030_a_failed_step_is_said_and_the_next_step_still_runs(expect):
    c = _cdir()
    r, said = Runner(c, rc=3), []
    ld.cycle(c, Path("repo"), [], "t0", _sup(c), said.append, r)
    expect.equal("both steps ran though the first failed", len(r.seen), 2)
    expect("the failure is said with its step", any("step land failed (exit 3)" in s for s in said), said)


def case_040_a_stop_turns_the_driver_to_observe_and_its_cycle_to_the_observing_tick(expect):
    """DESIGN-landing-pipeline.md section 9.2: under a stop the driver neither ends nor acts: each cycle is the landing
    tick with --observe alone (it reads, watches the queue and journals; the review step only starts agents)."""
    c = _cdir()
    (c / "STOP").write_text("x", encoding="utf-8", newline="\n")
    r, said, seen = Runner(c), [], []
    rc = ld.drive(c, Path("repo"), [], _sup(c), said.append, once=True,
                  runner=lambda argv, t: seen.append(argv) or r(argv, t), quota=lambda: "go")
    expect.equal("one step ran under the loop's STOP: the landing tick, observing", (r.seen, rc), ([("land_lane.py", "land")], 0))
    expect("its argv carries --observe and the stop", "--observe" in seen[0] and "STOP" in seen[0][seen[0].index("--observe") + 1])
    expect("it says it observes", any("OBSERVE" in s for s in said), said)
    expect("it ended its once-cycle with no run record left", not (ld.driver_dir(c) / ld.RUN).exists())


def case_050_one_driver_per_coordination_directory_and_a_dead_one_is_resumed(expect):
    from gate_slot import ExclusiveLock
    c = _cdir()
    started: list[list[str]] = []
    held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "planted driver")
    said: list[str] = []
    r = Runner(c)
    ld.drive(c, Path("repo"), [], _sup(c), said.append, once=True, runner=r)
    expect.equal("a second driver finds the lock taken, runs no step and says who holds it", r.seen, [])
    expect("it names the holder", any("planted driver" in s for s in said), said)
    ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("`ensure` starts no second driver beside a live one", started, [])
    held.release()
    ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("with the lock free (the driver died) `ensure` starts one that runs `drive`",
                 [a[a.index("drive")] for a in started], ["drive"])
    argv = started[0]
    expect.equal("it binds the driver to the supervisor holding the loop lock (review R1-1)",
                 (argv[argv.index("--supervisor-pid") + 1], argv[argv.index("--supervisor-started") + 1]),
                 (str(os.getpid()), _sup(c)["started_at"]))
    r2 = Runner(c)
    ld.drive(c, Path("repo"), [], _sup(c), said.append, once=True, runner=r2)
    expect.equal("the resumed driver runs the cycle from the lanes' own state", len(r2.seen), 2)


def case_060_the_cycle_s_steps_are_the_measure_s_steps_in_its_order(expect):
    """The gap rule (landing_measure.step_gaps, its self-test's arm) measures the wait from one step to the next of ONE
    cycle by the measure's own step names: the driver's cycle must be exactly those, in that order."""
    expect.equal("the cycle's steps are landing_measure.DRIVER_STEP_NAMES, in order",
                 tuple(n for n, _ in ld.cycle_steps(Path("c"), Path("r"), [])), landing_measure.DRIVER_STEP_NAMES)
    c = _cdir()
    ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, Runner(c))
    expect.equal("the driver's step records are the measure's, read back by its reader",
                 [(r["step"], r["event"]) for r in landing_measure.read_steps(c)],
                 [("land", "start"), ("land", "end"), ("review", "start"), ("review", "end")])


def case_070_the_supervisor_starts_the_driver_and_the_cycle_is_the_lanes_own_ticks(expect):
    ps1 = (ORCH / "orchestrate.ps1").read_text(encoding="utf-8")
    expect("the supervisor's lane step ensures the driver, in the background", "'landing_driver.py'" in ps1
           and "'ensure'" in ps1 and "Start-DriverCall" in ps1)
    expect("the supervisor ticks no lane itself: the driver is the one thing that runs them (no step waits for its timer)",
           "'land_lane.py'" not in ps1 and "'review_lane.py'" not in ps1 and "Wait-LaneTick" not in ps1)
    steps = dict(ld.cycle_steps(Path("c"), Path("r"), []))
    expect.equal("the cycle's steps are the landing lane's tick and the review lane's tick",
                 [Path(steps[k][1]).name for k in ("land", "review")], ["land_lane.py", "review_lane.py"])
    expect("the driver ends under every stop the lanes honour: it reads land_lane.loop_stop", land_lane.loop_stop(_cdir()) is None)


def case_080_the_driver_observes_when_its_supervisor_exits_and_ends_when_another_takes_the_loop(expect):
    """A supervisor that exits without a stop file (its circuit breaker, an owner question, -MaxUnits, Ctrl+C) leaves no
    driver ACTING on the lanes: its driver observes (section 9.2); and a restarted supervisor's driver replaces the old
    one (new code, new -ReviewAgents)."""
    c = _cdir()
    sup = _sup(c)
    (c / coord.LOOP_LOCK).unlink()
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], sup, said.append, once=True, runner=r, quota=lambda: "go")
    expect.equal("the supervisor's lock is gone: only the observing landing tick ran", (r.seen, rc), ([("land_lane.py", "land")], 0))
    expect("it says its supervisor ended and it observes", any("OBSERVE" in s and "ended" in s for s in said), said)
    _lock(c, os.getppid())   # a successor (Restart-Supervisor's child, or a new start) holds the loop now
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], sup, said.append, runner=r, sleep=lambda s: None)
    expect.equal("another supervisor holds the loop: the old driver runs no step", (r.seen, rc), ([], 0))
    expect("it names the other supervisor", any("another supervisor" in s for s in said), said)
    expect.equal("the successor's driver is bound to the successor", ld.supervisor_of(c)["pid"], os.getppid())
    stale = _cdir(supervised=False)
    (stale / coord.LOOP_LOCK).write_text(json.dumps({"pid": 2 ** 22 + 12345, "started_at": "t"}), encoding="utf-8",
                                         newline="\n")
    expect("a lock whose supervisor PID is gone turns the driver to OBSERVE too",
           "is gone" in (ld.supervisor_gone(stale, {"pid": 2 ** 22 + 12345, "started_at": "t"}) or ""))


def case_085_ensure_without_a_live_supervisor_starts_an_observing_driver_bound_to_none(expect):
    """Section 9.2: `ensure` needs no live supervisor (the session-start hook calls it too); the driver it starts is bound
    to no supervisor and observes, and the first supervisor to take the loop ends it (its own `ensure` starts the one
    that acts)."""
    for name, c in (("no loop lock", _cdir(supervised=False)), ("a stale loop lock", _cdir(supervised=False))):
        if name == "a stale loop lock":
            (c / coord.LOOP_LOCK).write_text(json.dumps({"pid": 2 ** 22 + 12345}), encoding="utf-8", newline="\n")
        started, said = [], []
        ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
        expect.equal(f"{name}: one driver started, bound to no supervisor",
                     [("--supervisor-pid" in a, "drive" in a) for a in started], [(False, True)])
        expect(f"{name}: it says the driver observes", any("observes" in s for s in said), said)
    c = _cdir(supervised=False)
    expect.equal("a driver bound to none runs on while no supervisor holds the loop", ld.end_reason(c, None), None)
    _lock(c, os.getpid())
    expect("the first supervisor to hold the loop ends it", "another supervisor" in (ld.end_reason(c, None) or ""))
    expect.equal("and a driver bound to that supervisor runs on", ld.end_reason(c, _sup(c)), None)
    stop = _cdir()
    (stop / "STOP").write_text("x", encoding="utf-8", newline="\n")
    started = []
    ld.ensure(stop, ["--repo", "r"], lambda s: None, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("under a stop `ensure` starts the driver too: it observes", len(started), 1)


def case_087_the_quota_line_turns_the_driver_to_observe(expect):
    c = _cdir()
    expect.equal("under the line with a live supervisor and no stop: ACT", ld.mode(c, _sup(c), lambda: "go")[0], ld.ACT)
    expect.equal("above the line: OBSERVE, naming the decision", ld.mode(c, _sup(c), lambda: "hold-day"),
                 (ld.OBSERVE, "the quota is above the line (hold-day)"))

    def unreadable():
        raise OSError("no telemetry")
    expect.equal("an unreadable quota observes: nothing that spends starts", ld.mode(c, _sup(c), unreadable)[0], ld.OBSERVE)


def case_090_the_wait_between_cycles_ends_within_a_poll_of_another_supervisor_taking_the_loop(expect):
    c = _cdir()
    sup, slept = _sup(c), []

    def sleep(s: float) -> None:
        slept.append(s)
        _lock(c, os.getppid())   # a successor takes the loop during the idle wait

    rc = ld.drive(c, Path("repo"), [], sup, lambda s: None, runner=Runner(c), sleep=sleep)
    expect.equal("one POLL_S slice of the IDLE_S wait, then the driver ends", (slept, rc), ([ld.POLL_S], 0))
    expect("POLL_S is far under the idle wait", ld.POLL_S * 10 <= ld.IDLE_S)


def _survey(c: Path, *rows: tuple[str, str, str]) -> None:
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": "2026-12-01T10:00:00+00:00",
                                            "rows": [{"name": n, "state": s, "tip": t} for n, s, t in rows]})


def case_100_a_branch_only_the_operator_can_move_is_no_path_in_flight(expect):
    """STOPPED, NOT QUEUED after the watch ALERTED, and a review hold at the tip
    wait for the operator, so they keep the driver at IDLE_S; work the driver's cycle (or a running step) advances keeps
    it at FAST_S."""
    c = _cdir()
    _survey(c, ("s", "STOPPED", "a" * 40), ("n", "NOT QUEUED", "b" * 40), ("h", "WAITING FOR REVIEW", "c" * 40))
    holds = c / coord.REVIEW_LANE_DIR / coord.REVIEW_LANE_HOLDS
    holds.mkdir(parents=True)
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap"})
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-n.json", {"branch": "n", "id": "1", "rc": 0, "watch": {"state": land_lane.ALERTED}})
    expect.equal("operator-held rows only: nothing in flight", ld.paths(c), [])
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap", "collected": True})
    expect.equal("a collected hold gives the branch back to the review lane",
                 [(x.path, x.step) for x in ld.paths(c)], [("h", "review")])
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap"})
    coord.write_json(atts / "000002-q.json", {"branch": "q", "id": "2", "rc": 0, "watch": {"state": land_lane.IN_QUEUE}})
    expect.equal("a queue watch not yet ended is in flight", [(x.path, x.step) for x in ld.paths(c)], [("q", "merge watch")])
    (atts / "000002-q.json").unlink()
    runs = c / coord.REVIEW_LANE_DIR / "runs"
    runs.mkdir(parents=True)
    coord.write_json(runs / "000001-r.json", {"branch": "r", "id": "1", "kind": "review"})
    expect.equal("a reviewer still running is in flight", [(x.path, x.step) for x in ld.paths(c)], [("r", "review")])
    (runs / "000001-r.json").unlink()
    _survey(c, ("s", "STOPPED", "a" * 40), ("w", "READY", "d" * 40))
    expect.equal("a READY branch the train lane builds next is in flight", [(x.path, x.step) for x in ld.paths(c)],
                 [("w", "build")])
    expect.equal("a path's line names it, its head and its step", ld.paths(c)[0].line(),
                 "w @ dddddddddd: build (the survey reads READY)")


def _findings(c: Path, branch: str, head: str) -> Path:
    """A review FINDINGS file whose round-1 verdict has one blocking finding (a finisher is due: review_findings.finisher_due)."""
    fp = c / "scratch" / f"review-lane-{branch}.jsonl"
    fp.parent.mkdir(parents=True, exist_ok=True)
    review_findings.start(fp, 1, branch, head, "lane-review")
    review_findings.finding(fp, 1, json.dumps({"file": "x.py", "line": 3, "category": "c", "severity": "high",
                                               "summary": "s", "failure_scenario": "f"}))
    review_findings.verdict(fp, 1)
    return fp


def case_110_every_path_in_flight_is_named_once_with_the_step_that_moves_it_next(expect):
    """THE PATH RECORDS (module doc): each lane's own per-path record, read into one list the run record carries after
    every cycle and `status` prints; a train's members are its path, never listed again from the survey."""
    c = _cdir()
    import train_state  # noqa: PLC0415  (the train's journal: its open train is a path in flight)
    jp = train_state.journal_path(_train_lane(c), "T1")
    train_state.append(jp, 0.0, "planned", train="T1", members=[["m1", "1" * 40], ["m2", "2" * 40]])
    train_state.append(jp, 0.0, "built", subject="T1", branch="train-T1", worktree="w", head="e" * 40, base="b",
                       merged=["m1", "m2"], dropped={})
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-y.json", {"branch": "y", "id": "1", "head": "f" * 40})   # no rc: running
    runs = c / coord.REVIEW_LANE_DIR / "runs"
    runs.mkdir(parents=True)
    coord.write_json(runs / "000001-z.json", {"branch": "z", "id": "1", "kind": "conflict", "head": "1" * 40})
    _survey(c, ("m1", "READY", "2" * 40), ("x", "WAITING TO LAND", "3" * 40), ("y", "WAITING TO LAND", "f" * 40),
            ("b", "BOUNCED", "4" * 40), ("s", "STOPPED", "5" * 40))
    got = [(x.path, x.step, x.head[:1]) for x in ld.paths(c)]
    expect.equal("one entry per path, each at the step its own record names", got,
                 [("train T1", "gate", "e"), ("y", "land", "f"), ("z", "finish", "1"), ("x", "land", "3"), ("b", "finish", "4")])
    ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, Runner(c))
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
    expect.equal("the run record names every path in flight after the cycle, with its step and head",
                 [(x["path"], x["step"], x["head"][:1]) for x in run.get("paths", [])], got)
    said: list[str] = []
    ld.status(c, said.append)
    expect("status prints the paths in flight, one line each", "paths in flight: 5" in said
           and any(s.strip().startswith("train T1 @ eeeeeeeeee: gate") for s in said), said)


def case_120_findings_and_conflict_finishers_due_are_paths_in_flight_by_the_review_lane_s_own_rule(expect):
    """FINDINGS -> finisher and CONFLICT -> finisher: a branch whose finisher the review lane's next tick starts is in
    flight (FAST_S) whatever survey state carries it (a FINDINGS branch reads DECISION, a CONFLICT stop STOPPED); one whose
    finisher already ran at this head is the operator's."""
    c = _cdir()
    fp = _findings(c, "F", "a" * 40)
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": "2026-12-01T10:00:00+00:00", "rows": [
        {"name": "F", "state": "DECISION", "tip": "a" * 40, "findings_file": str(fp), "worktree": "w", "report": "r.md"},
        {"name": "K", "state": "STOPPED", "tip": "b" * 40, "worktree": "w2"}]})
    atts = d / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-K.json", {"branch": "K", "id": "1", "rc": land_lane.EXIT_CONFLICT, "head": "9" * 40,
                                              "end_head": "b" * 40})
    expect.equal("a FINDINGS verdict and a CONFLICT stop: each a path whose next step is its finisher",
                 [(x.path, x.step) for x in ld.paths(c)], [("F", "finish"), ("K", "finish")])
    runs = c / coord.REVIEW_LANE_DIR / "runs"
    runs.mkdir(parents=True)
    coord.write_json(runs / "000001-K.json", {"branch": "K", "id": "1", "kind": "conflict", "head": "b" * 40, "rc": 0,
                                              "ended": "2026-12-01T10:05:00+00:00"})
    expect.equal("a conflict finisher that already ran at this head: the CONFLICT stop waits for the operator",
                 [(x.path, x.step) for x in ld.paths(c)], [("F", "finish")])


def case_130_minus_review_agents_0_gives_the_driver_no_review_step(expect):
    steps = [n for n, _ in ld.cycle_steps(Path("c"), Path("r"), [], review=False)]
    expect.equal("-ReviewAgents 0 (review False): the landing step only", steps, ["land"])
    c = _cdir()
    r = Runner(c)
    ld.drive(c, Path("repo"), [], _sup(c), lambda s: None, once=True, runner=r, review=False)
    expect.equal("a driver started so runs no review lane tick", [n for n, _ in r.seen], ["land_lane.py"])
    src = Path(ld.__file__).read_text(encoding="utf-8")
    expect("`drive` is started with the review step only when the supervisor gives it agents",
           "review=a.max_agents > 0" in src)


def case_140_a_released_train_is_reviewed_in_the_same_cycle_and_a_clean_review_landed_in_the_next(expect):
    """The step transitions a path takes through the driver's own cycle: the land step's train lane releases a GREEN train
    (its branch reads WAITING FOR REVIEW) and the review step of the SAME cycle, the same driver, reads that survey; a
    reviewer still running keeps the driver at FAST_S, so its CLEAN verdict (WAITING TO LAND) is landed by the next cycle's
    land step within FAST_S, never a supervisor period."""
    c = _cdir()
    seen: list[tuple[str, list[str]]] = []

    def runner(argv: list[str], timeout: int) -> tuple[int, str]:
        name = Path(argv[1]).name
        survey = coord.read_json(land_lane.survey_path(c), {"rows": []})
        seen.append((name, [f"{r['name']}={r['state']}" for r in survey["rows"]]))
        if name == "land_lane.py" and len(seen) == 1:      # cycle 1: the train lane's step released train T (GREEN)
            _survey(c, ("train-T", "WAITING FOR REVIEW", "a" * 40))
        elif name == "review_lane.py" and len(seen) == 2:  # the review lane starts the ONE reviewer
            runs = c / coord.REVIEW_LANE_DIR / "runs"
            runs.mkdir(parents=True, exist_ok=True)
            coord.write_json(runs / "000001-T.json", {"branch": "train-T", "id": "1", "kind": "review", "head": "a" * 40})
        elif name == "land_lane.py" and len(seen) == 3:    # cycle 2: the reviewer stamped CLEAN; the survey reads it
            coord.write_json(c / coord.REVIEW_LANE_DIR / "runs" / "000001-T.json",
                             {"branch": "train-T", "id": "1", "kind": "review", "head": "a" * 40, "rc": 0,
                              "ended": "2026-12-01T10:05:00+00:00", "verdict": "CLEAN"})
            _survey(c, ("train-T", "WAITING TO LAND", "a" * 40))
        return 0, ""
    wait1 = ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, runner)
    expect.equal("GREEN -> review: the review step of the same cycle reads the released branch", seen[1],
                 ("review_lane.py", ["train-T=WAITING FOR REVIEW"]))
    expect.equal("a reviewer running: the driver cycles again within FAST_S", wait1, ld.FAST_S)
    wait2 = ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, runner)
    expect.equal("CLEAN -> enqueue: the branch WAITING TO LAND is the next land step's, still within FAST_S",
                 ([(x.path, x.step) for x in ld.paths(c)], wait2), ([("train-T", "land")], ld.FAST_S))


def case_150_a_lane_record_the_reader_cannot_read_is_said_and_read_as_a_path_in_flight(expect):
    """Silent-failure lens: a survey row with no name (a record the reader cannot read) neither ends the driver nor slows
    it to IDLE_S; it is said, and the next cycle comes within FAST_S."""
    c = _cdir()
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": "2026-12-01T10:00:00+00:00", "rows": [{"state": "READY", "tip": "a"}]})
    said: list[str] = []
    wait = ld.cycle(c, Path("repo"), [], "t0", _sup(c), said.append, Runner(c))
    expect.equal("an unreadable record: the fast wait", wait, ld.FAST_S)
    expect("it is said with its cause", any("could not be read (KeyError" in s for s in said), said)



def case_160_a_wake_ends_the_idle_wait_within_a_poll_and_starts_the_next_cycle(expect):
    """The rolling wave's hand-off (module doc, A NEW PATH WAKES THE DRIVER): an implementer's READY or DONE return runs
    `wake`; an idle driver's next cycle then starts within POLL_S, not after the rest of IDLE_S."""
    c = _cdir()
    runner, slept, said = Runner(c), [], []

    def sleep(s: float) -> None:
        slept.append(s)
        if len(slept) == 1:
            ld.wake(c, "w9 A DONE bA", said.append)   # the wave's return lands during the first slice of the idle wait
        else:
            _lock(c, os.getppid())   # after the second cycle: a successor takes the loop, which ends the drive

    rc = ld.drive(c, Path("repo"), [], _sup(c), said.append, runner=runner, sleep=sleep)
    expect.equal("one POLL_S slice of the idle wait, the woken cycle, then its own wait ended by a successor",
                 (slept, [n for n, _ in runner.seen], rc),
                 ([ld.POLL_S, ld.POLL_S], ["land_lane.py", "review_lane.py"] * 2, 0))
    expect("the wake is said with the path it names", any("woken (w9 A DONE bA)" in s for s in said), said)
    expect("wake says the running driver takes it", any("its next cycle starts within" in s for s in said), said)


def case_170_a_wake_during_a_cycle_leaves_no_wait_after_it_and_wake_alone_starts_no_driver(expect):
    c = _cdir()
    said: list[str] = []

    class WakingRunner(Runner):
        def __call__(self, argv: list[str], timeout: int) -> tuple[int, str]:
            if not self.seen:
                ld.wake(c, "w9 B READY bB", said.append)   # a path that started after the cycle's survey read the tree
            return super().__call__(argv, timeout)

    slept: list[float] = []

    def sleep(s: float) -> None:
        slept.append(s)
        _lock(c, os.getppid())   # a successor takes the loop: the drive ends

    runner = WakingRunner(c)
    ld.drive(c, Path("repo"), [], _sup(c), said.append, runner=runner, sleep=sleep)
    expect.equal("the wake inside cycle 1 starts cycle 2 with no wait between them", len(runner.seen), 4)
    expect.equal("only cycle 2's own wait slept", slept, [ld.POLL_S])
    bare, out = _cdir(), []
    ld.wake(bare, "w9 C DONE bC", out.append)
    expect("with no driver, wake writes its record, starts nothing and names the supervisor's ensure",
           (ld.driver_dir(bare) / ld.WAKE).exists() and not (ld.driver_dir(bare) / ld.RUN).exists()
           and any("none runs; the supervisor's `ensure` starts one" in s for s in out), out)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
