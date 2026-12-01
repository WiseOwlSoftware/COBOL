#!/usr/bin/env python3
"""Cases of landing_driver.py (kb/Work PB6580): the driver's cycle runs the landing step and the review step back to back
(the run record names the step BEFORE it runs), waits FAST_S while a path is in flight and IDLE_S when none is, ends under a
stop, is ONE per coordination directory (an OS lock a dead process releases, so `ensure` resumes a dead driver and never
starts a second), measures a wait between steps as a defect, and is started by the supervisor.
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
    steps = [(s["step"], s["event"]) for s in ld.read_steps(c)]
    expect.equal("each step's start and end are recorded in order",
                 steps, [("land", "start"), ("land", "end"), ("review", "start"), ("review", "end")])
    expect.equal("nothing in flight: the idle wait", wait, ld.IDLE_S)
    expect("the run record ends the cycle with no step", coord.read_json(ld.driver_dir(c) / ld.RUN, {})["step"] is None)


def case_020_a_path_in_flight_makes_the_driver_cycle_again_within_the_fast_wait(expect):
    c = _cdir()
    (c / "train-lane").mkdir()
    coord.write_json(c / "train-lane" / "cycle.json", {"train": "t", "gate": {}})
    wait = ld.cycle(c, Path("repo"), [], "t0", _sup(c), lambda s: None, Runner(c))
    expect.equal("a train cycle in flight: the fast wait, not the supervisor's period", wait, ld.FAST_S)
    expect("the fast wait is far under the lane period the supervisor ticked at", ld.FAST_S * 4 <= ld.IDLE_S)


def case_030_a_failed_step_is_said_and_the_next_step_still_runs(expect):
    c = _cdir()
    r, said = Runner(c, rc=3), []
    ld.cycle(c, Path("repo"), [], "t0", _sup(c), said.append, r)
    expect.equal("both steps ran though the first failed", len(r.seen), 2)
    expect("the failure is said with its step", any("step land failed (exit 3)" in s for s in said), said)


def case_040_a_stop_ends_the_driver_and_starts_no_step(expect):
    c = _cdir()
    (c / "STOP").write_text("x", encoding="utf-8", newline="\n")
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], _sup(c), said.append, runner=r, sleep=lambda s: None)
    expect.equal("no step ran under the loop's STOP and the driver returned 0", (r.seen, rc), ([], 0))
    expect("it ended with no run record left", not (ld.driver_dir(c) / ld.RUN).exists())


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


def case_060_a_wait_between_two_steps_of_one_cycle_above_a_minute_is_a_defect(expect):
    recs = [{"at": "2026-12-01T10:00:00+00:00", "step": "land", "event": "end"},
            {"at": "2026-12-01T10:00:20+00:00", "step": "review", "event": "start"},
            {"at": "2026-12-01T10:01:00+00:00", "step": "review", "event": "end"},
            {"at": "2026-12-01T10:06:00+00:00", "step": "land", "event": "start"},
            {"at": "2026-12-01T10:06:30+00:00", "step": "land", "event": "end"},
            {"at": "2026-12-01T10:09:00+00:00", "step": "review", "event": "start"}]
    lines = ld.gaps(recs)
    expect.equal("the 20 s step gap is fine and the 5 min wait BETWEEN cycles is by design, the 2.5 min one is a defect",
                 len(lines), 1)
    expect("it names the steps and the gap", "2.5 min between the end of land" in lines[0] and "start of review" in lines[0], lines)


def case_070_the_supervisor_starts_the_driver_and_the_cycle_is_the_lanes_own_ticks(expect):
    ps1 = (ORCH / "orchestrate.ps1").read_text(encoding="utf-8")
    expect("the supervisor's lane step ensures the driver", "Ensure-LandingDriver" in ps1 and "'landing_driver.py'" in ps1)
    steps = dict(ld.cycle_steps(Path("c"), Path("r"), []))
    expect.equal("the cycle's steps are the landing lane's tick and the review lane's tick",
                 [Path(steps[k][1]).name for k in ("land", "review")], ["land_lane.py", "review_lane.py"])
    expect("the driver ends under every stop the lanes honour: it reads land_lane.loop_stop", land_lane.loop_stop(_cdir()) is None)


def case_080_the_driver_ends_when_its_supervisor_exits_or_another_takes_the_loop(expect):
    """Review R1-1 and R1-3 of train-20261201T081124Z: a supervisor that exits without a stop file (its circuit breaker, an
    owner question, -MaxUnits, Ctrl+C) leaves no driver running the lanes, and a restarted supervisor's driver replaces
    the old one (new code, new -ReviewAgents)."""
    c = _cdir()
    sup = _sup(c)
    (c / coord.LOOP_LOCK).unlink()
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], sup, said.append, runner=r, sleep=lambda s: None)
    expect.equal("the supervisor's lock is gone: no step ran and the driver returned 0", (r.seen, rc), ([], 0))
    expect("it says its supervisor ended", any("supervisor" in s and "ended" in s for s in said), said)
    _lock(c, os.getppid())   # a successor (Restart-Supervisor's child, or a new start) holds the loop now
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], sup, said.append, runner=r, sleep=lambda s: None)
    expect.equal("another supervisor holds the loop: the old driver runs no step", (r.seen, rc), ([], 0))
    expect("it names the other supervisor", any("another supervisor" in s for s in said), said)
    expect.equal("the successor's driver is bound to the successor", ld.supervisor_of(c)["pid"], os.getppid())
    stale = _cdir(supervised=False)
    (stale / coord.LOOP_LOCK).write_text(json.dumps({"pid": 2 ** 22 + 12345, "started_at": "t"}), encoding="utf-8",
                                         newline="\n")
    expect("a lock whose supervisor PID is gone ends the driver too",
           "is gone" in (ld.supervisor_gone(stale, {"pid": 2 ** 22 + 12345, "started_at": "t"}) or ""))


def case_085_ensure_starts_no_driver_without_a_live_supervisor(expect):
    for name, c in (("no loop lock", _cdir(supervised=False)), ("a stale loop lock", _cdir(supervised=False))):
        if name == "a stale loop lock":
            (c / coord.LOOP_LOCK).write_text(json.dumps({"pid": 2 ** 22 + 12345}), encoding="utf-8", newline="\n")
        started, said = [], []
        ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
        expect.equal(f"{name}: no driver started", started, [])
        expect(f"{name}: it says why", any("no live supervisor" in s for s in said), said)


def case_090_the_wait_between_cycles_ends_within_a_poll_of_the_supervisor_exit(expect):
    c = _cdir()
    sup, slept = _sup(c), []

    def sleep(s: float) -> None:
        slept.append(s)
        (c / coord.LOOP_LOCK).unlink(missing_ok=True)   # the supervisor exits during the idle wait

    rc = ld.drive(c, Path("repo"), [], sup, lambda s: None, runner=Runner(c), sleep=sleep)
    expect.equal("one POLL_S slice of the IDLE_S wait, then the driver ends", (slept, rc), ([ld.POLL_S], 0))
    expect("POLL_S is far under the idle wait", ld.POLL_S * 10 <= ld.IDLE_S)


def _survey(c: Path, *rows: tuple[str, str, str]) -> None:
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(d / land_lane.SURVEY, {"at": "2026-12-01T10:00:00+00:00",
                                            "rows": [{"name": n, "state": s, "tip": t} for n, s, t in rows]})


def case_100_a_branch_only_the_operator_can_move_is_no_path_in_flight(expect):
    """Review R1-2 of train-20261201T081124Z: STOPPED, NOT QUEUED after the watch ALERTED, and a review hold at the tip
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
    expect.equal("operator-held rows only: nothing in flight", ld.in_flight(c), None)
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap", "collected": True})
    expect("a collected hold gives the branch back to the review lane", "waiting in the survey: h" in (ld.in_flight(c) or ""))
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap"})
    coord.write_json(atts / "000002-q.json", {"branch": "q", "id": "2", "rc": 0, "watch": {"state": land_lane.IN_QUEUE}})
    expect("a queue watch not yet ended is in flight", "queue watch: q" in (ld.in_flight(c) or ""))
    (atts / "000002-q.json").unlink()
    runs = c / coord.REVIEW_LANE_DIR / "runs"
    runs.mkdir(parents=True)
    coord.write_json(runs / "000001-r.json", {"branch": "r", "id": "1", "kind": "review"})
    expect("a reviewer still running is in flight", "review lane agent running: r" in (ld.in_flight(c) or ""))
    (runs / "000001-r.json").unlink()
    _survey(c, ("s", "STOPPED", "a" * 40), ("w", "READY", "d" * 40))
    expect("a READY branch the train lane builds next is in flight", "waiting in the survey: w" in (ld.in_flight(c) or ""))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
