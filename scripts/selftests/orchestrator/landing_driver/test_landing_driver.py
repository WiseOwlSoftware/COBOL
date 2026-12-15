#!/usr/bin/env python3
"""Cases of landing_driver.py: the driver's cycle runs, for every account lane in turn, the landing step and the review
step back to back as that lane's account (the run record names the lane and step BEFORE it runs); each lane acts unless a
stop addressed to it, its quota or its account says otherwise, and never depends on a supervisor; a supervisor's
settings apply to its own lane while it holds the loop; the driver waits FAST_S while a lane that acts has a path in
flight and IDLE_S when none has, is ONE per coordination directory (an OS lock a dead process releases, so `ensure`
resumes a dead driver and never starts a second), measures a wait between steps as a defect, names every lane's path
in flight with the step that moves it next (`paths`, from the lanes' own records), and follows main: it adopts a
stable landing while no supervisor does, and hands its lock to exactly one successor when its own code changed. The
replay cases rebuild the recorded shapes of a host restart with nobody logged on, of the hand loop that ended when its
list had landed, of a caller that ends, and of a lane above its quota line that the owner's grant, recorded by the
`grant` verb, lets act.
Every world the driver touches is a seam here: no real driver, step, agent, quota reading or account check runs, but
the owner's grant replay's quota reading, which is real over a planted coordination directory and a scratch HOME. The
replays whose trigger is the launch itself launch for real (detached.spawn_detached) a stub in a scratch main checkout
that runs this code's `drive` once on planted steps, against a planted coordination directory.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/landing_driver/test_landing_driver.py"""
from __future__ import annotations

import contextlib
import dataclasses
import datetime as dt
import io
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

import selftest_cases
import sharedfile
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

ld = selftest_cases.subject(__file__)   # scripts/orchestrator/landing_driver.py
import account  # noqa: E402
import coord  # noqa: E402
from pipeline import owner  # noqa: E402  (the environment of an account, which account runs as a lane)
from pipeline import quota as quota_mod  # noqa: E402  (the quota decision a lane is planned by)
import jobs  # noqa: E402
import land_lane  # noqa: E402
import landing_measure  # noqa: E402
import live_tools  # noqa: E402
import review_findings  # noqa: E402
import review_lane  # noqa: E402
import train_state  # noqa: E402

ORCH = Path(ld.__file__).resolve().parent
OPERATOR, MYTHOS = "operator", "mythos"
DEAD_PID = 2 ** 22 + 12345   # no process has it (detached.py's own self-test reads it dead)


class Stop(Exception):
    """Raised by a planted sleep to end a drive that runs more than one cycle."""


def _cdir(supervised: bool = False) -> Path:
    """A coordination directory whose operator-session.json names account 2's config dir (the operator lane, as on the
    host); `supervised` plants the loop lock of a live supervisor of the operator lane (this test process)."""
    c = scratch_dir("landing-driver-") / "coord"
    c.mkdir()
    coord.write_json(c / "operator-session.json", {"account": "account2",
                                                   "config_dir": str(account.by_name("account2").config_dir)})
    if supervised:
        _lock(c, os.getpid())
    return c


def _started(pid: int) -> str:
    """A started_at that names `pid` as its writer: from the process's own start time, never the wall clock (the gate
    shifts the clock: self_test_clock.py), as coord's own self-test does."""
    born = coord.process_start_time(pid) or dt.datetime.now(dt.timezone.utc)
    return (born + dt.timedelta(seconds=1)).isoformat()


def _lock(c: Path, pid: int, lane: str | None = OPERATOR, name: str = coord.LOOP_LOCK) -> dict:
    """The loop lock orchestrate.ps1 Take-Lock writes, naming `pid` and its `lane` (None: a supervisor older than the
    lane's record); `name` coord.LOOP_LAST plants the lock a supervisor released as it ended."""
    held = {"pid": pid, "started_at": _started(pid), "host": "h", **({"lane": lane} if lane else {})}
    (c / name).write_text(json.dumps(held), encoding="utf-8", newline="\n")
    return held


def _fleet_stop(c: Path, pid: int, why: str = "context-hard") -> Path:
    """The loop's fleet stop as orchestrate.ps1 Write-FleetStop writes it for its own wind-down, naming `pid` as its
    writer."""
    path = coord.fleet_stop(c / "scratch", "loop")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps({"writer": coord.FLEET_STOP_WRITER, "pid": pid, "why": why, "started_at": _started(pid)}),
                    encoding="utf-8", newline="\n")
    return path


class Runner:
    """A planted process runner: records each step's lane (read from the account its environment names), its script,
    the run record's lane and step as the step starts, and its argv."""

    def __init__(self, cdir: Path, rc: int = 0):
        self.cdir, self.rc, self.seen, self.argvs = cdir, rc, [], []

    def __call__(self, argv: list[str], timeout: int, env) -> tuple[int, str]:
        run = coord.read_json(ld.driver_dir(self.cdir) / ld.RUN, None)
        lane = ld.owner.mine(self.cdir, env)
        self.seen.append((lane, Path(argv[1]).name, (run["lane"], run["step"]) if run else None))
        self.argvs.append(argv)
        return self.rc, f"ran {Path(argv[1]).name}"

    def scripts(self) -> list[tuple[str, str]]:
        return [(lane, name) for lane, name, _ in self.seen]


@dataclasses.dataclass(frozen=True)
class Kept:
    """What a planted adoption answers: the checkout stays (adopt_main.Adoption's `line`)."""
    line: str = "adopt main: current (planted)"


def _no_start(argv, log, cwd=None) -> int:
    raise AssertionError(f"a planted world starts no process: {argv}")


def _world(runner=None, quota=None, check=None, sleep=None, **planted) -> "ld.World":
    """A world where nothing real runs: the steps are `runner`'s, every quota reads `go` and every account checks out,
    no adoption moves anything, HEAD never changes and no successor starts, unless the case plants otherwise (`planted`:
    World's adopt, head, own, start); a sleep ends a drive that would cycle again."""
    def stop(s: float) -> None:
        raise Stop()
    return ld.World(runner=runner or (lambda argv, t, env: (0, "")), quota=quota or (lambda *a: quota_mod.QuotaRead("go")),
                    check=check or (lambda *a: ""), sleep=sleep or stop,
                    **{"adopt": lambda repo, cdir: Kept(), "head": lambda repo: "1" * 40, "own": lambda repo: (),
                       "start": _no_start, **planted})


def _drive(c: Path, world, said=None, once=False, repo: Path = Path("repo")) -> int | None:
    """drive() until it returns, or until its planted sleep ends it (None)."""
    try:
        return ld.drive(c, repo, (said.append if said is not None else (lambda s: None)), world=world, once=once)
    except Stop:
        return None


@contextlib.contextmanager
def _no_session_env():
    """The environment of a process no session started: no CLAUDE_CONFIG_DIR and no Claude Code session variables."""
    saved = {k: v for k, v in os.environ.items() if k == account.ENV or k.startswith(("CLAUDECODE", "CLAUDE_CODE"))}
    for k in saved:
        del os.environ[k]
    try:
        yield
    finally:
        os.environ.update(saved)


def _survey(c: Path, lane: str, *rows: tuple[str, str, str], foreign: str = "") -> None:
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c, lane), {"at": "2026-12-01T10:00:00+00:00", "rows": [
        {"name": n, "state": s, "tip": t, "foreign": foreign} for n, s, t in rows]})


def _lane_job(c: Path, job_id: str, kind: str, branch: str, head: str, *, pid: int | None = None,
              started: str | None = None) -> jobs.Job:
    """A review lane agent's job (review_lane.launch's shape: its kind's role, its exit its result), with no result
    yet: its agent runs, or the jobs step resumes it."""
    return jobs.register(c, subject=branch, role=review_lane.JOB_ROLE[kind], job_id=job_id, head=head, pid=pid,
                         argv=["claude", "-p", "--agent", review_lane.ROLE[kind]], ends_at_exit=True,
                         now=dt.datetime.fromisoformat(started).timestamp() if started else None)


def _train_lane(c: Path, lane: str = MYTHOS) -> Path:
    d = c / "train-lane" / lane
    d.mkdir(parents=True, exist_ok=True)
    return d


def case_010_a_cycle_runs_every_lane_s_steps_as_that_lane_s_account(expect):
    """Section 9.4 decision 1: one driver serves every account lane; each lane's land and review ticks run as processes
    of that lane's account (CLAUDE_CONFIG_DIR set to its config dir, or unset for the default account), so each surveys
    its own branches and its agents spend its own quota."""
    c = _cdir()
    r, said = Runner(c), []
    wait = ld.cycle(c, Path("repo"), "t0", said.append, _world(r))
    expect.equal("the operator's land and review ticks, then the mythos lane's, each with the run record naming its lane "
                 "and step before it runs",
                 r.seen, [(OPERATOR, "land_lane.py", (OPERATOR, "land")), (OPERATOR, "review_lane.py", (OPERATOR, "review")),
                          (MYTHOS, "land_lane.py", (MYTHOS, "land")), (MYTHOS, "review_lane.py", (MYTHOS, "review"))])
    steps = [(s["lane"], s["step"], s["event"]) for s in landing_measure.read_steps(c)]
    expect.equal("each step's start and end are recorded with its lane, in order",
                 steps, [(ln, st, ev) for ln in (OPERATOR, MYTHOS) for st in ("land", "review") for ev in ("start", "end")])
    expect.equal("nothing in flight: the idle wait", wait, ld.IDLE_S)
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
    expect.equal("the run record ends the cycle with no step, and both lanes acting as their own accounts",
                 (run["step"], {k: (v["mode"], v["account"]) for k, v in run["lanes"].items()}),
                 (None, {OPERATOR: (ld.ACT, "account2"), MYTHOS: (ld.ACT, "account1")}))


def case_020_a_path_in_flight_of_a_lane_that_acts_makes_the_driver_cycle_again_within_the_fast_wait(expect):
    c = _cdir()
    train_state.append(train_state.journal_path(_train_lane(c), "t"), 0.0, "planned", train="t", members=[["m", "1" * 40]])
    wait = ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(Runner(c)))
    expect.equal("the mythos lane's train in flight: the fast wait, not the supervisor's period", wait, ld.FAST_S)
    expect("the fast wait is far under the lane period the supervisor ticked at", ld.FAST_S * 4 <= ld.IDLE_S)
    quota = lambda cd, name, tele: quota_mod.QuotaRead("go" if name == "account2" else "hold-day")  # noqa: E731
    expect.equal("the same train while its lane observes: nothing the driver's next cycle can move, the idle wait",
                 ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(Runner(c), quota=quota)), ld.IDLE_S)


def case_030_a_failed_step_is_said_and_the_next_step_still_runs(expect):
    c = _cdir()
    r, said = Runner(c, rc=3), []
    ld.cycle(c, Path("repo"), "t0", said.append, _world(r))
    expect.equal("every step ran though each failed", len(r.seen), 4)
    expect("the failure is said with its lane and step", any("operator: step land failed (exit 3)" in s for s in said), said)


