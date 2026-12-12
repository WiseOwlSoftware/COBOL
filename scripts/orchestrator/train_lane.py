#!/usr/bin/env python3
"""train_lane.py — THE LOOP'S TRAIN LANE: the whole train cycle of kb/Work PB6357, run by the loop with no operator step
and no agent turn (docs/rearchitecture/DESIGN-orchestrator-loop.md section 17.6). Deterministic, no model.

    python scripts/orchestrator/train_lane.py step      # one step of the cycle (what every landing-lane tick runs,
                                                        # so the landing driver's `land` step)
    python scripts/orchestrator/train_lane.py status    # the train in flight, the hold, the last outcomes

WHY. READY branches land only in trains: `enqueue.py land` refuses a non-train branch while a READY branch waits
(exit 18, TRAIN WAITING), and the landing lane retries it only once none waits. Without a step that starts
`train.py plan|build|release|bisect|record`, every landing deadlocks behind the READY branches until an operator builds
a train by hand. So `land_lane.py tick` runs `step` every tick, under its tick lock and after its stops (a stop or the queue's
HALT starts nothing here either; a gate already running finishes), BEFORE it decides its landings, so a branch that a
train just took is not waited on in the same tick.

THE CYCLE, one train at a time per account (`<coord>/train-lane/<account lane>/cycle.json`, the train in flight; `lane_dir`:
each account's driver steps only its own train, whose members are all that account's):
  1. PLAN  no train in flight and no hold: the READY branches (`train.ready_branches`, less every branch a live train
           carries, `train.live_trains`: a train the operator built by hand is respected), of THIS account only
           (owner.py: a READY branch another account owns, or whose owner cannot be read, is never a
           member, and each one is said, once per step, with its owner or the remedy). A train is built
           when `train.train_due` says so: N of them (`measured_params.train_n`), or two or more, or ONE that has waited
           `model_rules.json` `train.lone_wait_min` (`train.docs_lone_wait_min` when its diff is docs and kb only).
           Otherwise it waits, said each tick.
  2. BUILD `train.select_train` and `train.build` (the branch `train-<id>`, its worktree, the gate's audits run on it first with each member an audit red names marked SPLIT and dropped, its `.pending` report) and the
           train's record (`train.record_built`).
  3. GATE  ONE gate of the train's worktree: `pwsh scripts/build-local.ps1 -Priority BelowNormal` started DETACHED
           (scripts/detached.py) as a `landing`-class gate (COBOL_GATE_CLASS, gate_slot's service order: the train's gate
           is the landing of N fixes), so it takes a gate slot like every other loop gate and outlives the tick. The
           gate's own record is read back (`outcome`: the worktree's gate lock says RUNNING; then its newest verdict
           record that THIS launch made, at the gated head: GREEN, RED, or another reading such as NOT RUN, which is
           no verdict about the train).
  4. GREEN `train.release_train` publishes the DONE report (the review lane reviews the ONE train branch, the landing lane
           lands it with one DEVLOG entry), `record --outcome green` with the bisection's gates, and the cycle ends.
  5. RED   the train's report is shelved (`train.shelve`) and the train bisected (`train.bisect_next`): its first half is
           built and gated as a subset train (`<id>-b<k>`). A GREEN subset is released as a train of its own (its members
           land; its gate is what the design allows a subset: its own GREEN), a RED one is shelved, and the search goes
           on until it ends on ONE branch: `train.mark_red` turns that member's report SPLIT with the evidence (the wave
           planner plans its finisher; it is no READY branch until a new report covers a new tip), `record --outcome red
           --bisect-gates K`, and the cycle ends: every other member is READY again and rides the next train. A member is
           named only by a gate that holds it and failed: one left by ELIMINATION (every half gated beside it GREEN) is
           gated alone first, and GREEN there ends the search NOT REPRODUCED:
           nobody is marked, the account is told to file the failure as a defect, and it is recorded red. A subset
           member that is not READY (its branch moved) or a subset whose merge dropped a member ends the
           bisection the same way, with no red branch named, said and recorded red.
  6. HUNG the gate's hang watchdog killed a test host that stopped making progress (scripts/gate_watchdog.py)
           and nothing else was red. A hang is a sample, not a test's verdict, so the train's own hang names nobody: it
           is bisected as a RED train is, but from an UNCONFIRMED start (`on_hung`, `train.bisect_next`), so a member is
           named only when a gate holding it hangs or reds again; a train of one is gated again alone. A hang that does
           not come back (a main defect that hangs now and then) ends NOT REPRODUCED and blames nobody, and a
           GREEN subset meanwhile lands its members. The code on the hung stacks (`hung[].paths`) goes to the history
           and the finisher as evidence and clears nobody: a stack sample holds only the frames on a test thread, never
           the code that made the wait (the compiler that emitted a blocking program, a child process).
  A gate that gives no verdict (it died, NOT RUN, BUSY, or the release refused its record) is relaunched once
  (GATE_TRIES); a second time the train's report is shelved, the account's lane is told (the mailbox), and the lane
  HOLDS for HOLD_MIN before it plans again (`hold.json`): an environment that kills gates is not retried every tick,
  and no operator command is needed to resume.

Every outcome is appended to the account's `<coord>/train-lane/<account lane>/history.jsonl`. `STARTED_BY` names, for each command a refusal, wait or
train report tells an operator to run, the function of this lane that runs it: the drift test
(scripts/selftests/orchestrator/train_lane) holds every such command to a starter reached from `step`, and `step` to
being called by the landing lane's tick.
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import pathlib
import sys
import time
from typing import Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import owner  # noqa: E402  (THE owning account of a branch: the lane trains only its own)
import train  # noqa: E402
from reports import same_commit  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

LANE_DIR = "train-lane"
CYCLE = "cycle.json"
HOLD = "hold.json"
HISTORY = "history.jsonl"
#: A launched gate with no run record yet is STARTING this long (pwsh, the interpreter and the gate driver start).
START_GRACE_S = 600
#: A run directory named this many seconds before its launch was recorded is still that launch's (the two clocks are one
#: host's, read a moment apart); a relaunch comes a landing-lane tick (the landing driver's 30 s, or 300 s idle) after the
#: run it replaces.
RUN_SLACK_S = 60
#: A gate that gave no verdict is launched this many times in all before the cycle gives up and holds.
GATE_TRIES = 2
#: How long the lane holds after a train whose gate gave no verdict twice, or whose build failed.
HOLD_MIN = 60
#: The gate class of a train's gate (gate_slot.GATE_CLASSES): a train's gate is the landing of its members.
GATE_CLASS = "landing"
GATE_COMMAND = "pwsh scripts/build-local.ps1 -Priority BelowNormal"

#: THE COMMANDS THE LOOP'S REFUSALS AND WAITS NAME, and the function of this lane that runs each: the
#: drift test extracts every command the solo refusal, the train report's gate placeholder and `train.py build`'s
#: summary tell an operator to run, and requires each here, its function reached from `step`, and that function's source
#: calling what the command runs.
STARTED_BY: dict[str, tuple[str, str]] = {
    "train.py plan": ("plan", "train.select_train("),
    "train.py build": ("build_train", "fx.build("),          # the real build: train.build
    "build-local.ps1": ("launch_gate", "fx.launch("),         # the real launch: launch_detached_gate
    "train.py release": ("on_green", "fx.release("),           # the real release: train.release_train
    "train.py record": ("finish", "fx.record("),               # the real record: train.record_outcome
    "train.py bisect": ("bisect_red", "train.bisect_next("),
}

Say = Callable[[str], None]


def lane_dir(cdir: pathlib.Path, account: str) -> pathlib.Path:
    """The train lane's state of ONE account lane (`owner.mine`): its cycle, hold and history. A train carries only its own
    account's branches (`train.ready_branches`), and its bisection reads that account's READY list, so only that account's
    driver steps, bisects or records it; the other account's driver reads its own state and never sees the train."""
    return cdir / LANE_DIR / account


