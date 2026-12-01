#!/usr/bin/env python3
"""landing_driver.py — THE LANDING DRIVER (kb/Work PB6580, decided in PB6579): one detached process that takes the loop's
landing work from READY to merged, each step started when the previous one ends, never when a supervisor's 300 s timer
next fires.

    python scripts/orchestrator/landing_driver.py drive  --supervisor-pid P --supervisor-started T [--repo R] ... # detached
    python scripts/orchestrator/landing_driver.py ensure [same arguments]   # start the driver when none runs (the supervisor)
    python scripts/orchestrator/landing_driver.py status                    # the run record and the last steps
    python scripts/orchestrator/landing_driver.py gaps [--since ISO]        # waits between steps above GAP_MIN minutes

WHY. The owner's rule (2026-11-30): "Each path to main should run sequentially, not wait indefinitely for some random
other process to detect its waiting and pick it up". The lanes (land_lane.py, review_lane.py, train_lane.py) are
state machines that each advance one step per tick; the supervisor ticked them every `-LandLaneSeconds` (300 s). A gate that
ended one second after a tick waited 299 s for the release, the review that follows waited another tick, the finisher a
third: a path of eight steps paid its waits eight times (PB6578 measured DONE -> clean p90 215 min).

THE DRIVER keeps those state machines and owns their cadence. Its CYCLE is the steps of a path, in order, each a process of
its own (so each runs the code on disk now, and a step that fails is said and the cycle goes on):
  1. `land`    `land_lane.py tick`: reap, survey, the queue watch (the merge watch, bounces to the finisher), the train
               lane's step (build, gate, release on GREEN, bisection on RED), the landings (`enqueue.py land` at once on a
               clean review);
  2. `review`  `review_lane.py tick`: the ONE reviewer of a branch the train released, and the ONE finisher of a FINDINGS or
               CONFLICT stop (a finisher's new head is a new READY report, so the next cycle gates it: round k+1).
After a cycle the driver waits only while it must: FAST_S when a path is in flight (`in_flight`: a step of it runs outside
the driver, or the driver's next cycle can advance it), IDLE_S when nothing is. A step that ends GREEN or a gate that
finishes is therefore picked up within FAST_S, not within a supervisor tick. A branch only the operator can move (a STOPPED
landing, a queue watch that has ALERTED, a review lane hold at its tip) is no path in flight: polling it every FAST_S moves
nothing (review R1-2 of train-20261201T081124Z).

THE DRIVER LIVES AND DIES WITH ITS SUPERVISOR (review R1-1, R1-3 of train-20261201T081124Z). `ensure` starts it only for the
supervisor that holds the loop's lock now (`coord.LOOP_LOCK`, judged by `coord.lock_held`) and names that holder ({pid,
started_at}) to `drive`; the driver ends, before each step and within POLL_S of its wait, once that lock is gone (the
supervisor exited: its circuit breaker, an owner question, -MaxUnits, Ctrl+C) or names another supervisor (a restart:
Restart-Supervisor's successor, or one the operator started with other -LandLaneSeconds or -ReviewAgents). So no driver runs
the lanes unattended, and a restarted supervisor's own `ensure` starts a driver on the adopted code with its own arguments.

ONE DRIVER, RESUMED WHEN DEAD. `<coord>/landing-driver/driver.lock` is an OS lock (gate_slot.ExclusiveLock) the driver holds
for its life: a second `drive` finds it taken and ends, and a killed driver's lock is released by the OS, so `ensure` (what
the supervisor runs every lane period) starts a new one that continues from the lanes' own on-disk state (cycle.json, the
attempt records, the review runs): a killed driver costs one step. `run.json` names the driver, its pid and the step it is
in, written BEFORE the step starts; `steps.jsonl` records the start and end of every step, which `gaps` reads.

THE LANES' TICKS STILL RUN from the supervisor (a backstop at the slow cadence); each takes its own tick lock, so a tick
that finds the driver's step running says so and does nothing. Under any stop (`land_lane.loop_stop`: the loop's STOP, its
fleet stop, the owner's global stop) the driver ends, and the ticks start no work under them either.
"""
from __future__ import annotations