def _person_stop(path: Path) -> None:
    """A stop a person writes (stop.ps1: an empty file)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("", encoding="utf-8", newline="\n")


def case_040_a_stop_turns_only_the_lanes_it_addresses_to_observe(expect):
    """Section 9.4 decision 2(a): the owner's global stop addresses every lane; the loop's STOP and its fleet stop
    address the lane of the supervisor that runs or last ran the loop (the lane its lock names, kept when it ends), and
    every lane while none has recorded one. A STOP a person wrote stands until a person clears it; the fleet stop is the
    supervisor's own and ends with it. A lane under a stop runs the landing tick with --observe alone, and its line names
    who wrote the stop. The replays: a supervisor that never configured the driver (-LandLaneSeconds 0) beside the
    settings record of an earlier supervisor of the other lane, and the fleet stop of a supervisor that has ended."""
    def last_operator(c):   # the operator's supervisor ran the loop and ended: its released lock names its lane
        _lock(c, DEAD_PID, OPERATOR, coord.LOOP_LAST)
    for name, arrange, observing, by in (
            ("the owner's global stop", lambda c: _person_stop(coord.global_stop(str(c))), {OPERATOR, MYTHOS},
             "a person's (stop.ps1 -Global)"),
            ("the loop's STOP, no supervisor recorded", lambda c: _person_stop(c / "STOP"), {OPERATOR, MYTHOS},
             "a person's (stop.ps1)"),
            ("the loop's STOP while the operator's supervisor holds the loop",
             lambda c: (_lock(c, os.getpid()), _person_stop(c / "STOP")), {OPERATOR}, "a person's (stop.ps1)"),
            ("the loop's STOP after the operator's supervisor ended", lambda c: (last_operator(c), _person_stop(c / "STOP")),
             {OPERATOR}, "it stands until stop.ps1 -Clear"),
            ("REPLAY: the operator's supervisor never configured the driver, an earlier mythos supervisor's settings are on "
             "record, and the owner's STOP", lambda c: (
                 (c / coord.LOOP_SUPERVISOR).parent.mkdir(parents=True, exist_ok=True),
                 coord.write_json(c / coord.LOOP_SUPERVISOR, {"lane": MYTHOS, "pid": DEAD_PID, "started_at": "t", "settings": {}}),
                 _lock(c, os.getpid()), _person_stop(c / "STOP")), {OPERATOR}, "a person's (stop.ps1)"),
            ("the fleet stop of the operator's live supervisor", lambda c: (_lock(c, os.getpid()), _fleet_stop(c, os.getpid())),
             {OPERATOR}, f"written by supervisor pid {os.getpid()} for its own wind-down (context-hard)"),
            ("REPLAY: the fleet stop of a supervisor that has ended", lambda c: (last_operator(c), _fleet_stop(c, DEAD_PID)),
             set(), ""),
            ("the fleet stop with no recorded writer, while the operator's supervisor holds the loop",
             lambda c: (_lock(c, os.getpid()), _person_stop(coord.fleet_stop(c / "scratch", "loop"))), {OPERATOR},
             f"written by supervisor pid {os.getpid()} for its own wind-down"),
            ("the fleet stop with no recorded writer, after the operator's supervisor ended",
             lambda c: (last_operator(c), _person_stop(coord.fleet_stop(c / "scratch", "loop"))), set(), "")):
        c = _cdir()
        arrange(c)
        r, said = Runner(c), []
        rc = _drive(c, _world(r), said, once=True)
        want = [(ln, s) for ln in (OPERATOR, MYTHOS) for s in (("land_lane.py",) if ln in observing else
                                                                 ("land_lane.py", "review_lane.py"))]
        expect.equal(f"{name}: only the lanes it addresses observe (the landing tick alone)", (r.scripts(), rc), (want, 0))
        observed = {ln for (ln, s, _), argv in zip(r.seen, r.argvs) if "--observe" in argv}
        expect.equal(f"{name}: their tick carries --observe", observed, observing)
        expect(f"{name}: each observing lane says it observes, why, and who wrote the stop",
               all(any(f"driver: {ln}: OBSERVE (" in s and "STOP" in s and by in s for s in said) for ln in observing), said)
        if not observing:
            expect(f"{name}: the stop that ended with its supervisor is removed by the reader that found it so",
                   not coord.fleet_stop(c / "scratch", "loop").exists())
    expect("the run record is gone once the drive ends", not (ld.driver_dir(c) / ld.RUN).exists())


def case_050_one_driver_per_coordination_directory_and_a_dead_one_is_resumed(expect):
    """One driver per coordination directory: a second waits HANDOVER_S for the lock and ends; a probe that holds the
    lock for an instant (an `ensure`) delays a fresh driver and never ends it (the replay); `wake` takes no lock at all
    and reads whether a driver runs from its run record; a dead driver is resumed by `ensure`."""
    from pipeline import capacity
    from pipeline.capacity import ExclusiveLock
    c = _cdir()
    started: list[list[str]] = []
    held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "planted driver")
    said: list[str] = []
    r, slept = Runner(c), []
    _drive(c, _world(r, sleep=slept.append), said, once=True)
    expect.equal("a second driver waits HANDOVER_S for the lock, finds it still taken and runs no step",
                 (r.seen, slept), ([], [1] * ld.HANDOVER_S))
    expect("it names the holder", any("planted driver" in s for s in said), said)
    took: list[str] = []
    real = ExclusiveLock.try_take.__func__
    capacity.ExclusiveLock.try_take = classmethod(lambda cls, path, label: took.append(label) or real(cls, path, label))
    try:
        woke: list[str] = []
        ld.wake(c, "w9 D READY bD", woke.append)
        ld.write_run(c, _started(os.getpid()), {})   # this process as a driver that runs
        ld.wake(c, "w9 E READY bE", woke.append)
    finally:
        capacity.ExclusiveLock.try_take = classmethod(real)
        (ld.driver_dir(c) / ld.RUN).unlink(missing_ok=True)
    expect.equal("`wake` takes no lock: whether a driver runs is its run record's (`running`)", took, [])
    expect.equal("... with no live record none runs; with one, it names the driver's pid",
                 ["none runs" in woke[0], f"its next cycle starts within {ld.POLL_S} s (pid {os.getpid()})" in woke[1]],
                 [True, True])
    ld.ensure(c, Path("r"), said.append, start=lambda argv, log, cwd=None: started.append(argv) or 1)
    expect.equal("`ensure` starts no second driver beside a live one", started, [])
    held.release()
    ld.ensure(c, Path("r"), said.append, start=lambda argv, log, cwd=None: started.append(argv) or 1)
    expect.equal("with the lock free (the driver died) `ensure` starts one that runs `drive`, bound to nothing",
                 [(a[a.index("drive")], "--supervisor-pid" in a) for a in started], [("drive", False)])
    r2 = Runner(c)
    _drive(c, _world(r2), said, once=True)
    expect.equal("the resumed driver runs the cycle from the lanes' own state", len(r2.seen), 4)
    probe = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "landing_driver.py ensure")   # an ensure's probe
    waited: list[float] = []

    def sleep(s: float) -> None:
        waited.append(s)
        if len(waited) == 3:
            probe.release()
    r3, said3 = Runner(c), []
    _drive(c, _world(r3, sleep=sleep), said3, once=True)
    expect.equal("REPLAY: a probe that held the lock as a fresh driver first tried it delays that driver, never ends it",
                 (len(r3.seen), waited, any("another driver runs" in s for s in said3)), (4, [1, 1, 1], False))


def case_060_a_lane_s_steps_are_the_measure_s_steps_in_its_order(expect):
    """The gap rule (landing_measure.step_gaps, its self-test's arm) measures the wait from one step to the next of ONE
    lane in one cycle by the measure's own step names: each lane's steps must be exactly those, in that order."""
    expect.equal("a lane's steps are landing_measure.DRIVER_STEP_NAMES, in order",
                 tuple(n for n, _ in ld.cycle_steps(Path("c"), Path("r"), [])), landing_measure.DRIVER_STEP_NAMES)
    c = _cdir()
    ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(Runner(c)))
    expect.equal("the driver's step records are the measure's, and the measure finds no wait inside a lane",
                 landing_measure.step_gaps(landing_measure.read_steps(c)), [])


def case_070_the_supervisor_ensures_the_driver_and_the_cycle_is_the_lanes_own_ticks(expect):
    ps1 = (ORCH / "orchestrate.ps1").read_text(encoding="utf-8")
    expect("the supervisor's lane step ensures the driver, in the background, naming itself", "'landing_driver.py'" in ps1
           and "'ensure'" in ps1 and "Start-DriverCall" in ps1 and "'--supervisor-pid', \"$PID\"" in ps1)
    expect("the supervisor ticks no lane itself: the driver is the one thing that runs them (no step waits for its timer)",
           "'land_lane.py'" not in ps1 and "'review_lane.py'" not in ps1 and "Wait-LaneTick" not in ps1)
    steps = dict(ld.cycle_steps(Path("c"), Path("r"), []))
    expect.equal("a lane's steps are the landing lane's tick and the review lane's tick, from the adopted checkout",
                 [Path(steps[k][1]).relative_to(Path("r")).as_posix() for k in ("land", "review")],
                 ["scripts/orchestrator/land_lane.py", "scripts/orchestrator/review_lane.py"])
    expect("no stop stands in a fresh directory, for either lane",
           land_lane.loop_stop(_cdir(), OPERATOR) is None and land_lane.loop_stop(_cdir(), MYTHOS) is None)


def case_080_the_supervisor_configures_its_own_lane_and_the_driver_outlives_it(expect):
    """Section 9.4 decision 3: what the supervisor's `ensure` passes is its own lane's settings, recorded with it and in
    force while it holds the loop; the other lane, and every lane once the supervisor is gone, runs on the tick
    defaults; no lane's mode depends on the supervisor. Its lane is the one its lock names (Take-Lock
    records it), never the environment of the `ensure` that passes the settings: here that environment is the other
    account's, and a lock that names no lane (a supervisor older than the record) records nothing."""
    c = _cdir(supervised=True)   # the operator's supervisor holds the loop
    said: list[str] = []
    s = ld.Settings(("claude-x",), "bypassPermissions", 0, "tele")
    saved = os.environ.get(account.ENV)
    os.environ.pop(account.ENV, None)   # the ensure process runs as the default account: the mythos lane
    try:
        ld.ensure(c, Path("r"), said.append, supervisor_pid=os.getpid(), settings=s, start=lambda argv, log, cwd=None: 7)
        again: list[str] = []
        ld.ensure(c, Path("r"), again.append, supervisor_pid=os.getpid(), settings=s, start=lambda argv, log, cwd=None: 7)
    finally:
        if saved is None:
            os.environ.pop(account.ENV, None)
        else:
            os.environ[account.ENV] = saved
    expect("the supervisor's settings are recorded for its own lane, said once",
           any("lane operator runs on the settings of supervisor pid" in x for x in said)
           and not any("runs on the settings" in x for x in again), (said, again))
    asked: list[tuple[str, object]] = []

    def quota(cd, name, tele):
        asked.append((name, tele))
        return quota_mod.QuotaRead("go")
    r = Runner(c)
    ld.cycle(c, Path("repo"), "t0", lambda x: None, _world(r, quota=quota))
    expect.equal("in force: the operator lane has no review step (--max-agents 0) and reads its quota from the "
                 "supervisor's telemetry directory; the mythos lane runs on the defaults",
                 (r.scripts(), asked), ([(OPERATOR, "land_lane.py"), (MYTHOS, "land_lane.py"), (MYTHOS, "review_lane.py")],
                                        [("account2", "tele"), ("account1", None)]))
    expect("the mythos review tick gets no supervisor's arguments", "--max-agents" not in r.argvs[-1], r.argvs[-1])
    (c / coord.LOOP_LOCK).unlink()   # the supervisor exits (its circuit breaker, an owner question, Ctrl+C)
    r2, said2 = Runner(c), []
    asked.clear()
    ld.cycle(c, Path("repo"), "t0", said2.append, _world(r2, quota=quota))
    expect.equal("with the supervisor gone both lanes still ACT, on the tick defaults",
                 (r2.scripts(), asked, any("OBSERVE" in x for x in said2)),
                 ([(ln, s) for ln in (OPERATOR, MYTHOS) for s in ("land_lane.py", "review_lane.py")],
                  [("account2", None), ("account1", None)], False))
    other = _cdir()
    expect("a supervisor that does not hold the loop's lock records nothing",
           "not recorded" in ld.configure(other, os.getpid(), s) and not (other / coord.LOOP_SUPERVISOR).exists())
    _lock(other, os.getpid(), lane=None)
    expect("a supervisor whose lock names no lane records nothing, and says why",
           "names no lane" in ld.configure(other, os.getpid(), s) and not (other / coord.LOOP_SUPERVISOR).exists())