def now_iso(t: float) -> str:
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(t))


@dataclasses.dataclass
class Effects:
    """What the cycle reads and does outside its own state; `real_effects` is the loop's, a self-test plants each."""
    ready: Callable[[], list[train.Ready]]                       # the READY branches no live train carries, oldest first
    size: Callable[[], tuple[int, str]]                          # N in force and why
    docs_only: Callable[[train.Ready], bool]                     # the branch's diff is docs and kb only (train.branch_docs_only)
    build: Callable[[list[train.Ready], str], dict[str, Any]]    # -> {branch, worktree, head, base, members, dropped}
    launch: Callable[[str, pathlib.Path], int]                   # (worktree, log) -> the gate launcher's pid
    outcome: Callable[[dict[str, Any], float], tuple[str, str]]  # the gate -> (RUNNING|GREEN|RED|HUNG|NONE, detail)
    release: Callable[[str], str]                                # train id -> the released report's name (SystemExit: refused)
    shelve: Callable[[str, str], None]                           # (train id, why): its pending report becomes .red
    mark_red: Callable[[str, str], None]                         # (branch, why): its READY report becomes SPLIT
    record: Callable[..., None]                                  # (id, outcome=, bisect_gates=): train.record_outcome
    record_built: Callable[[str, int, list[train.Ready], dict[str, str]], None]
    notify: Callable[[str, str], None]                           # (subject, body) to the account's lane
    hang: Callable[[dict[str, Any]], list[dict[str, Any]]]      # a HUNG gate's `hung` records
    account: str                                                 # the account lane whose train this is (`lane_dir`)
    now: Callable[[], float] = time.time