import argparse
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
from standard_streams import ensure_utf8  # noqa: E402

DRIVER_DIR = "landing-driver"
LOCK = "driver.lock"
RUN = "run.json"
STEPS = "steps.jsonl"
#: The wait between cycles while a path is in flight, and while nothing is.
FAST_S = 30
IDLE_S = 300
#: A step that outlasts this is killed (its lane's own tick is a minute or two; a hung one must not stop the driver).
STEP_TIMEOUT_S = 1800
#: How often the driver's wait re-reads its end conditions (a stop, its supervisor gone).
POLL_S = 5
#: `gaps` prints a wait between one step's end and the next step's start above this many minutes as a defect.
GAP_MIN = 1.0

#: The survey states whose next step the driver's own cycle starts (the train lane builds a READY branch, the landing lane
#: lands a WAITING TO LAND one, the review lane reviews or finishes the other two). STOPPED waits for the operator, and an
#: ENQUEUED or NOT QUEUED branch is the queue watch's, which `in_flight` reads from its attempt (review R1-2).
PATH_STATES = ("READY", "WAITING FOR REVIEW", "WAITING TO LAND", "BOUNCED")

#: The cycle's steps, in order (`cycle_steps`); `gaps` reads only the wait from one to the next within a cycle.
STEP_NAMES = ("land", "review")

Say = Callable[[str], None]
#: One step of the cycle: (name, argv builder). The argv is run as its own process.
Step = tuple[str, list[str]]


def driver_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / DRIVER_DIR


def now_iso(t: float | None = None) -> str:
    return dt.datetime.fromtimestamp(time.time() if t is None else t, dt.timezone.utc).isoformat(timespec="seconds")


