#!/usr/bin/env python3
"""train_lane.py — THE LOOP'S TRAIN LANE: the whole train cycle of kb/Work PB6357, run by the loop with no operator step
and no agent turn, as the phases of one journal per train (docs/rearchitecture/DESIGN-landing-pipeline.md section 7;
DESIGN-orchestrator-loop.md section 17.6). Deterministic, no model.

    python scripts/orchestrator/train_lane.py step      # one tick of the lane (what every landing-lane tick runs,
                                                        # so the landing driver's `land` step), under the tick lock
    python scripts/orchestrator/train_lane.py status    # the open train, the hold, the last trains (reads only)

WHY. READY branches land only in trains: `enqueue.py land` refuses a non-train branch while a READY branch waits
(exit 18, TRAIN WAITING), and the landing lane retries it only once none waits. So `land_lane.py tick` runs `step` every
tick in which the driver acts, under its tick lock and after its stops, BEFORE it decides its landings, so a branch that a
train just took is not waited on in the same tick. A tick under a stop, the queue's HALT or the driver's OBSERVE runs
`observe` instead (OBSERVE below): it starts nothing, and a gate already running is read back when it ends.

THE VERB `step` (DESIGN-landing-pipeline.md section 9.3). Run by hand it is a taker of the landing lane's tick lock
(`hand_step`), the lock every tick steps this lane inside, so the journals have one writer at a time (section 7.1). It
waits for the lock as every taker does (`land_lane.take_tick_lock`) and steps inside it; it obeys the stops a tick obeys
(`land_lane.stop_reason`); and a step that acts journals one hand event (`lane_health.hand_event`). Exit: 0 stepped; 1
nothing done and nothing written, a stop standing or the lock held past its wait, each said with what or who. `status`
takes no lock: it writes nothing.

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
            (N of them, two or more, or one that no branch of its account could join, `lone_partners` over the rows of
            this tick's survey and the READY branches whose stamp the lane owes, or one that waited its bound while one
            could), `planned` opens the train with the tips and the base, and a train of one with its possible partners.
  PLANNED   `train.build` of the planned members on the planned base (it adopts a train already built): `built`; a typed
            refusal is `build-failed`.
  NOT_BUILT the train ends (`finished`, no outcome): held HOLD_MIN unless the base merely moved (CONFLICT); a bisection
            subset that could not be built ends the search naming nobody.
  BUILT     ONE gate of the train's worktree (GATE_COMMAND, a GATE_CLASS gate, started DETACHED): `gate-launched`.
  GATING    the gate read back from its own records: RUNNING waits; otherwise `gate-read` with its class, its run and
            its host's reading.
  GREEN     `train.release_train` (an ensure): `released`. The review lane reviews the ONE train branch and the landing
            lane lands it. A GREEN composed from a second observation (DESIGN-landing-pipeline.md section 3.1: its gate
            observed and passed a case or host a carried run of the tree could not judge) journals `unobserved` for
            each, with both runs, the members and the host readings, and is released only once an open kb/Work defect
            names each in `flaky_cases`: until then it waits in GREEN and the account is told once.
  RELEASED  the train: recorded green, `finished`. A bisection subset: the search goes on (`train.bisect_next`).
  RED       the report shelved (`shelved`), then THE SEARCH (`train.locate`, DESIGN-landing-pipeline.md section 4):
            PROBES of the failed checks (scripts/probe.py) at the base, with each member alone, then on prefixes of the
            merge (`probe-launched`, then `probe` with the answers); only when no probe reproduces the red, the base's
            own whole-population gate (`<id>-c`, cached per base in `controls/`; none when the base has no check of the
            red, each ABSENT there), and then halves of the train gated whole (`bisect`, `<id>-b<k>`). A check that
            fails at the base is MAIN RED. A red that names no check (a host lost twice, RED — UNJUDGED TWICE) starts at
            the base's gate.
  PROBING   the probe read back: RUNNING waits (PROBE_MAX_S of the driver's acting time, then a fault); otherwise
            `probe` with its answers.
  UNJUDGED  a gate that gave no verdict about the train (NOT RUN, BUSY, its gate dead, or HUNG: a hang is a sample, never
            a test red, and the base's control's hang is never MAIN RED) is gated again in the same worktree
            (GATE_TRIES launches), where the pass carry runs only what it could not judge and the gate reds a host lost
            the same way twice (section 3.1); then the train is HELD HOLD_MIN, kept with its worktree and its members,
            and gated again from try 1. The code on hung stacks goes to the journal as evidence and clears nobody.
  LOCATED   each named member's report turns SPLIT with the evidence (`marked`); MAIN RED writes `main-red.json`
            (notified `main-red`); a red nothing reproduced is a `flake`; the account is told, the train recorded red and
            `finished`, carrying the REMAINDER (the members neither named nor released) when a member was named: its
            `planned` opens the next journal, and its one gate is the only whole-population gate the red adds.
MAIN RED STOPS THE LINE. While `main-red.json` stands the planner plans no train but the one that carries its fix: the
branch of the lane's finisher job for `main` (jobs.main_red: the review lane starts it, the jobs step writes its branch
READY), alone, its `planned` carrying the record (`fixes`); a red of that train on the record's own checks names its
member at once. One red base has one finisher job, whichever account's lane reads it, from the record's birth until its
fix is on main: a record born while another standing record names a job whose fix is on its way names that job
(`fix_on_its_way`), so no lane starts a second. When `origin/main` moves the planner probes the checks there, and the
record clears when each one passes there or is ABSENT there; while main is still red there, it moves there with only
the checks still main's, those failing there and those no probe observed (DESIGN-landing-pipeline.md section 4.1).
THE STAMP (DESIGN-landing-pipeline.md section 5.2). A train carries only a READY report stamped at its HEAD
(reports.Report.ready); the lane stamps every other READY report itself, so none is stranded. Every tick first reads the
stamps in flight back (`read_stamps`: by the answer file and the process, as a gate is read back; an observing tick
reads them too, `observe_stamps`), then an acting tick ensures one for each unstamped READY report (`ensure_stamps`):
`ready.py stamp` started DETACHED, in a
gate slot, in the branch's worktree under its lease (or the account's stamp worktree, `lane-stamp-<account>`, at the
HEAD), journaled `stamping` in the branch's stamp journal (train_state.STAMPS, whose every event names the branch tip's
whole sha, never the report's spelling of it); never run inside the tick, one at a time per branch, as many at once as
the gate slots allow. A red no path of the branch explains is decided by the stamp's BASE CONTROL, each red run alone at
the branch's merge base in the stamp worktree (ready.py's module doc), its answers kept per base and check in the
lane's `controls/` (CONTROLS). GREEN, or a red that fails at the base too (the base's stamp), is `stamped-by-lane` and
the branch is planned like any READY branch; RED (a path names it, or the control finds it green or absent at the
base) turns the report SPLIT under `## Ready stamp RED at <tip12>` (the tip's first 12 characters,
reports.stamp_red_heading), naming each red and its control, the fifth turn-back: the report is TURNED BACK and the
review lane's finisher job takes it. A stamp that died or stamped nothing (a check or a control that did not judge),
or a READY written again at the head whose red the lane marked, is started again, STAMP_TRIES in all, then the branch
is PARKED and its account told.
THE GUARD. A step that raises (a TrainError, an OSError, a SystemExit from anything it calls) is journaled `fault` and
ends the tick; the landings go on. FAULT_MAX faults in a row in one phase PARK the train (`parked`, terminal): its pending
report is shelved, the account told, and the next tick plans the next train. A member parked twice at the same phase with
the same error type rides no train until a kb/Work note carrying that `lane_fault` key is closed.
THE LEASE (DESIGN-landing-pipeline.md section 9.1). Every act of the lane in a worktree is done under the worktree's
lease (scripts/worktree_lease.py), kind `train`: the build creates its worktree born leased to the subject it builds (the
train, a subset, the base's control) or takes the one standing (`fx.build` reports the lease, journaled before the step's
other effects, and gives it back itself however a build ends unbuilt: a TrainError, or anything else it raises, which
the guard below counts), and the gate and the probe take theirs first (`take_lease`): the subject's, and the lane's own
(`lane_holder`) for the account's probe worktree, which every train of the lane probes in. Each take is journaled
`leased`, and the lease is held across the train's phases.
After a crash the lane re-reads it by its holder (section 7.3): its own is resumed. Another holder's live lease refuses
the take: journaled `lease-refused` once, said, and the train waits on it (LeaseWait), never a fault and never a steal. A
gate the lane starts presents the lease (WISEOWL_COBOL_LEASE) and nests its own over it; so does a probe (`--lease`). The
lease is given back (`unleased`) when its subject is released (the worktree is the review and landing lanes' from then
on), and every lease a train holds when it ends (FINISHED, PARKED) is given back by the planner, the step after
(`unlease_ended`). A tick in which the driver does not act (OBSERVE below) takes, hands over and gives back
no lease and journals no lease event: a lease the train holds stays the train's while the driver observes (its
gate may still run under it), and the first acting tick resumes it by the rule of section 7.3.
OBSERVE (DESIGN-landing-pipeline.md section 9.2). A tick in which the driver does not act runs `observe`, the step's
read-only half: the stamps in flight are read back (`observe_stamps`, no stamp started), the open train is HELD (`held`
with cause OBSERVE and the tick's why, one event per hold: an ensure), and the read its phase begins with
(OBSERVE_READS: GATING's `read_gate`, PROBING's `read_probe`) runs over `observed` effects, which refuse every effect but
the reads (PHASE_EFFECTS[OBSERVE]): a gate, a probe or a stamp that ended is journaled by the first tick that reads it,
acting or not. What the acting tick does with that read (a release, the record of a second
observation and its held release, a second gate or a hold, a shelve and a search) the observing tick neither does nor
journals: it says it (OBSERVE_NEXT). Nothing starts, no deadline runs (`State.acting_s`) and no fault is journaled: a read
that fails is said, and the next acting tick meets it in its own step. The first acting tick journals `hold-ended`, and
the train goes on from the phase under the hold.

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
import os
import pathlib
import sys
import time
from typing import Any, Callable, NoReturn

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import jobs  # noqa: E402  (who has MAIN RED: jobs.main_red, the one rule the planner, the review lane and lane_health read)
import mailbox  # noqa: E402  (PARTIES: the account lanes)
import owner  # noqa: E402  (THE owning account of a branch: the lane trains only its own)
import train  # noqa: E402
import train_state as ts  # noqa: E402
import worktree_lease  # noqa: E402  (scripts/: THE worktree lease, section 9.1)
from reports import GATE_RED, MERGE_CONFLICT, answers_for, same_commit, stamp_red_heading  # noqa: E402  (the turn-back headings: reports.is_turn_back)
from standard_streams import ensure_utf8  # noqa: E402
from pipeline import subject  # noqa: E402  (scripts/pipeline/: THE rule of a subject with nothing to land)
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the old lanes' trains, folded)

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
#: A probe running longer than this, counted in ticks in which the driver acts (`State.acting_s`), is a fault (section
#: 7.3: no wait without an end).
PROBE_MAX_S = 90 * 60
#: The lane's MAIN RED record (DESIGN-landing-pipeline.md section 4) and its cache of the base's whole-population gates
#: (`<base>.json`), beside which the READY stamp keeps its base controls, one file per check (`<base>/`, ready.py).
MAIN_RED = "main-red.json"
CONTROLS = "controls"
PROBES = "probes"
#: The gate class of a train's gate (capacity.GATE_CLASSES): a train's gate is the landing of its members.
GATE_CLASS = "landing"
GATE_COMMAND = "pwsh scripts/build-local.ps1 -Priority BelowNormal"
#: A round of the lane's stamp (section 5.2) starts this many stamps in all: one that died, or that ended with the report
#: still unstamped, is started again; then the branch is PARKED.
STAMP_TRIES = 2
#: The rows of the two stamp steps in PHASE_EFFECTS (`STAMP_STEPS`): every tick runs them before the train's steps.
STAMP_READ, STAMP = "stamp-read", "stamp"

#: THE COMMANDS THE LOOP'S REFUSALS AND WAITS NAME, and the function of this lane that runs each: the drift test extracts
#: every command the solo refusal, the train report's gate placeholder and `train.py build`'s summary tell an operator to
#: run, and requires each here, its function reached from `step`, and that function's source calling what it runs.
STARTED_BY: dict[str, tuple[str, str]] = {
    "train.py plan": ("plan", "fx.select("),                  # the real select: train.select
    "train.py build": ("ensure_built", "fx.build("),          # the real build: train.build
    "build-local.ps1": ("launch_gate", "fx.launch("),         # the real launch: launch_detached_gate
    "train.py release": ("ensure_released", "fx.release("),   # the real release: train.release_train
    "train.py record": ("finish", "fx.record("),              # the real record: train.record_outcome
    "train.py bisect": ("search", "train.bisect_next("),
    "ready.py stamp": ("start_stamp", "fx.stamp("),           # the real stamp: ready.launch, detached
}

Say = Callable[[str], None]


class Fault(Exception):
    """A step that could not do its work and has no typed error of its own (a step that made no progress)."""


class LeaseWait(Exception):
    """Another holder's live lease refused the step's take (`lease_refused`, journaled once): the train waits on it, and
    the tick ends with no fault."""


def lane_dir(cdir: pathlib.Path, account: str) -> pathlib.Path:
    """The train lane's state of ONE account lane (`owner.mine`): its journals and its hold. A train carries only its own
    account's branches (`train.ready_branches`), so only that account's driver steps, bisects or records it."""
    return cdir / ts.LANES / account


#: THE TRAIN LANE'S OWN WORKTREES, one of each per account: the probe's (probe.launch) and the stamps' fallback
#: (ready.lane_stamp), each checked out at the head its use needs and created again when gone. The survey reads one as
#: the lane's, never a decision (prune_worktrees.lifecycle through `lane_worktree_use`).
LANE_WORKTREE_USES = ("probe", "stamp")


def lane_worktree(repo: pathlib.Path, use: str, account: str) -> pathlib.Path:
    """The account's own `use` worktree (LANE_WORKTREE_USES)."""
    if use not in LANE_WORKTREE_USES:
        raise ValueError(f"{use!r} is no use of a train lane worktree ({', '.join(LANE_WORKTREE_USES)})")
    return repo / ".claude" / "worktrees" / f"lane-{use}-{account}"


def lane_worktree_use(path: str | pathlib.PurePath) -> str | None:
    """The use of the train lane's own worktree at `path` (`lane_worktree`), None for any other path."""
    name = pathlib.PurePath(path).name
    return next((use for use in LANE_WORKTREE_USES for account in mailbox.PARTIES if name == f"lane-{use}-{account}"),
                None)