# ── the state ──────────────────────────────────────────────────────────────────────────────────────────────────────
def read_cycle(cdir: pathlib.Path, account: str) -> dict[str, Any] | None:
    return coord.read_json(lane_dir(cdir, account) / CYCLE, None)


def write_cycle(cdir: pathlib.Path, account: str, c: dict[str, Any] | None) -> None:
    path = lane_dir(cdir, account) / CYCLE
    if c is None:
        path.unlink(missing_ok=True)
    else:
        coord.write_json(path, c)


def history(cdir: pathlib.Path, account: str, t: float, event: str, **fields: Any) -> None:
    with (lane_dir(cdir, account) / HISTORY).open("a", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps({"at": now_iso(t), "event": event, **fields}) + "\n")


def hold(cdir: pathlib.Path, account: str, t: float, why: str) -> None:
    coord.write_json(lane_dir(cdir, account) / HOLD, {"until": t + HOLD_MIN * 60, "why": why, "at": now_iso(t)})


def held(cdir: pathlib.Path, account: str, t: float) -> str | None:
    """Why the lane plans no train now (a hold not yet expired), or None; an expired hold is removed."""
    h = coord.read_json(lane_dir(cdir, account) / HOLD, None)
    if not isinstance(h, dict):
        return None
    if t >= float(h.get("until", 0)):
        (lane_dir(cdir, account) / HOLD).unlink(missing_ok=True)
        return None
    return f"held until {now_iso(float(h['until']))}: {h.get('why')}"


# ── the cycle ──────────────────────────────────────────────────────────────────────────────────────────────────────
def step(cdir: pathlib.Path, fx: Effects, say: Say) -> None:
    """One step of the train cycle (module doc). The landing lane's tick calls it under its tick lock, after its stops."""
    lane_dir(cdir, fx.account).mkdir(parents=True, exist_ok=True)
    c = read_cycle(cdir, fx.account)
    if c is None:
        plan(cdir, fx, say)
        return
    g = c["gate"]
    state, detail = fx.outcome(g, fx.now())
    if state == "RUNNING":
        say(f"train lane: {g['id']}: its gate runs ({detail})")
    elif state == "GREEN":
        on_green(cdir, c, detail, fx, say)
    elif state == "RED":
        on_red(cdir, c, detail, fx, say)
    elif state == "HUNG":
        on_hung(cdir, c, detail, fx, say)
    else:
        no_verdict(cdir, c, detail, fx, say)