def cycle_steps(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str]) -> list[Step]:
    """THE CYCLE (module doc): the steps of a path, in order. `lane_args` is what the review lane's tick is given beside
    its repository (the supervisor's `--claude`, `--permission-mode`, `--max-agents`, `--borrow-days`, `--telemetry-dir`)."""
    py = sys.executable
    return [("land", [py, str(HERE / "land_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo)]),
            ("review", [py, str(HERE / "review_lane.py"), "--coord", str(cdir), "tick", "--repo", str(repo), *lane_args])]


def in_flight(cdir: pathlib.Path) -> str | None:
    """Why a path is in flight now (the driver cycles at FAST_S), or None. Read from the lanes' own records: a train cycle,
    a landing attempt, a reviewer or finisher still running, a queue watch not yet ended (merged, left or ALERTED), a
    branch in a PATH_STATES survey state that no uncollected review lane hold at its tip gives to the operator."""
    import review_lane  # noqa: PLC0415  (imports train: only the cadence needs them)
    import train_lane  # noqa: PLC0415
    if train_lane.read_cycle(cdir) is not None:
        return "a train cycle is in flight"
    lane = land_lane.view(cdir)
    running = [a["branch"] for a, c in lane.latest if c == "running"]
    if running:
        return f"landing running: {', '.join(running)}"
    agents = [str(r.get("branch")) for r in review_lane.view(cdir).runs if not review_lane.finished(r)]
    if agents:
        return f"review lane agent running: {', '.join(agents[:5])}"
    watched = [a["branch"] for a, c in lane.latest
               if c == land_lane.DONE and (a.get("watch") or {}).get("state") not in land_lane.WATCH_DONE]
    if watched:
        return f"queue watch: {', '.join(watched[:5])}"
    held = [(h["branch"], str(h.get("head") or "")) for h in coord.review_lane_holds(cdir) if not h.get("collected")]
    waiting = [r["name"] for r in lane.rows if r.get("state") in PATH_STATES
               and not any(b == r["name"] and review_lane.same_commit(head, str(r.get("tip") or "")) for b, head in held)]
    if waiting:
        return f"waiting in the survey: {', '.join(waiting[:5])}"
    return None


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
    """Why the driver's supervisor `sup` no longer runs the loop (the driver ends), or None while it does. A lock caught
    mid-write (unreadable) proves nothing and reads as still held, as `coord.loop_state` reads it."""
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


def end_reason(cdir: pathlib.Path, sup: dict[str, Any]) -> str | None:
    """Why the driver ends now: a stop the lanes honour (`land_lane.loop_stop`), or its supervisor gone."""
    return land_lane.loop_stop(cdir) or supervisor_gone(cdir, sup)


def record_step(cdir: pathlib.Path, name: str, event: str, **fields: Any) -> None:
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    with (d / STEPS).open("a", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps({"at": now_iso(), "step": name, "event": event, **fields}) + "\n")


def write_run(cdir: pathlib.Path, step: str | None, started: str) -> None:
    driver_dir(cdir).mkdir(parents=True, exist_ok=True)
    coord.write_json(driver_dir(cdir) / RUN, {"pid": os.getpid(), "started": started, "step": step, "at": now_iso()})


def run_step(cdir: pathlib.Path, name: str, argv: list[str], say: Say,
             runner: Callable[[list[str], int], tuple[int, str]] | None = None) -> int:
    """One step as a process of its own: its start is recorded (run.json, steps.jsonl) BEFORE it runs, its end after."""
    run = runner or _run
    record_step(cdir, name, "start")
    try:
        rc, out = run(argv, STEP_TIMEOUT_S)
    except (OSError, subprocess.SubprocessError) as exc:
        rc, out = 1, f"{type(exc).__name__}: {exc}"
    record_step(cdir, name, "end", rc=rc)
    for line in out.splitlines():
        say(f"driver: {name}: {line}")
    if rc:
        say(f"driver: step {name} failed (exit {rc}); the cycle goes on")
    return rc


def _run(argv: list[str], timeout: int) -> tuple[int, str]:
    p = subprocess.run(argv, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout,
                       stdin=subprocess.DEVNULL)
    return p.returncode, (p.stdout or "") + (p.stderr or "")


def cycle(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], started: str, sup: dict[str, Any], say: Say,
          runner: Callable[[list[str], int], tuple[int, str]] | None = None) -> float:
    """One pass over the steps; -> the seconds to wait before the next (FAST_S while a path is in flight, else IDLE_S).
    Before each step it ends the driver (SystemExit 0) under a stop or with its supervisor `sup` gone (`end_reason`)."""
    for name, argv in cycle_steps(cdir, repo, lane_args):
        if why := end_reason(cdir, sup):
            say(f"driver: {why}: the driver ends")
            raise SystemExit(0)
        write_run(cdir, name, started)
        run_step(cdir, name, argv, say, runner)
    write_run(cdir, None, started)
    why = in_flight(cdir)
    return FAST_S if why else IDLE_S


def wait(cdir: pathlib.Path, seconds: float, sup: dict[str, Any], say: Say, sleep: Callable[[float], None]) -> None:
    """The wait between cycles, re-reading the end conditions every POLL_S: a stop or its supervisor's exit ends the
    driver within POLL_S, never after a whole IDLE_S."""
    left = seconds
    while left > 0:
        if why := end_reason(cdir, sup):
            say(f"driver: {why}: the driver ends")
            raise SystemExit(0)
        sleep(min(POLL_S, left))
        left -= POLL_S


def drive(cdir: pathlib.Path, repo: pathlib.Path, lane_args: list[str], sup: dict[str, Any], say: Say = print, *,
          once: bool = False, runner: Callable[[list[str], int], tuple[int, str]] | None = None,
          sleep: Callable[[float], None] = time.sleep) -> int:
    """THE DRIVER (module doc), bound to the supervisor `sup` (the {pid, started_at} of the loop lock `ensure` read).
    `once` runs a single cycle (a self-test seam)."""
    from gate_slot import ExclusiveLock  # noqa: PLC0415  (scripts/)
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
                pause = cycle(cdir, repo, lane_args, started, sup, say, runner)
                if once:
                    return 0
                wait(cdir, pause, sup, say, sleep)
        except SystemExit as exc:
            return int(exc.code or 0)
        finally:
            (d / RUN).unlink(missing_ok=True)


def ensure(cdir: pathlib.Path, argv_tail: list[str], say: Say = print,
           start: Callable[[list[str], pathlib.Path], int] | None = None) -> int:
    """Start the driver when none runs (the supervisor's call each lane period: a dead driver is resumed here, from the
    lanes' own state), bound to the supervisor holding the loop's lock. Starts none under a stop, and none with no live
    supervisor (module doc: no driver runs the lanes unattended)."""
    from gate_slot import ExclusiveLock  # noqa: PLC0415
    from detached import spawn_detached  # noqa: PLC0415
    d = driver_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    if why := land_lane.loop_stop(cdir):
        say(f"driver: {why}: not started")
        return 0
    sup = supervisor_of(cdir)
    if sup is None:
        say(f"driver: no live supervisor holds {coord.LOOP_LOCK}: not started")
        return 0
    probe = ExclusiveLock.try_take(d / LOCK, "landing_driver.py ensure")
    if probe is None:
        say(f"driver: running ({ExclusiveLock.holder(d / LOCK)})")
        return 0
    probe.release()
    log = cdir / "logs" / "landing-driver.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    pid = (start or spawn_detached)([sys.executable, str(pathlib.Path(__file__).resolve()), "--coord", str(cdir), "drive",
                                     "--supervisor-pid", str(sup["pid"]), "--supervisor-started", str(sup["started_at"]),
                                     *argv_tail], log)
    say(f"driver: started (pid {pid}, {log})")
    return 0