def case_087_each_lane_s_quota_line_is_its_own(expect):
    """Section 9.4 decision 2(b): a quota above its line turns only its own lane to OBSERVE, naming the decision; a
    quota that cannot be read starts nothing that spends."""
    c = _cdir()
    r, said = Runner(c), []
    ld.cycle(c, Path("repo"), "t0", said.append,
             _world(r, quota=lambda cd, name, tele: quota_mod.QuotaRead("hold-day" if name == "account1" else "go")))
    expect.equal("account 1 above its line: the mythos lane observes, the operator lane acts",
                 r.scripts(), [(OPERATOR, "land_lane.py"), (OPERATOR, "review_lane.py"), (MYTHOS, "land_lane.py")])
    expect("it says why, and that no owner's grant is in force",
           any("driver: mythos: OBSERVE (account1's quota is above the line (hold-day; no owner's grant in force))" in s
               for s in said), said)

    def unreadable(*a):
        raise OSError("no telemetry")
    plan = ld.plan_lane(c, Path("repo"), MYTHOS, owner.lane_account(c), None, unreadable, lambda *a: "")
    expect.equal("an unreadable quota observes: nothing that spends starts", (plan.mode, plan.cause), (ld.OBSERVE, ld.QUOTA))


def case_090_a_lane_the_driver_cannot_act_as_observes_and_says_why(expect):
    """Section 9.4 decision 2(c): an account whose config directory is missing, or that `gh` or the remote refuse,
    is checked, never assumed; its lane observes and says why while the other lane acts. A lane no account runs as runs
    no step at all."""
    gone = account.Account("account9", scratch_dir("landing-driver-acct-") / "missing", True, {}, {})
    expect("the real check names a config directory that does not exist (before any command runs)",
           "config directory" in ld.can_act(Path("repo"), gone, {}) and "does not exist" in ld.can_act(Path("repo"), gone, {}))
    c = _cdir()
    r, said = Runner(c), []
    check = lambda repo, acct, env: "`gh auth status` failed (exit 1)" if acct.name == "account2" else ""  # noqa: E731
    ld.cycle(c, Path("repo"), "t0", said.append, _world(r, check=check))
    expect.equal("account 2 refused: the operator lane observes (its landing tick alone), the mythos lane acts",
                 r.scripts(), [(OPERATOR, "land_lane.py"), (MYTHOS, "land_lane.py"), (MYTHOS, "review_lane.py")])
    expect("it says which check failed", any("operator: OBSERVE (cannot act as account2: `gh auth status` failed" in s
                                             for s in said), said)
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
    expect.equal("the run record names the cause", run["lanes"][OPERATOR]["cause"], ld.ACCOUNT)
    (c / "operator-session.json").unlink()   # no operator recorded: both accounts read as the mythos lane
    r2, said2 = Runner(c), []
    ld.cycle(c, Path("repo"), "t0", said2.append, _world(r2))
    expect.equal("no account runs as the operator lane and two as mythos: neither lane runs a step", r2.seen, [])
    expect("each says why", any("operator: OBSERVE (cannot act as lane operator: no account" in s for s in said2)
           and any("mythos: OBSERVE (cannot act as lane mythos: more than one account" in s for s in said2), said2)


def case_095_replay_a_lane_that_cannot_act_the_health_line_stops_on_it_while_a_subject_waits(expect):
    """Section 9.4 decisions 2 and 6, the replay of a lane nobody drives: one account with no config directory (the
    real check), then one account whose quota is above its line. That lane observes and says why, the other acts, and
    the health line (lane_health.py, over the run record this cycle wrote) prints ⛔ for the observing lane while a row
    of its own waits, and a plain line saying ACT for the lane that acts."""
    import lane_health
    rules = {"red_rate_pct": 15, "wasted_pct": 20, "faults_24h": 0, "stalled_min": 30, "hand_24h": 2, "drift_stage_min": 6}
    missing = scratch_dir("landing-driver-noconfig-") / "missing"

    def no_config(repo, acct, env):   # the real check, with account 2's config directory gone
        return ld.can_act(repo, dataclasses.replace(acct, config_dir=missing), env) if acct.name == "account2" else ""
    arms = (("no config directory", OPERATOR, {"check": no_config}, "account: cannot act as account2: its config directory"),
            ("a quota above the line", MYTHOS,
             {"quota": lambda cd, name, tele: quota_mod.QuotaRead("hold-day" if name == "account1" else "go")},
             "quota: account1's quota is above the line (hold-day; no owner's grant in force)"))
    for arm, lane, planted, why in arms:
        other = MYTHOS if lane == OPERATOR else OPERATOR
        c = _cdir()
        _survey(c, OPERATOR, ("o1", "WAITING FOR REVIEW", "1" * 40))
        _survey(c, MYTHOS, ("m1", "IN FLIGHT", "2" * 40))
        _train_lane(c, OPERATOR), _train_lane(c, MYTHOS)   # each lane has a train lane directory, so each has a line
        r, said = Runner(c), []
        ld.cycle(c, Path("repo"), ld.now_iso(), said.append, _world(r, **planted))
        expect.equal(f"{arm}: the {lane} lane runs its landing tick alone, in OBSERVE; the {other} lane runs both steps",
                     sorted(r.scripts()), sorted([(lane, "land_lane.py"), (other, "land_lane.py"), (other, "review_lane.py")]))
        expect(f"{arm}: it says why", any(f"driver: {lane}: OBSERVE (" in s for s in said), said)
        run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
        now = dt.datetime.fromisoformat(run["at"]).timestamp() + 1
        got = {x.lstrip("⛔ ").split(" 7d:")[0]: x for x in lane_health.lines(c, now, rules)}
        expect(f"{arm}: the health line stops on the {lane} lane while its own row waits, naming the cause",
               got[lane].startswith("⛔ ") and f"driver OBSERVE ({why}" in got[lane]
               and "while 1 subject(s) of this lane are not terminal: " in got[lane], got[lane])
        expect(f"{arm}: the {other} lane's line is plain and says ACT", not got[other].startswith("⛔")
               and got[other].endswith("driver ACT"), got[other])


def case_100_a_branch_only_the_operator_can_move_is_no_path_in_flight(expect):
    """STOPPED, NOT QUEUED after the watch ALERTED, and a review hold at the tip
    wait for the operator, so they keep the driver at IDLE_S; work the driver's cycle (or a running step) advances keeps
    it at FAST_S."""
    c = _cdir()
    _survey(c, MYTHOS, ("s", "STOPPED", "a" * 40), ("n", "NOT QUEUED", "b" * 40), ("h", "WAITING FOR REVIEW", "c" * 40),
            ("q", "ENQUEUED", "e" * 40), ("r", "IN FLIGHT", "f" * 40))
    holds = c / coord.REVIEW_LANE_DIR / coord.REVIEW_LANE_HOLDS
    holds.mkdir(parents=True)
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap"})
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-n.json", {"branch": "n", "id": "1", "rc": 0, "watch": {"state": land_lane.ALERTED}})
    expect.equal("operator-held rows only: nothing in flight", ld.paths(c, MYTHOS), [])
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap", "collected": True})
    expect.equal("a collected hold gives the branch back to the review lane",
                 [(x.path, x.step) for x in ld.paths(c, MYTHOS)], [("h", "review")])
    coord.write_json(holds / "h.json", {"branch": "h", "head": "c" * 40, "why": "round cap"})
    coord.write_json(atts / "000002-q.json", {"branch": "q", "id": "2", "rc": 0, "watch": {"state": land_lane.IN_QUEUE}})
    expect.equal("a queue watch not yet ended is in flight", [(x.path, x.step) for x in ld.paths(c, MYTHOS)], [("q", "merge watch")])
    (atts / "000002-q.json").unlink()
    reviewer = _lane_job(c, "000001-r", review_lane.REVIEW, "r", "f" * 40)
    expect.equal("a reviewer still running is in flight", [(x.path, x.step) for x in ld.paths(c, MYTHOS)], [("r", "review")])
    jobs.end_start(c, reviewer.id, rc=0, end_head="f" * 40)
    _survey(c, MYTHOS, ("s", "STOPPED", "a" * 40), ("w", "READY", "d" * 40))
    expect.equal("a READY branch the train lane builds next is in flight", [(x.path, x.step) for x in ld.paths(c, MYTHOS)],
                 [("w", "build")])
    expect.equal("a path's line names it, its head and its step", ld.paths(c, MYTHOS)[0].line(),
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


def case_110_every_path_of_a_lane_is_named_once_with_the_step_that_moves_it_next(expect):
    """THE PATH RECORDS (module doc): each lane's own per-path record, read into one list per lane that the run record
    carries after every cycle and `status` prints; a train's members are its path, never listed again from the survey;
    an attempt or a review lane job is the path of the lane whose survey reads its branch as its own."""
    c = _cdir()
    jp = train_state.journal_path(_train_lane(c), "T1")
    train_state.append(jp, 0.0, "planned", train="T1", members=[["m1", "1" * 40], ["m2", "2" * 40]])
    train_state.append(jp, 0.0, "built", subject="T1", branch="train-T1", worktree="w", head="e" * 40, base="b",
                       merged=["m1", "m2"], dropped={})
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-y.json", {"branch": "y", "id": "1", "head": "f" * 40})   # no rc: running
    coord.write_json(atts / "000002-o.json", {"branch": "o", "id": "2", "head": "6" * 40})   # the operator's, running
    _lane_job(c, "000001-z", review_lane.CONFLICT, "z", "1" * 40)
    _survey(c, MYTHOS, ("m1", "READY", "2" * 40), ("x", "WAITING TO LAND", "3" * 40), ("y", "WAITING TO LAND", "f" * 40),
            ("b", "BOUNCED", "4" * 40), ("s", "STOPPED", "5" * 40), ("z", "STOPPED", "1" * 40))
    rows = coord.read_json(land_lane.survey_path(c, MYTHOS), {})
    rows["rows"].append({"name": "o", "state": "IN FLIGHT", "tip": "6" * 40, "foreign": "OTHER ACCOUNT"})
    coord.write_json(land_lane.survey_path(c, MYTHOS), rows)
    _survey(c, OPERATOR, ("o", "WAITING TO LAND", "6" * 40))
    got = [(x.path, x.step, x.head[:1]) for x in ld.paths(c, MYTHOS)]
    expect.equal("one entry per path of the lane, each at the step its own record names; the operator's attempt is not "
                 "the mythos lane's", got,
                 [("train T1", "gate", "e"), ("y", "land", "f"), ("z", "finish", "1"), ("x", "land", "3"), ("b", "finish", "4")])
    expect.equal("the operator's own attempt is its lane's one path: the mythos lane's attempt and finisher are not",
                 [(x.path, x.step) for x in ld.paths(c, OPERATOR)], [("o", "land")])
    ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(Runner(c)))
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
    expect.equal("the run record names every path in flight of each lane after the cycle, with its step and head",
                 [(x["path"], x["step"], x["head"][:1]) for x in run["lanes"][MYTHOS].get("paths", [])], got)
    said: list[str] = []
    ld.status(c, said.append)
    expect("status prints each lane's mode and paths, one line each", any(s.startswith("mythos: ACT; paths in flight: 5")
                                                                         for s in said)
           and any(s.strip().startswith("train T1 @ eeeeeeeeee: gate") for s in said), said)


