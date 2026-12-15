#!/usr/bin/env python3
"""lane_health.py — THE LANES' HEALTH LINE (docs/rearchitecture/DESIGN-landing-pipeline.md section 10).

    python scripts/orchestrator/lane_health.py            # one line per account; the session probe prints it as `lanes  :`
    python scripts/orchestrator/lane_health.py --json     # the figures

It reads the train lanes' journals (`<coord>/train-lane/<account>/trains/*.jsonl`, train_state.py), their stamp
journals (`stamps/*.jsonl`), the hand events (`<coord>/landing/hand.jsonl`, `hand_event`) and the landing driver's run
record, and prints for each account the last 7 days: trains planned, red, the red rate; gate-hours read back and those
not GREEN; faults in the last 24 hours (a train's own `fault` events and the planner's, `plan-fault` and
`reshelve-fault` of the lane journal, and the stamps'), parked trains, parked trains whose report is still unshelved
(a park whose shelve keeps failing), trains held twice by the gate's hold; the cases a gate observed only the second
time (`unobserved` events, DESIGN-landing-pipeline.md section 3.1); the longest an open train has sat in a phase that
is not a wait, in ticks in which the driver acted (`State.acting_s`); the open train an OBSERVE hold holds (section
9.2: the ticks in which the driver does not act for the lane), with the phase under the hold, how long and why, a plain
figure: no deadline runs and no fault counts while it holds, so it is never stalled, never a fault and never a hold of
the gate's, and it is a stop only as a subject of a lane nobody drives (THE DRIVER FIGURE); hand events in 24 hours;
the open bounces (a branch whose landing journal, `<coord>/landing/<branch slug>.jsonl`, ends in `bounced`: section
9.2), each with its age; the branches the lane is stamping and the stamps it parked; the driver as that lane sees it
(THE DRIVER FIGURE); and MAIN RED (`main-red.json`, train_lane.py: a check of a red train failed at its base alone, so
the lane plans no train but its fix's), with who has it (`jobs.main_red` over the jobs and the lane's survey: the
finisher job for `main`, its state and its age against its deadline, the turn-back rule's while a train or its stamp
has the fix turned back, or the account's when the record names no check or its job or the fix parked: section
4.1), and a release held for such a case (an open train the lane held in GREEN, its notice sent under
`train_lane.held_key`, until a defect names it, an OBSERVE hold over it included; printed with the case and its
evidence, `train_state.unobserved_line`), which always print ⛔.
Each figure has a threshold in `model_rules.json` `lane_health`; a figure past it prints the line with ⛔
and the subjects behind it. A lane inside every threshold prints one plain line. A lane has a line when it has a train
lane journal directory or a survey of its own (`land_lane.survey_path`), so a lane with work and no train still has one.

THE DRIVER FIGURE (section 9.4), per lane, from the landing driver's run record: ACT; OBSERVE with its cause and why
(the lane's plan in the record); or NOT RUNNING: no run record, a record whose process has ended (`coord.lock_held` on
its pid and start, never a probe of the driver's lock), a live driver that has written no record for longer than its
longest step, an idle wait and a hand-over together, or a driver that does not serve the lane. A driver that is not
running, or a lane that observes for any cause but a stop, prints ⛔ while ANY subject of that lane is not terminal: an
open train of its journals (one an OBSERVE hold holds among them), or a row of its own survey whose state landing_states
does not mark terminal, and beside a driver that is not running at all a stamp that runs (THE STAMPS: nobody reads it
back). A subject is one branch: a stamp that runs stands for its branch's survey row (it says more), so the stop counts
and names each branch once. A stop is a person's decision, so a lane stopped on purpose is no alarm. After the lanes'
lines, while the host's scheduled task is not registered, one more line says so with the one command that registers it
(landing_driver.task_line).

Two figures belong to flow_numbers.py, which owns them, and are asked of it at every print, never computed here and never
read from a file of this module's own shape: trains with no outcome per 100 built (`train_figures`, over the same window as
the line) and notes carried by two live branches (`kept_duplicates`: the last full reading of its duplicate work, with its
age on the line; a full reading is half a minute of git, so the line never takes one). A figure its owner cannot measure
prints UNMEASURED and the reason the owner gives, never a number.

THE TRAINS OLDER THAN THE JOURNALS. A window that reaches back past a lane's first journal holds trains only the lane's
retired record names (`history.jsonl` and their gate logs). They are trains of the window like any other: lane_measure.py,
which owns that reading, hands them over (`retired_trains`), and their count, their reds and their gate-hours join the
journals' figures, so the line never prints a lane that ran as a lane that did not. A train with a journal is read from
its journal alone.

THE STAMPS (section 5.2). The train lane stamps each READY report that has no stamp at its HEAD
(train_lane.ensure_stamps), one journal per branch (`<coord>/train-lane/<account>/stamps/*.jsonl`). A branch whose
stamp runs is counted `stamping`: it waits for its stamp as a train waits for its gate, so it is never stalled and
never a stop. A stamp the lane PARKED in the window (two stamps started at one HEAD and none left it stamped, or
FAULT_MAX faults) is a stop: ⛔ `stamp parked:` and the branch; a round a retired answer reopened (train_state.RETIRED)
reads as the lane's work again, no stop. A stamp that runs is a subject of the driver's stop
while the driver is not running at all (THE DRIVER FIGURE): nobody reads it back. A driver that observes does (section
9.2), so beside it a stamp that runs stays a plain figure. A stamp journal's `fault` events and the lane journal's
`stamp-fault` count among the faults of the 24 hours.

THE DRIFT STAGE (sections 5.1 and 10). The gate records the drift stage's wall time in its record's `timings`
(`drift_stage_s`, gate_legs.Legs.preflight, only when the stage ran), and the train lane's `gate-read` carries it
(train_lane.gate_checks). The line prints its median over the window's gates that ran the stage (`drift_stage`), ⛔ past
`drift_stage_min` with the gates past it, slowest first; a window with no such gate prints it UNMEASURED with the reason.

THE HAND EVENT. A lane verb run without the driver's `COBOL_LANE_ACTOR` in its environment (a hand `train.py build`,
`release` or `record`, `land_lane.py rearm` or `clear-halt`) appends one line to `<coord>/landing/hand.jsonl`
(`hand_event`): the lanes count what an operator did for them. A hand take of a worktree's lease is one too
(scripts/pipeline/worktree_lease.py writes it there, its time in `at`).

THE PULL REQUEST OF A TRAIN THAT IS OVER. Each one the landing lane's last tick to act could not close
(land_lane.close_shelved_trains, DESIGN-landing-pipeline.md section 7.4) is read from that lane's record
(`<coord>/land-lane/unclosed-prs.json`, coord.LAND_UNCLOSED), never from GitHub, and always prints ⛔ with its branch,
its train's shelved report and GitHub's answer: while it is open it owns the DEVLOG entry it adds, and a landing that
carries that entry waits on it.

THE OWNER'S GRANT (DESIGN-landing-pipeline.md section 9.5). A lane's line ends with the owner's grant in force for the
account that runs as the lane, in its words (`borrowing 3 days by the owner's grant until <expiry>, set by <who>:
"<the owner's words>"`), read from the record (`<coord>/quota-grants.json`, budget.grant_in_force), never from the
driver's run record, so the line is right with no driver running (`lane_grants`). A grants file budget.py cannot read
is a stop: ⛔ `GRANT FILE PROBLEM:` and what is wrong.

THE LINUX WAIT (DESIGN-orchestrator-loop.md section 4.9). While landings wait for the Linux host (land_lane.py's exit
19: the Linux tool's question answers no), one more line follows the accounts', always with ⛔: the tool's answer in its
own words, since when, and how many landings wait and which, read from the landing lane's record
(`<coord>/land-lane/linux-wait.json`, coord.LAND_LINUX_WAIT), never by asking the question. No landing waiting, no line.

THE LEASES (DESIGN-landing-pipeline.md section 9.1). The lease journal (`<coord>/landing/leases.jsonl`) holds each
`lease-stolen` event (a holder died holding a worktree's lease and the next taker took it over) and each hand take. When
the last 24 hours hold a stolen lease, one more line follows the accounts', always with ⛔: the stolen leases and the
hand takes counted, and each stolen lease with its holder (the stale lease) and its taker. None stolen, no line.

THE FINISHERS (DESIGN-landing-pipeline.md section 10.1). A finisher job in flight whose present phase (lane_measure.py,
THE PHASES OF A JOB: the time it has spent under the phase its newest fact begins) is past the 90th percentile of that
phase over the window's ended jobs of its role gets one more line, always with ⛔: the job, its phase, its minutes and
the percentile it is past. A phase the window measured for fewer than PHASE_MIN jobs has no percentile to be past. A
start's acts reach the job's record only when the start ends (its runner reads them then), so the line reads the
present start's acts itself, from the job's worktree and by the runner's own reader (`seen_now`): without that a
finisher in its gate would read as one that has done nothing since it started.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import os
import pathlib
import statistics
import sys
import time
from typing import Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import jobs  # noqa: E402  (who has MAIN RED: jobs.main_red, the job, its state and its age against its deadline)
import lane_measure  # noqa: E402
from landing_states import STATES  # noqa: E402  (which landing state is terminal)
import train_state as ts  # noqa: E402
from train_lane import MAIN_RED, held_key  # noqa: E402  (MAIN RED stops the line; a held release's notice key)
from detached import open_shared_text  # noqa: E402  (THE one opener of a file several processes append to)
from standard_streams import ensure_utf8  # noqa: E402

ACTOR_ENV = "COBOL_LANE_ACTOR"
LANDING = pathlib.Path("landing")
HAND = LANDING / "hand.jsonl"
LEASES = LANDING / "leases.jsonl"
#: The window of every figure of the line, in days.
WINDOW_DAYS = 7
#: The ended jobs of a role that must have had a phase before a job in flight can be past its 90th percentile.
PHASE_MIN = 5
#: The two figures flow_numbers.py owns, as the line words them.
FLOW_TRAINS = "trains with no outcome per 100 built"
FLOW_DUPLICATES = "notes on two branches"
#: How many of a lane's waiting subjects the driver's ⛔ names (the rest are counted).
SUBJECTS_SHOWN = 3
DAY = 86400.0
WAITS = (ts.GATING, ts.HELD, ts.PROBING)
#: The lane journal's events that are faults of the planner (train_lane.plan's guard and reshelve_parked) and of the
#: stamps' reading of the unstamped READY reports (train_lane.ensure_stamps).
LANE_FAULTS = ("plan-fault", "reshelve-fault", "stamp-fault")


def hand_event(cdir: pathlib.Path, command: str, now: float | None = None) -> None:
    """Journal a lane verb run by hand (module doc): nothing when the driver's ACTOR_ENV is set. Never fatal."""
    if os.environ.get(ACTOR_ENV):
        return
    path = cdir / HAND
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        t = time.time() if now is None else now
        with open_shared_text(path) as fh:
            fh.write(json.dumps({"at": ts.now_iso(t), "t": t, "command": command, "pid": os.getpid()}) + "\n")
    except OSError:
        pass


