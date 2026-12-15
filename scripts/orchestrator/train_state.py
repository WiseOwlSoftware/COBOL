#!/usr/bin/env python3
"""train_state.py — THE TRAIN'S JOURNAL AND ITS FOLD (docs/rearchitecture/DESIGN-landing-pipeline.md sections 7.1 to 7.3).

A train's state is one append-only journal, `<coord>/train-lane/<account>/trains/<train id>.jsonl`, with one writer at a
time: whoever holds the landing lane's tick lock (train_lane.py: the account's landing driver in its tick, or the verb
`step` run by hand). Each line is one event with a sequence number; a torn last line (a writer killed mid-write) is
ignored. The state is the fold of the journal (`fold`): there is no second file beside it to tear. The lane's own events that belong to no train (a branch waiting on a member, a fault
of the planner) go to `<coord>/train-lane/<account>/lane.jsonl`. THE JOURNAL OF UNOBSERVED CASES (`unobserved_events`,
DESIGN-landing-pipeline.md section 3.1) is every account's `unobserved` events, read here, so `work.py check` reads it
with no lane code.

THE PHASES (section 7.2), each entered by an event; train_lane.STEPS names the step that leaves each:
  PLANNED   `planned` (the members and the tips `select` merged, the base), or `bisect` (a subset of a red train)
  NOT_BUILT `build-failed`: the build refused (a typed TrainError); the train ends, held unless the base merely moved
  BUILT     `built`
  GATING    `gate-launched`
  GREEN     `gate-read` GREEN; `unobserved` keeps it there, the evidence of each case a carried run could not judge
            (DESIGN-landing-pipeline.md section 3.1), until a defect names each and the release is made
  RED       `gate-read` RED; `shelved` keeps it there with its report shelved; `probe` (a probe's answers) and
            `control` (the base's whole-population gate read) return the search to it
  PROBING   `probe-launched`: a probe of the failed checks runs (section 4)
  UNJUDGED  `gate-read` NONE or HUNG (no verdict about the subject: a hang of the train, a half or the base's control
            is a sample, never a test red and never MAIN RED)
  RELEASED  `released`
  LOCATED   `located`: the search ended (members named, MAIN RED, a flake, or nobody)
  HELD      `held`: the gate's hold (`until`), gated again from try 1 once it ends; or `held` with `cause` OBSERVE, the
            driver observing (section 9.2): the phase under the hold (`under`) is kept, moved only by what the
            observing tick reads back (`gate-read`, `probe`), and `hold-ended`, journaled by the first acting tick,
            returns the train to it. No deadline runs while a train is HELD
  PARKED    `parked`: terminal; FAULT_MAX faults in one phase
  FINISHED  `finished`: terminal
A `fault` changes no phase: it counts. `marked`, `notified`, `flake` and `unobserved` record an effect done, so a
repeated step skips it. THE LEASES (DESIGN-landing-pipeline.md section 9.1): `leased` (a worktree's lease the train
holds, its id), `unleased` (given back, or gone with its worktree) and `lease-refused` (another holder's live lease
refused the take; the train waits on it, and the same refusal is journaled once) enter no phase either, and end no
hold. A DEADLINE COUNTS ONLY TICKS IN WHICH THE DRIVER ACTS (section 7.2): an OBSERVE hold and its end
count no fault and end no run of faults, and the time a train spends under one is no time in its phase
(`State.acting_s`).

THE STAMP JOURNALS (section 5.2), one per branch whose READY report the lane stamps, use the same `read` and `append`; a
round's phases: STAMPING `stamping` (a stamp started), STAMPED `stamped-by-lane`, STAMP_RED `stamp-red` (the branch's
red), STAMP_REFUSED `stamp-refused`, STAMP_DIED `stamp-died` (it ended with no answer), PARKED `parked` (`fold_stamp`).
A RETIRED answer (`stamp-unattributed`) is read and never written: it reopens its round.
"""
from __future__ import annotations

import dataclasses
import json
import pathlib
import sys
import time
import urllib.parse
from typing import Any, Iterable