def case_120_findings_and_conflict_finishers_due_are_paths_in_flight_by_the_review_lane_s_own_rule(expect):
    """FINDINGS -> finisher and CONFLICT -> finisher: a branch whose finisher the review lane's next tick starts is in
    flight (FAST_S) whatever survey state carries it (a FINDINGS branch reads DECISION, a CONFLICT stop STOPPED); one whose
    finisher already ran at this head is the operator's."""
    c = _cdir()
    fp = _findings(c, "F", "a" * 40)
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c, MYTHOS), {"at": "2026-12-01T10:00:00+00:00", "rows": [
        {"name": "F", "state": "DECISION", "tip": "a" * 40, "findings_file": str(fp), "worktree": "w", "report": "r.md"},
        {"name": "K", "state": "STOPPED", "tip": "b" * 40, "worktree": "w2"}]})
    atts = d / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-K.json", {"branch": "K", "id": "1", "rc": land_lane.EXIT_CONFLICT, "head": "9" * 40,
                                              "end_head": "b" * 40})
    expect.equal("a FINDINGS verdict and a CONFLICT stop: each a path whose next step is its finisher",
                 [(x.path, x.step) for x in ld.paths(c, MYTHOS)], [("F", "finish"), ("K", "finish")])
    finisher = _lane_job(c, "000001-K", review_lane.CONFLICT, "K", "b" * 40)
    jobs.end_start(c, finisher.id, rc=0, end_head="b" * 40)
    expect.equal("a conflict finisher that already ran at this head: the CONFLICT stop waits for the operator",
                 [(x.path, x.step) for x in ld.paths(c, MYTHOS)], [("F", "finish")])


def case_140_a_released_train_is_reviewed_in_the_same_cycle_and_a_clean_review_landed_in_the_next(expect):
    """The step transitions a path takes through the driver's own cycle: the land step's train lane releases a GREEN train
    (its branch reads WAITING FOR REVIEW) and the review step of the SAME lane in the SAME cycle reads that survey; a
    reviewer still running keeps the driver at FAST_S, so its CLEAN verdict (WAITING TO LAND) is landed by the next cycle's
    land step within FAST_S, never a supervisor period."""
    c = _cdir()
    seen: list[tuple[str, list[str]]] = []

    def runner(argv: list[str], timeout: int, env) -> tuple[int, str]:
        if ld.owner.mine(c, env) != MYTHOS:
            return 0, ""
        name = Path(argv[1]).name
        survey = coord.read_json(land_lane.survey_path(c, MYTHOS), {"rows": []})
        seen.append((name, [f"{r['name']}={r['state']}" for r in survey["rows"]]))
        if name == "land_lane.py" and len(seen) == 1:      # cycle 1: the train lane's step released train T (GREEN)
            _survey(c, MYTHOS, ("train-T", "WAITING FOR REVIEW", "a" * 40))
        elif name == "review_lane.py" and len(seen) == 2:  # the review lane starts the ONE reviewer
            _lane_job(c, "000001-T", review_lane.REVIEW, "train-T", "a" * 40)
        elif name == "land_lane.py" and len(seen) == 3:    # cycle 2: the reviewer stamped CLEAN; the survey reads it
            jobs.end_start(c, "000001-T", rc=0, end_head="a" * 40, verdict="CLEAN")
            _survey(c, MYTHOS, ("train-T", "WAITING TO LAND", "a" * 40))
        return 0, ""
    wait1 = ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(runner))
    expect.equal("GREEN -> review: the review step of the same cycle reads the released branch", seen[1],
                 ("review_lane.py", ["train-T=WAITING FOR REVIEW"]))
    expect.equal("a reviewer running: the driver cycles again within FAST_S", wait1, ld.FAST_S)
    wait2 = ld.cycle(c, Path("repo"), "t0", lambda s: None, _world(runner))
    expect.equal("CLEAN -> enqueue: the branch WAITING TO LAND is the next land step's, still within FAST_S",
                 ([(x.path, x.step) for x in ld.paths(c, MYTHOS)], wait2), ([("train-T", "land")], ld.FAST_S))


def case_150_a_lane_record_the_reader_cannot_read_is_said_and_read_as_a_path_in_flight(expect):
    """Silent-failure lens: a survey row with no name (a record the reader cannot read) neither ends the driver nor slows
    it to IDLE_S; it is said, and the next cycle comes within FAST_S."""
    c = _cdir()
    d = land_lane.lane_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c, MYTHOS), {"at": "2026-12-01T10:00:00+00:00", "rows": [{"state": "READY", "tip": "a"}]})
    said: list[str] = []
    wait = ld.cycle(c, Path("repo"), "t0", said.append, _world(Runner(c)))
    expect.equal("an unreadable record: the fast wait", wait, ld.FAST_S)
    expect("it is said with its lane and cause", any("mythos: the paths in flight could not be read (KeyError" in s for s in said), said)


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
            raise Stop()

    _drive(c, _world(runner, sleep=sleep), said)
    expect.equal("one POLL_S slice of the idle wait, then the woken cycle, then its own wait",
                 (slept, len(runner.seen)), ([ld.POLL_S, ld.POLL_S], 8))
    expect("the wake is said with the path it names", any("woken (w9 A DONE bA)" in s for s in said), said)
    expect("wake says the running driver takes it", any("its next cycle starts within" in s for s in said), said)


def case_170_a_wake_during_a_cycle_leaves_no_wait_after_it_and_wake_alone_starts_no_driver(expect):
    c = _cdir()
    said: list[str] = []

    class WakingRunner(Runner):
        def __call__(self, argv: list[str], timeout: int, env) -> tuple[int, str]:
            if not self.seen:
                ld.wake(c, "w9 B READY bB", said.append)   # a path that started after the cycle's survey read the tree
            return super().__call__(argv, timeout, env)

    slept: list[float] = []

    def sleep(s: float) -> None:
        slept.append(s)
        raise Stop()

    runner = WakingRunner(c)
    _drive(c, _world(runner, sleep=sleep), said)
    expect.equal("the wake inside cycle 1 starts cycle 2 with no wait between them", len(runner.seen), 8)
    expect.equal("only cycle 2's own wait slept", slept, [ld.POLL_S])
    bare, out = _cdir(), []
    ld.wake(bare, "w9 C DONE bC", out.append)
    expect("with no driver, wake writes its record, starts nothing and names `ensure`",
           (ld.driver_dir(bare) / ld.WAKE).exists() and not (ld.driver_dir(bare) / ld.RUN).exists()
           and any("none runs; the next `ensure` starts one" in s for s in out), out)


# ── the replays ───────────────────────────────────────────────────────────────────────────────────────────────────────
#: The restart replay: the records both lanes held when the host restarted itself for an update with nobody logged on,
#: in their recorded shapes and names (the train lane's history, the review lane's runs). The mythos lane's train had
#: been bisected to a subset whose GREEN release the lane refused and re-gated: a gate in flight whose holder the restart
#: killed. The subset's branch, reviewed CLEAN, was WAITING TO LAND. The operator lane's two conflict finishers were
#: running: runs whose runners the restart killed. No supervisor and no session ran afterwards, so nothing ticked either
#: lane until a person logged on.
RESTART_TRAIN = "20261212T074209Z-b1"
RESTART_HEAD = "c2254ec23022f7265258fb095dd4d804d905658a"
RESTART_FINISHERS = (("000781-20261212T091132Z", "worktree-agent-ae2fcb22f9da60a07", "78a25529fd7b789192a07469148268b9cdef8886",
                      "2026-12-12T09:11:32+00:00"),
                     ("000782-20261212T091353Z", "worktree-agent-afc4e6dd76d48f49d", "c198739e3e58827752825855dc6f5b40dbc29abc",
                      "2026-12-12T09:13:53+00:00"))


#: The main checkout's driver in the replays whose trigger is the launch itself: this code's `drive`, once, on planted
#: steps (each records its lane, its script, whether it observes, and the run record's lane and step as it starts),
#: recording what it was started with. It says one line of its own once `ensure`'s line is in the log, as the driver's
#: own lines follow that line in a real start.
DRIVER_STUB = (
    "import json, os, pathlib, sys, time\n"
    "sys.path[:0] = [{scripts!r}, {orch!r}]\n"
    "import landing_driver as ld\n"
    "a = sys.argv[1:]\n"
    "cdir, repo = pathlib.Path(a[a.index('--coord') + 1]), pathlib.Path(a[a.index('--repo') + 1])\n"
    "for _ in range(12000):   # a hang guard, never a verdict\n"
    "    if 'landing_driver.py ensure (pid ' in ld.log_path(cdir).read_text(encoding='utf-8', errors='replace'):\n"
    "        break\n"
    "    time.sleep(0.05)\n"
    "print(f'driver stub (pid {{os.getpid()}}): up', flush=True)\n"
    "ran = []\n"
    "def runner(argv, timeout, env):\n"
    "    run = ld.run_record(cdir) or {{}}\n"
    "    ran.append([ld.owner.mine(cdir, env), pathlib.Path(argv[1]).name, '--observe' in argv, run.get('lane'),\n"
    "                run.get('step')])\n"
    "    return 0, ''\n"
    "world = ld.World(runner=runner, quota=lambda *x: ld.quota.QuotaRead('go'), check=lambda *x: '', head=lambda r: '1' * 40)\n"
    "rc = ld.drive(cdir, repo, lambda s: print(s, flush=True), world=world, once=True)\n"
    "tmp = pathlib.Path({out!r} + '.tmp')\n"
    "tmp.write_text(json.dumps({{'argv': a, 'cwd': os.getcwd(), 'pid': os.getpid(), 'rc': rc, 'ran': ran}}),\n"
    "               encoding='utf-8', newline='\\n')\n"
    "os.replace(tmp, {out!r})\n")


def _stub_main(tag: str):
    """A scratch main checkout whose landing_driver.py is DRIVER_STUB; -> (it, the file the stub records in)."""
    from scratch_repo import ScratchRepo
    root = scratch_dir(f"landing-driver-{tag}-")
    out = root / "driver.json"
    main = ScratchRepo.init(root / "main")
    main.commit("the driver stub", {"scripts/orchestrator/landing_driver.py": DRIVER_STUB.format(
        scripts=str(ORCH.parent), orch=str(ORCH), out=str(out))})
    return main, out


def _launched(c: Path, repo: Path, out: Path) -> tuple[dict, list[str]]:
    """The REAL `ensure` from `repo` (no planted start: detached.spawn_detached launches the stub); -> (the stub's
    record, what `ensure` said), once the stub has ended."""
    import detached
    said: list[str] = []
    ld.ensure(c, repo, said.append)
    rec = json.loads(sharedfile.await_text(out, "the launched driver's record"))
    detached._wait_for(lambda: not detached.pid_alive(rec["pid"]), "the launched driver's exit")
    return rec, said


