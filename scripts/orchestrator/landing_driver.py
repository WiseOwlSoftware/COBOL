#!/usr/bin/env python3
"""landing_driver.py — THE LANDING DRIVER(decided in PB6579): one detached process that takes the loop's
landing work from READY to merged, each step started when the previous one ends, never when a supervisor's 300 s timer
next fires.

    python scripts/orchestrator/landing_driver.py drive  --supervisor-pid P --supervisor-started T [--repo R] ... # detached
    python scripts/orchestrator/landing_driver.py ensure [same arguments]   # start the driver when none runs (the supervisor)
    python scripts/orchestrator/landing_driver.py wake --why TEXT           # a new path: the driver's next cycle starts now (the wave)
    python scripts/orchestrator/landing_driver.py status                    # the run record, the paths in flight, the last steps
    python scripts/orchestrator/landing_measure.py gaps [--since ISO]       # waits between steps above a minute (its measure)

WHY. The rule: "Each path to main should run sequentially, not wait indefinitely for some random
other process to detect its waiting and pick it up". The lanes (land_lane.py, review_lane.py, train_lane.py) are
state machines that each advance one step per tick; a tick every `-LandLaneSeconds` (300 s) would make a gate that
ended one second after a tick wait 299 s for the release, the review that follows another tick, the finisher a
third: a path of eight steps would pay its waits eight times (measured DONE -> clean p90 215 min).

THE DRIVER keeps those state machines and is the ONLY thing that runs them for the loop: the supervisor ticks no lane
(orchestrate.ps1 Step-Lane only runs `ensure`). Its CYCLE is the steps of a path, in order, each a process of its own (so
each runs the code on disk now, and a step that fails is said and the cycle goes on):
  1. `land`    `land_lane.py tick`: reap, survey, the queue watch (the merge watch, bounces to the finisher), the train
               lane's step (build, gate, release on GREEN, bisection on RED), the landings (`enqueue.py land` at once on a
               clean review);
  2. `review`  `review_lane.py tick`: the ONE reviewer of a branch the train released, and the ONE finisher of a FINDINGS,
               CONFLICT, REFUSAL or BOUNCE stop (a finisher's new head is a new READY report, so the next cycle gates it:
               round k+1). A supervisor run with -ReviewAgents 0 starts a driver with no review step (`cycle_steps`).
After a cycle the driver waits only while it must: FAST_S when a path is in flight (`paths`: a step of it runs outside
the driver, or the driver's next cycle can advance it), IDLE_S when nothing is. A step that ends GREEN or a gate that
finishes is therefore picked up within FAST_S, not within a supervisor tick. A branch only the operator can move (a STOPPED
landing, a queue watch that has ALERTED, a bounce HELD for its cause's fix, a review lane hold at its tip) is no path in
flight: polling it every FAST_S moves nothing.

A NEW PATH WAKES THE DRIVER(the rolling wave's hand-off). A path starts when an implementer returns READY or
DONE. The rolling wave reviews nothing itself (wf_rolling_wave.js): for that return it runs `wake`, which writes
`landing-driver/wake.json`. The driver's wait re-reads that record every POLL_S and starts its next cycle once the record
changed after the cycle before began (`wake_mark`), so a branch returned to an idle driver is built or reviewed within
POLL_S, not after the rest of an IDLE_S. `wake` starts no driver: that is the supervisor's `ensure`, the one caller bound to
the loop's lock.

TWO MODES (docs/rearchitecture/DESIGN-landing-pipeline.md section 9.2). The driver ACTS (the cycle above) while a live
supervisor holds the loop's lock (`coord.LOOP_LOCK`, judged by `coord.lock_held`), no stop file stands
(`land_lane.loop_stop`) and the quota is under the line (`budget.py`'s decision is `go` at the supervisor's
--borrow-days). Otherwise it OBSERVES (`mode`): each cycle is the landing lane's tick with `--observe <why>` alone, which
reaps, surveys, watches the merge queue and writes the journals (a bounce among them) and starts no agent, no gate, no
train and no landing; the review step, which only starts agents, is left out. So a pull request the queue removes while
the loop is stopped is journaled within one cycle. `ensure` needs no live supervisor: the session-start hook and the
supervisor both call it, and a driver started with none observes.
A DRIVER IS BOUND TO ONE SUPERVISOR, or to none. `ensure` names the supervisor holding the loop's lock ({pid,
started_at}) to `drive`, or none. The driver ends, before each step and within POLL_S of its wait, once the lock names
another live supervisor than its own (a restart: Restart-Supervisor's successor, one the operator started with other
-LandLaneSeconds or -ReviewAgents, or the first supervisor after an observing driver), so that supervisor's own `ensure`
starts a driver on the adopted code with its own arguments. Its own supervisor exiting (its circuit breaker, an owner
question, -MaxUnits, Ctrl+C) turns it to OBSERVE: no driver acts unattended, and none goes blind.

ONE DRIVER, RESUMED WHEN DEAD. `<coord>/landing-driver/driver.lock` is an OS lock (gate_slot.ExclusiveLock) the driver holds
for its life: a second `drive` finds it taken and ends, and a killed driver's lock is released by the OS, so `ensure` (what
the supervisor runs every lane period) starts a new one that continues from the lanes' own on-disk state (a train's journal, the
attempt records, the review runs): a killed driver costs one step. `run.json` names the driver, its pid and the step it is
in, written BEFORE the step starts; `steps.jsonl` records the start and end of every step (landing_measure.record_step,
the measure's one writer), which `landing_measure.py gaps` and `summary` read.

THE PATH RECORDS. The driver is one process per coordination directory, not one per path: the paths share one gate slot
pool, one train cycle and one review-agent cap, and each lane already keeps a record PER PATH that names its step and head
(a train's journal, a landing's attempt, a reviewer's or finisher's run, a survey row). `paths` reads them into one
list, a `PathStep` per path (its branch or train, the step that moves it next, its head, why), which `run.json` carries
after every cycle and `status` prints: what each path waits on, and that a dead driver's successor resumes each at the
step its own record names. An operator's or the enqueue unit's own `land_lane.py tick` still works beside the driver: each
lane's tick lock makes a tick that meets the driver's step wait for it, up to the lock's bound (`land_lane.take_tick_lock`),
and say so. Under any stop (`land_lane.loop_stop`:
the loop's STOP, its fleet stop, the owner's global stop) the driver observes, and the ticks start no work under them either.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import os
import pathlib
import subprocess
import sys
import time
from typing import Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import land_lane  # noqa: E402
import landing_measure  # noqa: E402  (the step records' one writer and reader)
from standard_streams import ensure_utf8  # noqa: E402

DRIVER_DIR = landing_measure.DRIVER_DIR   # the step records sit beside the run record
LOCK = "driver.lock"
RUN = "run.json"
#: The wake record (module doc, A NEW PATH WAKES THE DRIVER): written by `wake`, read by the driver's wait.
WAKE = "wake.json"
#: The wait between cycles while a path is in flight, and while nothing is.
FAST_S = 30
IDLE_S = 300
#: A step that outlasts this is killed (its lane's own tick is a minute or two; a hung one must not stop the driver).
STEP_TIMEOUT_S = 1800
#: How often the driver's wait re-reads its end condition (another supervisor took the loop).
POLL_S = 5
ACT, OBSERVE = "ACT", "OBSERVE"

#: The survey states whose next step the driver's own cycle starts (the train lane builds a READY branch, the landing lane
#: lands a WAITING TO LAND one, the review lane reviews or finishes the other three: a TURNED BACK one through its
#: finisher job). STOPPED waits for the operator (but a CONFLICT or REFUSAL stop the review lane finishes, which `paths`
#: reads from the lane's own rules), and an ENQUEUED or NOT QUEUED branch is the queue watch's, which `paths` reads from
#: its attempt. A BOUNCED branch whose queue watch ended at a red (land_lane.bounce_stop) is in flight only while the
#: review lane's bounce finisher is due: a held one, or one whose finisher already ran at its head, is the operator's.
PATH_STATES = ("READY", "WAITING FOR REVIEW", "WAITING TO LAND", "BOUNCED", "TURNED BACK")

#: The cycle's steps, in order (`cycle_steps`): the measure's own names (landing_measure.DRIVER_STEP_NAMES), whose gap rule
#: reads only the wait from one to the next within a cycle.
STEP_NAMES = landing_measure.DRIVER_STEP_NAMES

Say = Callable[[str], None]
#: One step of the cycle: (name, argv builder). The argv is run as its own process.
Step = tuple[str, list[str]]


def driver_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / DRIVER_DIR


def now_iso(t: float | None = None) -> str:
    return dt.datetime.fromtimestamp(time.time() if t is None else t, dt.timezone.utc).isoformat(timespec="seconds")


def cycle_steps(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], review: bool = True,
                observe: str | None = None) -> list[Step]:
    """THE CYCLE (module doc): the steps of a path, in order. `lane_args` is what the review lane's tick is given beside
    its repository (the supervisor's `--claude`, `--permission-mode`, `--max-agents`, `--borrow-days`, `--telemetry-dir`);
    `review` False (the supervisor's -ReviewAgents 0) leaves the review step out. `observe` (why the driver observes)
    makes the cycle the landing tick in OBSERVE alone (module doc, TWO MODES)."""
    py = sys.executable
    steps: list[Step] = [("land", [py, str(HERE / "land_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo),
                                   *(["--observe", observe] if observe else [])])]
    if review and not observe:
        steps.append(("review", [py, str(HERE / "review_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo),
                                 *lane_args]))
    return steps


@dataclasses.dataclass(frozen=True)
class PathStep:
    """One path to main as its lane's own record shows it: `path` (a branch, or `train <id>`), `step` (what moves it next,
    one of STEP_OF's values), `head` (the commit the step is at, '' when the record names none) and `why` (the record)."""
    path: str
    step: str
    head: str
    why: str

    def line(self) -> str:
        return f"{self.path} @ {self.head[:10] or '?'}: {self.step} ({self.why})"


#: The step that moves a branch in a PATH_STATES survey state next: the train lane builds and gates a READY branch, the
#: review lane reviews a WAITING FOR REVIEW one and finishes a BOUNCED or TURNED BACK one, the landing lane lands a
#: WAITING TO LAND one.
STEP_OF = {"READY": "build", "WAITING FOR REVIEW": "review", "WAITING TO LAND": "land", "BOUNCED": "finish",
           "TURNED BACK": "finish"}


def paths(cdir: pathlib.Path) -> list[PathStep]:
    """Every path in flight now, one PathStep each (module doc, THE PATH RECORDS), read from the lanes' own records: the
    train cycle, a landing attempt running, a reviewer or finisher running, a queue watch not yet ended (merged, left or
    ALERTED), a CONFLICT, REFUSAL or BOUNCE stop or FINDINGS verdict whose finisher the review lane starts next, and a
    branch in a PATH_STATES survey state, less a BOUNCE stop whose finisher is not due (held for its cause's fix, or its
    finisher ran at its head); a branch an uncollected review lane hold at its tip gives to the operator is none. A path
    the first of those already names is not listed again from a later one. Empty: nothing is in flight (the driver
    waits IDLE_S)."""
    import review_lane  # noqa: PLC0415  (imports train: only the cadence needs them)
    import owner  # noqa: PLC0415  (the train in flight is this account's own)
    import train_lane  # noqa: PLC0415
    out: list[PathStep] = []
    seen: set[str] = set()

    def add(p: PathStep, *names: str) -> None:
        if not seen.intersection(names or (p.path,)):
            out.append(p)
        seen.update(names or (p.path,))
    st = train_lane.open_train(cdir, owner.mine(cdir))
    if st is not None:
        members = [m[0] for m in st.members]
        sub = f", bisecting ({st.subject})" if st.bisect is not None else ""
        add(PathStep(f"train {st.train}", "gate", str((st.gate or st.built or {}).get("head") or ""),
                     f"the train lane's open train: {st.phase}, {len(members)} member(s){sub}"), f"train {st.train}", *members)
    lane, rs = land_lane.view(cdir), review_lane.view(cdir).runs
    for a, cls in lane.latest:
        if cls == "running":
            add(PathStep(str(a["branch"]), "land", str(a.get("head") or ""), "a landing attempt runs"))
    for r in rs:
        if not review_lane.finished(r):
            kind = str(r.get("kind") or "review")
            add(PathStep(str(r.get("branch")), "review" if kind == "review" else "finish", str(r.get("head") or ""),
                         f"a review lane {kind} agent runs"))
    for a, cls in lane.latest:
        if cls == land_lane.DONE and (a.get("watch") or {}).get("state") not in land_lane.WATCH_DONE:
            add(PathStep(str(a["branch"]), "merge watch", str(a.get("end_head") or a.get("head") or ""),
                         f"enqueued, the queue watch reads {(a.get('watch') or {}).get('state') or 'nothing yet'}"))
    held = [(h["branch"], str(h.get("head") or "")) for h in coord.review_lane_holds(cdir) if not h.get("collected")]
    atts = land_lane.by_branch(land_lane.attempts(cdir))
    for r in lane.rows:
        state, tip = r.get("state"), str(r.get("tip") or "")
        if any(b == r["name"] and review_lane.same_commit(head, tip) for b, head in held):
            continue
        # The review lane's own finisher rules (one rule, never a copy): a CONFLICT, REFUSAL or BOUNCE stop or a FINDINGS
        # verdict whose finisher its next tick starts is in flight, whatever survey state carries it (a FINDINGS row reads
        # DECISION).
        theirs = atts.get(r["name"], [])
        cause = review_lane.conflict_cause(r, theirs)
        if cause and r.get("worktree") and review_lane.plan_conflict(r, rs).launch:
            add(PathStep(str(r["name"]), "finish", tip, cause))
        elif (stop := review_lane.stop_cause(r, theirs)) and r.get("worktree") \
                and review_lane.plan_stop(stop[0], r, rs).launch:
            add(PathStep(str(r["name"]), "finish", tip, stop[1]))
        elif r.get("findings_file") and r.get("worktree") and r.get("report") \
                and (plan := review_lane.plan_findings(r, rs)).launch:
            add(PathStep(str(r["name"]), "finish", tip, f"review FINDINGS: {plan.why}"))
        elif state in PATH_STATES and land_lane.bounce_stop(r, theirs) is None:
            add(PathStep(str(r["name"]), STEP_OF[state], tip, f"the survey reads {state}"))
    return out


def supervisor_of(cdir: pathlib.Path) -> dict[str, Any] | None:
    """The supervisor holding the loop's lock now ({pid, started_at}), or None when none does (no lock, a stale one)."""
    try:
        held = json.loads((cdir / coord.LOOP_LOCK).read_text(encoding="utf-8-sig"))
    except (OSError, ValueError):
        return None
    if not isinstance(held, dict) or not coord.lock_held(held):
        return None
    return {"pid": held.get("pid"), "started_at": held.get("started_at")}


def supervisor_gone(cdir: pathlib.Path, sup: dict[str, Any]) -> str | None:
    """Why the driver's supervisor `sup` does not run the loop (the driver observes), or None while it does. A lock
    caught mid-write (unreadable) proves nothing and reads as still held, as `coord.loop_state` reads it."""
    try:
        held = json.loads((cdir / coord.LOOP_LOCK).read_text(encoding="utf-8-sig"))
    except FileNotFoundError:
        return f"its supervisor (PID {sup.get('pid')}) ended: no {coord.LOOP_LOCK}"
    except (OSError, ValueError):
        return None
    if not isinstance(held, dict) or (held.get("pid"), held.get("started_at")) != (sup.get("pid"), sup.get("started_at")):
        named = held.get("pid") if isinstance(held, dict) else "?"
        return f"{coord.LOOP_LOCK} now names another supervisor (PID {named}), which starts its own driver"
    if not coord.lock_held(held):
        return f"its supervisor (PID {sup.get('pid')}) is gone"
    return None


def end_reason(cdir: pathlib.Path, sup: dict[str, Any] | None) -> str | None:
    """Why the driver ends now: the loop's lock names a live supervisor other than its own `sup` (None: a driver bound
    to no supervisor), whose `ensure` starts the driver that acts for it (module doc)."""
    held = supervisor_of(cdir)
    if held is None or (sup is not None and (held.get("pid"), held.get("started_at")) == (sup.get("pid"), sup.get("started_at"))):
        return None
    return f"{coord.LOOP_LOCK} now names another supervisor (PID {held.get('pid')}), which starts its own driver"


Quota = Callable[[], str]


def quota_decision(lane_args: list[str]) -> str:
    """budget.py's decision at the supervisor's --borrow-days and --telemetry-dir (the review lane's own reading)."""
    import review_lane  # noqa: PLC0415  (budget_decision: the one reading of the quota a lane makes)
    days = int(lane_args[lane_args.index("--borrow-days") + 1]) if "--borrow-days" in lane_args else 0
    tele = lane_args[lane_args.index("--telemetry-dir") + 1] if "--telemetry-dir" in lane_args else None
    return review_lane.budget_decision(days, tele)


def mode(cdir: pathlib.Path, sup: dict[str, Any] | None, quota: Quota) -> tuple[str, str]:
    """(ACT or OBSERVE, why) for this cycle (module doc, TWO MODES): OBSERVE under a stop, with no live supervisor of
    its own, or above the quota line (a budget that cannot be read is above it: nothing that spends starts)."""
    if why := land_lane.loop_stop(cdir):
        return OBSERVE, why
    if sup is None:
        return OBSERVE, "no supervisor runs the loop"
    if gone := supervisor_gone(cdir, sup):
        return OBSERVE, gone
    try:
        decision = quota()
    except Exception as exc:  # noqa: BLE001  (an estimate that cannot be read starts nothing that spends)
        return OBSERVE, f"the quota could not be read ({type(exc).__name__}: {exc})"
    if decision != "go":
        return OBSERVE, f"the quota is above the line ({decision})"
    return ACT, ""


def write_run(cdir: pathlib.Path, step: str | None, started: str, flight: list[PathStep] | None = None,
              driving: tuple[str, str] = (ACT, "")) -> None:
    """The run record: the driver, its mode and why, the step it is in (None between cycles) and, after a cycle, every
    path in flight."""
    driver_dir(cdir).mkdir(parents=True, exist_ok=True)
    rec: dict[str, Any] = {"pid": os.getpid(), "started": started, "step": step, "at": now_iso(), "mode": driving[0],
                           **({"why": driving[1]} if driving[1] else {})}
    if flight is not None:
        rec["paths"] = [dataclasses.asdict(p) for p in flight]
    coord.write_json(driver_dir(cdir) / RUN, rec)


def run_step(cdir: pathlib.Path, name: str, argv: list[str], say: Say,
             runner: Callable[[list[str], int], tuple[int, str]] | None = None) -> int:
    """One step as a process of its own: its start is recorded (run.json, steps.jsonl) BEFORE it runs, its end after."""
    run = runner or _run
    landing_measure.record_step(cdir, name, "start")
    try:
        rc, out = run(argv, STEP_TIMEOUT_S)
    except (OSError, subprocess.SubprocessError) as exc:
        rc, out = 1, f"{type(exc).__name__}: {exc}"
    landing_measure.record_step(cdir, name, "end", rc=rc)
    for line in out.splitlines():
        say(f"driver: {name}: {line}")
    if rc:
        say(f"driver: step {name} failed (exit {rc}); the cycle goes on")
    return rc


def _run(argv: list[str], timeout: int) -> tuple[int, str]:
    p = subprocess.run(argv, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout,
                       stdin=subprocess.DEVNULL)
    return p.returncode, (p.stdout or "") + (p.stderr or "")


def cycle(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], started: str, sup: dict[str, Any] | None,
          say: Say, runner: Callable[[list[str], int], tuple[int, str]] | None = None, review: bool = True,
          quota: Quota | None = None) -> float:
    """One pass over the steps of this cycle's mode (`mode`); -> the seconds to wait before the next (FAST_S while a path
    is in flight and the driver acts, else IDLE_S). Before each step it ends the driver (SystemExit 0) once another
    supervisor holds the loop (`end_reason`). After the steps the run record names every path in flight (`paths`)."""
    driving = mode(cdir, sup, quota or (lambda: "go"))
    if driving[0] == OBSERVE:
        say(f"driver: OBSERVE ({driving[1]}): reads and journals, starts nothing")
    for name, argv in cycle_steps(cdir, repo, lane_args, review, driving[1] if driving[0] == OBSERVE else None):
        if why := end_reason(cdir, sup):
            say(f"driver: {why}: the driver ends")
            raise SystemExit(0)
        write_run(cdir, name, started, driving=driving)
        run_step(cdir, name, argv, say, runner)
    try:
        flight = paths(cdir)
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
        # A lane record the reader cannot read (a survey row missing a field, a record caught mid-write) must neither end
        # the driver nor slow it to IDLE_S: it is said, and an unknown is treated as a path in flight.
        say(f"driver: the paths in flight could not be read ({type(exc).__name__}: {exc}); the next cycle in {FAST_S} s")
        write_run(cdir, None, started, driving=driving)
        return FAST_S
    write_run(cdir, None, started, flight, driving)
    return FAST_S if flight and driving[0] == ACT else IDLE_S


def wake_mark(cdir: pathlib.Path) -> int | None:
    """The wake record's modification time (ns), or None while there is none: what the driver's wait compares."""
    try:
        return (driver_dir(cdir) / WAKE).stat().st_mtime_ns
    except OSError:
        return None


def wake(cdir: pathlib.Path, why: str, say: Say = print) -> int:
    """A new path (module doc, A NEW PATH WAKES THE DRIVER): the running driver's wait ends within POLL_S and its next
    cycle starts. Starts no driver; says whether one runs, so the caller's log shows who takes the path."""
    from gate_slot import ExclusiveLock  # noqa: PLC0415
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    coord.write_json(d / WAKE, {"at": now_iso(), "why": why, "pid": os.getpid()})
    probe = ExclusiveLock.try_take(d / LOCK, "landing_driver.py wake")
    if probe is None:
        say(f"driver: woken ({why}); its next cycle starts within {POLL_S} s ({ExclusiveLock.holder(d / LOCK)})")
    else:
        probe.release()
        say(f"driver: none runs; the supervisor's `ensure` starts one, whose first cycle reads this path ({why})")
    return 0


def wait(cdir: pathlib.Path, seconds: float, sup: dict[str, Any] | None, say: Say, sleep: Callable[[float], None],
         mark: int | None = None) -> None:
    """The wait between cycles, re-reading the end condition every POLL_S: another supervisor taking the loop ends the
    driver within POLL_S, never after a whole IDLE_S; and a wake record that changed after `mark` (`wake_mark`, read
    before the cycle began) ends the wait, so the next cycle starts at once."""
    left = seconds
    while left > 0:
        if why := end_reason(cdir, sup):
            say(f"driver: {why}: the driver ends")
            raise SystemExit(0)
        if wake_mark(cdir) != mark:
            rec = coord.read_json(driver_dir(cdir) / WAKE, None) or {}
            say(f"driver: woken ({rec.get('why') or 'no reason given'}): the next cycle starts now")
            return
        sleep(min(POLL_S, left))
        left -= POLL_S


def drive(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], sup: dict[str, Any] | None, say: Say = print, *,
          once: bool = False, runner: Callable[[list[str], int], tuple[int, str]] | None = None,
          sleep: Callable[[float], None] = time.sleep, review: bool = True, quota: Quota | None = None) -> int:
    """THE DRIVER (module doc), bound to the supervisor `sup` (the {pid, started_at} of the loop lock `ensure` read), or
    to none (it observes until a supervisor takes the loop, then ends). `once` runs a single cycle (a self-test seam);
    `review` False runs no review step (-ReviewAgents 0); `quota` is the quota's reading (`quota_decision`, which `main`
    passes; None reads none, a self-test seam)."""
    from gate_slot import ExclusiveLock  # noqa: PLC0415  (scripts/)
    import lane_health  # noqa: PLC0415  (the actor mark: a lane verb the driver's steps run is no hand event)
    os.environ[lane_health.ACTOR_ENV] = "landing-driver"
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    lock = ExclusiveLock.try_take(d / LOCK, f"landing_driver.py drive (pid {os.getpid()}, {now_iso()})")
    if lock is None:
        say(f"driver: another driver runs ({ExclusiveLock.holder(d / LOCK)}); nothing done")
        return 0
    started = now_iso()
    with lock:
        try:
            while True:
                mark = wake_mark(cdir)   # a wake during the cycle names a path its steps may have missed: no wait
                pause = cycle(cdir, repo, lane_args, started, sup, say, runner, review, quota)
                if once:
                    return 0
                wait(cdir, pause, sup, say, sleep, mark)
        except SystemExit as exc:
            return int(exc.code or 0)
        finally:
            (d / RUN).unlink(missing_ok=True)