def now_iso(t: float) -> str:
    return ts.now_iso(t)


@dataclasses.dataclass
class Effects:
    """What the lane reads and does outside its journal; `real_effects` is the loop's, a self-test plants each. Every
    effect that changes the world is an ENSURE (module doc): called twice, it does its work once."""
    ready: Callable[[], list[train.Ready]]                        # the READY branches no live train carries, `offered`, oldest first
    markable: Callable[[str, str], bool]                          # (branch, the tip a train merged) -> a READY branch at that tip no hand integration carries; held or not: a mark starts nothing
    carried: Callable[[], set[str]]                               # the members a live train carries (lane_import.carried_by_trains)
    size: Callable[[], tuple[int, str]]                           # N in force and why
    docs_only: Callable[[train.Ready], bool]                      # the branch's diff is docs and kb only
    select: Callable[[list[train.Ready], int], train.Selection]   # membership by the merge (train.select)
    build: Callable[[str, list[list[str]], str], dict[str, Any]]  # (id, [[branch, tip]], base) -> {branch, worktree, head, base, merged, dropped, lease}
    record_built: Callable[[str, int, dict[str, Any]], None]      # (train id, N, the built record): landing_measure, an upsert
    launch: Callable[[str, pathlib.Path, str | None], int]        # (worktree, log, the train's lease) -> the gate launcher's pid
    gate_since: Callable[[dict[str, Any], float], bool]           # a gate of {worktree, head} running, or recorded, since t
    outcome: Callable[[dict[str, Any], float], tuple[str, str, dict[str, Any]]]   # the gate -> (RUNNING|GREEN|RED|HUNG|NONE, detail, `gate_checks` with its run, host and `again`)
    hang: Callable[[dict[str, Any]], list[dict[str, Any]]]        # a HUNG gate's `hung` records
    unfiled: Callable[[list[str], str], list[str]]                # (cases, worktree) -> those no open defect names in `flaky_cases`
    release: Callable[[str], str]                                 # id -> the released report's name (ensure)
    shelve: Callable[[str, str], None]                            # (id, why): its pending report becomes .red (ensure)
    mark: Callable[[str, str, str], None]                         # (branch, heading, why): its READY report SPLIT (ensure)
    record: Callable[[str, str, int], None]                       # (train id, outcome, bisect gates): an upsert
    notify: Callable[[str, str], None]                            # (subject, body) to the account's lane
    lane_fault_closed: Callable[[str], bool]                      # a closed kb/Work note carries this `lane_fault` key
    probe: Callable[[dict[str, Any], pathlib.Path], int]          # (request {subject, base, merge, checks}, answer file) -> pid (ensure)
    probe_answer: Callable[[dict[str, Any], float], tuple[str, dict[str, str], str]]   # the launched probe -> (RUNNING|DONE, answers, detail)
    build_control: Callable[[str, str], dict[str, Any]]           # (subject, base) -> the base's own worktree, as `build` answers
    main_head: Callable[[], str]                                  # origin/main's head now
    on_main: Callable[[str], bool]                                # the commit has nothing to land (subject.nothing_to_land; False: unknown)
    flake_filed: Callable[[str], bool]                            # an open kb/Work defect names this check
    changed: Callable[[str, str], list[str]]                      # (base, tip) -> every path the tip changes against the base
    survey: Callable[[], tuple[list[dict[str, Any]] | None, str]]  # this tick's survey rows (`tick_survey`), or (None, why they were not read)
    shares: Callable[[str, str, str], bool]                       # (base, tip, tip) -> the two tips share a commit the base lacks (`shares_unlanded`)
    lease: Callable[[str, str, str], str | None]                  # (worktree, holder, why) -> its lease id, taken or resumed (section 7.3); None: no worktree there; worktree_lease.LeaseHeld: another holder's
    unlease: Callable[[str, str], bool]                           # (worktree, lease id) -> given back, or in the lock no more (False: under a gate or probe still running)
    probe_worktree: str                                           # the account's probe worktree, where scripts/probe.py runs
    unstamped: Callable[[], list[train.Ready]]                    # the branches READY but for the stamp (train.unstamped_branches), `offered`
    stamp: Callable[[dict[str, Any], pathlib.Path], int]          # (request {branch, report, head, try}, answer file) -> pid (ensure)
    stamp_answer: Callable[[dict[str, Any]], tuple[str, dict[str, Any]]]   # the started stamp -> (RUNNING|DONE|DIED, its answer)
    account: str                                                  # the account lane whose train this is (`lane_dir`)
    now: Callable[[], float] = time.time


#: The effects each phase's step may call: the replay harness sweeps a crash before and after each one, and the drift
#: case holds each step's source to its row. The OBSERVE row is the observing half's (`observe`): the reads of
#: OBSERVE_READS, and the only effects `observed` lets through.
PHASE_EFFECTS: dict[str, tuple[str, ...]] = {
    "plan": ("shelve", "ready", "carried", "size", "docs_only", "select", "mark", "lane_fault_closed", "main_head",
             "survey", "shares", "unstamped",
             "probe", "probe_answer", "unlease", "notify", "on_main"),
    ts.OBSERVE: ("outcome", "hang", "probe_answer", "stamp_answer"),
    ts.PLANNED: ("build", "record_built", "build_control"),
    ts.NOT_BUILT: ("notify",),
    ts.BUILT: ("gate_since", "launch", "shelve", "lease"),
    ts.GATING: ("outcome", "hang"),
    ts.GREEN: ("unfiled", "notify", "release"),
    ts.RELEASED: ("record", "ready", "unlease"),
    ts.RED: ("shelve", "ready", "probe", "flake_filed", "changed", "lease"),
    ts.PROBING: ("probe_answer",),
    ts.UNJUDGED: ("gate_since", "launch", "notify", "lease"),
    ts.HELD: ("gate_since", "launch", "lease"),
    ts.LOCATED: ("markable", "mark", "notify", "record", "on_main"),
    ts.PARKED: ("shelve", "notify"),
    STAMP_READ: ("stamp_answer",),
    STAMP: ("unstamped", "stamp", "mark", "notify"),
}


# ── the lane's own records ─────────────────────────────────────────────────────────────────────────────────────────
def hold(lane: pathlib.Path, until: float, why: str) -> None:
    """The planner's hold (an ensure: the same `until` written twice is one hold)."""
    coord.write_json(lane / HOLD, {"until": until, "why": why, "at": now_iso(until - HOLD_MIN * 60)})


def hold_why(h: Any, t: float) -> str | None:
    """Why the hold record `h` bars a plan at time `t`, or None when it is no hold or has expired. Reads only."""
    if not isinstance(h, dict) or t >= float(h.get("until", 0)):
        return None
    return f"held until {now_iso(float(h['until']))}: {h.get('why')}"


def held(lane: pathlib.Path, t: float) -> str | None:
    """Why the lane plans no train now (a hold not yet expired), or None; an expired hold is removed. The planner's read:
    `status` reads with `hold_why` and removes nothing."""
    h = coord.read_json(lane / HOLD, None)
    if isinstance(h, dict) and t >= float(h.get("until", 0)):
        (lane / HOLD).unlink(missing_ok=True)
    return hold_why(h, t)


def open_train(cdir: pathlib.Path, account: str) -> ts.State | None:
    """The account's open train, folded from its journal, or None."""
    return ts.open_train(lane_dir(cdir, account))


def _append(lane: pathlib.Path, st: ts.State, fx: Effects, event: str, **fields: Any) -> None:
    ts.append(ts.journal_path(lane, st.train), fx.now(), event, **fields)


# ── the tick ───────────────────────────────────────────────────────────────────────────────────────────────────────
def step(cdir: pathlib.Path, fx: Effects, say: Say) -> None:
    """One tick of the train lane (module doc), a tick in which the driver acts. The landing lane's tick calls it under
    its tick lock, after its stops. The stamp steps run first (STAMP_STEPS: `read_stamps`, then `ensure_stamps`), so a
    branch stamped GREEN is planned in the same tick; each branch's stamp runs under a guard of its own. Then an
    OBSERVE hold ends (`end_hold`), and the train goes on from the phase under it.
    THE GUARD: every step runs inside it; anything a step raises but KeyboardInterrupt is journaled `fault` and ends this
    tick, and FAULT_MAX in a row in one phase park the train."""
    lane = lane_dir(cdir, fx.account)
    lane.mkdir(parents=True, exist_ok=True)
    read_stamps(lane, fx, say)
    ensure_stamps(lane, fx, say)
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
        if st.hold is not None:
            end_hold(lane, st, fx, say)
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
        except LeaseWait:
            return
        except BaseException as exc:  # noqa: BLE001  (the guard: journaled as a fault, never the tick's end)
            _append(lane, st, fx, "fault", phase=st.phase, type=type(exc).__name__, text=str(exc)[:500])
            say(f"train lane: {st.subject}: {st.phase} faulted ({type(exc).__name__}: {exc}); fault {st.faults + 1} of "
                f"{FAULT_MAX}")
            return
        if not moved or st.phase in LAUNCHING:
            return


#: The landing lane's survey's state of a branch a train or a stamp is offered to (prune_worktrees.lifecycle: a READY
#: report at its tip, stamped or not, whose stamp the lane has not parked).
SURVEY_READY = "READY"


def offered(ready: list[train.Ready], cdir: pathlib.Path, say: Say) -> list[train.Ready]:
    """THE ONE TEST of the branches the lane offers a train or a stamp (DESIGN-landing-pipeline.md section 5.2): of both
    lists the lane starts work from (`real_effects`' `ready` and `unstamped`; a stamp runs the audits and the preflight
    in a gate slot, so it is a starter), only a branch whose row in the landing lane's survey (land_lane.view, the
    survey the tick this step runs in wrote) reads READY (SURVEY_READY). Every other reading keeps it off, said with the
    row's own evidence (`real_effects` says it once per tick): HELD (landing_states.held, section 7.5: the
    better-evidenced branch carrying its note goes on), IN FLIGHT with a carrier that lands it
    (landing_states.carried, section 7.4: a hand integration or a branch a report names), DECISION (an abandon record, land_lane.step_held; a parked
    stamp), LANDED, and a branch the survey has no row for."""
    import land_lane  # noqa: PLC0415  (it imports this module back, lazily)
    rows = {str(row.get("name")): row for row in land_lane.view(cdir).rows if isinstance(row, dict)}
    out = []
    for r in ready:
        row = rows.get(r.branch)
        if row is not None and row.get("state") == SURVEY_READY:
            out.append(r)
            continue
        why = ("the landing lane's survey has no row for it" if row is None else
               row.get("why") or f"the landing lane's survey reads it {row.get('state')}")
        say(f"train lane: {r.branch}: rides no train: {why}")
    return out