def case_200_replay_the_restart_at_20261212T0959Z_ensure_starts_a_driver_whose_first_cycle_acts_for_both_lanes(expect):
    """Section 9.4: after a host restart with no logon (no supervisor, no session variables), `ensure` (the scheduled
    task's call) starts the driver, and its first cycle ACTS for both lanes on the records the restart left: the
    train whose gate died, the branch waiting to land, the finishers whose runners died. The last arm launches for real:
    the driver `ensure` launches is a process that drives."""
    c = _cdir()
    jp = train_state.journal_path(_train_lane(c, MYTHOS), RESTART_TRAIN)
    t = dt.datetime(2026, 12, 12, 9, 46, 16, tzinfo=dt.timezone.utc).timestamp()
    train_state.append(jp, t - 3900, "planned", train=RESTART_TRAIN, members=[["worktree-wf_6973dfb2-66e-1", RESTART_HEAD]],
                       base="b")
    train_state.append(jp, t - 3890, "built", subject=RESTART_TRAIN, branch=f"train-{RESTART_TRAIN}", worktree="w",
                       head=RESTART_HEAD, base="b", merged=["worktree-wf_6973dfb2-66e-1"], dropped={})
    train_state.append(jp, t, "gate-launched", subject=RESTART_TRAIN, **{"try": 2}, pid=DEAD_PID, launched=t, worktree="w",
                       head=RESTART_HEAD, members=["worktree-wf_6973dfb2-66e-1"])
    _survey(c, MYTHOS, (f"train-{RESTART_TRAIN}", "WAITING TO LAND", RESTART_HEAD))
    _survey(c, OPERATOR, *[(branch, "STOPPED", head) for _, branch, head, _ in RESTART_FINISHERS])
    for run_id, branch, head, began in RESTART_FINISHERS:   # each finisher's job, its runner dead with the host
        _lane_job(c, f"{run_id}-conflict-{branch}", review_lane.CONFLICT, branch, head, pid=DEAD_PID, started=began)
    started: list[list[str]] = []
    with _no_session_env():
        ld.ensure(c, Path("repo"), lambda s: None, start=lambda argv, log, cwd=None: started.append(argv) or 4242)
        r, said = Runner(c), []
        wait = ld.cycle(c, Path("repo"), "t0", said.append, _world(r))
    expect.equal("`ensure` with no supervisor and no session starts one driver", [a[a.index("drive")] for a in started], ["drive"])
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
    expect.equal("its first cycle ACTS for both lanes", {k: v["mode"] for k, v in run["lanes"].items()},
                 {OPERATOR: ld.ACT, MYTHOS: ld.ACT})
    expect.equal("both lanes' land and review ticks ran, none observing",
                 (r.scripts(), [a for a in r.argvs if "--observe" in a]),
                 ([(ln, s) for ln in (OPERATOR, MYTHOS) for s in ("land_lane.py", "review_lane.py")], []))
    expect.equal("the records the restart left are each lane's paths in flight, and the driver cycles again within FAST_S",
                 ({k: [(p["path"], p["step"]) for p in v["paths"]] for k, v in run["lanes"].items()}, wait),
                 ({OPERATOR: [(branch, "finish") for _, branch, _, _ in RESTART_FINISHERS],
                   MYTHOS: [(f"train {RESTART_TRAIN}", "gate"), (f"train-{RESTART_TRAIN}", "land")]}, ld.FAST_S))
    main, out = _stub_main("restart")
    with _no_session_env():
        rec, said = _launched(c, main.path, out)
    expect.equal("REPLAY, THE REAL LAUNCH: with no session `ensure` launches the main checkout's driver, in that checkout",
                 (rec["argv"][0], rec["argv"][2:4], Path(rec["argv"][1]).resolve(), Path(rec["argv"][4]).resolve(),
                  Path(rec["cwd"]).resolve(), any(f"driver: started (pid {rec['pid']}," in s for s in said)),
                 ("--coord", ["drive", "--repo"], c.resolve(), main.path.resolve(), main.path.resolve(), True))
    expect.equal("... and the launched driver's first cycle ACTS for both lanes: each lane's land and review ticks ran, "
                 "none observing, each named in the run record as it started",
                 (rec["rc"], rec["ran"]), (0, [[ln, s, False, ln, step] for ln in (OPERATOR, MYTHOS)
                                               for s, step in (("land_lane.py", "land"), ("review_lane.py", "review"))]))


def case_205_a_step_runs_in_the_host_s_environment_never_in_the_session_s_that_started_the_driver(expect):
    """A step's environment (owner.step_env): the driver's own, without what a Claude Code session exports (its
    identity, its messaging bridge, its settings for that one session: SESSION_VARS and every CLAUDE_CODE_* name), with
    the host's own CLAUDE_CODE_* settings (owner.host_env) put back, and the lane's account. A driver that a session's `ensure`
    started inherits that session's environment; its steps never run in it."""
    planted = {"CLAUDECODE": "1", "CLAUDE_CODE_SESSION_ID": "s-planted", "CLAUDE_CODE_ENTRYPOINT": "cli",
               "CLAUDE_PID": "4242", "CLAUDE_EFFORT": "max", "AI_AGENT": "planted", "PLANTED_KEEP": "kept"}
    host = {k: v for k, v in owner.host_env().items() if k.startswith(owner.SESSION_PREFIX)}
    saved = {k: os.environ.get(k) for k in planted}
    os.environ.update(planted)
    seen: list[dict[str, str]] = []
    try:
        _drive(_cdir(), _world(lambda argv, t, env: seen.append(dict(env)) or (0, "")), once=True)
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v
    leaked = sorted({k for env in seen for k in env if k in planted and k != "PLANTED_KEEP" and env[k] != host.get(k)})
    expect.equal("REPLAY: every step of both lanes ran with no variable of the session that started the driver, and with "
                 "the rest of the driver's environment", (len(seen), leaked, all(e.get("PLANTED_KEEP") == "kept" for e in seen)),
                 (4, [], True))
    expect("... and with the host's own CLAUDE_CODE_* settings", all(e.get(k) == v for e in seen for k, v in host.items()),
           host)
    expect.equal("step_env: the session's names go whatever their case, the host's own CLAUDE_CODE_* settings come back, "
                 "and nothing else of the host's", owner.step_env(
                     {"CLAUDECODE": "1", "claude_code_entrypoint": "cli", "CLAUDE_CODE_MAX_OUTPUT_TOKENS": "1",
                      "CLAUDE_PID": "7", "AI_AGENT": "a", "PATH": "p"}, {"CLAUDE_CODE_MAX_OUTPUT_TOKENS": "32000", "TEMP": "t"}),
                 {"PATH": "p", "CLAUDE_CODE_MAX_OUTPUT_TOKENS": "32000"})


#: The hand loop's replay: account 1's lanes were ticked by a shell loop over a fixed list of branches that exited 0
#: once the list had landed (its log's last line before its longest hole reads `all landed`); a branch that read READY
#: after that waited for a person to start the loop again. The landed names are from the loop's list; the late
#: branch's name is the fixture's own.
LIST_LANDED = ("w20262477a-lanes", "w20262477b-gate", "w20262477c-pins")
LATE_READY = "worktree-wf_20261211T1806Z-1"


def case_210_replay_the_list_that_landed_20261211T1806Z_a_branch_ready_after_it_is_carried_by_the_next_cycle(expect):
    """Section 9.4: the driver has no list to finish. With every earlier branch LANDED it waits IDLE_S and cycles again;
    a branch that reads READY during that wait is the next cycle's, acted on (not observed)."""
    c = _cdir()
    _survey(c, MYTHOS, *[(b, "LANDED", "a" * 40) for b in LIST_LANDED])
    r, slept, said = Runner(c), [], []

    def sleep(s: float) -> None:
        slept.append(s)
        if len(slept) == 1:   # the list has landed; a branch reads READY during the idle wait
            _survey(c, MYTHOS, *[(b, "LANDED", "a" * 40) for b in LIST_LANDED], (LATE_READY, "READY", "b" * 40))
        elif sum(slept) >= ld.IDLE_S + ld.POLL_S:
            raise Stop()

    _drive(c, _world(r, sleep=sleep), said)
    mythos = [argv for (ln, name, _), argv in zip(r.seen, r.argvs) if ln == MYTHOS and name == "land_lane.py"]
    expect.equal("the driver did not end with its list: a second cycle's mythos land tick ran, acting, within IDLE_S",
                 (len(mythos), ["--observe" in a for a in mythos], sum(slept[:-1]) <= ld.IDLE_S), (2, [False, False], True))
    run = coord.read_json(ld.driver_dir(c) / ld.RUN, None)
    expect("the drive ended (its run record is gone)", run is None, run)
    expect.equal("the late branch is that cycle's path in flight", [(p.path, p.step) for p in ld.paths(c, MYTHOS)],
                 [(LATE_READY, "build")])


def case_220_a_world_with_nothing_planted_is_the_real_one(expect):
    """The seams default to the real world (main's `drive` passes none): the real runner, quota reading, account check,
    sleep, adoption, HEAD reading, own files and launch, so no self-test default can leak into a running driver."""
    w = ld.World()
    expect.equal("the real world's members", (w.runner, w.quota, w.check, w.adopt, w.head, w.own, w.start),
                 (ld._run, quota_mod.read, ld.can_act, ld._adopt, ld._head, ld._own_files, None))
    expect("a planted world replaces each", dataclasses.replace(w, check=len).check is len)
    own = ld._own_files(ORCH.parent.parent)
    expect("the driver's own files are the modules it has loaded from its checkout, as repository paths, this module "
           "among them", "scripts/orchestrator/landing_driver.py" in own and all(f.endswith(".py") for f in own), own)
    expect.equal("a checkout it loaded nothing from names nothing", ld._own_files(scratch_dir("landing-driver-own-")), ())


@contextlib.contextmanager
def _shared_log_opens():
    """While entered, each path the one opener of a log a process shares (detached.open_shared_log) opens is appended
    to the list it yields, and the opener opens as it does."""
    real, paths = ld.detached.open_shared_log, []

    def opener(path):
        paths.append(Path(path))
        return real(path)
    ld.detached.open_shared_log = opener
    try:
        yield paths
    finally:
        ld.detached.open_shared_log = real


def case_230_ensure_from_a_worktree_starts_the_main_checkout_s_driver_in_that_checkout(expect):
    """Section 9.4 decision 4: `ensure` is the one way the driver starts, from whatever checkout it is called: a session
    in a worktree starts the MAIN checkout's driver, on the main checkout, never the worktree's code; the start is a line
    of the driver's log, written before the launch through the one opener of a shared log. The replay launches for real
    (the incident: a line `ensure` wrote after the launch lay under the driver's first line, which the driver wrote
    through the handle it inherited, at that handle's own offset): the start and the driver's first line both stand
    whole, in that order."""
    main, out = _stub_main("wt")
    wt = main.worktree(main.path / ".claude" / "worktrees" / "w1", branch="w1")
    c = _cdir()
    seen: list[tuple[list[str], Path, object]] = []
    with _shared_log_opens() as opened:
        ld.ensure(c, wt.path, lambda s: None, start=lambda argv, log, cwd=None: seen.append((argv, log, cwd)) or 99)
    expect.equal("the start's line goes through the one opener of a log a process shares (detached.open_shared_log)",
                 opened, [ld.log_path(c)])
    argv, log, cwd = seen[0]
    real = main.path.resolve()
    expect.equal("the driver started is main's, with main as its repository and its working directory",
                 (Path(argv[1]).resolve(), Path(argv[argv.index("--repo") + 1]).resolve(), Path(cwd).resolve()),
                 (real / "scripts" / "orchestrator" / "landing_driver.py", real, real))
    line = f"landing_driver.py ensure (pid {os.getpid()}): starting the driver from {account.main_checkout(wt.path)}\n"
    expect("its log names the start, the caller and the checkout",
           log == ld.log_path(c) and line in log.read_text(encoding="utf-8"), log.read_text(encoding="utf-8"))
    rec, said = _launched(c, wt.path, out)
    text = ld.log_path(c).read_text(encoding="utf-8")
    first = f"driver stub (pid {rec['pid']}): up\n"
    expect("REPLAY, THE REAL LAUNCH: `ensure`'s line and the launched driver's first line both stand whole, in that order",
           text.count(line) == 2 and first in text and text.rindex(line) < text.index(first), text)