def ensure(cdir: pathlib.Path, argv_tail: list[str], say: Say = print,
           start: Callable[[list[str], pathlib.Path], int] | None = None) -> int:
    """Start the driver when none runs (the supervisor's call each lane period and the session-start hook's: a dead
    driver is resumed here, from the lanes' own state), bound to the supervisor holding the loop's lock, or to none, when
    it observes (module doc, TWO MODES: a stop or no supervisor makes it observe, never go blind)."""
    from gate_slot import ExclusiveLock  # noqa: PLC0415
    from detached import spawn_detached  # noqa: PLC0415
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    sup = supervisor_of(cdir)
    probe = ExclusiveLock.try_take(d / LOCK, "landing_driver.py ensure")
    if probe is None:
        say(f"driver: running ({ExclusiveLock.holder(d / LOCK)})")
        return 0
    probe.release()
    log = cdir / "logs" / "landing-driver.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    bound = ["--supervisor-pid", str(sup["pid"]), "--supervisor-started", str(sup["started_at"])] if sup else []
    pid = (start or spawn_detached)([sys.executable, str(pathlib.Path(__file__).resolve()), "--coord", str(cdir), "drive",
                                     *bound, *argv_tail], log)
    say(f"driver: started (pid {pid}, {log})" + ("" if sup else f"; no live supervisor holds {coord.LOOP_LOCK}: it observes"))
    return 0