@dataclasses.dataclass
class Health:
    """One account's figures over the window (module doc)."""
    account: str
    trains: int = 0
    red: int = 0
    gate_min: float = 0.0
    wasted_min: float = 0.0
    faults_24h: int = 0
    parked: list[str] = dataclasses.field(default_factory=list)
    unshelved: list[str] = dataclasses.field(default_factory=list)
    held_twice: list[str] = dataclasses.field(default_factory=list)
    unobserved: int = 0                  # `unobserved` events of the window: cases observed only the second time
    held_release: list[str] = dataclasses.field(default_factory=list)   # each case an open train's held release waits on
    stalled_min: float = 0.0
    stalled: str = ""
    held: str = ""          # the open train an OBSERVE hold holds: the train, the phase under the hold, how long, why
    open: list[str] = dataclasses.field(default_factory=list)   # its trains not terminal, however old: subjects
    stamping: dict[str, str] = dataclasses.field(default_factory=dict)  # {branch: words}: its stamp runs, never stalled
    stamp_parked: list[str] = dataclasses.field(default_factory=list)   # branches whose stamp was parked in the window

    @property
    def red_pct(self) -> float:
        return 100.0 * self.red / self.trains if self.trains else 0.0

    @property
    def wasted_pct(self) -> float:
        return 100.0 * self.wasted_min / self.gate_min if self.gate_min else 0.0