def case_235_a_running_driver_older_than_this_code_is_named_with_what_ends_it(expect):
    """Section 9.4, at the cutover: a running driver older than this code (its run record names no lanes) holds the
    driver's lock, so `ensure` starts none of this code's; `ensure` and `status` name it and what ends it. The record of
    this code's driver, or of an older one that has ended, names nothing."""
    from pipeline.capacity import ExclusiveLock
    me = _started(os.getpid())
    line = f"driver: ⛔ pid {os.getpid()} is a driver older than this code (its run record names no lanes)"
    for shape, run in (("one bound to its supervisor", {"pid": os.getpid(), "started": me, "step": None, "at": "t"}),
                       ("one bound to a supervisor or to none",
                        {"pid": os.getpid(), "started": me, "step": None, "at": "t", "mode": "bound", "why": "w"})):
        c = _cdir()
        held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, f"landing_driver.py drive (pid {os.getpid()})")
        try:
            coord.write_json(ld.driver_dir(c) / ld.RUN, run)
            said, shown = [], []
            ld.ensure(c, Path("r"), said.append, start=_no_start)
            ld.status(c, shown.append, registered=lambda: True)
        finally:
            held.release()
        expect(f"an older driver ({shape}) holds the lock: `ensure` starts none, and it and `status` name it and say "
               "what ends it", any(s.startswith(line) and f"ending pid {os.getpid()} ends it now" in s for s in said)
               and any(s.startswith(line) for s in shown), (said, shown))
    c, shown = _cdir(), []
    ld.driver_dir(c).mkdir(parents=True)
    for run in ({"pid": os.getpid(), "started": me, "step": None, "at": "t", "lanes": {}},
                {"pid": DEAD_PID, "started": me, "step": None, "at": "t"}):
        coord.write_json(ld.driver_dir(c) / ld.RUN, run)
        ld.status(c, shown.append, registered=lambda: True)
    expect("this code's driver, and an older one that has ended, name nothing older",
           not any("older than this code" in s for s in shown), shown)


#: The caller that ends: the supervisor that ran `ensure` ends (its process tree killed, as the agent harness and a
#: closed terminal end a session); the driver it started runs on and still acts, and the next `ensure` finds that one
#: driver by its pid. The driver is a stub that holds the driver's lock as `drive` does and runs no lane.
CALLER_STUB = ("import os, pathlib, sys, time\n"
               "sys.path[:0] = [{scripts!r}, {orch!r}]\n"
               "import sharedfile\n"
               "from pipeline.capacity import ExclusiveLock\n"
               "lock = ExclusiveLock.try_take(pathlib.Path({lock!r}), f'landing_driver.py drive (pid {{os.getpid()}})')\n"
               "assert lock is not None, 'the driver lock was taken'\n"
               "sharedfile.replace_text(pathlib.Path({mark!r}), str(os.getpid()))\n"
               "while not pathlib.Path({release!r}).exists(): time.sleep(0.05)\n")
#: The caller: a supervisor as orchestrate.ps1 is one (its loop lock, as Take-Lock writes it), whose `ensure` records its
#: settings and starts the stub through the real detached launch.
CALLER = ("import datetime as dt, json, os, pathlib, sys, time\n"
          "sys.path[:0] = [{scripts!r}, {orch!r}]\n"
          "import coord, landing_driver as ld\n"
          "from detached import spawn_detached\n"
          "c = pathlib.Path({cdir!r})\n"
          "born = coord.process_start_time(os.getpid())\n"
          "(c / coord.LOOP_LOCK).write_text(json.dumps({{'pid': os.getpid(), 'started_at': "
          "(born + dt.timedelta(seconds=1)).isoformat(), 'host': 'h', 'lane': 'operator'}}), encoding='utf-8')\n"
          "ld.ensure(c, pathlib.Path('repo'), supervisor_pid=os.getpid(), settings=ld.Settings(('claude',), "
          "'bypassPermissions', 2, None), start=lambda argv, log, cwd=None: spawn_detached([sys.executable, '-c', "
          "{stub!r}], log))\n"
          "pathlib.Path({ensured!r}).touch()\n"
          "time.sleep(600)\n")


def case_240_replay_the_caller_that_ends_the_driver_outlives_it_acts_and_the_next_ensure_finds_the_same_one(expect):
    """Section 9.4 decisions 3 and 4: the caller of `ensure` (here a supervisor, the caller the driver was bound to)
    ends; the driver it started does not, its lanes still ACT on the tick defaults, and a second `ensure` while it lives
    starts no other: one driver, the same pid."""
    import detached
    from pipeline.capacity import ExclusiveLock
    c = _cdir()
    work = scratch_dir("landing-driver-caller-")
    mark, release, ensured = work / "driver.pid", work / "release", work / "ensured"
    stub = CALLER_STUB.format(scripts=str(ORCH.parent), orch=str(ORCH), lock=str(ld.driver_dir(c) / ld.LOCK),
                              mark=str(mark), release=str(release))
    caller = subprocess.Popen([sys.executable, "-c", CALLER.format(scripts=str(ORCH.parent), orch=str(ORCH), cdir=str(c),
                                                                    stub=stub, ensured=str(ensured))],
                              start_new_session=os.name != "nt")
    driver = None
    try:
        detached._wait_for(ensured.exists, "the caller's ensure")
        driver = int(sharedfile.await_text(mark, "its driver's pid"))
        configured = ld.settings_in_force(c)
        detached.kill_tree(caller.pid)   # the supervisor's session ends
        caller.wait()
        said, starts = [], []
        ld.ensure(c, Path("repo"), said.append, start=lambda argv, log, cwd=None: starts.append(argv) or 1)
        expect.equal("the supervisor's settings were in force while it lived, and are not once it is gone",
                     ((configured or (None, None))[1], ld.settings_in_force(c)), (caller.pid, None))
        expect.equal("the driver outlived its caller, and the second `ensure` starts none and names it by its pid",
                     (detached.pid_alive(driver), starts, any(f"(pid {driver})" in s for s in said)), (True, [], True))
        expect("one driver holds the lock: the one the first `ensure` started",
               f"(pid {driver})" in ExclusiveLock.holder(ld.driver_dir(c) / ld.LOCK), ExclusiveLock.holder(ld.driver_dir(c) / ld.LOCK))
        plans = [ld.plan_lane(c, Path("repo"), lane, owner.lane_account(c), ld.settings_in_force(c),
                              lambda *a: quota_mod.QuotaRead("go"), lambda *a: "") for lane in ld.LANES]
        expect.equal("with its caller gone, the driver's next cycle still ACTS for every lane, on the tick defaults",
                     [(p.lane, p.mode, p.args) for p in plans], [(lane, ld.ACT, ()) for lane in ld.LANES])
    finally:
        release.touch()
        if caller.poll() is None:
            detached.kill_tree(caller.pid)
        if driver is not None:
            detached._wait_for(lambda: not detached.pid_alive(driver), "the stub driver's exit")

def _green_gh(repo, args):
    """A planted GitHub CLI: CI's push run at the asked commit succeeded."""
    return 0, json.dumps([{"status": "completed", "conclusion": "success"}]), ""


def _main_and_lander(tag: str):
    """A main checkout with its origin, at lane code v1, and a lander's clone that pushes the next commits."""
    from scratch_repo import ScratchRepo
    root = scratch_dir(f"landing-driver-{tag}-")
    main = ScratchRepo.init(root / "main")
    main.origin(root / "origin.git")
    main.commit("v1", {"scripts/orchestrator/land_lane.py": "# v1\n", "scripts/orchestrator/landing_driver.py": "# v1\n"})
    main.git("push", "-q", "origin", "main")
    return main, ScratchRepo.clone(root / "origin.git", root / "lander")


def _land(lander, files: dict[str, str]) -> None:
    lander.commit("v2", files)
    lander.git("push", "-q", "origin", "main")


class Reader(Runner):
    """A planted runner that also reads each landing step's script as the step starts: the code the step runs."""

    def __init__(self, cdir: Path):
        super().__init__(cdir)
        self.code: list[str] = []

    def __call__(self, argv: list[str], timeout: int, env) -> tuple[int, str]:
        if Path(argv[1]).name == "land_lane.py":
            self.code.append(Path(argv[1]).read_text(encoding="utf-8").strip())
        return super().__call__(argv, timeout, env)


def _two_cycles(c: Path, handover: list[float] | None = None):
    """A planted sleep: the first wait between cycles is woken at once (the next cycle runs), the second ends the drive;
    a one-second sleep (the hand-over's wait) is kept in `handover` and returns."""
    slept: list[float] = []

    def sleep(s: float) -> None:
        if handover is not None and s == 1:
            handover.append(s)
            return
        slept.append(s)
        if len(slept) == 1:
            ld.wake(c, "the next cycle", lambda x: None)
        else:
            raise Stop()
    return sleep


def case_250_main_moves_and_ci_succeeded_the_next_cycle_runs_the_adopted_code(expect):
    """Section 9.4 decision 5: with no live supervisor the driver adopts main between cycles (adopt_main.adopt, the
    AVAILABLE and STABLE rule), and the next cycle's steps run the adopted lane code; while a live supervisor holds the
    loop, adoption stays the supervisor's and the driver moves nothing."""
    import adopt_main
    for supervised in (False, True):
        c = _cdir(supervised=supervised)
        main, lander = _main_and_lander("adopt")
        _land(lander, {"scripts/orchestrator/land_lane.py": "# v2\n"})
        r, said = Reader(c), []
        _drive(c, _world(r, sleep=_two_cycles(c), adopt=lambda repo, cdir: adopt_main.adopt(repo, cdir, _green_gh),
                         head=ld._head), said, repo=main.path)
        if not supervised:
            expect.equal("no supervisor: cycle 1 runs v1, the driver adopts the green main, cycle 2 runs v2 in both lanes",
                         r.code, ["# v1", "# v1", "# v2", "# v2"])
            expect("the adoption is said once", sum(f"adopt main: {adopt_main.ADOPTED} " in s for s in said) == 1, said)
        else:
            expect.equal("a live supervisor holds the loop: the driver adopts nothing, both cycles run v1",
                         (r.code, [s for s in said if "adopt main" in s]), (["# v1"] * 4, []))


def case_260_the_driver_s_own_code_changed_exactly_one_successor_takes_over(expect):
    """Section 9.4 decision 5: an adoption that changes the driver's own code hands over: one successor starts on the
    adopted code (`drive --successor-of <pid>`), records the hand-over, and the old driver ends with its lock released,
    never left behind; the successor takes the lock once its predecessor has released it, and a second successor that
    finds the lock still taken after HANDOVER_S ends: never two drivers. The lock is the predecessor's liveness, never
    its pid: the replay is a predecessor whose pid a live process holds (the system handed it on)."""
    import adopt_main
    from pipeline.capacity import ExclusiveLock
    c = _cdir()
    main, lander = _main_and_lander("handover")
    _land(lander, {"scripts/orchestrator/landing_driver.py": "# v2\n"})
    starts, said = [], []

    def start(argv, log, cwd=None):
        starts.append(argv)
        coord.write_json(ld.driver_dir(c) / ld.HANDOVER, {"pid": 4242, "of": os.getpid(), "at": "t"})   # as the successor does
        return 4242
    rc = _drive(c, _world(Runner(c), adopt=lambda repo, cdir: adopt_main.adopt(repo, cdir, _green_gh), head=ld._head,
                          own=lambda repo: ("scripts/orchestrator/landing_driver.py",), start=start), said, repo=main.path)
    expect.equal("the driver ended after one cycle, having started exactly one successor on the adopted code",
                 (rc, [(Path(a[1]).resolve(), a[a.index("--successor-of") + 1]) for a in starts]),
                 (0, [((main.path / "scripts" / "orchestrator" / "landing_driver.py").resolve(), str(os.getpid()))]))
    expect("it says why and to whom", any("own code changed since it started (scripts/orchestrator/landing_driver.py" in s
                                          for s in said) and any("handed over to pid 4242" in s for s in said), said)
    probe = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "probe")
    expect("its lock is released, not left behind, and its run record is gone",
           probe is not None and not (ld.driver_dir(c) / ld.RUN).exists())
    if probe is not None:
        probe.release()
    r2, said2 = Runner(c), []
    ld.drive(c, main.path, said2.append, world=_world(r2), once=True, successor_of=DEAD_PID)
    rec = coord.read_json(ld.driver_dir(c) / ld.HANDOVER, {})
    expect.equal("the successor records the hand-over, waits for its predecessor's end and drives",
                 ((rec.get("pid"), rec.get("of")), len(r2.seen)), ((os.getpid(), DEAD_PID), 4))
    held = ExclusiveLock.try_take(ld.driver_dir(c) / ld.LOCK, "landing_driver.py drive (the successor)")
    try:
        r3, said3, slept3 = Runner(c), [], []
        ld.drive(c, main.path, said3.append, world=_world(r3, sleep=slept3.append), once=True, successor_of=DEAD_PID)
    finally:
        held.release()
    expect.equal("a second successor waits HANDOVER_S for the driver's lock, finds it still taken, runs nothing and says so",
                 (r3.seen, slept3, any("another driver runs (landing_driver.py drive (the successor))" in s for s in said3)),
                 ([], [1] * ld.HANDOVER_S, True))
    r4, said4, slept4 = Runner(c), [], []
    ld.drive(c, main.path, said4.append, world=_world(r4, sleep=slept4.append), once=True, successor_of=os.getpid())
    expect.equal("REPLAY: a predecessor whose pid a live process holds keeps no successor waiting: the lock it released "
                 "is the successor's at once, and it drives", (len(r4.seen), slept4), (4, []))


