#!/usr/bin/env python3
"""Cases of landing_driver.py (kb/Work PB6580): the driver's cycle runs the landing step and the review step back to back
(the run record names the step BEFORE it runs), waits FAST_S while a path is in flight and IDLE_S when none is, ends under a
stop, is ONE per coordination directory (an OS lock a dead process releases, so `ensure` resumes a dead driver and never
starts a second), measures a wait between steps as a defect, and is started by the supervisor.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_driver/test_landing_driver.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ld = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_driver.py
import coord  # noqa: E402
import land_lane  # noqa: E402

ORCH = Path(ld.__file__).resolve().parent


def _cdir() -> Path:
    c = scratch_dir("landing-driver-") / "coord"
    c.mkdir()
    return c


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
    wait = ld.cycle(c, Path("repo"), ["--max-agents", "1"], "t0", said.append, r)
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
    wait = ld.cycle(c, Path("repo"), [], "t0", lambda s: None, Runner(c))
    expect.equal("a train cycle in flight: the fast wait, not the supervisor's period", wait, ld.FAST_S)
    expect("the fast wait is far under the lane period the supervisor ticked at", ld.FAST_S * 4 <= ld.IDLE_S)


def case_030_a_failed_step_is_said_and_the_next_step_still_runs(expect):
    c = _cdir()
    r, said = Runner(c, rc=3), []
    ld.cycle(c, Path("repo"), [], "t0", said.append, r)
    expect.equal("both steps ran though the first failed", len(r.seen), 2)
    expect("the failure is said with its step", any("step land failed (exit 3)" in s for s in said), said)


def case_040_a_stop_ends_the_driver_and_starts_no_step(expect):
    c = _cdir()
    (c / "STOP").write_text("x", encoding="utf-8", newline="\n")
    r, said = Runner(c), []
    rc = ld.drive(c, Path("repo"), [], said.append, runner=r, sleep=lambda s: None)
    expect.equal("no step ran under the loop's STOP and the driver returned 0", (r.seen, rc), ([], 0))
    expect("it ended with no run record left", not (ld.driver_dir(c) / ld.RUN).exists())


def case_050_one_driver_per_coordination_directory_and_a_dead_one_is_resumed(expect):
    from gate_slot import ExclusiveLock
    c = _cdir()
    started: list[list[str]] = []
    held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "planted driver")
    said: list[str] = []
    r = Runner(c)
    ld.drive(c, Path("repo"), [], said.append, once=True, runner=r)
    expect.equal("a second driver finds the lock taken, runs no step and says who holds it", r.seen, [])
    expect("it names the holder", any("planted driver" in s for s in said), said)
    ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("`ensure` starts no second driver beside a live one", started, [])
    held.release()
    ld.ensure(c, ["--repo", "r"], said.append, start=lambda argv, log: started.append(argv) or 1)
    expect.equal("with the lock free (the driver died) `ensure` starts one that runs `drive`",
                 [a[a.index("drive")] for a in started], ["drive"])
    r2 = Runner(c)
    ld.drive(c, Path("repo"), [], said.append, once=True, runner=r2)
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
