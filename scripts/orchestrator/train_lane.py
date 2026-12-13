#!/usr/bin/env python3
"""train_lane.py — THE LOOP'S TRAIN LANE: the whole train cycle of kb/Work PB6357, run by the loop with no operator step
and no agent turn, as the phases of one journal per train (docs/rearchitecture/DESIGN-landing-pipeline.md section 7;
DESIGN-orchestrator-loop.md section 17.6). Deterministic, no model.

    python scripts/orchestrator/train_lane.py step      # one tick of the lane (what every landing-lane tick runs,
                                                        # so the landing driver's `land` step)
    python scripts/orchestrator/train_lane.py status    # the open train, the hold, the last trains

WHY. READY branches land only in trains: `enqueue.py land` refuses a non-train branch while a READY branch waits
(exit 18, TRAIN WAITING), and the landing lane retries it only once none waits. So `land_lane.py tick` runs `step` every
tick, under its tick lock and after its stops (a stop or the queue's HALT starts nothing here either; a gate already
running finishes), BEFORE it decides its landings, so a branch that a train just took is not waited on in the same tick.

THE STATE IS THE JOURNAL (train_state.py). Each train has one append-only journal,
`<coord>/train-lane/<account>/trains/<train id>.jsonl`; the open train is the newest one not FINISHED or PARKED, and its
phase is the fold of its events. No other file holds the cycle. `hold.json` is the lane's own record (a build that
failed holds the planner HOLD_MIN). Each account's driver steps only its own trains (`lane_dir`).

EVERY STEP IS AN ENSURE (section 7.3). A phase's step (STEPS) reads the world first and does its one effect only when its
result does not exist yet, then appends the event that enters the next phase: persist, act, persist. A crash before the
append repeats an ensure that finds its work done (a release already made, a report already shelved, a gate already
launched after the phase began, a build already made); a crash after it resumes at the next phase. One tick runs steps
until a phase waits (a gate runs, a hold lasts) or MAX_STEPS.

THE PHASES:
  plan      no open train and no hold: the READY branches of THIS account (owner.py; another account's is said and never
            a member), less any member parked twice with the same fault whose lane defect has not landed, go to
            `train.select`, which decides membership BY THE MERGE (`git merge-tree`, before any train exists): clean, a
            member; conflicting with the base, stale (its report turns SPLIT under `## Train merge CONFLICT`); conflicting
            only with a chosen member, it waits (journaled `waits-on`). When `train.train_due` says the chosen are due
            (N of them, two or more, or one that waited its bound), `planned` opens the train with the tips and the base.
  PLANNED   `train.build` of the planned members on the planned base (it adopts a train already built): `built`; a typed
            refusal is `build-failed`.
  NOT_BUILT the train ends (`finished`, no outcome): held HOLD_MIN unless the base merely moved (CONFLICT); a bisection
            subset that could not be built ends the search naming nobody.
  BUILT     ONE gate of the train's worktree (GATE_COMMAND, a GATE_CLASS gate, started DETACHED): `gate-launched`.
  GATING    the gate read back from its own records: RUNNING waits; otherwise `gate-read` with its class.
  GREEN     `train.release_train` (an ensure): `released`. The review lane reviews the ONE train branch and the landing
            lane lands it.
  RELEASED  the train: recorded green, `finished`. A bisection subset: the search goes on (`train.bisect_next`).
  RED       (and HUNG) the report shelved (`shelved`), then the bisection's next subset (`bisect`, which plans it as
            `<id>-b<k>`), or the end of the search (`located`). A HUNG train starts the search UNCONFIRMED: a hang is a
            sample, so a member is named only by a gate holding it that fails again. The code on the hung stacks goes to
            the journal as evidence and clears nobody.
  UNJUDGED  a gate that gave no verdict (it died, NOT RUN, BUSY) is gated again (GATE_TRIES launches); then the train is
            HELD HOLD_MIN, kept with its worktree, and gated again from try 1.
  LOCATED   the red member's report turns SPLIT with the evidence (`marked`), the account is told, the train recorded
            red and `finished`; NOT REPRODUCED names nobody and asks the account for the defect.
THE GUARD. A step that raises (a TrainError, an OSError, a SystemExit from anything it calls) is journaled `fault` and
ends the tick; the landings go on. FAULT_MAX faults in a row in one phase PARK the train (`parked`, terminal): its pending
report is shelved, the account told, and the next tick plans the next train. A member parked twice at the same phase with
the same error type rides no train until a kb/Work note carrying that `lane_fault` key is closed.

`STARTED_BY` names, for each command a refusal, wait or train report tells an operator to run, the function of this lane
that runs it: the drift test (scripts/selftests/orchestrator/train_lane) holds every such command to a starter reached
from `step`, and `step` to being called by the landing lane's tick. The replay harness
(scripts/selftests/orchestrator/lane_replay) replays the recorded incidents and sweeps a crash before and after every
effect of every phase (PHASE_EFFECTS).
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
import train_state as ts  # noqa: E402
from reports import same_commit  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

LANE_DIR = "train-lane"
HOLD = "hold.json"
#: The file the lane kept its cycle in before the journal; `adopt_cycle` turns one into a journal once.
LEGACY_CYCLE = "cycle.json"
#: A launched gate with no run record yet is STARTING this long (pwsh, the interpreter and the gate driver start).
START_GRACE_S = 600
#: A run directory named this many seconds before its launch was recorded is still that launch's (the two clocks are one
#: host's, read a moment apart).
RUN_SLACK_S = 60
#: A gate that gave no verdict is launched this many times in all before the train is HELD.
GATE_TRIES = 2
#: How long the lane holds: a train whose gate gave no verdict GATE_TRIES times, or the planner after a failed build.
HOLD_MIN = 60
#: Faults in a row in one phase that park the train (section 7.3).
FAULT_MAX = 3
#: Steps one tick runs at most (a phase that waits ends the tick first).
MAX_STEPS = 16
#: The gate class of a train's gate (gate_slot.GATE_CLASSES): a train's gate is the landing of its members.
GATE_CLASS = "landing"
GATE_COMMAND = "pwsh scripts/build-local.ps1 -Priority BelowNormal"

#: THE COMMANDS THE LOOP'S REFUSALS AND WAITS NAME, and the function of this lane that runs each: the drift test extracts
#: every command the solo refusal, the train report's gate placeholder and `train.py build`'s summary tell an operator to
#: run, and requires each here, its function reached from `step`, and that function's source calling what it runs.
STARTED_BY: dict[str, tuple[str, str]] = {
    "train.py plan": ("plan", "fx.select("),                  # the real select: train.select
    "train.py build": ("ensure_built", "fx.build("),          # the real build: train.build
    "build-local.ps1": ("launch_gate", "fx.launch("),         # the real launch: launch_detached_gate
    "train.py release": ("ensure_released", "fx.release("),   # the real release: train.release_train
    "train.py record": ("finish", "fx.record("),              # the real record: train.record_outcome
    "train.py bisect": ("locate", "train.bisect_next("),
}

Say = Callable[[str], None]


class Fault(Exception):
    """A step that could not do its work and has no typed error of its own (a step that made no progress)."""


def lane_dir(cdir: pathlib.Path, account: str) -> pathlib.Path:
    """The train lane's state of ONE account lane (`owner.mine`): its journals and its hold. A train carries only its own
    account's branches (`train.ready_branches`), so only that account's driver steps, bisects or records it."""
    return cdir / LANE_DIR / account


def now_iso(t: float) -> str:
    return ts.now_iso(t)


@dataclasses.dataclass
class Effects:
    """What the lane reads and does outside its journal; `real_effects` is the loop's, a self-test plants each. Every
    effect that changes the world is an ENSURE (module doc): called twice, it does its work once."""
    ready: Callable[[], list[train.Ready]]                        # the READY branches no live train carries, oldest first
    carried: Callable[[], set[str]]                               # the members a live train carries (train.live_trains)
    size: Callable[[], tuple[int, str]]                           # N in force and why
    docs_only: Callable[[train.Ready], bool]                      # the branch's diff is docs and kb only
    select: Callable[[list[train.Ready], int], train.Selection]   # membership by the merge (train.select)
    build: Callable[[str, list[list[str]], str], dict[str, Any]]  # (id, [[branch, tip]], base) -> {branch, worktree, head, base, merged, dropped}
    record_built: Callable[[str, int, dict[str, Any]], None]      # (train id, N, the built record): landing_measure, an upsert
    launch: Callable[[str, pathlib.Path], int]                    # (worktree, log) -> the gate launcher's pid
    gate_since: Callable[[dict[str, Any], float], bool]           # a gate of {worktree, head} running, or recorded, since t
    outcome: Callable[[dict[str, Any], float], tuple[str, str, dict[str, list[str]]]]   # the gate -> (RUNNING|GREEN|RED|HUNG|NONE, detail, `checks`)
    hang: Callable[[dict[str, Any]], list[dict[str, Any]]]        # a HUNG gate's `hung` records
    release: Callable[[str], str]                                 # id -> the released report's name (ensure)
    shelve: Callable[[str, str], None]                            # (id, why): its pending report becomes .red (ensure)
    mark: Callable[[str, str, str], None]                         # (branch, section, why): its READY report SPLIT (ensure)
    record: Callable[[str, str, int], None]                       # (train id, outcome, bisect gates): an upsert
    notify: Callable[[str, str], None]                            # (subject, body) to the account's lane
    lane_fault_closed: Callable[[str], bool]                      # a closed kb/Work note carries this `lane_fault` key
    account: str                                                  # the account lane whose train this is (`lane_dir`)
    now: Callable[[], float] = time.time


#: The effects each phase's step may call: the replay harness sweeps a crash before and after each one, and the drift
#: case holds each step's source to its row.
PHASE_EFFECTS: dict[str, tuple[str, ...]] = {
    "plan": ("shelve", "ready", "carried", "size", "docs_only", "select", "mark", "lane_fault_closed"),
    ts.PLANNED: ("build", "record_built"),
    ts.NOT_BUILT: ("notify",),
    ts.BUILT: ("gate_since", "launch", "shelve"),
    ts.GATING: ("outcome", "hang"),
    ts.GREEN: ("release",),
    ts.RELEASED: ("record", "ready"),
    ts.RED: ("shelve", "ready"),
    ts.UNJUDGED: ("gate_since", "launch", "notify"),
    ts.HELD: ("gate_since", "launch"),
    ts.LOCATED: ("mark", "notify", "record"),
    ts.PARKED: ("shelve", "notify"),
}


# ── the lane's own records ─────────────────────────────────────────────────────────────────────────────────────────
def hold(lane: pathlib.Path, until: float, why: str) -> None:
    """The planner's hold (an ensure: the same `until` written twice is one hold)."""
    coord.write_json(lane / HOLD, {"until": until, "why": why, "at": now_iso(until - HOLD_MIN * 60)})