def retired_trains(cdir: pathlib.Path, account: str, since: float) -> list[lane_measure.Train]:
    """The account's built trains that have no journal and were built in the window (module doc). Such a train's id is
    the stamp of its build: the retired lane named every train so, and lane_measure reads no other. The retired record
    is never written again, so a window that begins after its last write holds none of its trains: nothing is read."""
    history = cdir / "train-lane" / account / lane_measure.LEGACY_HISTORY
    if not history.is_file() or history.stat().st_mtime < since:
        return []
    return [t for t in lane_measure.trains(cdir, account)
            if t.source == "legacy" and t.members and lane_measure.stamp(t.train) >= since]


def account_health(cdir: pathlib.Path, account: str, now: float, days: float = WINDOW_DAYS) -> Health:
    """The figures of one account's trains over the last `days`: its journals, and the trains older than them (module doc)."""
    lane = cdir / "train-lane" / account
    h = Health(account)
    since = now - days * DAY
    for t in retired_trains(cdir, account, since):
        h.trains += 1
        h.red += t.outcome == "red"
        h.gate_min += sum(g.minutes for g in t.gates)
        h.wasted_min += sum(g.minutes for g in t.gates if g.cls != "GREEN")
    for path in ts.journals(lane):
        events = ts.read(path)
        st = ts.fold(events) if events else None
        if st is None:
            continue
        if st.phase == ts.PARKED and st.subject not in st.shelved and any(
                str(e).startswith("shelve") for e in (st.parked or {}).get("errors") or []):
            h.unshelved.append(st.train)      # named however old: its members stay carried until it is shelved
        if not st.terminal:
            h.open.append(f"train {st.train} in {st.phase}")
        if float(events[-1].get("t") or 0) < since:
            continue
        planned = float(events[0].get("t") or 0)
        if planned >= since:
            h.trains += 1
            h.red += st.outcome == "red"
        for ev in events:
            t = float(ev.get("t") or 0)
            if ev["event"] == "gate-read" and t >= since:
                h.gate_min += float(ev.get("minutes") or 0)
                if ev.get("class") != "GREEN":
                    h.wasted_min += float(ev.get("minutes") or 0)
            if ev["event"] == "fault" and t >= now - DAY:
                h.faults_24h += 1
            if ev["event"] == "unobserved" and t >= since:
                h.unobserved += 1
        if st.phase == ts.PARKED and planned >= since:
            h.parked.append(st.train)
        if sum(1 for ev in events if ev["event"] == "held" and not ts.observe_hold(ev)) >= 2:
            h.held_twice.append(st.train)
        if st.held_phase == ts.GREEN and held_key(st) in st.notified:
            # a held release is its own stop, with its evidence: it waits for a defect, never for the lane, and an OBSERVE
            # hold over it changes nothing of that
            h.held_release += [f"{st.subject}: {ts.unobserved_line(ev)}" for ev in st.unobserved.values()]
        elif not st.terminal and st.phase not in WAITS and (age := st.acting_s(now) / 60) > h.stalled_min:
            h.stalled_min, h.stalled = age, f"{st.train} in {st.phase}"
        if not st.terminal and st.hold is not None:
            h.held = (f"{st.train} in {st.held_phase} {(now - float(st.hold['since'])) / 60:.0f} min "
                      f"({st.hold.get('why')})")
    h.faults_24h += sum(1 for ev in ts.lane_events(lane)
                        if ev.get("event") in LANE_FAULTS and float(ev.get("t") or 0) >= now - DAY)
    for branch, path in ts.stamp_journals(lane).items():
        events = ts.read(path)
        st = ts.fold_stamp(branch, events)
        h.faults_24h += sum(1 for ev in events if ev["event"] == "fault" and float(ev.get("t") or 0) >= now - DAY)
        if st is not None and st.phase == ts.STAMPING:
            h.stamping[branch] = f"{branch} (try {st.tries}, {(now - st.entered) / 60:.0f} min)"
        if st is not None and st.phase == ts.PARKED and st.entered >= since:
            h.stamp_parked.append(branch)
    return h