def case_265_a_driver_that_could_not_read_the_commit_it_started_on_counts_its_own_code_as_changed(expect):
    """Section 9.4 decision 5: the commit the driver started on is read as it starts (`World.head`). One that could not
    be read ("") is never taken as current: HEAD is read again after every cycle, and once it reads, the driver's own code
    counts as changed and it hands over to a successor that knows its commit; while HEAD cannot be read, that is said
    once and the driver drives on."""
    c, said, starts = _cdir(), [], []
    heads = iter(["", "a" * 40])

    def start(argv, log, cwd=None):
        starts.append(argv)
        coord.write_json(ld.driver_dir(c) / ld.HANDOVER, {"pid": 4242, "of": os.getpid(), "at": "t"})   # as the successor does
        return 4242
    rc = _drive(c, _world(Runner(c), head=lambda repo: next(heads), start=start), said)
    expect.equal("REPLAY: the commit it started on unread, then HEAD reads: it hands over to exactly one successor",
                 (rc, [a[a.index("--successor-of") + 1] for a in starts]), (0, [str(os.getpid())]))
    expect("... and says why", any("the commit it started on is unknown (?..aaaaaaaaa), so its own code counts as changed"
                                   in s for s in said), said)
    c2, said2 = _cdir(), []
    r2 = Runner(c2)
    _drive(c2, _world(r2, head=lambda repo: "", sleep=_two_cycles(c2)), said2)
    expect.equal("HEAD never reads: two cycles driven, no successor started, and the unknown commit said once",
                 (len(r2.seen), sum("cannot be read, so the commit this driver started on is unknown" in s for s in said2)),
                 (8, 1))


def case_270_a_successor_or_an_adoption_that_fails_leaves_the_old_driver_driving(expect):
    """Section 9.4 decision 5: a successor that does not start, or never records the hand-over, leaves the old driver
    driving, said, and is not started again every cycle at the same commit; an adoption that fails is said and the
    cycles go on."""
    import adopt_main
    for arm in ("does not start", "never records"):
        c = _cdir()
        main, lander = _main_and_lander("failed")
        _land(lander, {"scripts/orchestrator/landing_driver.py": "# v2\n"})
        starts, said, waited = [], [], []

        def start(argv, log, cwd=None):
            starts.append(argv)
            if arm == "does not start":
                raise OSError("the launcher gave no pid")
            return 4242
        r = Runner(c)
        _drive(c, _world(r, sleep=_two_cycles(c, waited), adopt=lambda repo, cdir: adopt_main.adopt(repo, cdir, _green_gh),
                         head=ld._head, own=lambda repo: ("scripts/orchestrator/landing_driver.py",), start=start), said,
               repo=main.path)
        expect.equal(f"a successor that {arm}: one start tried, two cycles driven, the hand-over waited for "
                     f"{'nothing' if arm == 'does not start' else 'HANDOVER_S seconds'}",
                     (len(starts), len(r.seen), len(waited)), (1, 8, 0 if arm == "does not start" else ld.HANDOVER_S))
        expect(f"a successor that {arm}: it says it drives on", any(
            ("its successor did not start (the launcher gave no pid); it drives on" if arm == "does not start" else
             f"its successor (pid 4242) recorded no hand-over in {ld.HANDOVER_S} s; it drives on") in s for s in said), said)
    c, said = _cdir(), []

    def broken(repo, cdir):
        raise OSError("the coordination directory is not writable")
    r = Runner(c)
    _drive(c, _world(r, sleep=_two_cycles(c), adopt=broken), said)
    expect.equal("an adoption that fails is said once and both cycles run",
                 (sum("adopt main failed (OSError: the coordination directory is not writable)" in s for s in said),
                  len(r.seen)), (1, 8))


def case_280_the_host_s_task_is_only_asked_about_and_its_one_install_line_is_printed_while_it_is_missing(expect):
    """Section 9.4: nothing in the lanes registers, changes or removes the host's scheduled task; a person running
    install-driver-task.ps1 does. The driver only asks (`schtasks /Query`), and while the task is not registered `status`
    (and the health line) print the one line to run, elevated, from the repository root, the line the installer's help
    carries."""
    calls = []

    def planted(rc=0, exc=None):
        def run(argv, timeout):
            calls.append(argv)
            if exc:
                raise exc
            return subprocess.CompletedProcess(argv, rc, "", "")
        return run
    if shutil.which("schtasks") is None:
        expect.equal("with no schtasks the task cannot be asked, and nothing runs", (ld.task_registered(planted()), calls), (None, []))
    else:
        got = [ld.task_registered(planted(0)), ld.task_registered(planted(1)), ld.task_registered(planted(exc=OSError("x")))]
        expect.equal("registered, not registered, cannot be asked", got, [True, False, None])
        expect.equal("each is a query of the task's name and nothing else", {tuple(a[1:]) for a in calls},
                     {("/Query", "/TN", ld.TASK)})
    line = ld.task_line(False)
    expect("while it is not registered the line names the task and the one command, elevated, from the repository root",
           line.startswith("⛔ ") and ld.TASK in line and f"run, elevated, from the repository root: {ld.INSTALL_COMMAND}" in line, line)
    expect.equal("while it is registered, or cannot be asked, there is no line", (ld.task_line(True), ld.task_line(None)), ("", ""))
    said = []
    ld.status(_cdir(), said.append, registered=lambda: False)
    expect.equal("`status` prints it first", said[0], line)
    said = []
    ld.status(_cdir(), said.append, registered=lambda: True)
    expect.equal("... and says a registered task is registered", said[0], f"driver task {ld.TASK}: registered")
    root = ORCH.parent.parent
    expect("the installer's help carries the same line", ld.INSTALL_COMMAND in (ORCH / "install-driver-task.ps1").read_text(encoding="utf-8"))
    # Every route that changes a scheduled task, in any case (PowerShell and schtasks ignore it): the ScheduledTasks
    # cmdlets, the ScheduledJob module's, schtasks, and the Task Scheduler's COM object.
    changes = re.compile(r"(Register|Unregister|Set|Enable|Disable|Start|Stop|New)-Scheduled(Task|Job)"
                         r"|(Add|Set|Enable|Disable|Remove)-JobTrigger|schtasks(\.exe)?\W+/(Create|Delete|Change|Run|End)"
                         r"|Schedule\.Service", re.I)
    # The planted lines are built from pieces, so this file's own text names none of them.
    must = ["sch" + "tasks /create /tn x", "SCH" + "TASKS.EXE /Delete /TN x", "register-" + "scheduledtask -TaskName x",
            "Register-" + "ScheduledJob -Name x", "$s = New-Object -ComObject Schedule" + ".Service",
            "win32com.client.Dispatch('schedule" + ".service')"]
    never = ["sch" + "tasks /Query /TN x", "Get-ScheduledTask -TaskName x", "Get-ScheduledJob -Name x"]
    expect.equal("the sweep's pattern finds every planted route that changes a task, in any case, and no query",
                 ([bool(changes.search(s)) for s in must], [bool(changes.search(s)) for s in never]),
                 ([True] * len(must), [False] * len(never)))
    # The live tools' trees hold the code that runs on this host; .github's workflows run on GitHub's own runners.
    scripts = live_tools.tracked(root, (".py", ".ps1", ".psm1", ".sh", ".cmd", ".bat", ".yml", ".json"))
    found = sorted(f for f in scripts if Path(f).name not in ("install-driver-task.ps1", "test_install_driver_task.ps1")
                   and changes.search((root / f).read_text(encoding="utf-8", errors="replace")))
    expect("the sweep reads the live tools' trees (live_tools.tracked), not an empty listing",
           "scripts/orchestrator/landing_driver.py" in scripts, len(scripts))
    expect.equal("no script but the installer (and its test's tripwires) names a command that changes a scheduled task",
                 found, [])


#: A process with no console streams, as pythonw.exe (the scheduled task's action) runs one: landing_driver.py's
#: `main` with sys.stdout and sys.stderr None.
NO_STREAMS = ("import runpy, sys\n"
              "sys.stdout = sys.stderr = None\n"
              "sys.argv = [{script!r}, *{args!r}]\n"
              "runpy.run_path({script!r}, run_name='__main__')\n")


def case_290_with_no_stderr_what_ends_the_driver_is_read_in_its_log(expect):
    """Under pythonw.exe sys.stdout and sys.stderr are None, so what a verb says, an argument error and the traceback of
    an exception that ends it would go nowhere: `main` points both at the driver's log (`streams_to_log`), opened by the
    one opener of a log a process shares."""
    for what, args, block, want in (
            ("an exception that ends it (a file where its directory goes)", ["ensure"], True, "FileExistsError"),
            ("an argument error", ["no-such-verb"], False, "invalid choice: 'no-such-verb'")):
        c = _cdir()
        if block:
            ld.driver_dir(c).write_text("a file where the driver's directory goes", encoding="utf-8", newline="\n")
        p = subprocess.run([sys.executable, "-c", NO_STREAMS.format(script=str(ORCH / "landing_driver.py"),
                                                                    args=["--coord", str(c), *args])],
                           capture_output=True, text=True, encoding="utf-8", errors="replace")
        log = ld.log_path(c)
        text = log.read_text(encoding="utf-8") if log.exists() else ""
        expect(f"REPLAY: {what}: the process fails, and the driver's log says why", p.returncode != 0 and want in text,
               (p.returncode, text[-600:], p.stderr[-300:]))
    c = _cdir()
    out, err, moved = sys.stdout, sys.stderr, None
    try:
        with _shared_log_opens() as opened:
            sys.stderr = None
            ld.streams_to_log(["--coord", str(c), "status"])
            moved = sys.stdout
            print("a line through the moved streams")
    finally:
        sys.stdout, sys.stderr = out, err
        if moved is not None and moved is not out:
            moved.close()
    log = ld.log_path(c)
    expect("the moved streams are the one opener's of a log a process shares (detached.open_shared_log), line by line",
           opened == [log] and moved is not out
           and log.read_text(encoding="utf-8") == "a line through the moved streams\n",
           (opened, log.read_text(encoding="utf-8") if log.exists() else None))