def held(lane: pathlib.Path, t: float) -> str | None:
    """Why the lane plans no train now (a hold not yet expired), or None; an expired hold is removed."""
    h = coord.read_json(lane / HOLD, None)
    if not isinstance(h, dict):
        return None
    if t >= float(h.get("until", 0)):
        (lane / HOLD).unlink(missing_ok=True)
        return None
    return f"held until {now_iso(float(h['until']))}: {h.get('why')}"


def open_train(cdir: pathlib.Path, account: str) -> ts.State | None:
    """The account's open train, folded from its journal, or None."""
    return ts.open_train(lane_dir(cdir, account))


def _append(lane: pathlib.Path, st: ts.State, fx: Effects, event: str, **fields: Any) -> None:
    ts.append(ts.journal_path(lane, st.train), fx.now(), event, **fields)


# ── the tick ───────────────────────────────────────────────────────────────────────────────────────────────────────
def step(cdir: pathlib.Path, fx: Effects, say: Say) -> None:
    """One tick of the train lane (module doc). The landing lane's tick calls it under its tick lock, after its stops.
    THE GUARD: every step runs inside it; anything a step raises but KeyboardInterrupt is journaled `fault` and ends this
    tick, and FAULT_MAX in a row in one phase park the train."""
    lane = lane_dir(cdir, fx.account)
    lane.mkdir(parents=True, exist_ok=True)
    for _ in range(MAX_STEPS):
        st = ts.open_train(lane)
        if st is None:
            try:
                if not plan(lane, fx, say):
                    return
            except KeyboardInterrupt:
                raise
            except BaseException as exc:  # noqa: BLE001  (the guard: journaled, said, the tick ends)
                ts.lane_event(lane, fx.now(), "plan-fault", type=type(exc).__name__, text=str(exc)[:500])
                say(f"train lane: the planner failed ({type(exc).__name__}: {exc}); journaled, the landings go on")
                return
            continue
        if st.faults >= FAULT_MAX:
            park(lane, st, fx, say)
            continue
        try:
            moved = STEPS[st.phase](lane, st, fx, say)
            if not moved and st.phase not in WAITING:
                raise Fault(f"the {st.phase} step made no progress")
        except KeyboardInterrupt:
            raise
        except BaseException as exc:  # noqa: BLE001  (the guard: journaled as a fault, never the tick's end)
            _append(lane, st, fx, "fault", phase=st.phase, type=type(exc).__name__, text=str(exc)[:500])
            say(f"train lane: {st.subject}: {st.phase} faulted ({type(exc).__name__}: {exc}); fault {st.faults + 1} of "
                f"{FAULT_MAX}")
            return
        if not moved or st.phase in LAUNCHING:
            return