def event_time(ev: dict[str, Any]) -> float:
    """An event's time: its `t`, else its ISO `at` (the lease journal's writer, worktree_lease.journal, writes only `at`);
    0 when it carries neither."""
    if ev.get("t") is not None:
        return float(ev["t"])
    try:
        return dt.datetime.fromisoformat(str(ev.get("at")).replace("Z", "+00:00")).timestamp()
    except ValueError:
        return 0.0


#: The most gates past `drift_stage_min` the stop names, the slowest first.
DRIFT_NAMED = 5


@dataclasses.dataclass
class DriftStage:
    """The drift stage's wall time over one account's window (`drift_stage`)."""
    gates: int                                                                  # the gates of the window read back
    runs: list[tuple[str, float]] = dataclasses.field(default_factory=list)    # (subject, seconds) of each that ran the stage
    median_min: float | None = None                                             # the median of `runs`; None: none ran it

    def words(self) -> str:
        """The figure on the line: the median and how many gates it is of, or UNMEASURED and why."""
        if self.median_min is None:
            why = f"none of the window's {self.gates} gate(s) recorded the stage" if self.gates else "no gate in the window"
            return f"drift stage UNMEASURED ({why})"
        return f"drift stage median {self.median_min:.1f} min ({len(self.runs)} gate(s))"

    def past(self, limit_min: float) -> str:
        """The stop when the median is past `limit_min`, naming the gates past it, the slowest first; "" when it is not."""
        if self.median_min is None or self.median_min <= limit_min:
            return ""
        over = sorted(((s, subject) for subject, s in self.runs if s / 60 > limit_min), reverse=True)
        named = ", ".join(f"{subject} {s / 60:.1f} min" for s, subject in over[:DRIFT_NAMED])
        more = f" and {len(over) - DRIFT_NAMED} more" if len(over) > DRIFT_NAMED else ""
        return f"drift stage median {self.median_min:.1f} min > {limit_min:g} min: {named}{more}"


def drift_stage(cdir: pathlib.Path, account: str, now: float, days: float = WINDOW_DAYS) -> DriftStage:
    """THE DRIFT STAGE'S MEDIAN WALL TIME (module doc) over the window `account_health` reads: each `gate-read` of the
    account's train journals in the window is a gate read back, and one whose gate ran the stage carries its seconds
    (`drift_stage_s`); the median is theirs, in minutes."""
    since = now - days * DAY
    d = DriftStage(0)
    for path in ts.journals(cdir / "train-lane" / account):
        for ev in ts.read(path):
            if ev["event"] != "gate-read" or float(ev.get("t") or 0) < since:
                continue
            d.gates += 1
            if isinstance(s := ev.get("drift_stage_s"), (int, float)) and not isinstance(s, bool):
                d.runs.append((str(ev.get("subject")), float(s)))
    if d.runs:
        d.median_min = round(statistics.median(s for _, s in d.runs) / 60, 1)
    return d


def hand_count(cdir: pathlib.Path, now: float) -> int:
    path = cdir / HAND
    n = 0
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            n += event_time(json.loads(line)) >= now - DAY
        except ValueError:
            continue
    return n