def end_hold(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> None:
    """The driver acts again: the OBSERVE hold's end (`hold-ended`, with the phase the train goes on from and how long
    the hold lasted), journaled once; the fold returns the train to that phase."""
    hold = st.hold or {}
    t = fx.now()
    minutes = round((t - float(hold.get("since") or t)) / 60, 1)
    _append(lane, st, fx, ts.HOLD_ENDED, cause=hold.get("cause"), why=hold.get("why"), phase=st.held_phase,
            held_min=minutes)
    say(f"train lane: {st.subject}: the driver acts again after {minutes} min held ({hold.get('why')}); on from "
        f"{st.held_phase}")


def observe(cdir: pathlib.Path, fx: Effects, why: str, say: Say) -> None:
    """THE OBSERVING HALF of a tick (module doc, OBSERVE): what a tick in which the driver does not act runs instead of
    `step`. The stamps in flight are read back first (`observe_stamps`), as the acting step reads them before the
    train's steps. The open train is HELD for `why` (`held`, cause OBSERVE: one event per hold, an ensure), and the read
    the phase under the hold begins with (OBSERVE_READS) runs over `observed` effects, so a gate or a probe that ended is
    journaled by this tick. It plans, builds, launches, releases, shelves, locates, probes and stamps nothing, and
    journals nothing of what the acting tick does with the read: it says it (`acting_next`). No deadline runs and no
    fault is journaled: a read that fails is said, and the next acting tick meets it in its own step. A train about to be
    parked (FAULT_MAX faults) is read by that acting tick alone."""
    lane = lane_dir(cdir, fx.account)
    observe_stamps(lane, observed(fx), say)
    st = ts.open_train(lane)
    if st is None:
        return
    if st.hold is None:
        _append(lane, st, fx, "held", cause=ts.OBSERVE, why=why)
        say(f"train lane: {st.subject}: HELD in {st.phase} while the driver does not act ({why})")
        st = ts.open_train(lane)
        if st is None or st.hold is None:
            return
    read = OBSERVE_READS.get(st.held_phase)
    if read is None or st.faults >= FAULT_MAX:
        return
    try:
        moved = read(lane, st, observed(fx), say)
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (an observing tick counts no fault: said, and the acting tick meets it)
        say(f"train lane: {st.subject}: the observing read of {st.held_phase} failed ({type(exc).__name__}: {exc}); "
            "no fault is counted while the driver does not act")
        return
    if moved and (after := ts.open_train(lane)) is not None:
        say(f"train lane: {after.subject}: read back while the driver does not act ({why}); the first acting tick "
            f"{acting_next(after)}")


def observed(fx: Effects) -> Effects:
    """`fx` with every effect but the observing half's reads (PHASE_EFFECTS[OBSERVE]) refused: a read that reached one
    would start work in a tick in which the driver does not act."""
    def refused(name: str) -> Callable[..., Any]:
        def call(*_a: Any) -> Any:
            raise Fault(f"`{name}` called while the driver does not act: an observing tick starts nothing")
        return call
    return dataclasses.replace(fx, **{f.name: refused(f.name) for f in dataclasses.fields(Effects)
                                      if f.name not in (*PHASE_EFFECTS[ts.OBSERVE], "account", "now")})


def plan(lane: pathlib.Path, fx: Effects, say: Say) -> bool:
    """No open train: open one when READY branches wait and waiting longer buys nothing (module doc); -> whether one opened."""
    t = fx.now()
    reshelve_parked(lane, fx, say)
    unlease_ended(lane, fx, say)
    if ensure_remainder(lane, fx, say):
        return True
    stands = main_red_stands(lane, fx, say)
    if stands is not None and stands[1].step != "RIDES":
        return False
    if why := held(lane, t):
        say(f"train lane: no train planned: {why}")
        return False
    ready = fx.ready()
    ready_names = {r.branch for r in ready}   # every branch that holds a READY report this lane trains: no partner
    if stands is not None:
        # MAIN RED stands: the one branch a train may carry is the fix of its job (DESIGN-landing-pipeline.md 4.1)
        fix = stands[1].branch
        ready = [r for r in ready if r.branch == fix]
        if not ready:
            say(f"train lane: ⛔ MAIN RED: its fix {fix} "
                + ("rides a train on its way to main: no other train is planned until main moves" if fix in fx.carried()
                   else "went to main: no train is planned until the probe at the new head answers"
                   if fix_landed(stands[1], fx) else
                   "is READY and the lane stamps it (section 5.2): no train is planned until its stamp is GREEN"
                   if fix in stamps_owed(lane, fx.unstamped()) else "is not READY: no train is planned until it is"))
            return False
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
        fx.mark(branch, MERGE_CONFLICT,
                f"`train.select` merged this branch onto main ({sel.base[:12]}) and {conflict}: it is stale against main. "
                "Merge main and resolve the conflict; the lane writes READY at the new head when its finisher job closes, "
                "and it rides the next train.")
        ts.lane_event(lane, t, "stale", branch=branch, base=sel.base, conflict=conflict)
        say(f"train lane: {branch}: stale against main ({conflict}); its report is SPLIT: TURNED BACK, the lane's "
            "finisher job merges main")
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
    fixes = {"base": stands[0].get("base"), "checks": list(stands[0].get("checks") or []), "job": stands[1].job_id,
             "branch": stands[1].branch} if stands is not None else None
    lone = len(chosen) == 1 and fixes is None   # the fix of MAIN RED rides alone at once: no partner is asked (6.1)
    partners, unread = lone_partners(lane, chosen[0], ready_names, sel.base, fx) if lone else (None, "")
    why = (f"MAIN RED at {str(fixes['base'])[:12]}: its fix rides alone" if fixes is not None else
           train.train_due(chosen, n, oldest_min, coord.rules()["train"], fx.docs_only, partners))
    if why is None:
        say(f"train lane: {len(chosen)} READY branch(es) wait for a second branch or the lone-branch bound "
            f"(the oldest {oldest_min:.0f} min; train_due): {waits_for(partners, unread)}")
        return False
    tid = new_train_id(lane, t)
    ts.append(ts.journal_path(lane, tid), t, "planned", train=tid, members=[[r.branch, r.tip] for r in chosen],
              base=sel.base, why=why, n=n,
              **({"fixes": fixes} if fixes is not None else {"partners": partners} if lone else {}))
    say(f"train lane: train {tid} planned ({why}): {', '.join(r.branch for r in chosen)}")
    return True


def lone_partners(lane: pathlib.Path, lone: train.Ready, ready_names: set[str], base: str,
                  fx: Effects) -> tuple[list[str] | None, str]:
    """The branches that could join the one READY branch's train (`train.possible_partners` over the rows of this tick's
    survey, `fx.survey`): this account's branches in flight by their own work, or READY with the stamp the lane still owes
    them or is running (`stamps_owed` over `fx.unstamped`), holding no READY report stamped at its head (`ready_names`,
    and the members a live train carries) and sharing no commit off `base` with it (`fx.shares`). (None, why) when the
    survey was not read: then the bound applies (`train.train_due`)."""
    rows, why = fx.survey()
    if rows is None:
        return None, why
    return train.possible_partners(rows, ready_names | fx.carried(), stamps_owed(lane, fx.unstamped()), lone.tip,
                                   fx.account, lambda a, b: fx.shares(base, a, b)), ""


def waits_for(partners: list[str] | None, unread: str) -> str:
    """What a lone READY branch waits for, as the lane's waiting line says it: the branches that could join its train (at
    most three named, then a count), or why the survey was not read (the bound applies)."""
    if partners is None:
        return f"the survey was not read ({unread}): the bound applies"
    more = f" and {len(partners) - 3} more" if len(partners) > 3 else ""
    return f"{len(partners)} branch(es) of the account could join: {', '.join(partners[:3])}{more}"


def new_train_id(lane: pathlib.Path, t: float) -> str:
    """A train id: the UTC second `t`, or the first later second no journal of the lane holds (a train that ended unbuilt
    and the next one planned in the same second are two trains)."""
    while ts.journal_path(lane, tid := time.strftime("%Y%m%dT%H%M%SZ", time.gmtime(t))).is_file():
        t += 1
    return tid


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
    members (`lane_import.carried_by_trains`): the planner shelves it before it plans, so the members ride a later train and the park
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


def ensure_remainder(lane: pathlib.Path, fx: Effects, say: Say) -> bool:
    """The remainder a red train's `finished` names, planned as its own train when its journal is not written yet (an
    ensure: the parent's `finished` is written first, so a crash between the two is finished here); -> whether one opened."""
    past = ts.history(lane)
    last = past[-1] if past else None
    rem = (last.remainder or {}) if last is not None and last.phase == ts.FINISHED else {}
    if not rem or ts.journal_path(lane, rem["train"]).is_file():
        return False
    ts.append(ts.journal_path(lane, rem["train"]), fx.now(), "planned", train=rem["train"], members=rem["members"],
              base=last.base, why=f"the remainder of red train {last.train}", n=last.n, parent=last.train)
    say(f"train lane: train {rem['train']} planned: the remainder of red train {last.train} "
        f"({', '.join(m[0] for m in rem['members'])})")
    return True


def main_red_stands(lane: pathlib.Path, fx: Effects, say: Say) -> tuple[dict[str, Any], jobs.MainRed] | None:
    """MAIN RED STOPS THE LINE (DESIGN-landing-pipeline.md section 4.1): while `main-red.json` stands the planner plans
    no train but its fix's (`plan`), and who has the red is the one rule's answer (`jobs.main_red`, over the job records
    and this tick's survey, whose row of a fix turned back makes it the turn-back rule's), which the waiting line says:
    the record names the job that has it (`job`: born naming a job whose fix is on its way, `fix_on_its_way`; written
    here once one does, and kept when the base moves until its fix has gone to main, `fix_landed`), and a job that ended
    short, or a fix the turn-back rule parked, is told to the account once (`main-red-told` in the lane journal). When
    origin/main moves past its base, its checks are probed there, and the record keeps each answer (`probes`) and reads
    them as the search reads repeated probes (`train.observed`): a check passing there or ABSENT there (the new head
    does not have it: `train.NOT_RED`) is not main's red; one no probe there observed is asked again, PROBE_TRIES times
    in all. A record none of whose checks is red there clears. Once a check fails there, or no check is left to ask,
    the record moves its base to the new head with only the checks still main's: each one failing there and each one
    no probe there observed (nothing was learned of it); a check passing or ABSENT there leaves it, and the move's
    `main-red-moved` event names each one with its answer. A record with no check (a RED control that named none a
    probe can ask) clears when origin/main moves: nothing can be probed, and the new base gets its own control from the
    next red train.
    -> (the record, who has it) while it stands, else None."""
    path = lane / MAIN_RED
    rec = coord.read_json(path, None)
    if not isinstance(rec, dict):
        return None
    rows, _ = fx.survey()
    red = jobs.main_red(rec, jobs.load(lane.parents[1]), fx.now(), fx.account, rows=rows)
    if red.step not in ("NONE", "START") and rec.get("job") != red.job_id:
        rec = {**rec, "job": red.job_id}
        coord.write_json(path, rec)
    if red.step == "PARKED" and red.job is not None and not any(
            e.get("event") == "main-red-told" and e.get("job") == red.job.id for e in ts.lane_events(lane)):
        fx.notify(f"Train lane: ⛔ MAIN RED at {str(rec.get('base'))[:12]}: its finisher job is parked",
                  f"{red.why}. {', '.join(rec.get('checks') or [])} fail at origin/main {str(rec.get('base'))[:12]}, and "
                  "the lane plans no train until main moves and a probe of these checks passes there or finds them "
                  "absent: fix main "
                  f"(--fix-first). The job: {jobs.jobs_dir(lane.parents[1]) / (red.job.id + '.json')}; the record: {path}.")
        ts.lane_event(lane, fx.now(), "main-red-told", job=red.job.id, base=rec.get("base"))
    head = fx.main_head()
    if same_commit(head, str(rec.get("base") or "")):
        say(f"train lane: ⛔ MAIN RED at {str(rec.get('base'))[:12]} "
            f"({', '.join(rec.get('checks') or []) or 'its own gate, naming no check'}): no train is planned "
            + ("but its fix's, until origin/main moves and a probe of these checks passes there or finds them absent"
               if rec.get("checks") else "until origin/main moves") + f"; {red.why}")
        return rec, red
    if not rec.get("checks"):
        # a RED control that named no check a probe can ask: no probe can clear it, and the new head is a new base
        # whose own control decides the next red train
        path.unlink(missing_ok=True)
        ts.lane_event(lane, fx.now(), "main-red-cleared", base=head, checks=[], was=rec.get("base"))
        say(f"train lane: MAIN RED cleared: origin/main moved to {head[:12]}; the red at {str(rec.get('base'))[:12]} "
            "named no check a probe can ask, so a red train on the new base gates its own control")
        return None
    checks = list(rec.get("checks") or [])
    probe = rec.get("probe")
    at = probes_at(rec, head)
    asked = isinstance(probe, dict) and same_commit(str(probe.get("base")), head)
    detail = ""
    if asked:
        state, answers, detail = fx.probe_answer(probe, fx.now())
        if state == "RUNNING":
            say(f"train lane: ⛔ MAIN RED: the probe at {head[:12]} runs ({detail})")
            return rec, red
        # a check the probe left unanswered is one it did not observe: a try, as the search counts one
        asks = list(probe.get("checks") or [])
        at.append({"target": train.BASE, "members": [], "base": head, "checks": asks,
                   "answers": {c: answers.get(c, train.UNOBSERVED) for c in asks}, "answer": probe.get("answer"),
                   "detail": detail})
    seen, todo, _ = train.observed(at, train.BASE, [], checks)
    left = {c: seen[c] for c in checks if seen.get(c) in train.NOT_RED}
    kept = [c for c in checks if c not in left]
    failing = [c for c in kept if seen.get(c) == train.FAIL]
    if not kept:
        # each check passes at the new head, or the new head does not have it (ABSENT): main is not red on it
        path.unlink(missing_ok=True)
        ts.lane_event(lane, fx.now(), "main-red-cleared", base=head, checks=checks, was=rec.get("base"),
                      absent=[c for c in checks if left[c] == train.ABSENT])
        say(f"train lane: MAIN RED cleared: origin/main {head[:12]} is not red on "
            + ", ".join(f"{c} ({left[c]})" for c in checks))
        return None
    rest = {k: v for k, v in rec.items() if k not in ("probe", "probes")}
    if todo and not failing:
        # nothing fails at the new head yet, and a check no probe there observed is asked (PROBE_TRIES times in all);
        # the record keeps its own base's probes beside the new head's
        probes = [*probes_at(rec, str(rec.get("base") or "")), *at]
        if asked:
            coord.write_json(path, {**rest, "probes": probes})
            say(f"train lane: ⛔ MAIN RED: the probe at {head[:12]} observed nothing of {', '.join(todo)} ({detail}): "
                "asked again")
            return rec, red
        req = {"subject": f"main-{head[:12]}", "target": train.BASE, "members": [], "base": head, "merge": [],
               "checks": todo}
        answer = lane / PROBES / f"main-{head[:12]}-{len(at) + 1}.json"
        pid = fx.probe(req, answer)
        coord.write_json(path, {**rest, "probes": probes,
                                "probe": {**req, "pid": pid, "launched": fx.now(), "answer": str(answer)}})
        say(f"train lane: ⛔ MAIN RED: origin/main moved to {head[:12]}; probing {', '.join(todo)} there")
        return rec, red
    # main is still red at the new head: the record moves there with the checks still main's, each one failing there
    # and each one no probe there observed (nothing was learned of it); one passing or ABSENT there leaves it. The job
    # that has the red keeps it at the new base while its fix has not gone to main: a fix READY, in a train or in the
    # merge queue is still the one train the planner may plan, never a second job's
    gone = fix_landed(red, fx)
    unseen = [c for c in kept if c not in failing]
    was = rec.get("base")
    rec = {**{k: v for k, v in rest.items() if not (gone and k == "job")}, "base": head, "checks": kept, "probes": at}
    coord.write_json(path, rec)
    ts.lane_event(lane, fx.now(), "main-red-moved", base=head, was=was, checks=kept, left=left, unobserved=unseen)
    say(f"train lane: ⛔ MAIN RED stands at {head[:12]}: "
        + "; ".join([*([f"still failing there: {', '.join(failing)}"] if failing else []),
                     *([f"observed by no probe there, kept: {', '.join(unseen)}"] if unseen else []),
                     *([f"left the record: {', '.join(f'{c} ({a})' for c, a in left.items())}"] if left else []),
                     *([f"the probe: {detail}"] if detail else [])])
        + (f"; its fix {red.branch} went to main and did not clear it: the red at the new base is a new job's"
           if gone else ""))
    return rec, jobs.main_red(rec, jobs.load(lane.parents[1]), fx.now(), fx.account, rows=rows) if gone else red


def probes_at(rec: dict[str, Any], head: str) -> list[dict[str, Any]]:
    """The MAIN RED record's answered probes of origin/main at `head` (`probes`, each a probe as the search reads one:
    `train.observed`): the probes of a newer head while the record decides on it, and once it has moved there, the
    probes of its base that moved it."""
    return [p for p in rec.get("probes") or [] if same_commit(str(p.get("base")), head)]


def main_red_evidence(rec: dict[str, Any]) -> str:
    """THE RECORD'S EVIDENCE, for the brief of the finisher job of `main` (DESIGN-landing-pipeline.md section 4.1), read
    from the red train's journal (`rec['journal']`): each probe of the base with its answers, its answer file and its
    log, and the run directory and log of the base's own gate when it was the control (`<train>-c`), or the cached
    control of the base when an earlier train gated it; or why the journal cannot be read. A record that moved with
    origin/main adds its own probes of its base, which moved it there (`probes_at`), each with its answers, its answer
    file and its log: a check passing or ABSENT there left the record."""
    import gate_runs  # noqa: PLC0415  (scripts/: a gate's run directory under its worktree)
    base = str(rec.get("base") or "")
    moved = [f"- the probe of origin/main {base[:12]}, where the record moved with main: "
             + ", ".join(f"{c} {a}" for c, a in (p.get("answers") or {}).items())
             + f"; its answer {p.get('answer')}; its log {pathlib.Path(str(p.get('answer'))).with_suffix('.log')}"
             for p in probes_at(rec, base)]
    journal = pathlib.Path(str(rec.get("journal") or ""))
    events = ts.read(journal) if rec.get("journal") and journal.is_file() else []
    if not events:
        return (f"The red train's journal ({journal}) cannot be read: probe the checks at the base yourself.\n"
                + "".join(f"{line}\n" for line in moved))
    lines, launched = [], None
    for e in events:
        if e.get("event") == "probe-launched":
            launched = e
        elif e.get("event") == "probe" and e.get("target") == train.BASE and launched is not None:
            answer = pathlib.Path(str(launched.get("answer")))
            lines.append(f"- the probe of the base {str(launched.get('base'))[:12]}: "
                         + ", ".join(f"{c} {a}" for c, a in (e.get("answers") or {}).items())
                         + f"; its answer {answer}; its log {answer.with_suffix('.log')}")
    control = f"{rec.get('train')}-c"
    gates = [e for e in events if e.get("event") == "gate-launched" and e.get("subject") == control]
    reads = [e for e in events if e.get("event") == "gate-read" and e.get("subject") == control]
    if gates and reads:
        run = pathlib.Path(str(gates[-1].get("worktree"))) / gate_runs.RUN_ROOT / str(reads[-1].get("run"))
        lines.append(f"- the base's own gate ({control}): {reads[-1].get('class')}, {reads[-1].get('detail')}; its run "
                     f"directory {run}; its log {gates[-1].get('log')}")
    elif cached := next((e for e in events if e.get("event") == "control" and e.get("cached")), None):
        lines.append(f"- the base's own gate, cached from an earlier train on this base: {cached.get('class')}, "
                     f"{cached.get('detail')}")
    return "\n".join([*(lines or ["- the journal holds no probe of the base and no control: probe the checks there"]),
                      *moved]) + "\n"


def fix_landed(red: jobs.MainRed, fx: Effects) -> bool:
    """The fix of MAIN RED went to main (DESIGN-landing-pipeline.md section 4.1): the commit at which the lane closed the
    newest finisher job of its branch (`Job.closed`, the tip its READY report names and a train carries) has nothing to
    land (subject.nothing_to_land: it is on main, or main carries its work), whichever account's train carried it. A
    fix still on its way (READY, in a train, in the merge queue), turned back, or never closed has not, and neither has
    one git cannot tell. A base that moves after that is a new red, a new job's."""
    return red.job is not None and bool(red.job.closed) and fx.on_main(str(red.job.closed))


def fix_on_its_way(lane: pathlib.Path, fx: Effects) -> jobs.MainRed | None:
    """ONE RED BASE, ONE FINISHER JOB (DESIGN-landing-pipeline.md section 4.1), whichever account's lane reads it, from
    the record's birth until its fix is on main: the newest job a standing MAIN RED record of the lanes names
    (`<coord>/train-lane/*/main-red.json`, its `job`) while its fix has not gone to main, read by the one rule
    (`jobs.main_red`: the job and its branch's newest finisher job) and `fix_landed`; else None. The record born while
    one stands names that job (`ensure_marked`), so no lane's review lane starts a second job beside a fix on its way:
    a live job is the rule's own reading of any record, but a closed one needs `origin/main` to tell."""
    every = jobs.load(lane.parents[1])
    found: jobs.MainRed | None = None
    for path in sorted(lane.parent.glob(f"*/{MAIN_RED}")):
        rec = coord.read_json(path, None)
        if not isinstance(rec, dict) or not rec.get("job"):
            continue
        red = jobs.main_red(rec, every, fx.now(), fx.account)
        if red.job is None or fix_landed(red, fx):   # no job, or its fix is on main already
            continue
        if found is None or found.job is None or red.job.started > found.job.started:
            found = red
    return found


def ensure_built(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """PLANNED: the train (or the bisection's subset, or the base's control) built, adopted when it already is
    (`train.build`), in its worktree's lease: the build creates the worktree born leased or takes the one standing, and
    reports it, journaled `leased` before any other effect of the step (a record that cannot be written faults the step
    with the lease already the train's, which the planner gives back if the train parks); a build that does not end
    built gives the lease back itself; another holder's live lease there refuses it (`lease_refused`)."""
    members = [m for m in st.members if m[0] in st.subject_members]
    try:
        built = (fx.build_control(st.subject, st.base) if is_control(st) else fx.build(st.subject, members, st.base))
    except train.TrainError as exc:
        _append(lane, st, fx, "build-failed", subject=st.subject, kind=exc.kind, why=str(exc)[:500])
        say(f"train lane: {st.subject} was not built ({exc})")
        return True
    except worktree_lease.LeaseHeld as exc:
        lease_refused(lane, st, fx, say, None, exc)
    if built.get("lease") and (st.leases.get(str(built["worktree"])) != built["lease"] or st.refused is not None):
        _append(lane, st, fx, "leased", subject=st.subject, worktree=built["worktree"], lease=built["lease"],
                holder=st.subject)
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
    """Launch try `k` of the subject's gate under the worktree's lease (`take_lease`: a gate running under the train's
    own lease leaves it the train's; another holder's refuses the launch), unless a gate of its worktree runs or recorded
    since the phase began (that gate is this launch: a crash after the launch and before its event)."""
    built = st.built or {}
    ref = {"worktree": built["worktree"], "head": built["head"]}
    log = pathlib.Path(str(lane.parent.parent / "logs" / f"train-lane-{st.subject}-gate{k}.log"))
    lease = take_lease(lane, st, fx, say, str(built["worktree"]), st.subject, f"the train lane's gate of {st.subject}")
    fields = {"subject": st.subject, "try": k, "worktree": built["worktree"], "head": built["head"],
              "base": built.get("base"), "branch": built.get("branch"), "members": list(built.get("merged") or []),
              "log": str(log), "lease": lease}
    if fx.gate_since(ref, st.entered):
        _append(lane, st, fx, "gate-launched", pid=None, launched=st.entered, adopted=True, **fields)
        say(f"train lane: {st.subject}: a gate of {built['worktree']} already runs or ran since {now_iso(st.entered)}: "
            "that is this launch")
        return True
    log.parent.mkdir(parents=True, exist_ok=True)
    pid = fx.launch(built["worktree"], log, lease)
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
            failed=checks.get("failed") or [], unjudged=checks.get("unjudged") or [], checks=checks.get("checks") or [],
            findings=checks.get("findings") or [], run=checks.get("run"), host=checks.get("host"),
            again=checks.get("again") or [], drift_stage_s=checks.get("drift_stage_s"), **extra)
    say(f"train lane: {st.subject}: {state} ({detail})" + (f" in {', '.join(extra['tests'])}" if extra else ""))
    return True


def ensure_released(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """GREEN: the subject released (an ensure: a release already made is returned); the base's control is read instead.
    A GREEN composed from a second observation is journaled first (`journal_unobserved`) and released only through
    `hold_release`."""
    again = observed_again(st)
    if missing := [c for c in again if c not in st.unobserved]:
        return journal_unobserved(lane, st, fx, say, missing)
    if is_control(st):
        return read_control(lane, st, fx, say)
    if again and (held := hold_release(lane, st, fx, say, again)) is not None:
        return held
    name = fx.release(st.subject)
    _append(lane, st, fx, "released", subject=st.subject, report=name)
    say(f"train lane: {st.subject} GREEN: released as {name}; the review lane reviews it, the landing lane lands it")
    return True


def observed_again(st: ts.State) -> list[str]:
    """The cases and hosts the subject's GREEN gate observed and passed after a carried run of the tree could not judge
    them (its `gate-read`'s `again`, DESIGN-landing-pipeline.md section 3.1): a GREEN composed from a second observation."""
    return [str(c) for c in (st.read or {}).get("again") or []]


def journal_unobserved(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, cases: list[str]) -> bool:
    """THE RECORD OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1): one `unobserved` event per case or
    host the GREEN gate observed and passed after a carried run of the same tree could not judge it, carrying the runs
    that could not (the subject's UNJUDGED reads) and the run that did, each with its host's reading, and the members.
    The base's control journals its own the same way: the events are the record `work.py check` reads."""
    read = st.read or {}

    def evidence(r: dict[str, Any]) -> dict[str, Any]:
        return {k: r.get(k) for k in ("run", "class", "detail", "host") if r.get(k) is not None}
    for case in cases:
        _append(lane, st, fx, "unobserved", subject=st.subject, case=case, lost=[evidence(r) for r in st.lost_reads],
                observed=evidence(read), members=list(read.get("members") or st.subject_members))
    say(f"train lane: {st.subject}: GREEN composed from a second observation of {', '.join(cases[:3])}"
        f"{' …' if len(cases) > 3 else ''}: journaled `unobserved`")
    return True


def held_key(st: ts.State) -> str:
    """The `notified` key of a held release (`hold_release`), one per GREEN read: the account is told once, and
    lane_health tells a held release from a GREEN the lane has not yet released. An OBSERVE hold over the GREEN keeps its
    read's key (`State.held_entered`)."""
    return f"unobserved-{st.subject}-{st.held_entered}"


def hold_release(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, again: list[str]) -> bool | None:
    """THE RELEASE RULE OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1): None when an open kb/Work
    defect names every case of `again` in `flaky_cases` (`fx.unfiled`), and the release goes on; else the account told
    once for this read (`notified`), and the train waits in GREEN (False), said every tick: a flake is a defect, never a
    retry, so an unmeasured case names no member and is never forgotten."""
    unfiled = fx.unfiled(again, str((st.built or {}).get("worktree") or ""))
    if not unfiled:
        return None
    key = held_key(st)
    if key not in st.notified:
        fx.notify(f"Train lane: ⛔ {st.subject}'s release is HELD for {len(unfiled)} case(s) observed only the second time",
                  f"{st.subject} ({', '.join(st.subject_members)}) is GREEN, composed from a second observation "
                  "(DESIGN-landing-pipeline.md section 3.1). It is released once an open kb/Work defect names each case "
                  "in its `flaky_cases` frontmatter (a host as `<assembly> host died` or `<assembly> host hung`):\n"
                  + "\n".join(f"- {ts.unobserved_line(st.unobserved.get(c) or {'case': c})}" for c in unfiled)
                  + f"\nThe journal: {ts.journal_path(lane, st.train)}. Fix the flake at its root; the defect covers every "
                    "later train while it is open.")
        _append(lane, st, fx, "notified", key=key)
        return True
    say(f"train lane: ⛔ {st.subject} GREEN, its release HELD until an open kb/Work defect names in `flaky_cases` "
        f"{', '.join(unfiled[:3])}{' …' if len(unfiled) > 3 else ''} (observed only the second time)")
    return False


def after_release(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """RELEASED: the train is recorded green and ends; a GREEN subset moves the bisection on. The released subject's
    worktree is the review and landing lanes' from its release: its lease is given back first."""
    give_back(lane, st, fx, say, [str((st.built or {}).get("worktree"))])
    if st.bisect is None:
        finish(lane, st, fx, say, "green")
        return True
    return next_subset(lane, st, fx, say, train.bisect_next(st.bisect, True))


def is_control(st: ts.State) -> bool:
    """The subject is the base's own whole-population gate (`<train>-c`, section 4 step 4), not a set of members."""
    return st.bisect is not None and bool(st.bisect.get("control"))


def control_path(lane: pathlib.Path, base: str) -> pathlib.Path:
    return lane / CONTROLS / f"{base}.json"


def read_control(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """The base's gate read: GREEN or RED is cached by the base for every train built on it, then journaled as `control`,
    which returns the search to the train. Its `failed` are the read's CHECKS alone, in probe.py's spelling: MAIN RED
    probes them at every newer origin/main, so a gate's `reasons` (a leg, a points record) never enter it. A HUNG control
    never reaches here: it is a sample, not the base's verdict (DESIGN-landing-pipeline.md section 4, step 4), so its
    `gate-read` enters UNJUDGED (`train_state.READ_PHASE`) and it is gated again (`regate`), never cached and never MAIN
    RED."""
    read = st.read or {}
    result = {"class": str(read.get("class")), "failed": [str(c) for c in read.get("checks") or []],
              "reasons": list(read.get("failed") or []), "detail": read.get("detail"), "base": st.base}
    control_path(lane, st.base).parent.mkdir(parents=True, exist_ok=True)
    coord.write_json(control_path(lane, st.base), result)
    _append(lane, st, fx, "control", **result)
    say(f"train lane: train {st.train}: the base {st.base[:12]}'s own gate is {result['class']}")
    return True


def locate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """RED: the subject's report shelved, then the search's next step (`search`); the base's control gate is read
    instead (it has no report)."""
    read = st.read or {}
    if is_control(st):
        return read_control(lane, st, fx, say)
    if st.subject not in st.shelved:
        fx.shelve(st.subject, str(read.get("detail") or "RED"))
        _append(lane, st, fx, "shelved", subject=st.subject)
        return True
    if st.bisect is not None:
        # a half reproduces the train's red only on a check of F: a red on other checks is no answer to this search
        # (DESIGN-landing-pipeline.md section 4); the half stays shelved, and the search reads it as not holding the red
        F = set((st.red_read or {}).get("checks") or [])
        other = bool(F) and not F & set(read.get("checks") or [])
        if other:
            say(f"train lane: train {st.train}: {st.subject} is red only on {', '.join(read.get('checks') or []) or 'no check'}, "
                "not on the train's failed checks: it does not reproduce the red")
        return next_subset(lane, st, fx, say, train.bisect_next(st.bisect, other))
    return search(lane, st, fx, say)


def search(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """THE SEARCH (`train.locate`, DESIGN-landing-pipeline.md section 4) over the train's failed checks: launch the probe it
    asks, take the base's control (from the cache when a train on this base already gated it), start the halves, or end
    it (`located`). Its first step reads the red's finding lines for a path a member changes (`path_offenders`, step 0),
    which names that member with no probe and no gate. A red whose every check an earlier train journaled `flake` is
    searched again only once an open kb/Work defect names each check (step 5): until then it is located as a recurring
    flake, naming nobody. The train of the fix of MAIN RED (`State.fixes`) red on the record's own checks names its
    member at once (section 4.1): those checks fail at the base by the record, so a probe there decides nothing, and the
    fix did not fix them."""
    red = st.red_read or st.read or {}
    F = [str(c) for c in red.get("checks") or []]
    members = list((st.train_built or st.built or {}).get("merged") or st.subject_members)
    first = st.control is None and not st.probes
    if first and st.fixes and (kept := [c for c in F if c in set(st.fixes.get("checks") or [])]):
        fix = str(st.fixes.get("branch"))
        _append(lane, st, fx, "located", red=fix, named={fix: kept}, beside={}, main=[], main_red=False, flake=[],
                unreproduced=False, why=f"{', '.join(kept)} fail at origin/main {str(st.fixes.get('base'))[:12]} by the "
                                        "MAIN RED record and still fail with its fix merged: the fix did not fix them "
                                        "(DESIGN-landing-pipeline.md section 4.1)")
        say(f"train lane: train {st.train}: located: its fix of MAIN RED, {fix}, did not fix {', '.join(kept)}")
        return True
    offenders = path_offenders(st, red, members, fx) if first else {}
    if F and first and not offenders:
        past = ts.flaked(h for h in ts.history(lane) if h.train != st.train)
        if set(F) <= past and not all(fx.flake_filed(c) for c in F):
            _append(lane, st, fx, "located", red=None, named={}, main=[], flake=F, recurrent=True, unreproduced=True,
                    why=f"{', '.join(F)} flaked in an earlier train and no open kb/Work defect names it: this train is "
                        "not searched (DESIGN-landing-pipeline.md section 4, step 5)")
            return True
    nxt = train.locate(F, members, st.probes, st.control, offenders=offenders)
    if "probe" in nxt:
        return launch_probe(lane, st, fx, say, nxt["probe"])
    if "control" in nxt:
        cached = coord.read_json(control_path(lane, st.base), None)
        if isinstance(cached, dict):
            _append(lane, st, fx, "control", **cached, cached=True)
            say(f"train lane: train {st.train}: no probe reproduced its red; the base's gate is cached: {cached.get('class')}")
            return True
        sub = f"{st.train}-c"
        _append(lane, st, fx, "bisect", subset=sub, ask=[], state={"control": True}, gate_no=st.bisect_gates + 1)
        say(f"train lane: train {st.train}: no probe reproduced its red; the base {st.base[:12]} is gated whole as {sub}")
        return True
    if "halves" in nxt:
        start = {"members": members, "lo": 0, "hi": len(members)}
        return next_subset(lane, st, fx, say, train.bisect_next(start, None))
    loc = nxt["located"]
    named = {m: list(c) for m, c in loc["named"].items()}
    main, main_red, why = list(loc["main"]), bool(loc.get("main_red")), str(loc["why"])
    if st.fixes and main_red:
        # the train of the fix of MAIN RED: the record's job has main's red while it stands, so a check failing at the
        # base names its fix too, and no second record is written (DESIGN-landing-pipeline.md section 4.1)
        fix = str(st.fixes.get("branch"))
        named[fix] = list(dict.fromkeys([*named.get(fix, []), *(main or F)]))
        main, main_red, why = [], False, f"{why}; while MAIN RED stands its fix answers it"
    _append(lane, st, fx, "located", red=next(iter(named), None), named=named, beside=loc["beside"], main=main,
            main_red=main_red, flake=[], unreproduced=False, why=why)
    say(f"train lane: train {st.train}: located: {why}")
    return True


def path_offenders(st: ts.State, red: dict[str, Any], members: list[str], fx: Effects) -> dict[str, tuple[str, str]]:
    """The search's step 0 (DESIGN-landing-pipeline.md section 4): each member a finding line of the red gate (`findings`,
    `gate_checks`) names a path of, against the train's base (`train.path_offenders`). No finding line: no git read."""
    lines = [str(x) for x in red.get("findings") or []]
    if not lines:
        return {}
    tips = {b: t for b, t in st.members}
    return train.path_offenders(lines, {m: fx.changed(st.base, tips[m]) for m in members if tips.get(m)})


def launch_probe(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, ask: dict[str, Any]) -> bool:
    """The probe the search asks (scripts/probe.py, detached): the base with `ask`'s members merged at the tips the train
    merged, running exactly `ask`'s checks, in the account's probe worktree under the lane's lease (`take_lease`; the
    probe nests its own over it). `fx.probe` is an ensure on the answer file, so a crash after the launch and before its
    event finds the same probe."""
    tips = {b: tip for b, tip in st.members}
    k = len(st.probes) + 1
    lease = take_lease(lane, st, fx, say, fx.probe_worktree, lane_holder(fx.account),
                       f"the train lane's probes of {st.train}")
    req = {"subject": st.train, "target": ask["target"], "members": list(ask["members"]), "base": st.base,
           "merge": [[m, tips.get(m, "")] for m in ask["members"]], "checks": list(ask["checks"]), "lease": lease}
    answer = lane / PROBES / f"{st.train}-p{k}.json"
    pid = fx.probe(req, answer)
    _append(lane, st, fx, "probe-launched", pid=pid, launched=fx.now(), answer=str(answer), **req)
    say(f"train lane: train {st.train}: probe {k} ({ask['target']} {', '.join(ask['members']) or st.base[:12]}): "
        f"{', '.join(ask['checks'])}")
    return True


def read_probe(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """PROBING: the probe read back; RUNNING waits up to PROBE_MAX_S of the driver's acting time (then a fault: no wait
    without an end); otherwise `probe` with an answer for each asked check (a check it did not answer is UNOBSERVED)."""
    p = st.probe or {}
    state, answers, detail = fx.probe_answer(p, fx.now())
    if state == "RUNNING":
        if st.acting_s(fx.now()) > PROBE_MAX_S:
            raise Fault(f"the probe {p.get('answer')} ran past {PROBE_MAX_S // 60} min ({detail})")
        say(f"train lane: train {st.train}: its probe runs ({detail})")
        return False
    got = {c: answers.get(c, train.UNOBSERVED) for c in p.get("checks") or []}
    _append(lane, st, fx, "probe", target=p.get("target"), members=p.get("members") or [], checks=p.get("checks") or [],
            answers=got, detail=detail, other={c: a for c, a in answers.items() if c not in got and a == train.FAIL})
    say(f"train lane: train {st.train}: probe {p.get('target')} {', '.join(p.get('members') or [])}: "
        + ", ".join(f"{c} {a}" for c, a in got.items()))
    return True


def next_subset(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, state: dict[str, Any]) -> bool:
    """The halves' next subset (`train.bisect_next`'s `ask`, planned as `<train>-b<k>`), or the search's end (`located`):
    the red member, a FLAKE (no gate of the halves reproduced the red: nobody named), or a subset member not READY."""
    F = [str(c) for c in (st.red_read or {}).get("checks") or []]
    if state.get("unreproduced"):
        _append(lane, st, fx, "located", red=None, named={}, main=[], flake=F or ["(the train's gate)"],
                unreproduced=True,
                why=f"no gate of the halves ({st.bisect_gates} subset gate(s)) reproduced the train's failure: a flake")
        return True
    if "red" in state:
        _append(lane, st, fx, "located", red=state["red"], named={state["red"]: F}, main=[], flake=[], unreproduced=False,
                why=f"the halves ({st.bisect_gates} whole-population gate(s)) ended on this branch")
        return True
    ask = list(state["ask"])
    ready = {r.branch for r in fx.ready()}
    if missing := [m for m in ask if m not in ready]:
        _append(lane, st, fx, "located", red=None, named={}, main=[], flake=[], unreproduced=False,
                why=f"{', '.join(missing)} no longer READY (moved or landed): the search ends naming nobody")
        return True
    sub = f"{st.train}-b{st.bisect_gates + 1}"
    _append(lane, st, fx, "bisect", subset=sub, ask=ask, state={k: state[k] for k in ("members", "lo", "hi", "confirmed")})
    say(f"train lane: train {st.train}: by halves, subset {sub}: {', '.join(ask)}")
    return True


def gates_again(st: ts.State) -> bool:
    """UNJUDGED's choice (`regate`): True while fewer than GATE_TRIES gates of the subject launched, and it is gated
    again; False once they are spent, and it is held HOLD_MIN first."""
    return st.gate_launches < GATE_TRIES


def regate(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say) -> bool:
    """UNJUDGED (NONE or HUNG): gated again in the same worktree until GATE_TRIES launches, so the pass carry runs only
    what the gates could not judge; then HELD HOLD_MIN with the train kept, never shelved, parked or replanned
    (DESIGN-landing-pipeline.md section 3.1: a second run that is itself host-exhausted counts for nothing)."""
    k = st.gate_launches
    if gates_again(st):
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
    """LOCATED: each named member SPLIT with the evidence, MAIN RED recorded (`main-red.json`, the line stops), a flake
    journaled, the account told, then the train recorded red and finished with its remainder. One effect per call: each
    is journaled, so a repeated step skips what is done. A red member is known from the train's own record (its
    members, the tips it merged, the probe's verdict), so it is marked whatever the landing survey reads of the branch
    now: a mark starts nothing, and a branch the rule of evidence holds keeps its finisher job from starting until its
    hold ends (DESIGN-landing-pipeline.md sections 7.4 and 7.5). Passed over (`markable`) is a member whose report is
    not the one the train gated (no READY branch at the tip it merged), and one a hand integration carries: a turned-back
    branch is no carried one, so its mark would start the finisher of a branch the integration lands (section 6.2)."""
    loc = st.located or {}
    named: dict[str, list[str]] = dict(loc.get("named") or ({loc["red"]: []} if loc.get("red") else {}))
    beside = loc.get("beside") or {}
    journal = ts.journal_path(lane, st.train)
    tips = {b: t for b, t in st.members}
    for red, checks in named.items():
        if red in st.marked:
            continue
        if not fx.markable(red, tips.get(red, "")):
            # not the report the train gated, or turned back already, or carried by a hand integration: nothing to turn back
            _append(lane, st, fx, "marked", branch=red,
                    skipped="not a READY branch at the tip the train merged (a newer report covers a new tip, it "
                            "landed, another train or account holds it, its report is turned back already) or a hand "
                            "integration carries it")
            return True
        evidence = [f"{p.get('target')} {', '.join(p.get('members') or []) or 'the base'}: "
                    + ", ".join(f"{c} {a}" for c, a in (p.get("answers") or {}).items()) for p in st.probes]
        why = (f"train {st.train}'s gate failed (RED){': ' + ', '.join(checks) if checks else ''}, and "
               f"{loc.get('why')}" + (f" (it was merged after {', '.join(beside[red])}, which are not blamed)"
                                      if beside.get(red) else "")
               + (f". The probes: {'; '.join(evidence)}" if evidence else "")
               + f". The journal: {journal}. Fix it at its root; the lane writes READY at the new head when its finisher "
                 "job closes, and it rides the next train (kb/Work PB6398).")
        fx.mark(red, GATE_RED, why)
        _append(lane, st, fx, "marked", branch=red)
        return True
    main = list(loc.get("main") or [])
    main_red = bool(main) or bool(loc.get("main_red"))
    if main_red and not any(e == "main-red" for e in st.notified):
        # one red base, one finisher job: a red whose fix is on its way, any account's, is born naming that job
        has = fix_on_its_way(lane, fx) if main else None
        coord.write_json(lane / MAIN_RED, {"base": st.base, "checks": main, "train": st.train, "journal": str(journal),
                                           "at": now_iso(fx.now()), **({"job": has.job_id} if has is not None else {})})
        fx.notify(f"Train lane: ⛔ MAIN RED at {st.base[:12]}",
                  f"train {st.train}'s red reproduces on its base alone: "
                  + (f"{', '.join(main)} fail at origin/main {st.base[:12]} ({loc.get('why')}). Every train would fail "
                     "them, so the lane plans none until main moves and a probe of these checks passes there."
                     if main else
                     f"origin/main {st.base[:12]}'s own gate is red ({loc.get('why')}). The lane plans no train until "
                     "main moves; the next red train's control then decides the new base.")
                  + (f" A finisher job has this red already, its fix not yet on main (DESIGN-landing-pipeline.md "
                     f"section 4.1), so the review lane starts none: {has.why}." if has is not None else
                     " The lane's finisher job for main takes it (DESIGN-landing-pipeline.md section 4.1): the review "
                     "lane starts it, and the train of its fix is the one train the lane plans while the record stands."
                     if main else " It names no check a finisher could be told to fix: fix main (--fix-first).")
                  + f" The journal: {journal}.")
        _append(lane, st, fx, "notified", key="main-red")
        return True
    flake = list(loc.get("flake") or [])
    if flake and st.flake is None:
        _append(lane, st, fx, "flake", checks=flake, recurrent=bool(loc.get("recurrent")))
        if loc.get("recurrent"):
            hold(lane, fx.now() + HOLD_MIN * 60, f"train {st.train} failed {', '.join(flake)} again, a flake no open "
                                                  "kb/Work defect names: file it")
        return True
    if (named or flake or loc.get("unreproduced")) and "located" not in st.notified:
        if named:
            fx.notify(f"Train lane: {', '.join(named)} named red in train {st.train}", str(loc.get("why")))
        else:
            fx.notify(f"Train lane: train {st.train}'s failure did not reproduce",
                      f"train {st.train}'s gate failed, but {loc.get('why')}: no member is the red one (kb/Work PB6487). "
                      f"File the failure its gate named ({', '.join(flake)}; the journal {journal}) as a kb/Work defect "
                      "with its run's evidence and fix it at its root; until an open defect names it, a train that fails "
                      "it the same way is not searched again.")
        _append(lane, st, fx, "notified", key="located")
        return True
    say(f"train lane: train {st.train}: " + (f"named red: {', '.join(named)}; their reports are SPLIT" if named else
                                             f"nobody is named ({loc.get('why')})"))
    gone = set(named) | st.released_members | set(((st.train_built or {}).get("dropped") or {}))
    merged = set((st.train_built or {}).get("merged") or [])
    rest = [m for m in st.members if m[0] in merged and m[0] not in gone]
    remainder = None
    if named and rest and not main_red:
        remainder = {"train": new_train_id(lane, max(fx.now(), ts.stamp_time(st.train) + 1)), "members": rest}
    finish(lane, st, fx, say, "red", red=next(iter(named), None), remainder=remainder)
    ensure_remainder(lane, fx, say)
    return True


def finish(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, outcome: str, red: str | None = None,
           remainder: dict[str, Any] | None = None) -> None:
    """The train's end: its outcome and its whole-population attribution gates recorded (`train.py record`, an upsert),
    then `finished`, carrying the remainder's train id and members when there is one (`ensure_remainder` plans it)."""
    fx.record(st.train, outcome, st.bisect_gates)
    _append(lane, st, fx, "finished", outcome=outcome, bisect_gates=st.bisect_gates, red=red, remainder=remainder)
    say(f"train lane: train {st.train} {outcome.upper()} finished ({1 + st.bisect_gates} gate(s), {len(st.probes)} "
        f"probe(s))" + (f"; its remainder is train {remainder['train']}" if remainder else ""))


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


# ── the lease (module doc, THE LEASE) ──────────────────────────────────────────────────────────────────────────────
#: The newest train journals the planner reads for the leases an ended train holds (`unlease_ended`).
ENDED_SCAN = 20


def lane_holder(account: str) -> str:
    """The holder of the leases the lane holds for itself, not for one subject: the account's probe worktree, which every
    train of the lane probes in (a lease of the lane's is any of its trains' own, section 7.3)."""
    return f"train-lane {account}"


def take_lease(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, worktree: str, holder: str, why: str) -> str | None:
    """THE TAKE before an act in `worktree` -> the lease id, taken or resumed (section 7.3: a lease of this holder is the
    train's own), journaled `leased` when the journal holds another or stands on a refusal; None when no worktree stands
    there (its act creates it, or it was removed: the lease went with it, journaled `unleased`). Another holder's live
    lease refuses it (`lease_refused`)."""
    try:
        lease = fx.lease(worktree, holder, why)
    except worktree_lease.LeaseHeld as exc:
        lease_refused(lane, st, fx, say, worktree, exc)
    if lease is None:
        if worktree in st.leases:
            _append(lane, st, fx, "unleased", subject=st.subject, worktree=worktree, lease=st.leases.pop(worktree),
                    gone=True)
        return None
    if st.leases.get(worktree) != lease or st.refused is not None:
        _append(lane, st, fx, "leased", subject=st.subject, worktree=worktree, lease=lease, holder=holder)
        st.leases[worktree] = lease
        st.refused = None
    return lease


def lease_refused(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, worktree: str | None,
                  exc: worktree_lease.LeaseHeld) -> NoReturn:
    """Another holder's live lease refused the take: journaled `lease-refused` once (a refusal the journal already stands
    on is not journaled again), said, and the train waits on it: LeaseWait ends the tick with no fault. That lease ends
    when its holder releases it or its heartbeat goes stale; the lane never takes it over."""
    text = str(exc)[:500]
    if st.refused != text:
        _append(lane, st, fx, "lease-refused", subject=st.subject, **({"worktree": worktree} if worktree else {}),
                text=text)
    say(f"train lane: {st.subject}: the take was refused and the train waits: {text}")
    raise LeaseWait(text)


def give_back(lane: pathlib.Path, st: ts.State, fx: Effects, say: Say, worktrees: list[str] | None = None) -> None:
    """Give back the leases the train holds (`fx.unlease`), each journaled `unleased`: those of `worktrees`, else every
    one. A lease under a gate or a probe still running stays held in the journal: that holder writes it back when it
    ends, and the planner gives it back then (`unlease_ended`)."""
    for wt, lease in list(st.leases.items()):
        if worktrees is not None and wt not in worktrees:
            continue
        if fx.unlease(wt, lease):
            _append(lane, st, fx, "unleased", subject=st.subject, worktree=wt, lease=lease)
            st.leases.pop(wt, None)
        else:
            say(f"train lane: train {st.train}: its lease {lease} of {wt} lies under a gate or a probe still running; "
                "it is given back once that ends")


def unlease_ended(lane: pathlib.Path, fx: Effects, say: Say) -> None:
    """THE LEASES AN ENDED TRAIN HOLDS, given back by the planner (it runs the step after every end, FINISHED or
    PARKED, and before it plans): the newest ENDED_SCAN journals are read and each lease their ended trains hold is given
    back (`give_back`), journaled `unleased` in its train's journal. An ensure: a lease the lock holds no more (taken
    over, or its worktree removed) is journaled given back; one under a gate or a probe still running waits for the next
    plan."""
    for path in ts.journals(lane)[-ENDED_SCAN:]:
        st = ts.fold(ts.read(path))
        if st is not None and st.terminal and st.leases:
            give_back(lane, st, fx, say)


#: The step that leaves each non-terminal phase (section 7.2), and the phases that may wait without a fault (GREEN while
#: its release is held for a defect, `hold_release`).
STEPS: dict[str, Callable[[pathlib.Path, ts.State, Effects, Say], bool]] = {
    ts.PLANNED: ensure_built, ts.NOT_BUILT: end_unbuilt, ts.BUILT: ensure_gate, ts.GATING: read_gate,
    ts.GREEN: ensure_released, ts.RELEASED: after_release, ts.RED: locate, ts.PROBING: read_probe, ts.UNJUDGED: regate,
    ts.HELD: resume, ts.LOCATED: ensure_marked,
}
WAITING = (ts.GATING, ts.GREEN, ts.HELD, ts.PROBING)
#: The phases whose step launches a gate: the tick ends after one, since a gate just launched has nothing to read.
LAUNCHING = (ts.BUILT, ts.UNJUDGED, ts.HELD)
#: THE OBSERVING HALF's reads (`observe`): the phases whose step begins with a read of work already running, and that
#: read. Every other phase's step starts work, so a tick in which the driver does not act reads nothing there.
OBSERVE_READS: dict[str, Callable[[pathlib.Path, ts.State, Effects, Say], bool]] = {
    ts.GATING: read_gate, ts.PROBING: read_probe,
}


def next_green(st: ts.State) -> str:
    """GREEN's step (`ensure_released`) in words."""
    again = observed_again(st)
    first = f"journals `unobserved` for {', '.join(again)}, then " if again else ""
    if is_control(st):
        return first + "records the base's own gate GREEN, and the search goes on over the train"
    if again:
        return first + "releases it once an open kb/Work defect names each in `flaky_cases`, the account told once until then"
    return "releases it"


def next_red(st: ts.State) -> str:
    """RED's step (`locate`) in words."""
    if is_control(st):
        return "records the base's own gate RED, and the search goes on over the train"
    if st.subject not in st.shelved:
        return "shelves its report and searches its red (DESIGN-landing-pipeline.md section 4)"
    return "goes on with the search of its red (DESIGN-landing-pipeline.md section 4)"


def next_unjudged(st: ts.State) -> str:
    """UNJUDGED's step (`regate`) in words. The second gate is launched under the subject's lease of the worktree, taken
    first (`launch_gate`); a refused take changes what comes next (a wait in place of the gate), so the words say it."""
    if gates_again(st):
        return (f"gates it again in the same worktree (try {st.gate_launches + 1} of {GATE_TRIES}) under its own lease "
                "of it; if another holder's live lease refuses that take, it waits in UNJUDGED until that lease ends")
    return f"holds it {HOLD_MIN} min, the train kept, then gates it again from try 1"


#: What the first acting tick does with each phase an observing read can leave a train in (READ_PHASE, and RED after a
#: probe's answers), in words: the observing tick says it and does none of it (section 9.2). The drift case holds its
#: phases to those the reads of OBSERVE_READS enter.
OBSERVE_NEXT: dict[str, Callable[[ts.State], str]] = {ts.GREEN: next_green, ts.RED: next_red, ts.UNJUDGED: next_unjudged}


def acting_next(st: ts.State) -> str:
    """What the first tick in which the driver acts does with a train an observing read left in `st.held_phase`."""
    return OBSERVE_NEXT[st.held_phase](st)


# ── the stamp (section 5.2) ────────────────────────────────────────────────────────────────────────────────────────
def read_stamps(lane: pathlib.Path, fx: Effects, say: Say) -> None:
    """THE STAMPS READ BACK, the half of the stamp an observing tick runs too (section 9.2, `observe_stamps`): each stamp
    in flight (a round in STAMPING) read the way a gate is read back, by its answer file and its process
    (`fx.stamp_answer`, ready.answer). RUNNING waits; an answer journals `stamped-by-lane` (WRITTEN), `stamp-red` (RED) or
    `stamp-refused` (REFUSED), with its base control (`control`), and a stamp that ended with no answer `stamp-died`. It
    starts, marks and tells nothing. A read that raises is a `fault` of that branch's round (`ensure_stamps` parks a
    round FAULT_MAX faults in a row), and the other rounds are read."""
    for st in ts.stamps(lane).values():
        if st.phase == ts.STAMPING:
            _stamp_guarded(lane, st, STAMP_READ, fx, say, lambda st=st: read_stamp(lane, st, fx, say))


def observe_stamps(lane: pathlib.Path, fx: Effects, say: Say) -> None:
    """THE STAMPS READ BACK WHILE THE DRIVER DOES NOT ACT (section 9.2): each stamp in flight read back by `read_stamp`,
    as `read_stamps` reads it, over the `observed` effects `observe` hands it (their one stamp effect is the read,
    `stamp_answer`), so a stamp that ended is journaled by the first tick that reads it, acting or not. Starting a stamp
    is acting work (`ensure_stamps`): no stamp is started, marked, parked or told here. A read that fails is said and
    journals no fault, since no fault counts while the driver does not act: the next acting tick's `read_stamps` meets
    it in its own guard."""
    for st in ts.stamps(lane).values():
        if st.phase != ts.STAMPING:
            continue
        try:
            read_stamp(lane, st, fx, say)
        except KeyboardInterrupt:
            raise
        except BaseException as exc:  # noqa: BLE001  (an observing tick counts no fault: said, and the acting tick meets it)
            say(f"train lane: {st.branch}: the observing read of its stamp failed ({type(exc).__name__}: {exc}); no "
                "fault is counted while the driver does not act")


#: The answer's fields a read-back journals (its head is the round's).
STAMP_ANSWER = ("verdict", "line", "already", "reds", "findings", "merge_base", "control", "worktree", "fell", "why")


def read_stamp(lane: pathlib.Path, st: ts.Stamp, fx: Effects, say: Say) -> None:
    """One round's stamp read back (`read_stamps`)."""
    state, got = fx.stamp_answer(st.stamp or {})
    path = ts.stamp_path(lane, st.branch)
    if state == "RUNNING":
        say(f"train lane: {st.branch}: its stamp at {st.head[:12]} runs (try {st.tries} of {STAMP_TRIES}; "
            f"{got.get('why', '')})")
        return
    if state == "DIED":
        ts.append(path, fx.now(), "stamp-died", head=st.head, why=got.get("why", ""))
        say(f"train lane: {st.branch}: its stamp at {st.head[:12]} died ({got.get('why', '')})")
        return
    event = {"WRITTEN": "stamped-by-lane", "RED": "stamp-red"}.get(str(got.get("verdict")), "stamp-refused")
    ts.append(path, fx.now(), event, head=st.head, **{k: got[k] for k in STAMP_ANSWER if k in got})
    say(f"train lane: {st.branch}: its stamp at {st.head[:12]} answered {got.get('verdict')}"
        + (f": {'; '.join(got.get('reds') or [])}" if event == "stamp-red" else
           f": {got.get('why')}" if event == "stamp-refused" else ""))


def ensure_stamps(lane: pathlib.Path, fx: Effects, say: Say) -> None:
    """THE TRAIN LANE STAMPS (section 5.2), so no READY report is stranded: every READY report with no stamp at its HEAD
    (`fx.unstamped`, train.unstamped_branches, `offered`: only a branch the landing lane's survey reads READY) gets a
    stamp, `ensure_stamp` for each in its own guard. A round is acted on only while its branch is listed at the round's
    head, so a RED round whose branch is not listed is left as it is: a report moved on or stamped is never listed at
    that head again, a SPLIT one only once it is READY there again (`stamp_next`), and the red of a branch the survey
    keeps off (HELD, carried) is marked once it reads READY again. A PARKED round whose account was never told (the
    lane stopped between the park and its notice) is told here, listed or not: the survey reads a parked stamp
    DECISION, so its branch is listed no more. A failure of the reading itself is the lane's `stamp-fault`
    (lane.jsonl), and the train's steps go on."""
    try:
        unstamped = fx.unstamped()
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (the guard: journaled, said, the train's steps go on)
        ts.lane_event(lane, fx.now(), "stamp-fault", type=type(exc).__name__, text=str(exc)[:500])
        say(f"train lane: the unstamped READY reports could not be read ({type(exc).__name__}: {exc}); journaled")
        return
    rounds = ts.stamps(lane)
    for st in rounds.values():
        if st.phase == ts.PARKED and "parked" not in st.notified:
            _stamp_guarded(lane, st, STAMP, fx, say, lambda st=st: notify_parked(lane, st, fx))
    listed = {r.branch: r.tip for r in unstamped}
    for r in unstamped:
        st = rounds.get(r.branch)
        if st is not None and st.head != listed[r.branch]:
            st = None                    # another tip: a new round
        _stamp_guarded(lane, st or ts.Stamp(r.branch, listed[r.branch]), STAMP, fx, say,
                       lambda r=r, st=st: ensure_stamp(lane, r, st, fx, say))


#: The acts of `stamp_next` that leave a stamp the lane still owes or is running (`stamps_owed`): a round with any other
#: is PARKED, is RED (its report turns SPLIT, TURNED BACK) or is parked next.
STAMP_OWED = ("START", "WAIT", "AGAIN")


def stamp_next(st: ts.Stamp | None) -> str:
    """THE ROUND'S NEXT ACT, the one reading `ensure_stamp` acts on and `stamps_owed` asks, of a branch's round at its
    tip (`st`; None: no round at this head), the branch listed READY with no stamp there: PARKED (the lane parked
    it), FAULTS (FAULT_MAX faults in a row: park it), START (no stamp in flight or answered in the round: none started,
    or the round reopened, train_state.fold_stamp), WAIT (a stamp in flight), RED (the branch's red, not yet marked:
    its report turns SPLIT, TURNED BACK), AGAIN (a stamp died or ended with nothing stamped, or its red was marked and
    the report is READY again at this head, the turn-back's job having closed with nothing pushed; and a try is left)
    or TRIES (STAMP_TRIES stamps left nothing stamped: park it)."""
    if st is not None and st.phase == ts.PARKED:
        return "PARKED"
    if st is not None and st.faults >= FAULT_MAX:
        return "FAULTS"
    if st is None or not st.phase:
        return "START"
    if st.phase == ts.STAMPING:
        return "WAIT"
    if st.phase == ts.STAMP_RED and not st.marked:
        return "RED"
    return "AGAIN" if st.tries < STAMP_TRIES else "TRIES"


def stamps_owed(lane: pathlib.Path, unstamped: list[train.Ready]) -> set[str]:
    """THE READY BRANCHES WHOSE STAMP THE LANE STILL OWES OR IS RUNNING (DESIGN-landing-pipeline.md section 6.1, rule 2):
    each READY branch with no stamp at its HEAD (`unstamped`, train.unstamped_branches) whose round at its tip is absent,
    in flight or to be started again (`stamp_next` in STAMP_OWED). A GREEN stamp makes it a READY branch that can ride the
    lone branch's train; a round that is RED, PARKED or parked next owes nothing."""
    rounds = ts.stamps(lane)
    owed = set()
    for r in unstamped:
        st = rounds.get(r.branch)
        if stamp_next(st if st is not None and st.head == r.tip else None) in STAMP_OWED:
            owed.add(r.branch)
    return owed


def ensure_stamp(lane: pathlib.Path, r: train.Ready, st: ts.Stamp | None, fx: Effects, say: Say) -> None:
    """ONE BRANCH'S ROUND, an ENSURE: no round at this HEAD starts the first stamp (`start_stamp`), and a round
    reopened (train_state.fold_stamp) its next, numbered after the ones it started; a stamp in flight is waited for (one
    at a time per branch); a RED one (the branch's red: a path names it, or its base control finds it green or absent
    at the merge base) turns the report SPLIT under `## Ready stamp RED at <head>` (reports.stamp_red_heading, the
    fifth turn-back: the report is TURNED BACK, and the review lane's finisher job takes it) with its reds, its
    findings, each red check's control and the journal (`fx.mark`, then `marked`); one that died, or ended with nothing
    stamped (a REFUSED answer, or a WRITTEN one whose stamp the report does not carry), or whose marked red finds the
    report READY again at this head, is started again up to STAMP_TRIES in all, and then, or after FAULT_MAX faults in
    a row, the branch is PARKED and its account told once (`park_stamp`). The round's head is the branch tip's whole
    sha (`r.tip`), which train._readiness proved the report's HEAD names: the lane's own journal never carries a
    spelling an agent wrote into a report."""
    head = r.tip
    act = stamp_next(st)
    if act == "PARKED":
        say(f"train lane: {r.branch}: its stamp at {head[:12]} is PARKED ({(st.parked or {}).get('why')}); stamp it "
            "by hand (`ready.py stamp`) or report READY at a new head")
        return
    if act == "FAULTS":
        fault = st.last_fault or {}
        park_stamp(lane, st, fx, f"{st.faults} faults in a row at {fault.get('phase')} ({fault.get('type')}: "
                                 f"{fault.get('text')})")
        return
    if act == "START":
        start_stamp(lane, r, head, (st.tries if st is not None else 0) + 1, fx, say)
        return
    if act == "WAIT":
        return                           # one stamp at a time: `read_stamps` reads it back
    if act == "RED":
        got = st.answer or {}
        control = got.get("control") or {}
        fx.mark(r.branch, stamp_red_heading(head),
                f"The train lane's READY stamp (`ready.py stamp`) ran at `{head[:12]}` in {got.get('worktree')} and "
                f"is not GREEN: {'; '.join(got.get('reds') or [])}."
                + "".join(f"\n- {line}" for line in got.get("findings") or [])
                + (f"\nIts base control, each red run alone at the branch's merge base "
                   f"`{str(got.get('merge_base') or '')[:12]}` (PASS or ABSENT there: the branch brought it):"
                   + "".join(f"\n- `{check}`: {answer} at the base" for check, answer in control.items())
                   if control else "")
                + f"\nThe stamp journal: {ts.stamp_path(lane, r.branch)}. No train carries a report that is not "
                "stamped: fix it at its root; the lane writes READY at the new head when its finisher job closes, and "
                "stamps it.")
        ts.append(ts.stamp_path(lane, r.branch), fx.now(), "marked", head=st.head)
        say(f"train lane: {r.branch}: its stamp at {head[:12]} is RED; its report is SPLIT, TURNED BACK")
        return
    if act == "AGAIN":
        start_stamp(lane, r, head, st.tries + 1, fx, say)
        return
    last = st.answer or {}
    park_stamp(lane, st, fx, f"{st.tries} stamps started at {head[:12]} and none left it stamped; the last "
                             f"{st.phase}: {last.get('why') or '; '.join(last.get('reds') or [])}")


def start_stamp(lane: pathlib.Path, r: train.Ready, head: str, k: int, fx: Effects, say: Say) -> None:
    """Stamp `k` of the round started DETACHED (`fx.stamp`, ready.launch), then `stamping`. The answer file is named by
    the branch, the head and `k`, and `fx.stamp` is an ensure on it, so a crash after the start and before its event
    finds the same stamp."""
    req = {"branch": r.branch, "report": str(r.report.path), "head": head, "try": k}
    answer = lane / ts.STAMPS / f"{ts.stamp_slug(r.branch)}-{head[:12]}-{k}.json"
    pid = fx.stamp(req, answer)
    ts.append(ts.stamp_path(lane, r.branch), fx.now(), "stamping", head=head, pid=pid, answer=str(answer),
              launched=fx.now(), report=str(r.report.path), **{"try": k})
    say(f"train lane: {r.branch}: READY with no stamp at {head[:12]}: stamp {k} of {STAMP_TRIES} started (pid {pid})")


def park_stamp(lane: pathlib.Path, st: ts.Stamp, fx: Effects, why: str) -> None:
    """The round PARKED (`parked`), then its account told once (`notify_parked`)."""
    ts.append(ts.stamp_path(lane, st.branch), fx.now(), "parked", head=st.head, why=why, tries=st.tries)
    notify_parked(lane, dataclasses.replace(st, parked={"why": why}), fx)


def notify_parked(lane: pathlib.Path, st: ts.Stamp, fx: Effects) -> None:
    fx.notify(f"Train lane: the READY stamp of {st.branch} PARKED",
              f"{st.branch}'s READY report at {st.head[:12]} has no stamp and the lane's stamp of it is PARKED: "
              f"{(st.parked or {}).get('why')}. The stamp journal: {ts.stamp_path(lane, st.branch)}. No train carries it "
              "until it is stamped: run `python scripts/orchestrator/ready.py stamp <report>` once its worktree can "
              "prove the HEAD, or report READY at a new head.")
    ts.append(ts.stamp_path(lane, st.branch), fx.now(), "notified", head=st.head, key="parked")


def _stamp_guarded(lane: pathlib.Path, st: ts.Stamp, row: str, fx: Effects, say: Say, act: Callable[[], None]) -> None:
    """THE STAMP GUARD: `act` for one branch's round; anything it raises but KeyboardInterrupt is a `fault` of the
    round (`row` names the step), and the other rounds go on."""
    try:
        act()
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (the guard: journaled, said, the next round goes on)
        ts.append(ts.stamp_path(lane, st.branch), fx.now(), "fault", head=st.head, phase=row, type=type(exc).__name__,
                  text=str(exc)[:500])
        say(f"train lane: {st.branch}: its stamp's {row} step faulted ({type(exc).__name__}: {exc}); fault "
            f"{st.faults + 1} of {FAULT_MAX}")


#: The two stamp steps, in the order every tick runs them, by their PHASE_EFFECTS row.
STAMP_STEPS: dict[str, Callable[[pathlib.Path, Effects, Say], None]] = {STAMP_READ: read_stamps, STAMP: ensure_stamps}


def stamp_rounds(cdir: pathlib.Path) -> dict[str, ts.Stamp]:
    """{branch: its newest stamp round} over every account's train lane (a branch's stamps are its own account's
    lane's): what the survey reads (prune_worktrees.lifecycle), so a branch the lane is stamping reads as the lane's
    work and one whose stamp the lane PARKED reads as the decision it is."""
    root = cdir / ts.LANES
    return ({b: st for lane in sorted(p for p in root.iterdir() if p.is_dir()) for b, st in ts.stamps(lane).items()}
            if root.is_dir() else {})


# ── the loop's effects ─────────────────────────────────────────────────────────────────────────────────────────────
def launch_record(g: dict[str, Any], now: float) -> tuple[pathlib.Path, dict[str, Any]] | None:
    """The newest gate record THIS launch of the train's gate made at its head (or at a settle commit made over it,
    `reports.answers_for`), with its run directory, or None."""
    import gate_runs  # noqa: PLC0415  (scripts/: the run store)
    wt = pathlib.Path(g["worktree"])
    for run in gate_runs.run_dirs(wt / gate_runs.RUN_ROOT)[::-1]:
        # only a run THIS launch made: a relaunch's predecessor left its own record (NOT RUN, say) at the same head
        age = gate_runs.run_age_s(run, now)
        if age is None or age > now - float(g["launched"]) + RUN_SLACK_S:
            continue
        rec = gate_runs.read_record(run)
        if rec is None or not answers_for(rec, g["head"], wt):
            continue
        return run, rec
    return None


#: The most checks a red gate hands the search: a red of more cases than this is no member's few cases, and the probes
#: run them all (a probe's cost grows with its cases); the rest are said in the gate's own record.
MAX_CHECKS = 40


def gate_checks(rec: dict[str, Any], run: pathlib.Path | None = None) -> dict[str, Any]:
    """What a gate record says failed (its `reasons`: an audit, a leg or a test) and what it could not judge (its
    `unjudged` cases and hosts): the `gate-read` event's evidence (DESIGN-landing-pipeline.md section 10); the CHECKS
    the search probes (section 4), in probe.py's spelling: each failed case of the run's trx files (`<asm>.trx` and the
    preflight's `preflight-<asm>.trx`) as `<asm>::<case>`, and each red audit as `audit::<NAME>`; the FINDINGS, the
    lines the verdict itemizes under its first (a generator's `REFUSED <path>:<line>: ...`), which the search's step 0
    reads for a path a member changes; and the drift stage's wall time (`drift_stage_s`, the record's `timings`; None for
    a gate that ran no drift stage), whose median lane_health prints (section 5.1)."""
    import probe  # noqa: PLC0415  (scripts/: the spelling of a check)
    from test_population import UnreadableTrx, red_cases  # noqa: PLC0415
    unjudged = rec.get("unjudged") or {}
    checks: list[str] = []
    # Ordered by assembly, then file name, as ordinal strings: a Path sorts case-insensitively on Windows and
    # case-sensitively on Linux, and the checks' order (cut at MAX_CHECKS) must be one on both hosts.
    trxs = run.glob("*.trx") if run is not None and run.is_dir() else []
    for trx in sorted(trxs, key=lambda p: (p.stem.removeprefix("preflight-"), p.name)):
        asm = trx.stem.removeprefix("preflight-")
        try:
            checks += [probe.check_of(asm, c) for c in sorted(red_cases([trx])) if c]
        except UnreadableTrx:
            continue
    for red in rec.get("audit_reds") or []:
        name, _, state = str(red).rpartition(" ")
        if name and state in ("RED", "HANG"):
            checks.append(probe.audit_check(name))
    findings = [ln.strip() for ln in str(rec.get("line") or "").splitlines()[1:] if ln[:1].isspace() and ln.strip()]
    return {"failed": [str(r) for r in rec.get("reasons") or []][:20], "findings": findings[:MAX_CHECKS],
            "unjudged": sorted(str(k) for k in unjudged)[:20] if isinstance(unjudged, dict) else [str(u) for u in unjudged][:20],
            "checks": list(dict.fromkeys(checks))[:MAX_CHECKS],
            "drift_stage_s": (rec.get("timings") or {}).get("drift_stage_s")}


def gate_outcome(g: dict[str, Any], now: float) -> tuple[str, str, dict[str, Any]]:
    """The train's gate, read back from the gate's own records: RUNNING while the worktree's gate lock is held or the
    launch is young or its launcher lives; then this launch's newest record at the gated head, or NONE; with the
    record's `gate_checks`, its run, its host's reading (`host_reading`) and, of a GREEN, the cases and hosts it
    observed and passed after a carried run could not judge them (`again`, the record's `observed_again`)."""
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
        checks: dict[str, Any] = {**gate_checks(rec, run), "run": run.name, "host": host_reading(rec)}
        if reading == gate_verdict.GREEN_READING:
            again = rec.get("observed_again")
            checks["again"] = sorted({str(c) for cs in again.values() if isinstance(cs, list) for c in cs}) if isinstance(
                again, dict) else []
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


def host_reading(rec: dict[str, Any]) -> str:
    """A gate run's host, as its record read it (scripts/host_resources.py): the resources a signature named, or none,
    and the slot-held tree's peak commit."""
    exhausted = [str(r) for r in rec.get("exhausted") or []]
    peak = rec.get("peak_commit_bytes")
    return "; ".join([f"exhausted: {', '.join(exhausted)}" if exhausted else "no resource signature",
                      *([f"peak commit {peak / 2 ** 30:.1f} GiB"] if isinstance(peak, (int, float)) else [])])


def unfiled_flakes(cases: list[str], worktree: pathlib.Path) -> list[str]:
    """THE RELEASE RULE OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1): of `cases` (a GREEN gate's
    `observed_again`), those no open kb/Work defect names in `flaky_cases`, in the lane's register or the gated
    worktree's. Empty: the GREEN releases."""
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


def launch_detached_gate(worktree: str, log: pathlib.Path, lease: str | None) -> int:
    """GATE_COMMAND in `worktree`, a GATE_CLASS gate under the train's lease `lease` (its id in the gate's environment,
    worktree_lease.PRESENT_ENV: the gate nests its own lease over it, section 9.1), started detached (scripts/detached.py:
    it outlives the tick)."""
    from detached import spawn_detached  # noqa: PLC0415
    from pipeline import capacity  # noqa: PLC0415  (scripts/: the class variable the gate's ticket is read from)
    present = f"$env:{worktree_lease.PRESENT_ENV} = '{lease}'; " if lease else ""
    command = (f"$env:{capacity.CLASS_ENV} = '{GATE_CLASS}'; {present}& ./scripts/build-local.ps1 -Priority BelowNormal; "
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


def flake_filed(check: str, repo: pathlib.Path) -> bool:
    """Whether an open kb/Work defect names `check` (its case or audit name, the part after `::`), so a train that fails it
    the same way as an earlier flake is searched again (DESIGN-landing-pipeline.md section 4, step 5)."""
    import re  # noqa: PLC0415
    name = check.partition("::")[2] or check
    for note in sorted((repo / "kb" / "Work").glob("*.md")):
        text = note.read_text(encoding="utf-8", errors="replace")
        head = text.split("\n---", 1)[0]
        if name in text and re.search(r"^kind:\s*defect\b", head, re.M) and re.search(
                r"^status:\s*(open|in-progress|blocked)\b", head, re.M):
            return True
    return False


def tick_survey(cdir: pathlib.Path) -> tuple[list[dict[str, Any]] | None, str]:
    """The rows of the survey this account's landing tick wrote (`land_lane.view`, the reader of
    `land_lane.survey_path`): the tick writes it before it steps this lane, so they are the same tick's. (None, why) when
    there is none, it cannot be read (the view reads a file that is no JSON as none), or it is older than
    land_lane.SURVEY_MAX_AGE_MIN: then nobody knows which branch could join a lone branch's train, and its bound
    applies (`train.train_due`)."""
    import land_lane  # noqa: PLC0415  (it imports this module back, lazily: only the planner of a lone branch reads it)
    try:
        lane = land_lane.view(cdir)
        age = lane.survey_age_min()
    except (OSError, ValueError, TypeError) as exc:   # a file the view reads cannot be read; the survey's `at` is no time
        return None, f"the landing lane's survey is unreadable: {type(exc).__name__}: {exc}"
    if age is None:
        return None, "the landing lane has no survey it can read"
    if age > land_lane.SURVEY_MAX_AGE_MIN:
        return None, f"the landing lane's survey is {age:.0f} min old, over land_lane.SURVEY_MAX_AGE_MIN {land_lane.SURVEY_MAX_AGE_MIN}"
    if not isinstance(lane.rows, list) or not all(isinstance(r, dict) for r in lane.rows):
        return None, "the landing lane's survey holds rows that are no survey rows"
    return lane.rows, ""


def shares_unlanded(base: str, a: str, b: str, repo: pathlib.Path) -> bool:
    """Whether the commits `a` and `b` share a commit `base` lacks (`train.possible_partners`, rule 4): a merge base of the
    two that is no ancestor of the base. Two commits with no common ancestor share nothing. A question git cannot answer
    (a commit it does not know) is False: the row stays a possible partner and the lone branch's bound applies, so an
    unknown never shortens the wait."""
    rc, out = train.git("merge-base", "--all", a, b, cwd=repo)
    if rc != 0:
        return False
    return any(train.git("merge-base", "--is-ancestor", m, base, cwd=repo)[0] == 1 for m in out.split())


def real_effects(cdir: pathlib.Path, repo: pathlib.Path, say: Say) -> Effects:
    import measured_params  # noqa: PLC0415
    import probe as probe_mod  # noqa: PLC0415  (scripts/: the probe, started detached)
    import ready as ready_mod  # noqa: PLC0415  (the READY stamp, started detached)
    import reports as reports_mod  # noqa: PLC0415
    rdir = coord.reports_dir(str(cdir))
    account = owner.mine(cdir)
    worktrees = repo / ".claude" / "worktrees"
    probe_wt = lane_worktree(repo, "probe", account)

    def worktree_of(sid: str) -> pathlib.Path:
        return worktrees / f"{train.TRAIN_PREFIX}{sid}"

    def lease(worktree: str, holder: str, why: str) -> str | None:
        try:
            return worktree_lease.own(worktree, "train", holder, why, coord_dir=cdir).id
        except worktree_lease.NotLinked:
            return None

    def leased(wt: pathlib.Path, sid: str, why: str) -> worktree_lease.Lease:
        """The subject's lease of its worktree: resumed or taken where the worktree stands (worktree_lease.LeaseHeld:
        another holder's), minted where the build creates it born leased."""
        try:
            return worktree_lease.own(wt, "train", sid, why, coord_dir=cdir)
        except worktree_lease.NotLinked:
            return worktree_lease.mint("train", sid, why)

    def reps() -> list:
        return reports_mod.load_reports(rdir, cdir)

    def landed(branch: str) -> bool:
        """The one rule of nothing to land, in the repository `train.tip_of` reads."""
        return subject.landed(branch, train.REPO)

    def carried() -> set[str]:
        return set(lane_import.carried_by_trains(rdir, train.tip_of, landed))

    said: set[str] = set()

    def say_once(line: str) -> None:
        """One tick's effects say a branch kept off once (`offered`), however many of its steps read the lists."""
        if line not in said:
            said.add(line)
            say(line)

    def readiness() -> tuple[list[train.Ready], dict[str, str]]:
        """`train.ready_branches` over the reports now: the READY branches and the reports it refused, before the survey's
        test (`offered`) weighs any of them."""
        rs = reps()
        return train.ready_branches(rs, train.tip_of, landed, lane_import.carried_by_trains(rdir, train.tip_of, landed),
                                    accounts=owner.Accounts.read(cdir, rs, account))

    def ready() -> list[train.Ready]:
        got, refused = readiness()
        for line in foreign_skips(refused):
            say(line)
        return offered(got, cdir, say_once)

    def markable(branch: str, tip: str) -> bool:
        """Whether a red train that merged `tip` may turn `branch` back: it is a READY branch at that tip, and no hand
        integration carries it (the integration lands it, and a turned-back branch is no carried one). The rule of
        evidence's hold does not apply: a mark starts nothing, and the hold keeps the finisher job from starting."""
        import land_lane  # noqa: PLC0415  (it imports this module back, lazily)
        import landing_states  # noqa: PLC0415
        if branch in landing_states.integration_carried(land_lane.view(cdir).rows):
            return False
        return any(r.branch == branch and same_commit(r.tip, tip) for r in readiness()[0])

    def unstamped() -> list[train.Ready]:
        rs = reps()
        return offered(train.unstamped_branches(rs, train.tip_of, landed,
                                                lane_import.carried_by_trains(rdir, train.tip_of, landed),
                                                accounts=owner.Accounts.read(cdir, rs, account)), cdir, say_once)

    def stamp(req: dict[str, Any], answer: pathlib.Path) -> int:
        """The lane's stamp of one report (ready.py's lane form, detached): in the report's own worktree, else in the
        account's stamp worktree, where its base control runs too, its answers kept in the lane's CONTROLS."""
        return ready_mod.launch(pathlib.Path(req["report"]), answer, lane_worktree(repo, "stamp", account),
                                lane_dir(cdir, account) / CONTROLS)

    def select(chosen: list[train.Ready], n: int) -> train.Selection:
        _, base = train.git("rev-parse", "origin/main")
        return train.select(chosen, n, base, train.merge_in_memory)

    def members_of(branches: list[list[str]]) -> list[train.Ready]:
        return [train.Ready(b, rep, tip, account) for b, tip in branches
                if (rep := train.newest_by_branch(reps()).get(b)) is not None]

    def build(sid: str, branches: list[list[str]], base: str) -> dict[str, Any]:
        """The subject built under its worktree's lease, which reaches the journal only through the answer
        (`ensure_built`): a build that ends any other way (a TrainError, or anything else it raises) gives the lease
        back, so a train parked on its faults leaves no lock behind."""
        wt = worktree_of(sid)
        why = f"the train lane's build of {sid}"
        held = leased(wt, sid, why)
        built: dict[str, Any] | None = None
        try:
            if (done := train.adopt(sid, wt, rdir, members_of(branches))) is not None:
                branch, merged, dropped = done
            else:
                members = train.resolve_members([(b, tip) for b, tip in branches], reps(), account, train.tip_of)
                wave = max(m.report.wave for m in members)
                k = 1 + sum(1 for _ in rdir.glob(f"w{wave}t*-report.md*"))
                branch, merged, dropped = train.build(members, sid, wt, wave, k, rdir, base=base, lock=held.reason())
            _, head = train.git("rev-parse", "HEAD", cwd=wt)
            built = {"branch": branch, "worktree": str(wt), "head": head, "base": base,
                     "merged": [m.branch for m in merged], "dropped": dropped, "lease": leased(wt, sid, why).id}
        finally:
            if built is None:
                train.unlease_own(wt, sid)   # a build that did not end built holds nothing (NOT_BUILT, or a fault)
        return built

    def mark(branch: str, heading: str, why: str) -> None:
        rep = train.newest_by_branch(reports_mod.load_reports(rdir, None)).get(branch)
        if rep is None:
            raise train.TrainError(train.TrainError.MISSING, f"{branch}: no report to mark")
        train.mark_red(rep, why, heading)

    def notify(subject: str, body: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox, one message per subject)
        land_lane.notify_account(cdir, subject, body, str(lane_dir(cdir, account) / ts.JOURNALS), say,
                                owner_lane=account)

    def build_control(sid: str, base: str) -> dict[str, Any]:
        """The base's own worktree for its whole-population gate (section 4 step 4): detached at `base`, no report, no
        member, born leased to the control; an ensure (a worktree already at `base` is adopted under its lease)."""
        wt = worktree_of(sid)
        why = f"the train lane's control of {sid}"
        held = leased(wt, sid, why)
        built: dict[str, Any] | None = None
        try:
            if not (wt / ".git").exists():
                rc, out = train.git("worktree", "add", "--detach", "--lock", "--reason", held.reason(), str(wt), base)
                if rc:
                    raise train.TrainError(train.TrainError.GIT, f"git worktree add {wt} at {base[:12]} failed: {out}")
            _, head = train.git("rev-parse", "HEAD", cwd=wt)
            if not same_commit(head, base):
                raise train.TrainError(train.TrainError.GIT, f"{wt} holds {head[:12]}, not the base {base[:12]}")
            built = {"branch": None, "worktree": str(wt), "head": head, "base": base, "merged": [], "dropped": {},
                     "lease": leased(wt, sid, why).id}
        finally:
            if built is None:
                train.unlease_own(wt, sid)   # as `build`: however the control's build ends unbuilt
        return built

    def main_head() -> str:
        _, head = train.git("rev-parse", "origin/main")
        return head

    def on_main(commit: str) -> bool:
        return subject.nothing_to_land(commit, repo) is not None

    def record_built(tid: str, n: int, built: dict[str, Any]) -> None:
        merged = [m for m in members_of([[b, ""] for b in built["merged"]])]
        train.record_built(cdir, tid, n, merged, built["dropped"])

    return Effects(
        ready=ready, markable=markable, carried=carried,
        size=lambda: measured_params.train_n(coord.rules()["train"], measured_params.read(cdir / measured_params.TRAIN_FILE)),
        docs_only=train.branch_docs_only, select=select, build=build, record_built=record_built,
        launch=launch_detached_gate, gate_since=gate_since, outcome=gate_outcome, hang=gate_hangs,
        unfiled=lambda cases, wt: unfiled_flakes(cases, pathlib.Path(wt)),
        release=lambda sid: train.release_train(sid, rdir).name,
        shelve=lambda sid, why: (train.shelve_train(sid, why, rdir), None)[1],
        mark=mark,
        record=lambda tid, outcome, gates: (train.record_outcome(cdir, tid, outcome, gates, rdir), None)[1],
        notify=notify, lane_fault_closed=lambda key: lane_fault_closed(key, repo),
        probe=lambda req, answer: probe_mod.launch(probe_wt, req, answer),
        probe_answer=lambda p, now: probe_mod.answer(p), build_control=build_control, main_head=main_head,
        on_main=on_main, flake_filed=lambda check: flake_filed(check, repo), changed=train._changed_since,
        survey=lambda: tick_survey(cdir), shares=lambda base, a, b: shares_unlanded(base, a, b, repo), lease=lease,
        unlease=lambda wt, lease_id: worktree_lease.surrender(wt, lease_id), probe_worktree=str(probe_wt),
        unstamped=unstamped, stamp=stamp, stamp_answer=ready_mod.answer, account=account)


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
    """`step` with the loop's effects: what `land_lane.tick` calls, inside its tick lock. Takes no lock itself: a caller
    holds the landing lane's (`hand_step` for the verb)."""
    fx = real_effects(cdir, repo, say)
    adopt_cycle(cdir, fx.account, fx.now(), say)
    step(cdir, fx, say)


def hand_step(cdir: pathlib.Path, repo: pathlib.Path, say: Say, *, clock: Callable[[], float] = time.monotonic,
              sleep: Callable[[float], None] = time.sleep) -> int:
    """THE VERB `step`: `real_step` by hand, a taker of the landing lane's tick lock as every tick is
    (DESIGN-landing-pipeline.md section 9.3), so a journal has one writer at a time (section 7.1). It obeys the stops a
    tick obeys, read by the tick's own reader (`land_lane.stop_reason`): before it takes the lock, so a stop that stands
    costs no lock, and again inside it, for one written while it waited. A stop is said with its file and the step ends 1
    having written nothing. The lock comes by `land_lane.take_tick_lock`, the one take of every tick: at once, or after
    waiting for its holder up to the bound; a wait that runs out says who holds the lock and ends 1 with nothing written
    and nothing started. A step that acts journals one hand event first (`lane_health.hand_event`, as every lane verb
    run by hand does); a refused one journals none. -> the exit status: 0 stepped, 1 not."""
    import land_lane  # noqa: PLC0415  (land_lane imports this module the same way: the cycle is broken at the call)

    def stopped() -> bool:
        stood = land_lane.stop_reason(cdir)
        if stood:
            say(f"train lane: {stood}: nothing done (a step by hand obeys the stops a tick does)")
        return bool(stood)
    if stopped():
        return 1
    lock = land_lane.take_tick_lock(land_lane.lane_dir(cdir) / land_lane.TICK_LOCK,
                                    f"train_lane.py step (pid {os.getpid()}, {land_lane.now_utc():%Y-%m-%d %H:%M:%S}Z)",
                                    "train lane", say, clock=clock, sleep=sleep)
    if lock is None:
        return 1
    with lock:
        if stopped():
            return 1
        import lane_health  # noqa: PLC0415  (lane_health imports this module: the cycle is broken at the call)
        lane_health.hand_event(cdir, "train_lane.py step")
        real_step(cdir, repo, say)
    return 0


def real_observe(cdir: pathlib.Path, repo: pathlib.Path, why: str, say: Say) -> None:
    """`observe` with the loop's effects: what `land_lane.tick` calls in a tick in which the driver does not act."""
    observe(cdir, real_effects(cdir, repo, say), why, say)


def status(cdir: pathlib.Path, say: Say) -> int:
    account = owner.mine(cdir)
    lane = lane_dir(cdir, account)
    st = ts.open_train(lane)
    say(f"train lane ({account}): " + ("no open train" if st is None else
                                       f"train {st.train} {st.phase} ({st.subject}; {len(st.members)} member(s), "
                                       f"{st.bisect_gates} bisect gate(s), {st.faults} fault(s) in a row)"))
    if why := hold_why(coord.read_json(lane / HOLD, None), time.time()):
        say(f"train lane: {why}")
    for past in ts.history(lane)[-10:]:
        say(f"  {past.train}: {past.phase} {past.outcome or ''} ({len(past.members)} member(s))")
    for branch, stamp in sorted(ts.stamps(lane).items()):
        if stamp.phase in (ts.STAMPING, ts.PARKED):
            say(f"  stamp of {branch} at {stamp.head[:12]}: {stamp.phase} (try {stamp.tries} of {STAMP_TRIES})"
                + (f": {(stamp.parked or {}).get('why')}" if stamp.phase == ts.PARKED else ""))
    if st is not None:
        for ev in ts.read(ts.journal_path(lane, st.train))[-10:]:
            say(f"  {json.dumps(ev)}")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    sub = ap.add_subparsers(dest="verb", required=True)
    sub.add_parser("step", help="one tick of the train lane (every landing-lane tick runs it), inside the landing lane's "
                                "tick lock: it obeys the stops a tick does, waits for the lock, and exits 1 doing nothing "
                                "when a stop stands or the lock's holder keeps it")
    sub.add_parser("status", help="the open train, the hold and the last trains (reads only)")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "status":
        return status(cdir, print)
    return hand_step(cdir, a.repo.resolve(), print)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