def plan(cdir: pathlib.Path, fx: Effects, say: Say) -> None:
    """Step 1: build a train when READY branches wait and waiting longer buys nothing (module doc)."""
    t = fx.now()
    if why := held(cdir, fx.account, t):
        say(f"train lane: no train planned: {why}")
        return
    ready = fx.ready()
    if not ready:
        return
    n, _ = fx.size()
    chosen, _ = train.select_train(ready, n)
    oldest_min = (t - min(r.report.path.stat().st_mtime for r in ready)) / 60
    why = train.train_due(ready, n, oldest_min, coord.rules()["train"], fx.docs_only)
    if why is None:
        say(f"train lane: {len(ready)} READY branch(es) wait for a second branch or the lone-branch bound "
            f"(the oldest {oldest_min:.0f} min; train_due)")
        return
    tid = time.strftime("%Y%m%dT%H%M%SZ", time.gmtime(t))
    built = build_train(cdir, fx, say, chosen, tid)
    if built is None:
        return
    fx.record_built(tid, n, built["merged"], built["dropped"])
    c = {"train": tid, "n": n, "members": [m.branch for m in built["merged"]], "bisect": None, "bisect_gates": 0,
         "why": why, "gate": None}
    c["gate"] = launch_gate(cdir, fx, say, tid, built, tries=1)
    write_cycle(cdir, fx.account, c)
    history(cdir, fx.account, t, "built", train=tid, members=c["members"], dropped=built["dropped"], why=why)
    say(f"train lane: train {tid} built ({why}): {len(c['members'])} member(s), {len(built['dropped'])} dropped; gate started")


def build_train(cdir: pathlib.Path, fx: Effects, say: Say, members: list[train.Ready], tid: str) -> dict[str, Any] | None:
    """Step 2: `train.build` (through `fx.build`) of `members` as train `tid`; None (said, told, held) when it cannot be built."""
    try:
        return fx.build(members, tid)
    except SystemExit as exc:
        t = fx.now()
        hold(cdir, fx.account, t, f"train {tid} was not built: {exc}")
        history(cdir, fx.account, t, "build-failed", train=tid, why=str(exc))
        fx.notify(f"Train lane: train {tid} was not built", f"train.build of {', '.join(m.branch for m in members)}: {exc}. "
                  f"The lane holds {HOLD_MIN} min, then plans again.")
        say(f"train lane: train {tid} was not built ({exc}); holding {HOLD_MIN} min")
        return None


def launch_gate(cdir: pathlib.Path, fx: Effects, say: Say, gid: str, built: dict[str, Any], tries: int) -> dict[str, Any]:
    """Step 3: ONE gate of the train's worktree (GATE_COMMAND, a GATE_CLASS gate), started detached; -> the gate record."""
    log = cdir / "logs" / f"train-lane-{gid}-gate{tries}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    pid = fx.launch(built["worktree"], log)
    say(f"train lane: {gid}: `{GATE_COMMAND}` started in {built['worktree']} (pid {pid}, {log})")
    return {"id": gid, "branch": built["branch"], "worktree": built["worktree"], "head": built["head"], "base": built["base"],
            "members": [m.branch if isinstance(m, train.Ready) else m for m in built.get("merged", built.get("members", []))],
            "launched": fx.now(), "pid": pid, "log": str(log), "tries": tries}


def on_green(cdir: pathlib.Path, c: dict[str, Any], detail: str, fx: Effects, say: Say) -> None:
    """Step 4: release the GREEN train (or subset); the cycle ends, or the bisection goes on past a GREEN subset."""
    g = c["gate"]
    try:
        name = fx.release(g["id"])
    except SystemExit as exc:
        no_verdict(cdir, c, f"GREEN read, but the release refused it: {exc}", fx, say)
        return
    history(cdir, fx.account, fx.now(), "released", train=g["id"], report=name, gate=detail)
    say(f"train lane: {g['id']} GREEN ({detail}): released as {name}; the review lane reviews it, the landing lane lands it")
    if c["bisect"] is None:
        finish(cdir, c, "green", fx, say)
    else:
        continue_bisect(cdir, c, train.bisect_next(c["bisect"], True), fx, say)