def plan(lane: pathlib.Path, fx: Effects, say: Say) -> bool:
    """No open train: open one when READY branches wait and waiting longer buys nothing (module doc); -> whether one opened."""
    t = fx.now()
    reshelve_parked(lane, fx, say)
    if why := held(lane, t):
        say(f"train lane: no train planned: {why}")
        return False
    ready = fx.ready()
    blocked = {b: k for b, k in ts.twice_parked(ts.history(lane)).items() if not fx.lane_fault_closed(k)}
    for b in sorted(set(blocked) & {r.branch for r in ready}):
        say(f"train lane: {b}: parked twice at {blocked[b]}; it rides no train until a kb/Work note with `lane_fault: "
            f"{blocked[b]}` is closed")
    ready = [r for r in ready if r.branch not in blocked]
    waiting = still_waiting(lane, ready, fx)
    for b, member in sorted(waiting.items()):
        say(f"train lane: {b}: it waits READY for {member} to land (its merge conflicts with it; `waits-on`)")
    ready = [r for r in ready if r.branch not in waiting]
    if not ready:
        return False
    n, _ = fx.size()
    sel = fx.select(ready, n)
    for branch, conflict in sel.stale.items():
        fx.mark(branch, train.MERGE_CONFLICT_SECTION,
                f"`train.select` merged this branch onto main ({sel.base[:12]}) and {conflict}: it is stale against main. "
                "Merge main, resolve the conflict, and report READY at the new head; then it rides the next train.")
        ts.lane_event(lane, t, "stale", branch=branch, base=sel.base, conflict=conflict)
        say(f"train lane: {branch}: stale against main ({conflict}); its report is SPLIT (its finisher merges main)")
    tips = {r.branch: r.tip for r in ready}
    last_wait = {e["branch"]: (e.get("member"), e.get("tip")) for e in ts.lane_events(lane) if e.get("event") == "waits-on"}
    for branch, member in sel.waits.items():
        if last_wait.get(branch) != (member, tips.get(branch)):
            ts.lane_event(lane, t, "waits-on", branch=branch, member=member, tip=tips.get(branch), base=sel.base)
        say(f"train lane: {branch}: its merge conflicts with {member}, chosen first; it waits READY for {member} to land")
    chosen = list(sel.chosen)
    if not chosen:
        if sel.waits or sel.stale:
            say("train lane: no branch merges clean onto main: no train is planned")
        return False
    oldest_min = (t - min(r.report.path.stat().st_mtime for r in chosen)) / 60
    why = train.train_due(chosen, n, oldest_min, coord.rules()["train"], fx.docs_only)
    if why is None:
        say(f"train lane: {len(chosen)} READY branch(es) wait for a second branch or the lone-branch bound "
            f"(the oldest {oldest_min:.0f} min; train_due)")
        return False
    tid = time.strftime("%Y%m%dT%H%M%SZ", time.gmtime(t))
    ts.append(ts.journal_path(lane, tid), t, "planned", train=tid, members=[[r.branch, r.tip] for r in chosen],
              base=sel.base, why=why, n=n)
    say(f"train lane: train {tid} planned ({why}): {', '.join(r.branch for r in chosen)}")
    return True