def read_steps(cdir: pathlib.Path) -> list[dict[str, Any]]:
    path = driver_dir(cdir) / STEPS
    out = []
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            rec = json.loads(line)
        except ValueError:
            continue
        if isinstance(rec, dict):
            out.append(rec)
    return out


def gaps(recs: list[dict[str, Any]], since: str | None = None, limit_min: float = GAP_MIN) -> list[str]:
    """Each wait between a step's end and the next step's start above `limit_min`: a defect (PB6580's measure). Between
    cycles the driver waits by design, so only the gap between the two steps of ONE cycle counts."""
    lines = []
    for a, b in zip(recs, recs[1:]):
        if a.get("event") != "end" or b.get("event") != "start" or (since and a["at"] < since) \
                or STEP_NAMES.index(b["step"]) != STEP_NAMES.index(a["step"]) + 1:
            continue
        minutes = (dt.datetime.fromisoformat(b["at"]) - dt.datetime.fromisoformat(a["at"])).total_seconds() / 60
        if minutes > limit_min:
            lines.append(f"DEFECT: {minutes:.1f} min between the end of {a['step']} ({a['at']}) and the start of {b['step']}")
    return lines


def status(cdir: pathlib.Path, say: Say = print) -> int:
    run = coord.read_json(driver_dir(cdir) / RUN, None)
    say(f"driver: {'no run record (not running)' if not run else json.dumps(run)}")
    for rec in read_steps(cdir)[-6:]:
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
        if verb == "drive":   # the supervisor `ensure` bound it to: its loop lock's pid and started_at
            p.add_argument("--supervisor-pid", type=int, required=True)
            p.add_argument("--supervisor-started", required=True)
    sub.add_parser("status")
    g = sub.add_parser("gaps")
    g.add_argument("--since")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir)
    if a.verb == "gaps":
        lines = gaps(read_steps(cdir), a.since)
        print("\n".join(lines) or "no step waited more than a minute for the next")
        return 1 if lines else 0
    lane_args = [f"--claude={c}" for c in (a.claude or [])] + ["--permission-mode", a.permission_mode, "--max-agents",
                 str(a.max_agents), "--borrow-days", str(a.borrow_days)] + (["--telemetry-dir", a.telemetry_dir] if a.telemetry_dir else [])
    if a.verb == "ensure":
        tail = ["--repo", str(a.repo.resolve()), *lane_args]
        return ensure(cdir, tail)
    return drive(cdir, a.repo.resolve(), lane_args, {"pid": a.supervisor_pid, "started_at": a.supervisor_started})


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