@contextlib.contextmanager
def _scratch_home():
    """A scratch HOME (USERPROFILE on Windows, HOME elsewhere) and no account selection (CLAUDE_CONFIG_DIR), so every
    account's config directory, and with it its live meter reading, is a scratch directory with nothing in it: a quota
    read for real here reads only what the case plants."""
    home = scratch_dir("landing-driver-home-")
    saved = {k: os.environ.get(k) for k in ("USERPROFILE", "HOME", account.ENV)}
    os.environ["USERPROFILE"] = os.environ["HOME"] = str(home)
    os.environ.pop(account.ENV, None)
    try:
        yield home
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v


#: The run record of 2026-12-13T21:53:26Z, replayed: account 1 stood at 30 % of its week on its day 1 (its line 14.3 %),
#: the mythos lane OBSERVED (hold-day), and the owner's allowance to exceed the quota was in no record a lane reads.
G_NOW = dt.datetime(2026, 12, 13, 21, 53, 26, tzinfo=dt.timezone.utc)
G_SET = dt.datetime(2026, 12, 13, 21, 0, tzinfo=dt.timezone.utc)
G_EXPIRES = "2026-12-14T06:00:00+00:00"
G_AFTER = dt.datetime(2026, 12, 14, 6, 30, tzinfo=dt.timezone.utc)   # past the expiry, still account 1's day 1
G_WORDS = "You are allowed to exceed quota to complete all this work"
G_BY = "the operator session"


def _incident(c: Path) -> Path:
    """Plant the incident's reading of account 1 in `c`; -> an empty telemetry sink, so the reading alone decides."""
    coord.write_json(c / "readings.json", [{"noted_at": "2026-12-13T21:50:00+00:00", "account": "account1",
                                            "weekly_pct": 30.0, "session_pct": 1.0, "session_reset": None}])
    tele = scratch_dir("landing-driver-tele-")
    return tele


def case_300_replay_the_lane_above_its_line_acts_by_the_owner_s_grant_and_says_its_words(expect):
    """Section 9.5, the replay of the run record above with the REAL quota reading (quota.read, budget.py over a
    planted coordination directory, at the record's time): with no grant the mythos lane observes and says no owner's
    grant is in force; once `grant` records the owner's words, the same lane above its line ACTS, the cycle says the
    grant it acts by and the run record carries its words; past the grant's expiry the lane observes again, its cause
    the quota and its words the grant that expired."""
    with _scratch_home():
        bare = _cdir()
        tele = _incident(bare)
        at = lambda when: lambda cd, name, t: quota_mod.read(cd, name, str(tele), now=when)  # noqa: E731
        plan = ld.plan_lane(bare, Path("repo"), MYTHOS, owner.lane_account(bare), None, at(G_NOW), lambda *a: "")
        expect.equal("REPLAY: with no grant the lane above its line observes, as recorded, and says no grant is in force",
                     (plan.mode, plan.cause, plan.why, plan.grant),
                     (ld.OBSERVE, ld.QUOTA, "account1's quota is above the line (hold-day; no owner's grant in force)", ""))
        c = _cdir()
        _incident(c)
        said: list[str] = []
        rc = ld.grant(c, "account1", G_BY, said.append, days=3, expires=G_EXPIRES, owner_words=G_WORDS, now=G_SET,
                      telemetry_dir=str(tele))
        words = f"borrowing 3 days by the owner's grant until {G_EXPIRES}, set by {G_BY}: \"{G_WORDS}\""
        expect.equal("the grant is recorded", rc, 0)
        plan = ld.plan_lane(c, Path("repo"), MYTHOS, owner.lane_account(c), None, at(G_NOW), lambda *a: "")
        expect.equal("THE CASE ASKED FOR: above its line with the owner's grant in force the lane ACTS, by the grant's words",
                     (plan.mode, plan.grant, plan.record().get("grant")), (ld.ACT, words, words))
        r, said = Runner(c), []
        ld.cycle(c, Path("repo"), "t0", said.append, _world(r, quota=at(G_NOW)))
        run = coord.read_json(ld.driver_dir(c) / ld.RUN, {})
        expect.equal("the cycle runs the mythos lane's steps", [s for ln, s in r.scripts() if ln == MYTHOS],
                     ["land_lane.py", "review_lane.py"])
        expect("the cycle says the grant the lane acts by", f"driver: mythos: ACT ({words})" in said, said)
        expect.equal("the run record carries the grant's words for the mythos lane, and none for the operator lane's",
                     (run["lanes"][MYTHOS].get("grant"), run["lanes"][OPERATOR].get("grant")), (words, None))
        plan = ld.plan_lane(c, Path("repo"), MYTHOS, owner.lane_account(c), None, at(G_AFTER), lambda *a: "")
        expect.equal("past the grant's expiry the lane observes for its quota, naming the grant that expired",
                     (plan.mode, plan.cause, plan.why, plan.grant),
                     (ld.OBSERVE, ld.QUOTA, "account1's quota is above the line (hold-day; the owner's grant of 3 days "
                                            f"expired {G_EXPIRES})", ""))


def case_310_the_grant_verb_records_the_owner_s_words_refuses_what_the_record_never_holds_and_wakes_the_driver(expect):
    """Section 9.5: `grant` records the owner's words and decides nothing. Each refusal is exit 2 and one line, with
    nothing written and no wake: an account no row of model_rules.json names, days outside 1 to 6, an expiry without a
    zone or not after now, an empty --by, missing or empty owner's words, an end given days, an expiry or owner's
    words, and a grant given --why. A recorded grant holds exactly its fields, says budget.py's line for the account and
    wakes the driver; --end records the end, and the grant is then in force no more."""
    import budget  # noqa: PLC0415
    with _scratch_home():
        c, tele = _cdir(), str(scratch_dir("landing-driver-tele-"))
        good = {"days": 2, "expires": G_EXPIRES, "owner_words": G_WORDS}
        refusals = (("an account no row names", "account9", G_BY, good),
                    ("no days", "account1", G_BY, {**good, "days": 0}),
                    ("seven days", "account1", G_BY, {**good, "days": 7}),
                    ("an expiry with no zone", "account1", G_BY, {**good, "expires": "2026-12-14T06:00:00"}),
                    ("an expiry not after now", "account1", G_BY, {**good, "expires": G_SET.isoformat()}),
                    ("an empty --by", "account1", " ", good),
                    ("no owner's words", "account1", G_BY, {"days": 2, "expires": G_EXPIRES}),
                    ("empty owner's words", "account1", G_BY, {**good, "owner_words": "  "}),
                    ("an end with days", "account1", G_BY, {"end": True, "days": 2}),
                    ("an end with an expiry", "account1", G_BY, {"end": True, "expires": G_EXPIRES}),
                    ("an end with owner's words", "account1", G_BY, {"end": True, "owner_words": G_WORDS}),
                    ("a grant with --why", "account1", G_BY, {**good, "why": "a reason"}))
        for what, name, by, kw in refusals:
            said: list[str] = []
            rc = ld.grant(c, name, by, said.append, now=G_SET, telemetry_dir=tele, **kw)
            expect.equal(f"{what}: refused with exit 2 and one line, nothing recorded and no wake",
                         (rc, len(said), said[0].startswith("grant: refused, nothing recorded: ") if said else None,
                          (c / budget.GRANTS).exists(), (ld.driver_dir(c) / ld.WAKE).exists()),
                         (2, 1, True, False, False))
        said = []
        rc = ld.grant(c, "account1", G_BY, said.append, now=G_SET, telemetry_dir=tele, **good)
        entries = coord.read_json(c / budget.GRANTS, None)
        expect.equal("a grant is recorded with exactly its fields", (rc, entries),
                     (0, [{"account": "account1", "days": 2, "expires_at": G_EXPIRES, "set_at": G_SET.isoformat(),
                           "set_by": G_BY, "owner_words": G_WORDS}]))
        expect("it says budget.py's line for the account, at the grant", said and said[0].startswith("account1: weekly")
               and f"borrowing 2 days by the owner's grant until {G_EXPIRES}, set by {G_BY}: \"{G_WORDS}\"" in said[0], said)
        wake = coord.read_json(ld.driver_dir(c) / ld.WAKE, {})
        expect("it wakes the driver, naming the grant",
               "account1: borrowing 2 days by the owner's grant" in wake.get("why", "") and len(said) == 2, (wake, said))
        said = []
        end_at = G_SET + dt.timedelta(minutes=5)
        rc = ld.grant(c, "account1", G_BY, said.append, end=True, why="the work landed", now=end_at, telemetry_dir=tele)
        entries = coord.read_json(c / budget.GRANTS, None)
        expect.equal("--end appends the end, the grant before it kept", (rc, entries[1:]),
                     (0, [{"account": "account1", "days": 0, "set_at": end_at.isoformat(), "set_by": G_BY,
                           "why": "the work landed"}]))
        expect.equal("after the end no grant is in force", budget.grant_in_force(c, "account1", G_NOW).grant, None)
        expect("the end wakes the driver", "the owner's grant ended" in coord.read_json(ld.driver_dir(c) / ld.WAKE, {})
               .get("why", ""))
        out, err = io.StringIO(), io.StringIO()
        expires = (dt.datetime.now(dt.timezone.utc) + dt.timedelta(days=1)).replace(microsecond=0).isoformat()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            rc = _main(["--coord", str(c), "grant", "--account", "account2", "--days", "1", "--expires", expires,
                        "--by", G_BY, "--owner-words", G_WORDS, "--telemetry-dir", tele])
            refused = _main(["--coord", str(c), "grant", "--account", "account2", "--by", G_BY])
        expect.equal("the command line records a grant, and refuses one with no days, expiry or words with exit 2",
                     (rc, refused, coord.read_json(c / budget.GRANTS, [])[-1]["account"]), (0, 2, "account2"))
        expect("the command line says the line and the refusal",
               "borrowing 1 day by the owner's grant" in out.getvalue() and "grant: refused, nothing recorded: a grant "
               "needs its days" in out.getvalue(), out.getvalue())
        said = []
        ld.status(c, said.append, registered=lambda: True)
        expect("`status` prints the account 2 lane's grant in force under its lane, read from the record",
               f"  quota (account2): borrowing 1 day by the owner's grant until {expires}" in "\n".join(said), said)


def _main(argv: list[str]) -> int | str | None:
    """landing_driver.py's `main` on `argv`, an argument error read as its exit code (argparse exits 2)."""
    try:
        return ld.main(argv)
    except SystemExit as stop:
        return stop.code


def case_320_borrowed_days_are_no_setting_of_a_lane_or_argument_of_ensure(expect):
    """Section 9.5: the record is the one statement of borrowed days, so `ensure` takes no --borrow-days, a supervisor's
    settings carry none and the review tick is passed none. The ensure a parse lets through is planted, so no driver
    starts whatever the parser accepts."""
    c = _cdir()
    err, ensured, real = io.StringIO(), [], ld.ensure
    ld.ensure = lambda *a, **k: ensured.append((a, k)) or 0
    try:
        with contextlib.redirect_stderr(err):
            code = _main(["--coord", str(c), "ensure", "--supervisor-pid", str(os.getpid()), "--borrow-days", "2"])
    finally:
        ld.ensure = real
    expect.equal("ensure refuses --borrow-days as an unknown argument, and nothing is ensured",
                 (code, "unrecognized arguments: --borrow-days 2" in err.getvalue(), ensured), (2, True, []))
    expect.equal("a supervisor's settings name no borrowed days",
                 [f.name for f in dataclasses.fields(ld.Settings)], ["claude", "permission_mode", "max_agents", "telemetry_dir"])
    expect("the review tick is passed none", not any("borrow" in a for a in ld.Settings(telemetry_dir="t").review_args()))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