def on_red(cdir: pathlib.Path, c: dict[str, Any], detail: str, fx: Effects, say: Say) -> None:
    """Step 5: shelve the RED train (or subset) and bisect."""
    g = c["gate"]
    fx.shelve(g["id"], detail)
    history(cdir, fx.account, fx.now(), "red", train=g["id"], gate=detail)
    say(f"train lane: {g['id']} RED ({detail}): shelved; bisecting")
    bisect_red(cdir, c, fx, say)


def bisect_red(cdir: pathlib.Path, c: dict[str, Any], fx: Effects, say: Say, confirmed: bool = True) -> None:
    """The bisection's next step after a red gate (the train's own, which starts it, or a subset's). `confirmed` False
    starts it from a train gate whose failure is a sample, not a verdict (`on_hung`, `train.bisect_next`)."""
    state = (train.bisect_next({"members": c["members"], "lo": 0, "hi": len(c["members"]), "confirmed": confirmed}, None)
             if c["bisect"] is None else train.bisect_next(c["bisect"], False))
    continue_bisect(cdir, c, state, fx, say)


def on_hung(cdir: pathlib.Path, c: dict[str, Any], detail: str, fx: Effects, say: Say) -> None:
    """Step 6: a HUNG gate (module doc). Its report is shelved and the train bisected as a RED one is, but
    the train's own hang starts the search UNCONFIRMED: no member is named until a gate holding it fails again. The code
    on the hung stacks (`hung[].paths`) is the finisher's evidence, never a clearance:
    a sample holds only the frames on a test thread, not the code that made the wait (the compiler that
    emitted a blocking program, a child process)."""
    g = c["gate"]
    hangs = fx.hang(g)
    fx.shelve(g["id"], detail)
    paths = sorted({p for h in hangs for p in h.get("paths") or []})
    tests = sorted({t for h in hangs for t in h.get("tests") or []}) or ["(no test frame on its stacks)"]
    history(cdir, fx.account, fx.now(), "hung", train=g["id"], gate=detail, tests=tests, paths=paths)
    say(f"train lane: {g['id']} HUNG ({detail}) in {', '.join(tests)}: shelved; bisecting until a gate reproduces it")
    bisect_red(cdir, c, fx, say, confirmed=False)


def continue_bisect(cdir: pathlib.Path, c: dict[str, Any], state: dict[str, Any], fx: Effects, say: Say) -> None:
    """The bisection's next gate (`train.bisect_next`'s `ask`, built and gated as subset `<train>-b<k>`), or its end: on
    the red branch (`red`), which drops to the next train, or NOT REPRODUCED (`unreproduced`), which names nobody."""
    if state.get("unreproduced"):
        why = (f"train {c['train']}'s gate failed, but no gate of its bisection ({c['bisect_gates']} subset gate(s)) "
               f"reproduced it, the last a member alone ({c['gate']['id']}: {c['gate']['log']}): no member is the red one "
               "(kb/Work PB6487). File the failure the train's gate named (train-lane/<account lane>/history.jsonl) as a kb/Work defect "
               "with its run's evidence and fix it at its root (a flake is a defect, PB6076); the members ride the next train.")
        fx.notify(f"Train lane: train {c['train']}'s failure did not reproduce", why)
        say(f"train lane: train {c['train']}: no subset gate reproduced its failure; nobody is marked red, the rest ride "
            "the next train")
        finish(cdir, c, "red", fx, say)
        return
    if "red" in state:
        red = state["red"]
        why = (f"train {c['train']}'s gate failed (RED or HUNG) and its bisection ({c['bisect_gates']} subset gate(s)) ended on this "
               f"branch (the gate of {c['gate']['id']}: {c['gate']['log']}). Fix it at its root and report again; it rides "
               "the next train (kb/Work PB6398).")
        fx.mark_red(red, why)
        fx.notify(f"Train lane: {red} is the red member of train {c['train']}", why)
        say(f"train lane: train {c['train']}: the red member is {red}; its report is SPLIT (its finisher), the rest ride the next train")
        finish(cdir, c, "red", fx, say, red=red)
        return
    ask = list(state["ask"])
    by = {r.branch: r for r in fx.ready()}
    missing = [m for m in ask if m not in by]
    sub = f"{c['train']}-b{c['bisect_gates'] + 1}"
    if missing:
        say(f"train lane: train {c['train']}: its bisection ends with no red branch named: {', '.join(missing)} no "
            "longer READY (moved or landed); the rest ride the next train")
        finish(cdir, c, "red", fx, say)
        return
    built = build_train(cdir, fx, say, [by[m] for m in ask], sub)
    if built is None:
        finish(cdir, c, "red", fx, say)
        return
    if built["dropped"]:
        say(f"train lane: train {c['train']}: subset {sub} dropped {', '.join(built['dropped'])} at its merge; the bisection "
            "ends with no red branch named, the rest ride the next train")
        fx.shelve(sub, "the bisection's subset dropped a member at its merge: never gated")
        finish(cdir, c, "red", fx, say)
        return
    c["bisect"] = {k: state[k] for k in ("members", "lo", "hi", "confirmed")}
    c["bisect_gates"] += 1
    c["gate"] = launch_gate(cdir, fx, say, sub, built, tries=1)
    write_cycle(cdir, fx.account, c)
    history(cdir, fx.account, fx.now(), "bisect", train=c["train"], subset=sub, members=ask)