def lease_events(cdir: pathlib.Path, now: float) -> tuple[list[dict[str, Any]], int]:
    """The lease journal's last 24 hours (module doc, THE LEASES) -> (each `lease-stolen` event, the hand takes)."""
    path = cdir / LEASES
    stolen: list[dict[str, Any]] = []
    hands = 0
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        if not isinstance(ev, dict) or event_time(ev) < now - DAY:
            continue
        if ev.get("event") == "lease-stolen":
            stolen.append(ev)
        hands += ev.get("event") == "hand"
    return stolen, hands


def lease_line(cdir: pathlib.Path, now: float) -> str | None:
    """The leases' line (module doc, THE LEASES), or None when no lease was stolen in the last 24 hours."""
    stolen, hands = lease_events(cdir, now)
    if not stolen:
        return None
    each = "; ".join(f"{pathlib.PureWindowsPath(str(ev.get('worktree'))).name}: {ev.get('stale')} → taken by a "
                     f"{ev.get('kind')} lease {ev.get('lease')} held by {ev.get('holder')}" for ev in stolen)
    return f"⛔ leases 24h: {len(stolen)} stolen, {hands} hand take(s) — {each}"


def seen_now(job: jobs.Job, acts: Callable[..., list[list[Any]]] = jobs.worktree_acts) -> jobs.Job | None:
    """A JOB IN FLIGHT WITH WHAT ITS PRESENT START HAS DONE SO FAR (module doc, THE FINISHERS): its record's facts and
    the acts of the start that is running, read from its worktree as its runner reads them when the start ends
    (jobs.worktree_acts). A job that waits for a start (none yet, or its last one ended) is its record. None when the
    worktree's reading fails: a job the line cannot read is one it says nothing of."""
    starts = [float(at) for kind, at in job.facts if kind == jobs.START]
    ends = [float(at) for kind, at in job.facts if kind == jobs.END]
    if not starts or (ends and max(ends) >= max(starts)):
        return job
    try:
        return dataclasses.replace(job, facts=[*job.facts, *acts(job.worktree, job.branch, job.head, max(starts))])
    except (OSError, ValueError):
        return None


def finisher_line(cdir: pathlib.Path, now: float, days: float = WINDOW_DAYS,
                  acts: Callable[..., list[list[Any]]] = jobs.worktree_acts) -> str | None:
    """The finishers' line (module doc, THE FINISHERS), or None when no finisher in flight is past its phase. The
    window's ended jobs, the retired store's among them, are read only while a finisher is in flight; `acts` reads
    what a start has done in its worktree."""
    live = jobs.load(cdir)
    flying = [j for j in live if j.outcome is None and j.role in jobs.FINISHER_ROLES and j.facts]
    if not flying:
        return None
    since = now - days * DAY
    ended = [j for j in [*jobs.load_retired(cdir, since), *live] if j.outcome is not None and j.started >= since]
    by_account: dict[str | None, dict[str, dict[str, Any]]] = {}
    past = []
    for job in flying:
        if (j := seen_now(job, acts)) is None or (phase := lane_measure.phase_now(j)) is None:
            continue
        if j.account not in by_account:
            by_account[j.account] = lane_measure.phase_table(e for e in ended if e.account == j.account)
        measured = by_account[j.account].get(j.role, {}).get("phases", {}).get(phase)
        spent = lane_measure.phases(j, now).get(phase, 0.0) / 60
        if measured is not None and measured["jobs"] >= PHASE_MIN and spent > measured["p90_min"]:
            past.append(f"{j.id} ({j.role} of {j.subject}): {phase} for {spent:.0f} min, past the 90th percentile "
                        f"of {measured['p90_min']} min over {measured['jobs']} job(s)")
    return f"⛔ finishers past their phase, {days:g} d: " + "; ".join(past) if past else None


def linux_wait_line(cdir: pathlib.Path) -> str | None:
    """THE LINUX WAIT's one line (module doc), from the landing lane's record, None when no landing waits for the Linux
    host; a record that cannot be read is a line saying so."""
    path = cdir / coord.LAND_LANE_DIR / coord.LAND_LINUX_WAIT
    try:
        rec = coord.read_json(path, None)
    except ValueError as exc:
        return f"⛔ Linux host: the landing lane's wait record {path} cannot be read ({exc})"
    if not isinstance(rec, dict):
        return None
    import linux_gate_record  # noqa: PLC0415  (scripts/: the tool's answer in its own words)
    waiting = rec.get("waiting") or []
    return (f"⛔ Linux host: {len(waiting)} landing(s) wait for it since {rec.get('since')} — "
            f"{linux_gate_record.words(str(rec.get('cause')))} (the tool's question, asked {rec.get('at')}; each lands "
            f"by itself once it answers READY: {', '.join(waiting)})")