sys.path.append(str(pathlib.Path(__file__).resolve().parents[1]))  # scripts/, for detached
from detached import open_shared_text  # noqa: E402  (THE one opener of a file several processes append to)

#: The coordination directory's train lane: one directory per account lane, each holding its JOURNALS and LANE_JOURNAL.
LANES = "train-lane"
JOURNALS = "trains"
LANE_JOURNAL = "lane.jsonl"

PLANNED, NOT_BUILT, BUILT, GATING, GREEN, RED, PROBING, UNJUDGED, RELEASED, LOCATED, HELD, PARKED, FINISHED = (
    "PLANNED", "NOT_BUILT", "BUILT", "GATING", "GREEN", "RED", "PROBING", "UNJUDGED", "RELEASED", "LOCATED", "HELD",
    "PARKED", "FINISHED")
PHASES = (PLANNED, NOT_BUILT, BUILT, GATING, GREEN, RED, PROBING, UNJUDGED, RELEASED, LOCATED, HELD, PARKED, FINISHED)
TERMINAL = (PARKED, FINISHED)

#: The event that enters each phase it names (`gate-read` enters GREEN, RED or UNJUDGED by its class).
ENTERS = {"planned": PLANNED, "bisect": PLANNED, "build-failed": NOT_BUILT, "built": BUILT, "gate-launched": GATING,
          "released": RELEASED, "located": LOCATED, "held": HELD, "parked": PARKED, "finished": FINISHED,
          "probe-launched": PROBING, "probe": RED, "control": RED}
#: The gate-read classes and the phase each enters.
READ_PHASE = {"GREEN": GREEN, "RED": RED, "HUNG": UNJUDGED, "NONE": UNJUDGED}
#: Events that record an effect done inside a phase, entering none.
WITHIN = ("shelved", "marked", "notified", "fault", "flake", "unobserved", "leased", "unleased", "lease-refused")
#: The cause of a `held` event that the driver's mode makes (section 9.2): the driver observes (a stop, the quota line,
#: no supervisor), so the lane reads and starts nothing. Its end is `hold-ended`, journaled when the driver acts again.
OBSERVE = "observe"
HOLD_ENDED = "hold-ended"
#: THE STAMP JOURNALS (DESIGN-landing-pipeline.md section 5.2): one per branch whose READY report the train lane stamps,
#: `<coord>/train-lane/<account>/stamps/<branch, quoted>.jsonl`, written and read as a train's journal is (`append`,
#: `read`), the stamps' answer files beside it. Every event names the branch tip's whole sha (train_lane writes the tip
#: lane_import.readiness proved the report's HEAD names, never the report's spelling of it); an event naming another sha
#: starts a new ROUND, and the branch's stamp state is the fold of its newest round (`fold_stamp`). `marked`,
#: `notified`, `parked` and `fault` mean there what they mean in a train's journal.
STAMPS = "stamps"
STAMPING, STAMPED, STAMP_RED, STAMP_REFUSED, STAMP_DIED = (
    "STAMPING", "STAMPED", "STAMP_RED", "STAMP_REFUSED", "STAMP_DIED")
#: The events that read a stamp's answer back (or its death), each entering its phase.
STAMP_ANSWERS = {"stamped-by-lane": STAMPED, "stamp-red": STAMP_RED, "stamp-refused": STAMP_REFUSED,
                 "stamp-died": STAMP_DIED}
#: The event that enters each phase of a round: a stamp started, then its answer read back (or its death).
STAMP_ENTERS = {"stamping": STAMPING, **STAMP_ANSWERS, "parked": PARKED}
#: A RETIRED STAMP ANSWER, which no stamp gives any more and a journal may still hold: `stamp-unattributed`, a red no path
#: of the branch explained, which the lane parked with nothing decided. `read` accepts it and `append` refuses it; it
#: REOPENS its round (`fold_stamp`), so the next acting tick starts the round's next stamp and its base control decides
#: the red (DESIGN-landing-pipeline.md section 5.2).
RETIRED = ("stamp-unattributed",)
EVENTS = (*ENTERS, "gate-read", *WITHIN, HOLD_ENDED, *(e for e in STAMP_ENTERS if e not in ENTERS))