def no_verdict(cdir: pathlib.Path, c: dict[str, Any], detail: str, fx: Effects, say: Say) -> None:
    """A gate that told nothing about the train: relaunched once (GATE_TRIES), then the cycle gives up and holds."""
    g = c["gate"]
    if g["tries"] < GATE_TRIES:
        c["gate"] = launch_gate(cdir, fx, say, g["id"], g, tries=g["tries"] + 1)
        write_cycle(cdir, fx.account, c)
        history(cdir, fx.account, fx.now(), "regate", train=g["id"], why=detail)
        say(f"train lane: {g['id']}: its gate gave no verdict ({detail}); gated again")
        return
    t = fx.now()
    if c.get("bisect") is not None:
        # The train itself already gated RED (on_red started this bisection): that outcome stands though the subset told
        # nothing, so it is recorded with the bisection's gates; a train whose FIRST gate gave no verdict keeps an
        # outcome-less record, which measured_params.train_n counts as no sample.
        fx.record(c["train"], outcome="red", bisect_gates=c["bisect_gates"])
    fx.shelve(g["id"], f"no verdict after {g['tries']} gates: {detail}")
    hold(cdir, fx.account, t, f"{g['id']}'s gate gave no verdict {g['tries']} times: {detail}")
    history(cdir, fx.account, t, "no-verdict", train=g["id"], why=detail)
    fx.notify(f"Train lane: {g['id']}'s gate gave no verdict", f"{g['tries']} gates of {g['worktree']} ended with no verdict "
              f"about the train ({detail}; {g['log']}). Its report is shelved, the lane holds {HOLD_MIN} min, then plans again.")
    say(f"train lane: {g['id']}: no verdict after {g['tries']} gates ({detail}); shelved, holding {HOLD_MIN} min")
    write_cycle(cdir, fx.account, None)


def finish(cdir: pathlib.Path, c: dict[str, Any], outcome: str, fx: Effects, say: Say, red: str | None = None) -> None:
    """The cycle's end: the train's outcome and its bisection's gates in its record (`train.py record`), the cycle cleared."""
    fx.record(c["train"], outcome=outcome, bisect_gates=c["bisect_gates"])
    history(cdir, fx.account, fx.now(), "finished", train=c["train"], outcome=outcome, bisect_gates=c["bisect_gates"], red=red)
    say(f"train lane: train {c['train']} {outcome.upper()} recorded ({1 + c['bisect_gates']} gate(s))")
    write_cycle(cdir, fx.account, None)


# ── the loop's effects ─────────────────────────────────────────────────────────────────────────────────────────────
def launch_record(g: dict[str, Any], now: float) -> tuple[pathlib.Path, dict[str, Any]] | None:
    """The newest gate record THIS launch of the train's gate made at its head, with its run directory, or None."""
    import gate_runs  # noqa: PLC0415  (scripts/: the run store)
    wt = pathlib.Path(g["worktree"])
    for run in gate_runs.run_dirs(wt / gate_runs.RUN_ROOT)[::-1]:
        # only a run THIS launch made: a relaunch's predecessor left its own record (NOT RUN, say) at the same head
        age = gate_runs.run_age_s(run, now)
        if age is None or age > now - float(g["launched"]) + RUN_SLACK_S:
            continue
        rec = gate_runs.read_record(run)
        if rec is None or not same_commit(str(rec.get("head") or ""), g["head"]):
            continue
        return run, rec
    return None