def unclosed_prs(cdir: pathlib.Path) -> list[str]:
    """Each pull request of a train that is over that the landing lane's last tick to act could not close (module doc),
    as `#<n> <branch> (<shelved report>): <GitHub's answer>`; a record that cannot be read is one entry saying so."""
    path = cdir / coord.LAND_LANE_DIR / coord.LAND_UNCLOSED
    try:
        rec = coord.read_json(path, {})
    except ValueError as exc:
        return [f"its record {path} cannot be read ({exc})"]
    if not isinstance(rec, dict):
        return [f"its record {path} holds no table"]
    return [f"#{n} {u.get('branch')} ({u.get('report')}): {u.get('detail')}" if isinstance(u, dict) else f"#{n}: {u}"
            for n, u in sorted(rec.items())]


@dataclasses.dataclass(frozen=True)
class Driver:
    """The landing driver as one lane sees it (module doc, THE DRIVER FIGURE): `text` is ACT, OBSERVE (<cause>: <why>)
    or NOT RUNNING (<why>); `stops` is whether it stops the line while the lane has a subject that is not terminal;
    `reads` is whether it reads the lane back (ACT and OBSERVE do, section 9.2: a stamp that runs is read back; NOT
    RUNNING does not, so a stamp that runs is a subject of its stop, THE STAMPS)."""
    text: str
    stops: bool
    reads: bool


def driver_stale_s() -> int:
    """The longest a live driver goes without writing its run record (module doc): its longest step, an idle wait and a
    hand-over's wait, read from landing_driver.py, which owns all three."""
    import landing_driver as ld  # noqa: PLC0415  (its run record and its waits: the driver owns them)
    return ld.STEP_TIMEOUT_S + ld.IDLE_S + ld.HANDOVER_S


def driver_state(cdir: pathlib.Path, now: float, lane: str) -> Driver:
    """THE DRIVER FIGURE of `lane` (module doc), from the landing driver's run record."""
    import landing_driver as ld  # noqa: PLC0415
    try:
        rec = coord.read_json(ld.driver_dir(cdir) / ld.RUN, None)
    except ValueError as exc:
        return Driver(f"NOT RUNNING (its run record cannot be read: {exc})", True, False)
    if not isinstance(rec, dict):
        return Driver("NOT RUNNING (no run record)", True, False)
    pid = rec.get("pid")
    if not coord.lock_held({"pid": pid, "started_at": rec.get("started")}):
        return Driver(f"NOT RUNNING (its process, pid {pid}, has ended)", True, False)
    try:
        silent = now - dt.datetime.fromisoformat(str(rec.get("at"))).timestamp()
    except ValueError:
        silent = float("inf")
    if silent > driver_stale_s():
        return Driver(f"NOT RUNNING (pid {pid} has written no run record for {silent / 60:.0f} min)", True, False)
    if "lanes" not in rec:   # a driver older than this code, started for one supervisor's lane: which, it does not say
        return Driver(f"NOT RUNNING ({ld.older_driver(rec)})", True, False)
    plan = (rec.get("lanes") or {}).get(lane)
    if not isinstance(plan, dict):
        return Driver(f"NOT RUNNING (the driver, pid {pid}, does not serve this lane)", True, False)
    if plan.get("mode") == ld.OBSERVE:
        cause = str(plan.get("cause") or "no cause recorded")
        return Driver(f"OBSERVE ({cause}: {plan.get('why') or 'no reason recorded'})", cause != ld.STOP, True)
    return Driver(ld.ACT, False, True)


def survey_rows(cdir: pathlib.Path, lane: str) -> list[dict[str, Any]]:
    """The rows of the lane's own survey (land_lane.survey_path), none when it holds none; ValueError when it cannot be
    read."""
    import land_lane  # noqa: PLC0415  (survey_path: THE survey file of a lane)
    survey = coord.read_json(land_lane.survey_path(cdir, lane), None)
    rows = survey.get("rows") if isinstance(survey, dict) else None
    return [r for r in rows or [] if isinstance(r, dict)]


def waiting_rows(cdir: pathlib.Path, lane: str) -> dict[str, str]:
    """{branch: `<branch> <state>`} of the rows of the lane's own survey (`survey_rows`; a row of another account is not
    its own) whose state landing_states does not mark terminal. A survey that cannot be read is one subject, keyed by the
    empty name, since it is no branch: what it holds is unknown."""
    try:
        rows = survey_rows(cdir, lane)
    except ValueError as exc:
        return {"": f"its survey, which cannot be read ({exc})"}
    return {str(r.get("name")): f"{r.get('name')} {r.get('state')}" for r in rows if not r.get("foreign")
            and not (str(r.get("state")) in STATES and STATES[str(r.get("state"))].terminal)}