def status(cdir: pathlib.Path, say: Say = print) -> int:
    """The run record (the driver, its step) and every path in flight now, read from the lanes' own records (`paths`), so
    the answer is current whether or not a driver runs."""
    run = coord.read_json(driver_dir(cdir) / RUN, None)
    say(f"driver: {'no run record (not running)' if not run else json.dumps({k: v for k, v in run.items() if k != 'paths'})}")
    flight = paths(cdir)
    say(f"paths in flight: {len(flight) or 'none'}")
    for p in flight:
        say(f"  {p.line()}")
    for rec in landing_measure.read_steps(cdir)[-6:]:
        say(f"  {json.dumps(rec)}")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    for verb in ("drive", "ensure"):
        p = sub.add_parser(verb)
        p.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
        p.add_argument("--claude", action="append", help="one piece of the command that starts a headless session")
        p.add_argument("--permission-mode", default="bypassPermissions")
        p.add_argument("--max-agents", type=int, default=3)
        p.add_argument("--borrow-days", type=int, default=0)
        p.add_argument("--telemetry-dir")
        if verb == "drive":   # the supervisor `ensure` bound it to (its loop lock's pid and started_at), or none
            p.add_argument("--supervisor-pid", type=int)
            p.add_argument("--supervisor-started")
    sub.add_parser("status")
    sub.add_parser("wake").add_argument("--why", required=True, help="the path that started (the wave: group, status, branch)")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir)
    if a.verb == "wake":
        return wake(cdir, a.why)
    lane_args = [f"--claude={c}" for c in (a.claude or [])] + ["--permission-mode", a.permission_mode, "--max-agents",
                 str(a.max_agents), "--borrow-days", str(a.borrow_days)] + (["--telemetry-dir", a.telemetry_dir] if a.telemetry_dir else [])
    if a.verb == "ensure":
        tail = ["--repo", str(a.repo.resolve()), *lane_args]
        return ensure(cdir, tail)
    sup = {"pid": a.supervisor_pid, "started_at": a.supervisor_started} if a.supervisor_pid else None
    return drive(cdir, a.repo.resolve(), lane_args, sup, review=a.max_agents > 0,
                 quota=lambda: quota_decision(lane_args))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
