#!/usr/bin/env python3
"""Cases of landing_driver.py (kb/Work PB6580): the driver's cycle runs the landing step and the review step back to back
(the run record names the step BEFORE it runs), waits FAST_S while a path is in flight and IDLE_S when none is, ends under a
stop or once its supervisor is gone (the loop's lock no longer names it alive: any exit, the in-place restart), is ONE
per coordination directory (an OS lock a dead process releases, so `ensure` resumes a dead driver and never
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
    """A coordination directory; `supervised`: its loop lock names this live process (SUP), as orchestrate.ps1 Take-Lock
    writes it."""
    c = scratch_dir("landing-driver-") / "coord"
    c.mkdir()
    if supervised:
        _lock(c, SUP)
    return c


SUP = os.getpid()


def _lock(c: Path, pid: int, before_start: bool = False) -> None:
    """The loop lock naming `pid`, dated from THIS process's real start (never the Python clock, which the runner's clock
    proof moves): a second after it (its writer), or a day before it (`before_start`: the PID was reused, so the lock is
    stale, `coord.lock_held`)."""
    born = coord.process_start_time(SUP)
    if born is None:
        raise RuntimeError(f"the start time of this process (PID {SUP}) cannot be read; the lock fixtures need it")
    at = born + (-dt.timedelta(days=1) if before_start else dt.timedelta(seconds=1))
    (c / coord.LOOP_LOCK).write_text(json.dumps({"pid": pid, "started_at": at.isoformat()}),
                                     encoding="utf-8", newline="\n")


def _no_wait(limit: int = 1000):
    """A sleep seam that returns at once and fails after `limit` waits: a driver that does not end is a RED, never a hang."""
    calls = [0]

    def nap(_s: float) -> None:
        calls[0] += 1
        if calls[0] > limit:
            raise AssertionError(f"the driver did not end after {limit} waits")
    return nap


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
    wait = ld.cycle(c, Path("repo"), ["--max-agents", "1"], "t0", SUP, said.append, r)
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
    wait = ld.cycle(c, Path("repo"), [], "t0", SUP, lambda s: None, Runner(c))
    expect.equal("a train cycle in flight: the fast wait, not the supervisor's period", wait, ld.FAST_S)
    expect("the fast wait is far under the lane period the supervisor ticked at", ld.FAST_S * 4 <= ld.IDLE_S)


def case_030_a_failed_step_is_said_and_the_next_step_still_runs(expect):
    c = _cdir()
    r, said = Runner(c, rc=3), []
    ld.cycle(c, Path("repo"), [], "t0", SUP, said.append, r)
    expect.equal("both steps ran though the first failed", len(r.seen), 2)
    expect("the failure is said with its step", any("step land failed (exit 3)" in s for s in said), said)


def case_040_a_stop_ends_the_driver_and_starts_no_step(expect):
    c = _cdir()
    (c / "STOP").write_text("x", encoding="utf-8", newline="\n")
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], SUP, said.append, runner=r, sleep=_no_wait())
    expect.equal("no step ran under the loop's STOP and the driver returned 0", (r.seen, rc), ([], 0))
    expect("it ended with no run record left", not (ld.driver_dir(c) / ld.RUN).exists())


def case_050_one_driver_per_coordination_directory_and_a_dead_one_is_resumed(expect):
    from gate_slot import ExclusiveLock
    c = _cdir()
    started: list[list[str]] = []
    held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "planted driver")
    said: list[str] = []
    r = Runner(c)
    ld.drive(c, Path("repo"), [], SUP, said.append, once=True, runner=r)
    expect.equal("a second driver finds the lock taken, runs no step and says who holds it", r.seen, [])
    expect("it names the holder", any("planted driver" in s for s in said), said)
    ld.ensure(c, SUP, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("`ensure` starts no second driver beside a live one", started, [])
    held.release()
    ld.ensure(c, SUP, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("with the lock free (the driver died) `ensure` starts one that runs `drive` for its supervisor",
                 [a[a.index("drive"):a.index("drive") + 3] for a in started], [["drive", "--supervisor-pid", str(SUP)]])
    r2 = Runner(c)
    ld.drive(c, Path("repo"), [], SUP, said.append, once=True, runner=r2)
    expect.equal("the resumed driver runs the cycle from the lanes' own state", len(r2.seen), 2)


def case_055_the_driver_ends_once_its_supervisor_is_gone_by_any_exit_or_restart(expect):
    """Review R1-1 of PB6580: the supervisor's exits that write no stop file (circuit breaker, owner question, -MaxUnits,
    Ctrl+C: its `finally` removes the lock; a killed process: the lock is stale) and its in-place restart (a new PID takes
    the lock) each end the driver, before a step and during its wait, and `ensure` starts none for a supervisor gone."""
    dead = 2 ** 22 + 3   # no process: process ids stay far below this on Windows and Linux hosts the gate runs on
    exits = {"its lock removed (every orderly exit)": lambda c: (c / coord.LOOP_LOCK).unlink(),
             "its lock stale (a killed supervisor whose PID another process now has)": lambda c: _lock(c, SUP, before_start=True),
             "its lock naming the restarted successor": lambda c: _lock(c, SUP + 1)}
    for why, end in exits.items():
        c = _cdir()
        expect.equal(f"alive while the lock names it ({why})", ld.supervisor_gone(c, SUP), None)
        end(c)
        r, said = Runner(c), []
        rc = ld.drive(c, Path("repo"), [], SUP, said.append, runner=r, sleep=_no_wait())
        expect.equal(f"{why}: no step ran and the driver returned 0", (r.seen, rc), ([], 0))
        expect(f"{why}: it says it ends and why", any("the driver ends" in s and str(SUP) in s for s in said), said)
        started: list[list[str]] = []
        ld.ensure(c, SUP, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
        expect.equal(f"{why}: `ensure` starts no driver for a supervisor gone", started, [])
    c = _cdir()
    r, said, naps = Runner(c), [], []

    def nap(s: float) -> None:   # the supervisor exits during the driver's wait between cycles
        naps.append(s)
        if len(naps) == 2:
            (c / coord.LOOP_LOCK).unlink()
    rc = ld.drive(c, Path("repo"), [], SUP, said.append, runner=r, sleep=nap)
    expect.equal("an exit during the wait ends the driver within one slice, after one cycle",
                 (len(r.seen), naps, rc), (2, [ld.SLICE_S, ld.SLICE_S], 0))
    c = _cdir(supervised=False)
    _lock(c, dead)
    expect("a lock whose supervisor PID no longer runs is stale: gone", "stale" in (ld.supervisor_gone(c, dead) or ""))
    c = _cdir()
    (c / coord.LOOP_LOCK).write_text("", encoding="utf-8", newline="\n")
    expect.equal("a lock being written (Take-Lock creates, then writes) is no proof of an exit",
                 ld.supervisor_gone(c, SUP), None)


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
    expect("and names itself, so the driver ends with it", "'--supervisor-pid', \"$PID\"" in ps1)
    steps = dict(ld.cycle_steps(Path("c"), Path("r"), []))
    expect.equal("the cycle's steps are the landing lane's tick and the review lane's tick",
                 [Path(steps[k][1]).name for k in ("land", "review")], ["land_lane.py", "review_lane.py"])
    expect("the driver ends under every stop the lanes honour: it reads land_lane.loop_stop", land_lane.loop_stop(_cdir()) is None)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