def refused_report_line(cdir: pathlib.Path) -> str | None:
    """THE REFUSED REPORTS (coord.refused_report_names): a file in the reports directory that looks like a fix-lane report
    and that REPORT_NAME refuses is invisible to every lane, so its branch reads "no report" and nothing starts on it. One
    ⛔ line names each such file and the name the lanes need, for the branches the lanes' surveys hold that have no report
    (the survey rows' `refused`); a survey that cannot be read names none (waiting_rows says so)."""
    said: dict[str, str] = {}
    for lane in lanes_of(cdir):
        try:
            rows = survey_rows(cdir, lane)
        except ValueError:
            continue
        for r in rows:
            if r.get("refused") and not r.get("foreign"):
                said[str(r["refused"])] = str(r.get("name"))
    if not said:
        return None
    return "⛔ report name refused: " + "; ".join(f"{why} (branch {branch})" for why, branch in sorted(said.items()))


def lanes_of(cdir: pathlib.Path) -> list[str]:
    """The lanes the line prints (module doc): each with a train lane journal directory, and each account lane
    (mailbox.PARTIES) with a survey of its own."""
    import land_lane  # noqa: PLC0415
    import mailbox  # noqa: PLC0415  (PARTIES: the account lanes)
    root = cdir / "train-lane"
    named = {p.name for p in root.iterdir() if p.is_dir()} if root.is_dir() else set()
    return sorted(named | {lane for lane in mailbox.PARTIES if land_lane.survey_path(cdir, lane).is_file()})


def open_bounces(cdir: pathlib.Path, now: float) -> list[tuple[str, int, float]]:
    """[(branch, pull request, minutes since it was journaled)] of every landing journal whose last bounce event is
    `bounced` (land_lane.journal_bounces writes them), oldest first."""
    out = []
    for path in sorted((cdir / LANDING).glob("*.jsonl")) if (cdir / LANDING).is_dir() else []:
        last = None
        for line in path.read_text(encoding="utf-8").splitlines():
            try:
                ev = json.loads(line)
            except ValueError:
                continue
            if isinstance(ev, dict) and ev.get("event") in ("bounced", "cleared"):
                last = ev
        if last and last["event"] == "bounced":
            out.append((str(last.get("branch")), int(last.get("pr") or 0), (now - float(last.get("t") or now)) / 60))
    return sorted(out, key=lambda b: -b[2])


def flow_figures(cdir: pathlib.Path, now: float) -> list[str]:
    """The two figures flow_numbers.py owns, each asked of it and worded for the line (module doc): trains with no outcome
    per 100 built over the line's own window, and the notes on two branches of the last full reading, with its age. A
    figure its owner cannot measure is its words, then the owner's own wording of it (`flow_numbers.why_unmeasured`, the one
    its report and its brief line print): UNMEASURED and the owner's reason."""
    import flow_numbers as fn  # noqa: PLC0415  (it owns both figures)
    end = dt.datetime.fromtimestamp(now, dt.timezone.utc)
    figures = ((FLOW_TRAINS, fn.train_figures(cdir, end - dt.timedelta(days=WINDOW_DAYS), end),
                lambda d: f"{d['per_100_built']:.1f} {FLOW_TRAINS}"),
               (FLOW_DUPLICATES, fn.kept_duplicates(cdir, end),
                lambda d: f"{d['notes']} {FLOW_DUPLICATES} ({d['age_h']:g} h old)"))
    return [f"{words} {fn.why_unmeasured(fig)}" if fn.UNMEASURED in fig else text(fig) for words, fig, text in figures]


def lane_grants(cdir: pathlib.Path, now: float) -> Callable[[str], tuple[str, str]]:
    """lane -> (the owner's grant in force at `now` for the account that runs as the lane, in its words, or ""; what is
    wrong with the grants file, in its words, or ""), read from the record (budget.grant_in_force), never from the
    driver's run record, so the answer is right with no driver running (THE OWNER'S GRANT). A lane that no one account
    runs as (landing_driver.lane_account) has no grant to read."""
    import budget  # noqa: PLC0415  (the record's one reader)
    import landing_driver as ld  # noqa: PLC0415  (which account runs as a lane: the driver's rule)
    accounts, at = ld.lane_account(cdir), dt.datetime.fromtimestamp(now, dt.timezone.utc)

    def of(lane: str) -> tuple[str, str]:
        acct, _missing = accounts(lane)
        if acct is None:
            return "", ""
        g = budget.grant_in_force(cdir, acct.name, at)
        return (g.words() if g.grant else ""), (g.words() if g.problem else "")
    return of