def still_waiting(lane: pathlib.Path, ready: list[train.Ready], fx: Effects) -> dict[str, str]:
    """{branch: member} of each READY branch whose newest `waits-on` (at its current tip) names a member a live train still
    carries (section 7.2): its merge conflicts with that member, so it is offered again only once the member LANDS (its
    train's branch is on main, where the branch's merge meets the member) or LEAVES (its train shelved or refused, the
    member READY again or SPLIT). A finished train is not a landed one: until its branch reaches main, a merge onto
    origin/main lacks the member and would call the waiting branch clean."""
    tips = {r.branch: r.tip for r in ready}
    newest = {e["branch"]: e for e in ts.lane_events(lane) if e.get("event") == "waits-on" and e.get("branch") in tips}
    pending = {b: str(e.get("member")) for b, e in newest.items()
               if e.get("tip") is None or same_commit(str(e["tip"]), tips[b])}
    if not pending:
        return {}
    carried = fx.carried()
    return {b: m for b, m in pending.items() if m in carried}


def reshelve_parked(lane: pathlib.Path, fx: Effects, say: Say) -> None:
    """A park whose shelve failed (`parked` carries the error) left the subject's pending report, which still carries its
    members (`train.live_trains`): the planner shelves it before it plans, so the members ride a later train and the park
    held nothing. An ensure, journaled `shelved` in the parked train's journal. A shelve that fails again is journaled
    `reshelve-fault` in the lane journal (lane_health counts it and names the train unshelved) and never stops the
    planner: a park never holds the lane (section 7.3), so the other READY branches are planned whatever it answers."""
    for st in ts.history(lane)[-20:]:
        if st.phase == ts.PARKED and st.subject not in st.shelved and any(
                str(e).startswith("shelve") for e in (st.parked or {}).get("errors") or []):
            try:
                fx.shelve(st.subject, f"PARKED at {(st.parked or {}).get('phase')}: shelved by the planner")
            except KeyboardInterrupt:
                raise
            except BaseException as exc:  # noqa: BLE001  (journaled and said; the planner goes on)
                ts.lane_event(lane, fx.now(), "reshelve-fault", train=st.train, type=type(exc).__name__,
                              text=str(exc)[:500])
                say(f"train lane: parked train {st.train}: its report could not be shelved ({type(exc).__name__}: {exc});"
                    " journaled, the planner goes on")
                continue
            ts.append(ts.journal_path(lane, st.train), fx.now(), "shelved", subject=st.subject)
            say(f"train lane: parked train {st.train}: its report is shelved now")