def observe_hold(ev: dict[str, Any]) -> bool:
    """An OBSERVE hold's own event (`held` with cause OBSERVE, or `hold-ended`): it bounds ticks in which the driver did
    not act, and is none of the train's facts: no gate's hold, no fault and no end of a run of faults."""
    return ev.get("event") == HOLD_ENDED or (ev.get("event") == "held" and ev.get("cause") == OBSERVE)


class JournalError(ValueError):
    """A journal line that is not an event, anywhere but the last line (which a killed writer may have torn)."""


def now_iso(t: float) -> str:
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(t))


def stamp_time(train: str) -> float:
    """The UTC time a train id names (its build second; a subset's suffix is ignored)."""
    import calendar  # noqa: PLC0415
    return float(calendar.timegm(time.strptime(train.split("-")[0], "%Y%m%dT%H%M%SZ")))


def journal_dir(lane: pathlib.Path) -> pathlib.Path:
    return lane / JOURNALS


def journal_path(lane: pathlib.Path, train: str) -> pathlib.Path:
    return journal_dir(lane) / f"{train}.jsonl"


def read(path: pathlib.Path) -> list[dict[str, Any]]:
    """The events of a journal in order, a RETIRED one among them. A last line that does not parse is a torn write and is
    ignored; any other is a JournalError (the journal has one writer that writes whole lines)."""
    if not path.is_file():
        return []
    lines = path.read_text(encoding="utf-8").split("\n")
    while lines and not lines[-1].strip():
        lines.pop()
    out: list[dict[str, Any]] = []
    for i, line in enumerate(lines):
        try:
            ev = json.loads(line)
            if not isinstance(ev, dict) or ev.get("event") not in (*EVENTS, *RETIRED):
                raise ValueError(f"not an event: {line[:120]}")
        except ValueError as exc:
            if i == len(lines) - 1:
                break
            raise JournalError(f"{path}:{i + 1}: {exc}") from None
        out.append(ev)
    return out


def append(path: pathlib.Path, t: float, event: str, **fields: Any) -> dict[str, Any]:
    """Append one event (the next sequence number, its time) to the journal at `path`; -> the event. A torn last line is
    cut first, so the new event starts a line of its own. A RETIRED event is never written."""
    if event not in EVENTS:
        raise ValueError(f"{event!r} is not a journal event")
    events = read(path)
    if not events and not path.is_file():
        path.parent.mkdir(parents=True, exist_ok=True)
    elif not path.read_text(encoding="utf-8").endswith("\n"):
        # a torn last line (no newline: its writer was killed mid-line) is cut before the next event
        path.write_text("".join(json.dumps(e) + "\n" for e in events), encoding="utf-8", newline="\n")
    ev = {"seq": (events[-1]["seq"] + 1) if events else 1, "at": now_iso(t), "t": t, "event": event, **fields}
    with open_shared_text(path) as fh:
        fh.write(json.dumps(ev) + "\n")
    return ev


def lane_event(lane: pathlib.Path, t: float, event: str, **fields: Any) -> None:
    """One event of the lane that belongs to no train (lane.jsonl): `waits-on`, `stale`, `plan-fault`, `reshelve-fault`,
    `stamp-fault`, `adopted`, `main-red-cleared`, `main-red-moved`, `main-red-told`, `jobs-retired`."""
    lane.mkdir(parents=True, exist_ok=True)
    with open_shared_text(lane / LANE_JOURNAL) as fh:
        fh.write(json.dumps({"at": now_iso(t), "t": t, "event": event, **fields}) + "\n")


def lane_events(lane: pathlib.Path) -> list[dict[str, Any]]:
    path = lane / LANE_JOURNAL
    out = []
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            out.append(json.loads(line))
        except ValueError:
            continue
    return out