def lines(cdir: pathlib.Path, now: float, rules: dict[str, Any]) -> list[str]:
    """One line per account (module doc), ⛔ and the subjects behind each figure past its threshold."""
    hands = hand_count(cdir, now)
    unclosed = unclosed_prs(cdir)
    bounces = open_bounces(cdir, now)
    flow = flow_figures(cdir, now)
    grants = lane_grants(cdir, now)
    out = []
    for name in lanes_of(cdir):
        lane = cdir / "train-lane" / name
        h = account_health(cdir, name, now)
        driver = driver_state(cdir, now, name)
        drift = drift_stage(cdir, name, now)
        grant, grant_problem = grants(name)
        past: list[str] = []
        if grant_problem:
            past.append(grant_problem)
        if h.trains and h.red_pct > rules["red_rate_pct"]:
            past.append(f"red rate {h.red_pct:.0f} % > {rules['red_rate_pct']} %")
        if h.gate_min and h.wasted_pct > rules["wasted_pct"]:
            past.append(f"gate-hours not green {h.wasted_pct:.0f} % > {rules['wasted_pct']} %")
        if h.faults_24h > rules["faults_24h"]:
            past.append(f"{h.faults_24h} fault(s) in 24 h")
        if h.parked:
            past.append("parked: " + ", ".join(h.parked))
        if h.unshelved:
            past.append("parked and unshelved (its members stay carried): " + ", ".join(h.unshelved))
        if h.held_twice:
            past.append("held twice: " + ", ".join(h.held_twice))
        if h.held_release:
            past.append("release HELD until a kb/Work defect names in `flaky_cases` " + "; ".join(h.held_release))
        if h.stamp_parked:
            past.append("stamp parked: " + ", ".join(h.stamp_parked))
        if stop := drift.past(rules["drift_stage_min"]):
            past.append(stop)
        if h.stalled_min > rules["stalled_min"]:
            past.append(f"stalled {h.stalled_min:.0f} min: {h.stalled}")
        if hands > rules["hand_24h"]:
            past.append(f"{hands} hand events in 24 h")
        if isinstance(red := coord.read_json(lane / MAIN_RED, None), dict):
            try:   # the fix's row: while it stands turned back, its state is the turn-back rule's
                surveyed = survey_rows(cdir, name)
            except ValueError:
                surveyed = None                  # unread: the job records alone answer
            # who has it: the one rule, never a second record
            has = jobs.main_red(red, jobs.load(cdir), now, name, rows=surveyed)
            past.append(f"MAIN RED at {str(red.get('base'))[:12]}: {', '.join(red.get('checks') or []) or 'its own gate, naming no check'} "
                        f"(no train is planned{' but its fix' if red.get('checks') else ''}; {has.step}: {has.why})")
        # a driver that is not running reads no stamp back (THE STAMPS): each stamp that runs is a subject of its stop, and
        # stands for its branch's survey row: one subject is one branch, named once
        stamps = {} if driver.reads else {b: f"stamp {words}" for b, words in h.stamping.items()}
        rows = [words for b, words in waiting_rows(cdir, name).items() if b not in stamps]
        if driver.stops and (waiting := h.open + list(stamps.values()) + rows):
            more = len(waiting) - SUBJECTS_SHOWN
            past.append(f"driver {driver.text} while {len(waiting)} subject(s) of this lane are not terminal: "
                        + ", ".join(waiting[:SUBJECTS_SHOWN]) + (f" and {more} more" if more > 0 else ""))
        if bounces:
            past.append("bounce open: " + ", ".join(f"{b} #{n} {m:.0f} min" for b, n, m in bounces))
        if unclosed:
            past.append("pull request of a train that is over NOT closed: " + "; ".join(unclosed))
        flow_txt = " · ".join(flow)
        text = (f"{h.account} {WINDOW_DAYS:g}d: {h.trains} trains, {h.red} red ({h.red_pct:.0f} %) · wasted {h.wasted_min / 60:.1f} of "
                f"{h.gate_min / 60:.1f} gate-h ({h.wasted_pct:.0f} %) · {h.unobserved} unobserved · "
                f"{h.faults_24h} faults 24h, {len(h.parked)} parked · "
                f"{drift.words()} · "
                f"{hands} hand · stalled max {h.stalled_min:.0f} min · " + (f"held {h.held} · " if h.held else "")
                + f"{len(bounces)} bounce(s) open · {len(h.stamping)} stamping · {flow_txt} · driver {driver.text}"
                + (f" · {grant}" if grant else ""))
        out.append(("⛔ " + text + " — " + "; ".join(past)) if past else text)
    more = [line for line in (linux_wait_line(cdir), lease_line(cdir, now), finisher_line(cdir, now),
                               refused_report_line(cdir)) if line]
    return (out or ["no train lane journal yet"]) + more


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    now = time.time()
    rules = coord.rules()["lane_health"]
    if a.json:
        grants = lane_grants(cdir, now)
        print(json.dumps({name: {**dataclasses.asdict(account_health(cdir, name, now)),
                                 "driver": dataclasses.asdict(driver_state(cdir, now, name)),
                                 "grant": dict(zip(("in_force", "problem"), grants(name))),
                                 "waiting_rows": waiting_rows(cdir, name),
                                 "drift_stage": dataclasses.asdict(drift_stage(cdir, name, now))}
                          for name in lanes_of(cdir)}, indent=1))
        return 0
    for line in lines(cdir, now, rules):
        print(line)
    import landing_driver as ld  # noqa: PLC0415  (the host's task: the driver owns its name and its install line)
    if task := ld.task_line(ld.task_registered()):
        print(task)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