def gate_outcome(g: dict[str, Any], now: float) -> tuple[str, str]:
    """The train's gate, read back from the gate's own records (module doc, step 3)."""
    import enqueue  # noqa: PLC0415  (the gate lock's one reader: gate_busy)
    import gate_runs  # noqa: PLC0415  (scripts/: the run store)
    import gate_verdict  # noqa: PLC0415  (scripts/: the one reader of a verdict)
    from detached import pid_alive  # noqa: PLC0415
    wt = pathlib.Path(g["worktree"])
    if busy := enqueue.gate_busy(wt):
        return "RUNNING", busy
    if (found := launch_record(g, now)) is not None:
        run, rec = found
        text = str(rec.get("verdict", ""))
        reading = gate_verdict.read_verdict(text)
        if reading == gate_verdict.GREEN_READING:
            if unfiled := unfiled_flakes(rec, wt):
                return "RUNNING", (f"run {run.name}: GREEN, its release HELD (DESIGN-landing-pipeline.md section 3.1): {', '.join(unfiled[:3])} "
                                   f"{'…' if len(unfiled) > 3 else ''}unobserved in an earlier gate of this tree and observed "
                                   "only here; file a kb/Work defect naming each in `flaky_cases`")
            return "GREEN", f"run {run.name}: {text[:120]}"
        if reading == gate_verdict.RED_READING:
            return "RED", f"run {run.name}: {text[:160]}"
        if reading == gate_verdict.HUNG_READING:
            return "HUNG", f"run {run.name}: {text[:200]}"
        return "NONE", f"run {run.name} read {text[:120]}"
    if now - float(g["launched"]) < START_GRACE_S or (isinstance(g.get("pid"), int) and pid_alive(g["pid"])):
        return "RUNNING", "starting: no run record yet"
    return "NONE", f"no gate record at {g['head'][:12]} in {wt / gate_runs.RUN_ROOT}"


def unfiled_flakes(rec: dict[str, Any], worktree: pathlib.Path) -> list[str]:
    """THE RELEASE RULE OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1): the cases a GREEN
    gate record observed and passed after an earlier gate of the same tree could not observe them (`observed_again`)
    that no open kb/Work defect names in `flaky_cases`, in the lane's register or the train's. Empty: the GREEN releases."""
    again = rec.get("observed_again")
    cases = sorted({str(c) for cs in again.values() if isinstance(cs, list) for c in cs}) if isinstance(again, dict) else []
    if not cases:
        return []
    import work  # noqa: PLC0415  (scripts/spec: the register's one reader)
    named = work.open_flaky_cases() | work.open_flaky_cases(worktree / "kb" / "Work")
    return [c for c in cases if c not in named]


def gate_hangs(g: dict[str, Any]) -> list[dict[str, Any]]:
    """The `hung` records (scripts/gate_watchdog.py `Hang`) of the train gate's record that this launch made: what
    `on_hung` decides by. None found reads as no hang facts."""
    found = launch_record(g, time.time())
    hung = found[1].get("hung") if found is not None else None
    return [h for h in hung if isinstance(h, dict)] if isinstance(hung, list) else []


def launch_detached_gate(worktree: str, log: pathlib.Path) -> int:
    """GATE_COMMAND in `worktree`, a GATE_CLASS gate, started detached (scripts/detached.py: it outlives the tick)."""
    from detached import spawn_detached  # noqa: PLC0415
    import gate_slot  # noqa: PLC0415  (scripts/: the class variable the gate's ticket is read from)
    command = (f"$env:{gate_slot.CLASS_ENV} = '{GATE_CLASS}'; & ./scripts/build-local.ps1 -Priority BelowNormal; "
               "exit $LASTEXITCODE")
    return spawn_detached(["pwsh", "-NoProfile", "-NonInteractive", "-Command", command], log, cwd=worktree)