@dataclasses.dataclass
class State:
    """The fold of one train's journal (module doc)."""
    train: str
    phase: str = PLANNED
    members: list[list[str]] = dataclasses.field(default_factory=list)   # [[branch, tip]] as `select` chose them
    base: str = ""
    why: str = ""
    n: int = 0
    parent: str | None = None
    subject: str = ""                    # the train, or the bisection subset being built, gated and released
    subject_members: list[str] = dataclasses.field(default_factory=list)
    built: dict[str, Any] | None = None
    gate: dict[str, Any] | None = None
    read: dict[str, Any] | None = None
    bisect: dict[str, Any] | None = None
    bisect_gates: int = 0
    located: dict[str, Any] | None = None
    train_built: dict[str, Any] | None = None   # the train's own `built` (a subset's never overwrites it)
    red_read: dict[str, Any] | None = None      # the train's own RED `gate-read`: the search's failed checks
    lost_reads: list[dict[str, Any]] = dataclasses.field(default_factory=list)   # the subject's UNJUDGED `gate-read`s
    unobserved: dict[str, dict[str, Any]] = dataclasses.field(default_factory=dict)   # case -> its `unobserved`, this read
    probe: dict[str, Any] | None = None         # the probe in flight (`probe-launched`)
    probes: list[dict[str, Any]] = dataclasses.field(default_factory=list)   # each probe's answers, in order
    control: dict[str, Any] | None = None       # the base's whole-population gate, read (`control`)
    flake: list[str] | None = None              # the checks journaled `flake`
    held_until: float | None = None
    failed: dict[str, Any] | None = None
    shelved: set[str] = dataclasses.field(default_factory=set)
    released: set[str] = dataclasses.field(default_factory=set)
    released_members: set[str] = dataclasses.field(default_factory=set)   # the members a released subset carries
    remainder: dict[str, Any] | None = None     # the remainder train `finished` names ({train, members})
    marked: set[str] = dataclasses.field(default_factory=set)
    notified: set[str] = dataclasses.field(default_factory=set)
    faults: int = 0                      # faults in a row in this phase
    last_fault: dict[str, Any] | None = None
    entered: float = 0.0                 # the time of the event that entered the phase
    held_s: float = 0.0                  # the seconds of OBSERVE holds inside the phase (no time in it: `acting_s`)
    hold: dict[str, Any] | None = None   # the OBSERVE hold that holds the train now: {cause, why, since}
    under: dict[str, Any] | None = None  # the phase that hold keeps, and its `entered` and `held_s`
    outcome: str | None = None
    parked: dict[str, Any] | None = None
    events: int = 0
    leases: dict[str, str] = dataclasses.field(default_factory=dict)   # worktree -> the id of the lease the train holds
    refused: str | None = None           # the standing refusal of a take (`lease-refused`), until a lease is taken
    fixes: dict[str, Any] | None = None  # the MAIN RED record whose fix this train carries alone (`planned`'s `fixes`)

    @property
    def terminal(self) -> bool:
        return self.phase in TERMINAL

    @property
    def gate_launches(self) -> int:
        return int((self.gate or {}).get("try") or 0)

    @property
    def held_phase(self) -> str:
        """The phase the train is in under an OBSERVE hold, or its phase when none holds it."""
        return str(self.under["phase"]) if self.hold is not None and self.under is not None else self.phase

    @property
    def held_entered(self) -> float:
        """When the phase under an OBSERVE hold was entered (`held_phase`), or its phase when none holds the train."""
        return float(self.under["entered"]) if self.hold is not None and self.under is not None else self.entered

    def acting_s(self, now: float) -> float:
        """The seconds the train has spent in its phase in ticks in which the driver acts (section 7.2: every deadline
        counts only those): the time since the phase was entered less every OBSERVE hold inside it. Under an OBSERVE
        hold, the phase under it, as it stood when the hold began."""
        if self.hold is not None and self.under is not None:
            return max(0.0, float(self.hold["since"]) - float(self.under["entered"]) - float(self.under["held_s"]))
        return max(0.0, now - self.entered - self.held_s)