def ensure_built(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """PLANNED: the train (or the bisection's subset) built, adopted when it already is (`train.build`)."""
    members = [m for m in st.members if m[0] in st.subject_members]
    try:
        built = fx.build(st.subject, members, st.base)
    except train.TrainError as exc:
        _append(lane, st, fx, "build-failed", subject=st.subject, kind=exc.kind, why=str(exc)[:500])
        say(f"train lane: {st.subject} was not built ({exc})")
        return True
    if st.subject == st.train:
        fx.record_built(st.train, st.n, built)
    _append(lane, st, fx, "built", subject=st.subject, **built)
    say(f"train lane: {st.subject} built: {len(built['merged'])} member(s), {len(built['dropped'])} dropped")
    return True


def end_unbuilt(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """NOT_BUILT: a subset that could not be built ends the search naming nobody; a train ends with no outcome, the
    planner held HOLD_MIN unless the base merely moved (CONFLICT: it plans again at once)."""
    failed = st.failed or {}
    if st.bisect is not None:
        _append(lane, st, fx, "located", red=None, unreproduced=False,
                why=f"the bisection's subset {st.subject} could not be built: {failed.get('why')}")
        return True
    if failed.get("kind") != train.TrainError.CONFLICT:
        hold(lane, st.entered + HOLD_MIN * 60, f"train {st.train} was not built: {failed.get('why')}")
        if "build-failed" not in st.notified:
            fx.notify(f"Train lane: train {st.train} was not built",
                      f"train.build of {', '.join(st.subject_members)}: {failed.get('why')}. The lane holds {HOLD_MIN} "
                      "min, then plans again.")
            _append(lane, st, fx, "notified", key="build-failed")
    _append(lane, st, fx, "finished", outcome=None, bisect_gates=0, red=None)
    say(f"train lane: train {st.train} ended unbuilt ({failed.get('kind')}): nothing to record")
    return True


def ensure_gate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """BUILT: ONE gate of the built worktree; a subset whose pre-check dropped a member ends the search first."""
    built = st.built or {}
    if st.bisect is not None and built.get("dropped"):
        fx.shelve(st.subject, "the bisection's subset dropped a member at its pre-check: never gated")
        _append(lane, st, fx, "located", red=None, unreproduced=False,
                why=f"the bisection's subset {st.subject} dropped {', '.join(built['dropped'])} at its pre-check")
        return True
    return launch_gate(lane, st, fx, say, 1)


def launch_gate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, k: int) -> bool:
    """Launch try `k` of the subject's gate, unless a gate of its worktree runs or recorded since the phase began (that
    gate is this launch: a crash after the launch and before its event)."""
    built = st.built or {}
    ref = {"worktree": built["worktree"], "head": built["head"]}
    log = pathlib.Path(str(lane.parent.parent / "logs" / f"train-lane-{st.subject}-gate{k}.log"))
    fields = {"subject": st.subject, "try": k, "worktree": built["worktree"], "head": built["head"],
              "base": built.get("base"), "branch": built.get("branch"), "members": list(built.get("merged") or []),
              "log": str(log)}
    if fx.gate_since(ref, st.entered):
        _append(lane, st, fx, "gate-launched", pid=None, launched=st.entered, adopted=True, **fields)
        say(f"train lane: {st.subject}: a gate of {built['worktree']} already runs or ran since {now_iso(st.entered)}: "
            "that is this launch")
        return True
    log.parent.mkdir(parents=True, exist_ok=True)
    pid = fx.launch(built["worktree"], log)
    _append(lane, st, fx, "gate-launched", pid=pid, launched=fx.now(), **fields)
    say(f"train lane: {st.subject}: `{GATE_COMMAND}` started in {built['worktree']} (try {k}, pid {pid}, {log})")
    return True


def read_gate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """GATING: the gate read back; RUNNING waits, anything else is `gate-read`."""
    g = st.gate or {}
    state, detail, checks = fx.outcome(g, fx.now())
    if state == "RUNNING":
        say(f"train lane: {st.subject}: its gate runs ({detail})")
        return False
    extra: dict[str, Any] = {}
    if state == "HUNG":
        hangs = fx.hang(g)
        extra = {"tests": sorted({t for h in hangs for t in h.get("tests") or []}) or ["(no test frame on its stacks)"],
                 "paths": sorted({p for h in hangs for p in h.get("paths") or []})}
    _append(lane, st, fx, "gate-read", subject=st.subject, **{"class": state}, detail=detail,
            minutes=round((fx.now() - float(g.get("launched") or fx.now())) / 60, 1), members=g.get("members") or [],
            failed=checks.get("failed") or [], unjudged=checks.get("unjudged") or [], **extra)
    say(f"train lane: {st.subject}: {state} ({detail})" + (f" in {', '.join(extra['tests'])}" if extra else ""))
    return True


def ensure_released(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """GREEN: the subject released (an ensure: a release already made is returned)."""
    name = fx.release(st.subject)
    _append(lane, st, fx, "released", subject=st.subject, report=name)
    say(f"train lane: {st.subject} GREEN: released as {name}; the review lane reviews it, the landing lane lands it")
    return True


def after_release(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """RELEASED: the train is recorded green and ends; a GREEN subset moves the bisection on."""
    if st.bisect is None:
        finish(lane, st, fx, say, "green")
        return True
    return next_subset(lane, st, fx, say, train.bisect_next(st.bisect, True))


def locate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """RED (and HUNG): the subject's report shelved, then the bisection's next step."""
    read = st.read or {}
    if st.subject not in st.shelved:
        fx.shelve(st.subject, str(read.get("detail") or "RED"))
        _append(lane, st, fx, "shelved", subject=st.subject)
        return True
    if st.bisect is None:
        members = list((st.built or {}).get("merged") or st.subject_members)
        start = {"members": members, "lo": 0, "hi": len(members), "confirmed": read.get("class") != "HUNG"}
        return next_subset(lane, st, fx, say, train.bisect_next(start, None))
    return next_subset(lane, st, fx, say, train.bisect_next(st.bisect, False))


def next_subset(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, state: dict[str, Any]) -> bool:
    """The bisection's next subset (`train.bisect_next`'s `ask`, planned as `<train>-b<k>`), or its end (`located`): the
    red member, NOT REPRODUCED, or a subset member not READY."""
    if state.get("unreproduced"):
        _append(lane, st, fx, "located", red=None, unreproduced=True,
                why=f"no gate of the bisection ({st.bisect_gates} subset gate(s)) reproduced the train's failure")
        return True
    if "red" in state:
        _append(lane, st, fx, "located", red=state["red"], unreproduced=False,
                why=f"the bisection ({st.bisect_gates} subset gate(s)) ended on this branch")
        return True
    ask = list(state["ask"])
    ready = {r.branch for r in fx.ready()}
    if missing := [m for m in ask if m not in ready]:
        _append(lane, st, fx, "located", red=None, unreproduced=False,
                why=f"{', '.join(missing)} no longer READY (moved or landed): the bisection ends naming nobody")
        return True
    sub = f"{st.train}-b{st.bisect_gates + 1}"
    _append(lane, st, fx, "bisect", subset=sub, ask=ask, state={k: state[k] for k in ("members", "lo", "hi", "confirmed")})
    say(f"train lane: train {st.train}: bisecting, subset {sub}: {', '.join(ask)}")
    return True


def regate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """UNJUDGED: gated again until GATE_TRIES launches; then HELD HOLD_MIN with the train kept."""
    k = st.gate_launches
    if k < GATE_TRIES:
        say(f"train lane: {st.subject}: its gate gave no verdict ({(st.read or {}).get('detail')}); gated again")
        return launch_gate(lane, st, fx, say, k + 1)
    until = st.entered + HOLD_MIN * 60
    key = f"held-{st.subject}-{st.entered}"
    if key not in st.notified:
        fx.notify(f"Train lane: {st.subject}'s gate gave no verdict",
                  f"{k} gates of {(st.built or {}).get('worktree')} ended with no verdict about the train "
                  f"({(st.read or {}).get('detail')}). The train is held {HOLD_MIN} min and gated again; it is kept.")
        _append(lane, st, fx, "notified", key=key)
    _append(lane, st, fx, "held", until=until, why=f"no verdict after {k} gates: {(st.read or {}).get('detail')}")
    say(f"train lane: {st.subject}: no verdict after {k} gates; held until {now_iso(until)}, then gated again")
    return True


def resume(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """HELD: past the hold, gated again from try 1."""
    if st.held_until is not None and fx.now() < st.held_until:
        say(f"train lane: {st.subject}: held until {now_iso(st.held_until)}")
        return False
    return launch_gate(lane, st, fx, say, 1)


def ensure_marked(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """LOCATED: the red member SPLIT, the account told, the train recorded red."""
    loc = st.located or {}
    red = loc.get("red")
    why = (f"train {st.train}'s gate failed (RED or HUNG) and {loc.get('why')} (the journal "
           f"{ts.journal_path(lane, st.train)}). Fix it at its root and report again; it rides the next train "
           "(kb/Work PB6398).")
    if red and red not in st.marked:
        fx.mark(red, train.GATE_RED_SECTION, why)
        _append(lane, st, fx, "marked", branch=red)
        return True
    if (red or loc.get("unreproduced")) and "located" not in st.notified:
        if red:
            fx.notify(f"Train lane: {red} is the red member of train {st.train}", why)
        else:
            fx.notify(f"Train lane: train {st.train}'s failure did not reproduce",
                      f"train {st.train}'s gate failed, but {loc.get('why')}: no member is the red one (kb/Work PB6487). "
                      f"File the failure its gate named (the journal {ts.journal_path(lane, st.train)}) as a kb/Work "
                      "defect with its run's evidence and fix it at its root; the members ride the next train.")
        _append(lane, st, fx, "notified", key="located")
        return True
    say(f"train lane: train {st.train}: " + (f"the red member is {red}; its report is SPLIT, the rest ride the next train"
                                             if red else f"nobody is marked red ({loc.get('why')})"))
    finish(lane, st, fx, say, "red", red=red)
    return True


def finish(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, outcome: str, red: str | None = None) -> None:
    """The train's end: its outcome and its bisection's gates recorded (`train.py record`, an upsert), then `finished`."""
    fx.record(st.train, outcome, st.bisect_gates)
    _append(lane, st, fx, "finished", outcome=outcome, bisect_gates=st.bisect_gates, red=red)
    say(f"train lane: train {st.train} {outcome.upper()} finished ({1 + st.bisect_gates} gate(s))")


def park(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> None:
    """FAULT_MAX faults in a row in one phase: the train is PARKED (terminal), whatever its effects answer; its pending
    report shelved, the account told. A park never holds the lane: the next step plans the next train."""
    fault = st.last_fault or {}
    errors: list[str] = []
    for what, act in (("shelve", lambda: fx.shelve(st.subject, f"PARKED after {st.faults} faults at {st.phase}: "
                                                               f"{fault.get('type')}: {fault.get('text')}")),
                      ("notify", lambda: fx.notify(f"Train lane: train {st.train} PARKED",
                                                   f"{st.faults} faults in a row at {st.phase} ({fault.get('type')}: "
                                                   f"{fault.get('text')}); the journal {ts.journal_path(lane, st.train)}. "
                                                   "Its members are READY again unless it was released; a second park at "
                                                   "this phase with this error holds them until its lane defect lands."))):
        try:
            act()
        except KeyboardInterrupt:
            raise
        except BaseException as exc:  # noqa: BLE001  (a park ends the journal whatever its effects answer)
            errors.append(f"{what}: {type(exc).__name__}: {exc}"[:300])
    _append(lane, st, fx, "parked", phase=st.phase, type=fault.get("type"), text=fault.get("text"), errors=errors)
    say(f"train lane: train {st.train} PARKED at {st.phase} after {st.faults} faults ({fault.get('type')})")


#: The step that leaves each non-terminal phase (section 7.2), and the phases that may wait without a fault.
STEPS: dict[str, Callable[[pathlib.Path, ts.State, Effects, Say], bool]] = {
    ts.PLANNED: ensure_built, ts.NOT_BUILT: end_unbuilt, ts.BUILT: ensure_gate, ts.GATING: read_gate,
    ts.GREEN: ensure_released, ts.RELEASED: after_release, ts.RED: locate, ts.UNJUDGED: regate, ts.HELD: resume,
    ts.LOCATED: ensure_marked,
}
WAITING = (ts.GATING, ts.HELD)
#: The phases whose step launches a gate: the tick ends after one, since a gate just launched has nothing to read.
LAUNCHING = (ts.BUILT, ts.UNJUDGED, ts.HELD)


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


def gate_checks(rec: dict[str, Any]) -> dict[str, list[str]]:
    """What a gate record says failed (its `reasons`: an audit, a leg or a test) and what it could not judge (its
    `unjudged` cases and hosts): the `gate-read` event's evidence (DESIGN-landing-pipeline.md section 10)."""
    unjudged = rec.get("unjudged") or {}
    return {"failed": [str(r) for r in rec.get("reasons") or []][:20],
            "unjudged": sorted(str(k) for k in unjudged)[:20] if isinstance(unjudged, dict) else [str(u) for u in unjudged][:20]}


def gate_outcome(g: dict[str, Any], now: float) -> tuple[str, str, dict[str, list[str]]]:
    """The train's gate, read back from the gate's own records: RUNNING while the worktree's gate lock is held or the
    launch is young or its launcher lives; then this launch's newest record at the gated head, or NONE; with the
    record's `gate_checks`."""
    import enqueue  # noqa: PLC0415  (the gate lock's one reader: gate_busy)
    import gate_runs  # noqa: PLC0415  (scripts/: the run store)
    import gate_verdict  # noqa: PLC0415  (scripts/: the one reader of a verdict)
    from detached import pid_alive  # noqa: PLC0415
    wt = pathlib.Path(g["worktree"])
    if busy := enqueue.gate_busy(wt):
        return "RUNNING", busy, {}
    if (found := launch_record(g, now)) is not None:
        run, rec = found
        text = str(rec.get("verdict", ""))
        reading = gate_verdict.read_verdict(text)
        checks = gate_checks(rec)
        if reading == gate_verdict.GREEN_READING:
            if unfiled := unfiled_flakes(rec, wt):
                return "RUNNING", (f"run {run.name}: GREEN, its release HELD (DESIGN-landing-pipeline.md section 3.1): {', '.join(unfiled[:3])} "
                                   f"{'…' if len(unfiled) > 3 else ''}unobserved in an earlier gate of this tree and observed "
                                   "only here; file a kb/Work defect naming each in `flaky_cases`"), checks
            return "GREEN", f"run {run.name}: {text[:120]}", checks
        if reading == gate_verdict.RED_READING:
            return "RED", f"run {run.name}: {text[:160]}", checks
        if reading == gate_verdict.HUNG_READING:
            return "HUNG", f"run {run.name}: {text[:200]}", checks
        return "NONE", f"run {run.name} read {text[:120]}", checks
    if now - float(g["launched"]) < START_GRACE_S or (isinstance(g.get("pid"), int) and pid_alive(g["pid"])):
        return "RUNNING", "starting: no run record yet", {}
    return "NONE", f"no gate record at {g['head'][:12]} in {wt / gate_runs.RUN_ROOT}", {}


def gate_since(ref: dict[str, Any], since: float) -> bool:
    """A gate of `ref`'s worktree runs now, or one recorded at its head since `since`: a launch the journal has not
    recorded yet (`launch_gate`)."""
    import enqueue  # noqa: PLC0415
    wt = pathlib.Path(ref["worktree"])
    return bool(wt.is_dir() and (enqueue.gate_busy(wt) or launch_record({**ref, "launched": since}, time.time())))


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
    """The `hung` records (scripts/gate_watchdog.py `Hang`) of the train gate's record that this launch made."""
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
    owner cannot be read (owner.py): said once per step, so no READY branch is passed over unsaid."""
    return [f"train lane: {branch}: passed over, {why}" for branch, why in sorted(refused.items())
            if why.startswith(owner.FOREIGN_STATES)]


def lane_fault_closed(key: str, repo: pathlib.Path) -> bool:
    """Whether a kb/Work note whose frontmatter carries `lane_fault: <key>` is closed (its status is terminal)."""
    import re  # noqa: PLC0415
    pat = re.compile(r"^lane_fault:\s*[\"']?" + re.escape(key) + r"[\"']?\s*$", re.M)
    for note in sorted((repo / "kb" / "Work").glob("*.md")):
        head = note.read_text(encoding="utf-8", errors="replace").split("\n---", 1)[0]
        if pat.search(head):
            status = re.search(r"^status:\s*(\S+)", head, re.M)
            return bool(status) and status.group(1) not in ("open", "in-progress", "blocked")
    return False


def real_effects(cdir: pathlib.Path, repo: pathlib.Path, say: Say) -> Effects:
    import measured_params  # noqa: PLC0415
    import reports as reports_mod  # noqa: PLC0415
    rdir = coord.reports_dir(str(cdir))
    account = owner.mine(cdir)

    def reps() -> list:
        return reports_mod.load_reports(rdir, cdir)

    def carried() -> set[str]:
        return set(train.live_trains(rdir, train.tip_of, train.landed))

    def ready() -> list[train.Ready]:
        rs = reps()
        got, refused = train.ready_branches(rs, train.tip_of, train.landed,
                                            train.live_trains(rdir, train.tip_of, train.landed),
                                            accounts=owner.Accounts.read(cdir, rs, account))
        for line in foreign_skips(refused):
            say(line)
        return got

    def select(chosen: list[train.Ready], n: int) -> train.Selection:
        _, base = train.git("rev-parse", "origin/main")
        return train.select(chosen, n, base, train.merge_in_memory)

    def members_of(branches: list[list[str]]) -> list[train.Ready]:
        return [train.Ready(b, rep, tip, account) for b, tip in branches
                if (rep := train.newest_by_branch(reps()).get(b)) is not None]

    def build(sid: str, branches: list[list[str]], base: str) -> dict[str, Any]:
        wt = repo / ".claude" / "worktrees" / f"{train.TRAIN_PREFIX}{sid}"
        if (done := train.adopt(sid, wt, rdir, members_of(branches))) is not None:
            branch, merged, dropped = done
        else:
            members = train.resolve_members([(b, tip) for b, tip in branches], reps(), account, train.tip_of)
            wave = max(m.report.wave for m in members)
            k = 1 + sum(1 for _ in rdir.glob(f"w{wave}t*-report.md*"))
            branch, merged, dropped = train.build(members, sid, wt, wave, k, rdir, base=base)
        _, head = train.git("rev-parse", "HEAD", cwd=wt)
        return {"branch": branch, "worktree": str(wt), "head": head, "base": base,
                "merged": [m.branch for m in merged], "dropped": dropped}

    def mark(branch: str, section: str, why: str) -> None:
        rep = train.newest_by_branch(reports_mod.load_reports(rdir, None)).get(branch)
        if rep is None:
            raise train.TrainError(train.TrainError.MISSING, f"{branch}: no report to mark")
        train.mark_red(rep, why, section)

    def notify(subject: str, body: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox, one message per subject)
        land_lane.notify_account(cdir, subject, body, str(lane_dir(cdir, account) / ts.JOURNALS), say)

    def record_built(tid: str, n: int, built: dict[str, Any]) -> None:
        merged = [m for m in members_of([[b, ""] for b in built["merged"]])]
        train.record_built(cdir, tid, n, merged, built["dropped"])

    return Effects(
        ready=ready, carried=carried,
        size=lambda: measured_params.train_n(coord.rules()["train"], measured_params.read(cdir / measured_params.TRAIN_FILE)),
        docs_only=train.branch_docs_only, select=select, build=build, record_built=record_built,
        launch=launch_detached_gate, gate_since=gate_since, outcome=gate_outcome, hang=gate_hangs,
        release=lambda sid: train.release_train(sid, rdir).name,
        shelve=lambda sid, why: (train.shelve_train(sid, why, rdir), None)[1],
        mark=mark,
        record=lambda tid, outcome, gates: (train.record_outcome(cdir, tid, outcome, gates, rdir), None)[1],
        notify=notify, lane_fault_closed=lambda key: lane_fault_closed(key, repo), account=account)


def adopt_cycle(cdir: pathlib.Path, account: str, now: float, say: Say) -> None:
    """The cycle file the lane kept before its journal (`cycle.json`), turned into the open train's journal once: the
    train in flight when the journal landed keeps its gate and its bisection. Nothing writes the file any more."""
    lane = lane_dir(cdir, account)
    path = lane / LEGACY_CYCLE
    c = coord.read_json(path, None)
    if not isinstance(c, dict):
        return
    if ts.open_train(lane) is None and c.get("gate"):
        g, tid = c["gate"], c["train"]
        jp = ts.journal_path(lane, tid)
        members = [[m, train.tip_of(m) or ""] for m in c.get("members") or []]
        ts.append(jp, now, "planned", train=tid, members=members, base=g.get("base", ""), why=c.get("why", ""),
                  n=int(c.get("n") or 0), adopted=str(path))
        own = {"branch": f"{train.TRAIN_PREFIX}{tid}", "worktree": g["worktree"] if g["id"] == tid else "",
               "head": g["head"] if g["id"] == tid else "", "base": g.get("base"), "merged": c.get("members") or [],
               "dropped": {}}
        ts.append(jp, now, "built", subject=tid, **own)
        if c.get("bisect") is not None:
            ts.append(jp, now, "gate-read", subject=tid, **{"class": "RED"}, detail="adopted from cycle.json", minutes=0,
                      members=c.get("members") or [])
            ts.append(jp, now, "shelved", subject=tid)
            ts.append(jp, now, "bisect", subset=g["id"], ask=list(g.get("members") or []), state=c["bisect"],
                      gate_no=int(c.get("bisect_gates") or 1))
            ts.append(jp, now, "built", subject=g["id"], branch=g.get("branch"), worktree=g["worktree"], head=g["head"],
                      base=g.get("base"), merged=list(g.get("members") or []), dropped={})
        ts.append(jp, now, "gate-launched", subject=g["id"], **{"try": int(g.get("tries") or 1)}, pid=g.get("pid"),
                  launched=float(g["launched"]), worktree=g["worktree"], head=g["head"], base=g.get("base"),
                  branch=g.get("branch"), members=list(g.get("members") or []), log=g.get("log"))
        say(f"train lane: train {tid}'s cycle file adopted as its journal {jp}")
    ts.lane_event(lane, now, "adopted", cycle=c)
    path.unlink()


def real_step(cdir: pathlib.Path, repo: pathlib.Path, say: Say) -> None:
    """`step` with the loop's effects: what `land_lane.tick` calls."""
    fx = real_effects(cdir, repo, say)
    adopt_cycle(cdir, fx.account, fx.now(), say)
    step(cdir, fx, say)


def status(cdir: pathlib.Path, say: Say) -> int:
    account = owner.mine(cdir)
    lane = lane_dir(cdir, account)
    st = ts.open_train(lane)
    say(f"train lane ({account}): " + ("no open train" if st is None else
                                       f"train {st.train} {st.phase} ({st.subject}; {len(st.members)} member(s), "
                                       f"{st.bisect_gates} bisect gate(s), {st.faults} fault(s) in a row)"))
    if why := held(lane, time.time()):
        say(f"train lane: {why}")
    for past in ts.history(lane)[-10:]:
        say(f"  {past.train}: {past.phase} {past.outcome or ''} ({len(past.members)} member(s))")
    if st is not None:
        for ev in ts.read(ts.journal_path(lane, st.train))[-10:]:
            say(f"  {json.dumps(ev)}")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    sub = ap.add_subparsers(dest="verb", required=True)
    sub.add_parser("step", help="one tick of the train lane (every landing-lane tick runs it)")
    sub.add_parser("status", help="the open train, the hold and the last trains")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir, print)
    real_step(cdir, a.repo.resolve(), print)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