def foreign_skips(refused: dict[str, str]) -> list[str]:
    """One line for each READY report `train.ready_branches` refused because another account owns its branch or its
    owner cannot be read (owner.py): said once per step, so no READY branch is passed over unsaid.
   Never a member: the train lane trains only its own account's branches."""
    return [f"train lane: {branch}: passed over, {why}" for branch, why in sorted(refused.items())
            if why.startswith(owner.FOREIGN_STATES)]


def real_effects(cdir: pathlib.Path, repo: pathlib.Path, say: Say) -> Effects:
    import measured_params  # noqa: PLC0415
    import reports as reports_mod  # noqa: PLC0415
    rdir = coord.reports_dir(str(cdir))
    account = owner.mine(cdir)

    def ready() -> list[train.Ready]:
        reps = reports_mod.load_reports(rdir, cdir)
        got, refused = train.ready_branches(reps, train.tip_of, train.landed,
                                            train.live_trains(rdir, train.tip_of, train.landed),
                                            accounts=owner.Accounts.read(cdir, reps, account))
        for line in foreign_skips(refused):
            say(line)
        return got

    def build(members: list[train.Ready], tid: str) -> dict[str, Any]:
        wt = repo / ".claude" / "worktrees" / f"{train.TRAIN_PREFIX}{tid}"
        wave = max(m.report.wave for m in members)
        k = 1 + sum(1 for _ in rdir.glob(f"w{wave}t*-report.md*"))
        branch, merged, dropped = train.build(members, tid, wt, wave, k, rdir)
        _, head = train.git("rev-parse", "HEAD", cwd=wt)
        _, base = train.git("rev-parse", "origin/main")
        return {"branch": branch, "worktree": str(wt), "head": head, "base": base, "merged": merged, "dropped": dropped}

    def mark_red(branch: str, why: str) -> None:
        rep = train.newest_by_branch(reports_mod.load_reports(rdir, None)).get(branch)
        if rep is None:
            raise SystemExit(f"{branch}: no report to mark red")
        train.mark_red(rep, why)

    def notify(subject: str, body: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox, one message per subject)
        land_lane.notify_account(cdir, subject, body, str(lane_dir(cdir, account) / HISTORY), say)

    return Effects(
        ready=ready,
        size=lambda: measured_params.train_n(coord.rules()["train"], measured_params.read(cdir / measured_params.TRAIN_FILE)),
        docs_only=train.branch_docs_only, build=build, launch=launch_detached_gate, outcome=gate_outcome,
        release=lambda tid: train.release_train(tid, rdir).name,
        shelve=lambda tid, why: train.shelve(train.pending_report(tid, rdir), why),
        mark_red=mark_red,
        record=lambda tid, **f: train.record_outcome(cdir, tid, f["outcome"], f["bisect_gates"], rdir),
        record_built=lambda tid, n, merged, dropped: train.record_built(cdir, tid, n, merged, dropped),
        notify=notify, hang=gate_hangs, account=account)


def real_step(cdir: pathlib.Path, repo: pathlib.Path, say: Say) -> None:
    """`step` with the loop's effects: what `land_lane.tick` calls."""
    step(cdir, real_effects(cdir, repo, say), say)


def status(cdir: pathlib.Path, say: Say) -> int:
    account = owner.mine(cdir)
    c = read_cycle(cdir, account)
    say(f"train lane ({account}): {'no train in flight' if c is None else json.dumps(c, indent=1)}")
    if why := held(cdir, account, time.time()):
        say(f"train lane: {why}")
    path = lane_dir(cdir, account) / HISTORY
    for line in (path.read_text(encoding="utf-8").splitlines()[-10:] if path.is_file() else []):
        say(f"  {line}")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    sub = ap.add_subparsers(dest="verb", required=True)
    sub.add_parser("step", help="one step of the train cycle (every landing-lane tick runs it)")
    sub.add_parser("status", help="the train in flight, the hold and the last outcomes")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir, print)
    real_step(cdir, a.repo.resolve(), print)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