def fold(events: Iterable[dict[str, Any]]) -> State | None:
    """The state a journal's events make (module doc); None for a journal with no `planned` event."""
    st: State | None = None
    for ev in events:
        kind = ev["event"]
        if kind == "planned":
            st = State(train=ev["train"], members=[list(m) for m in ev["members"]], base=ev.get("base", ""),
                       why=ev.get("why", ""), n=int(ev.get("n") or 0), parent=ev.get("parent"), subject=ev["train"],
                       subject_members=[m[0] for m in ev["members"]], fixes=ev.get("fixes"))
        if st is None:
            continue
        st.events += 1
        t = float(ev.get("t") or 0)
        if kind == "held" and ev.get("cause") == OBSERVE:
            # the driver observes: the train is HELD over the phase it is in; a second one inside a hold is the same hold.
            # It counts no fault and ends no run of faults (module doc)
            if st.hold is None and st.phase not in TERMINAL:
                st.hold = {"cause": OBSERVE, "why": ev.get("why"), "since": t}
                st.under = {"phase": st.phase, "entered": st.entered, "held_s": st.held_s}
                st.phase, st.entered = HELD, t
            continue
        if kind == HOLD_ENDED:
            # the driver acts again: the train is back in the phase under the hold, which counted no time while it held
            if st.hold is not None and st.under is not None:
                u, since = st.under, float(st.hold["since"])
                st.phase, st.entered = str(u["phase"]), float(u["entered"])
                st.held_s = float(u["held_s"]) + max(0.0, t - max(since, st.entered))
                st.hold = st.under = None
            continue
        if kind == "bisect":
            st.bisect = ev["state"]
            st.bisect_gates = int(ev.get("gate_no") or st.bisect_gates + 1)
            st.subject, st.subject_members = ev["subset"], list(ev["ask"])
            st.built = st.gate = st.read = None
            st.lost_reads = []
        elif kind == "built":
            st.built = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")}
            if ev.get("subject") == st.train:
                st.train_built = st.built
        elif kind == "build-failed":
            st.failed = {"kind": ev.get("kind"), "why": ev.get("why")}
        elif kind == "gate-launched":
            st.gate = {k: v for k, v in ev.items() if k not in ("seq", "at", "event")}
            st.held_until = None
        elif kind == "gate-read":
            st.read = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")}
            st.unobserved = {}
            if ev.get("subject") == st.train and ev.get("class") == "RED":
                st.red_read = st.read
            if READ_PHASE.get(str(ev.get("class"))) == UNJUDGED:
                st.lost_reads.append(st.read)
        elif kind == "probe-launched":
            st.probe = {k: v for k, v in ev.items() if k not in ("seq", "at", "event")}
        elif kind == "probe":
            st.probes.append({k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")})
            st.probe = None
        elif kind == "control":
            # the base's gate answered: the search goes on over the train itself
            st.control = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")}
            st.bisect, st.subject, st.subject_members = None, st.train, [m[0] for m in st.members]
            st.built, st.read, st.gate = st.train_built, st.red_read, None
            st.lost_reads = []
        elif kind == "flake":
            st.flake = list(ev.get("checks") or [])
        elif kind == "released":
            st.released.add(ev["subject"])
            st.released_members |= set(st.subject_members)
        elif kind == "shelved":
            st.shelved.add(ev["subject"])
        elif kind == "located":
            st.located = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")}
        elif kind == "marked":
            st.marked.add(ev["branch"])
        elif kind == "notified":
            st.notified.add(ev["key"])
        elif kind == "unobserved":
            st.unobserved[str(ev.get("case"))] = {k: v for k, v in ev.items() if k not in ("seq", "at", "event")}
        elif kind == "held":
            st.held_until = float(ev["until"])
        elif kind == "parked":
            st.parked = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event")}
        elif kind == "finished":
            st.outcome = ev.get("outcome")
            st.remainder = ev.get("remainder")
        elif kind == "leased":
            st.leases[str(ev["worktree"])] = str(ev["lease"])
            st.refused = None
        elif kind == "unleased":
            st.leases.pop(str(ev["worktree"]), None)
        elif kind == "lease-refused":
            st.refused = str(ev.get("text"))
        phase = READ_PHASE.get(str(ev.get("class"))) if kind == "gate-read" else ENTERS.get(kind)
        if kind == "fault":
            st.faults += 1
            st.last_fault = {k: ev.get(k) for k in ("phase", "type", "text")}
        else:
            st.faults, st.last_fault = 0, None
        if phase is not None:
            if st.hold is not None and st.under is not None and phase not in TERMINAL:
                # read back under an OBSERVE hold (a gate or a probe that ended): the phase under the hold moves
                st.under = {"phase": phase, "entered": t, "held_s": 0.0}
            else:
                st.phase, st.entered, st.held_s = phase, t, 0.0
                if phase in TERMINAL:
                    st.hold = st.under = None
    return st


def journals(lane: pathlib.Path) -> list[pathlib.Path]:
    """Every train journal of the lane, oldest train first (a train id is its UTC build time)."""
    d = journal_dir(lane)
    return sorted(d.glob("*.jsonl")) if d.is_dir() else []


def unobserved_events(cdir: pathlib.Path) -> list[tuple[pathlib.Path, dict[str, Any], dict[str, Any]]]:
    """THE JOURNAL OF UNOBSERVED CASES (DESIGN-landing-pipeline.md section 3.1): every `unobserved` event of every
    account lane's train journals under the coordination directory `cdir`, each as (its journal, the event, its train's
    `planned` event: the base and the members' tips its gates ran on), oldest train first. The train journals are the
    record; no second file copies it. A journal line that is not an event raises JournalError."""
    root = cdir / LANES
    lanes = sorted(p for p in root.iterdir() if p.is_dir()) if root.is_dir() else []
    out: list[tuple[pathlib.Path, dict[str, Any], dict[str, Any]]] = []
    for path in sorted((p for lane in lanes for p in journals(lane)), key=lambda p: p.name):
        events = read(path)
        planned = next((e for e in events if e["event"] == "planned"), {})
        out += [(path, e, planned) for e in events if e["event"] == "unobserved"]
    return out


def unobserved_line(ev: dict[str, Any]) -> str:
    """One `unobserved` event in words: the case, the runs that could not judge it and the one that passed it, each with
    its host's reading, and the members (what the lane's notice, lane_health and `work.py check` print)."""
    def run(e: dict[str, Any]) -> str:
        return str(e.get("run") or e.get("detail") or "a run") + (f" ({e['host']})" if e.get("host") else "")
    lost = ", ".join(run(e) for e in ev.get("lost") or []) or "an earlier run"
    return (f"{ev.get('case')}: not judged in {lost}; observed and passed in {run(ev.get('observed') or {})}; members "
            f"{', '.join(ev.get('members') or []) or 'none'}")


def open_train(lane: pathlib.Path) -> State | None:
    """The account's one open train: the newest journal whose fold is not terminal, or None."""
    for path in reversed(journals(lane)):
        st = fold(read(path))
        if st is not None and not st.terminal:
            return st
    return None


def history(lane: pathlib.Path) -> list[State]:
    """Every train of the lane, folded, oldest first: what `status`, lane_health and the measurement read."""
    return [st for p in journals(lane) if (st := fold(read(p))) is not None]


def twice_parked(states: Iterable[State]) -> dict[str, str]:
    """{member: its lane fault key} for each member parked twice at the same phase with the same error type (section
    7.3): a lane defect stops the line for those members, not for the others. The key is `<phase>:<error type>`."""
    seen: dict[tuple[str, str], int] = {}
    for st in states:
        if st.phase != PARKED or not st.parked:
            continue
        key = f"{st.parked.get('phase')}:{st.parked.get('type')}"
        for branch, _ in st.members:
            seen[(branch, key)] = seen.get((branch, key), 0) + 1
    return {branch: key for (branch, key), k in seen.items() if k >= 2}


def flaked(states: Iterable[State]) -> set[str]:
    """Every check a train of the lane journaled `flake` (DESIGN-landing-pipeline.md section 4, step 5): a later train
    that fails only these is searched again only once an open kb/Work defect names each one."""
    return {c for st in states for c in st.flake or []}


# ── the stamp journals ─────────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass
class Stamp:
    """The fold of a branch's stamp journal: its newest ROUND, the lane's stamp of one READY report at one HEAD."""
    branch: str
    head: str
    phase: str = ""                              # "" until the round's first `stamping`
    report: str = ""                             # the report the stamps of the round stamp
    stamp: dict[str, Any] | None = None          # the newest stamp started: {pid, answer, try, launched, report}
    tries: int = 0                               # the stamps the round started
    answer: dict[str, Any] | None = None         # the newest stamp's answer, read back (or its death)
    marked: bool = False                         # its report turned SPLIT under the stamp's red (or skipped)
    notified: set[str] = dataclasses.field(default_factory=set)
    faults: int = 0                              # faults in a row
    last_fault: dict[str, Any] | None = None
    entered: float = 0.0                         # the time of the event that entered the phase
    parked: dict[str, Any] | None = None


def stamp_slug(branch: str) -> str:
    """A branch name as one file name (its stamp journal's, its answers')."""
    return urllib.parse.quote(branch, safe="")


def stamp_path(lane: pathlib.Path, branch: str) -> pathlib.Path:
    return lane / STAMPS / f"{stamp_slug(branch)}.jsonl"


def fold_stamp(branch: str, events: Iterable[dict[str, Any]]) -> Stamp | None:
    """The branch's newest round (`Stamp`), folded from its stamp journal; None for a journal with no event. A round is
    the events that carry one head, the tip's whole sha the lane wrote into `stamping` and copied into each later event,
    so plain equality tells one round from the next. A RETIRED answer REOPENS the round: it keeps its report and the
    stamps it started (`tries`, so the next is numbered after them) and enters no phase, and the park and notice the lane
    gave that answer are none of the reopened round's, up to its next `stamping`."""
    st: Stamp | None = None
    reopened = False
    for ev in events:
        kind, head = ev["event"], str(ev.get("head") or "")
        if st is None or (head and head != st.head):
            st, reopened = Stamp(branch=branch, head=head), False
        if kind in RETIRED:
            st, reopened = Stamp(branch=branch, head=st.head, report=st.report, tries=st.tries), True
            continue
        if reopened and kind in ("parked", "notified"):
            continue
        reopened = reopened and kind != "stamping"
        if kind == "stamping":
            st.stamp = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event", "head")}
            st.tries = int(ev.get("try") or st.tries + 1)
            st.report = str(ev.get("report") or st.report)
        elif kind in STAMP_ANSWERS:
            st.answer = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event", "head")}
        elif kind == "marked":
            st.marked = True
        elif kind == "notified":
            st.notified.add(ev["key"])
        elif kind == "parked":
            st.parked = {k: v for k, v in ev.items() if k not in ("seq", "at", "t", "event", "head")}
        if kind == "fault":
            st.faults += 1
            st.last_fault = {k: ev.get(k) for k in ("phase", "type", "text")}
        else:
            st.faults, st.last_fault = 0, None
        if (phase := STAMP_ENTERS.get(kind)) is not None:
            st.phase, st.entered = phase, float(ev.get("t") or 0)
    return st


def stamp_journals(lane: pathlib.Path) -> dict[str, pathlib.Path]:
    """{branch: its stamp journal} for every branch the lane has stamped."""
    d = lane / STAMPS
    return ({urllib.parse.unquote(p.name.removesuffix(".jsonl")): p for p in sorted(d.glob("*.jsonl"))}
            if d.is_dir() else {})


def stamps(lane: pathlib.Path) -> dict[str, Stamp]:
    """{branch: its newest round}: what the lane's stamp steps, `status` and lane_health read."""
    return {b: st for b, p in stamp_journals(lane).items() if (st := fold_stamp(b, read(p))) is not None}
