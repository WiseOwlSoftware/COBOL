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
9.2: the ticks in which the driver does not act), with the phase under the hold, how long and why, a plain figure: no
deadline runs and no fault counts while it holds, so it is never stalled, never a fault and never a hold of the gate's,
and it prints ⛔ only beside a driver that is not running at all; hand events in 24 hours; the open bounces (a branch
whose landing journal, `<coord>/landing/<branch slug>.jsonl`, ends in `bounced`: section 9.2), each with its age; the
branches the lane is stamping and the stamps it parked; the driver, with its mode (ACT, or OBSERVE and why: section
9.2); and MAIN RED (`main-red.json`, train_lane.py: a check of a red train failed at its base alone, so the lane plans
no train) and a release held for such a case (an open train the lane held in GREEN, its notice sent under
`train_lane.held_key`, until a defect names it, an OBSERVE hold over it included; printed with the case and its
evidence, `train_state.unobserved_line`), which always print ⛔. Each figure has a threshold in `model_rules.json`
`lane_health`; a figure past it prints the line with ⛔ and the subjects behind it. A lane inside every threshold prints
one plain line.

Two figures belong to flow_numbers.py, which owns them, and are read from its last reading (`<coord>/flow-numbers.json`,
its `trains_no_outcome` `per_100_built` and its `duplicate_work` `notes`) and never computed here: trains with no outcome
per 100 built, and notes carried by two live branches. A reading that carries neither prints it UNMEASURED.

THE TRAINS OLDER THAN THE JOURNALS. A window that reaches back past a lane's first journal holds trains only the lane's
retired record names (`history.jsonl` and their gate logs). They are trains of the window like any other: lane_measure.py,
which owns that reading, hands them over (`retired_trains`), and their count, their reds and their gate-hours join the
journals' figures, so the line never prints a lane that ran as a lane that did not. A train with a journal is read from
its journal alone.

THE STAMPS (section 5.2). The train lane stamps each READY report that has no stamp at its HEAD
(train_lane.ensure_stamps), one journal per branch (`<coord>/train-lane/<account>/stamps/*.jsonl`). A branch whose
stamp runs is counted `stamping`: it waits for its stamp as a train waits for its gate, so it is never stalled and
never a stop. A stamp the lane PARKED in the window (two stamps started at one HEAD and none left it stamped, or
FAULT_MAX faults) is a stop: ⛔ `stamp parked:` and the branch, and so is a driver that is not running at all while a
stamp runs: nobody reads it back (a driver that observes does, section 9.2, so beside it a stamp that runs stays a plain
figure). A stamp journal's `fault` events and the lane journal's `stamp-fault` count among the faults of the 24 hours.

THE DRIFT STAGE (sections 5.1 and 10). The gate records the drift stage's wall time in its record's `timings`
(`drift_stage_s`, gate_legs.Legs.preflight, only when the stage ran), and the train lane's `gate-read` carries it
(train_lane.gate_checks). The line prints its median over the window's gates that ran the stage (`drift_stage`), ⛔ past
`drift_stage_min` with the gates past it, slowest first; a window with no such gate prints it UNMEASURED with the reason.

THE HAND EVENT. A lane verb run without the driver's `COBOL_LANE_ACTOR` in its environment (a hand `train.py build`,
`release` or `record`, `land_lane.py rearm` or `clear-halt`) appends one line to `<coord>/landing/hand.jsonl`
(`hand_event`): the lanes count what an operator did for them. A hand take of a worktree's lease is one too
(scripts/worktree_lease.py writes it there, its time in `at`).

THE LEASES (DESIGN-landing-pipeline.md section 9.1). The lease journal (`<coord>/landing/leases.jsonl`) holds each
`lease-stolen` event (a holder died holding a worktree's lease and the next taker took it over) and each hand take. When
the last 24 hours hold a stolen lease, one more line follows the accounts', always with ⛔: the stolen leases and the
hand takes counted, and each stolen lease with its holder (the stale lease) and its taker. None stolen, no line.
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
from typing import Any

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import lane_measure  # noqa: E402
import train_state as ts  # noqa: E402
from train_lane import MAIN_RED, held_key  # noqa: E402  (MAIN RED stops the line; a held release's notice key)
from standard_streams import ensure_utf8  # noqa: E402

ACTOR_ENV = "COBOL_LANE_ACTOR"
LANDING = pathlib.Path("landing")
HAND = LANDING / "hand.jsonl"
LEASES = LANDING / "leases.jsonl"
DRIVER_RUN = pathlib.Path("landing-driver") / "run.json"
FLOW_CACHE = "flow-numbers.json"
#: The flow_numbers.py reading's (section, field) of the two figures it owns, and their words on the line.
FLOW_KEYS = {("trains_no_outcome", "per_100_built"): "trains with no outcome per 100 built",
             ("duplicate_work", "notes"): "notes on two branches"}
#: A driver whose run record is older than this is not running.
DRIVER_STALE_S = 15 * 60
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
        with path.open("a", encoding="utf-8", newline="\n") as fh:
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
    stamping: list[str] = dataclasses.field(default_factory=list)       # branches whose stamp runs: never stalled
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


def account_health(cdir: pathlib.Path, account: str, now: float, days: float = 7) -> Health:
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
            h.stamping.append(f"{branch} (try {st.tries}, {(now - st.entered) / 60:.0f} min)")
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


def drift_stage(cdir: pathlib.Path, account: str, now: float, days: float = 7) -> DriftStage:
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



def driver_state(cdir: pathlib.Path, now: float) -> str:
    rec = coord.read_json(cdir / DRIVER_RUN, None)
    if not isinstance(rec, dict) or not rec.get("at"):
        return "STOPPED (no run record)"
    at = dt.datetime.fromisoformat(str(rec["at"]).replace("Z", "+00:00")).timestamp()
    if now - at > DRIVER_STALE_S:
        return f"STOPPED ({(now - at) / 60:.0f} min since its last step)"
    if rec.get("mode") == "OBSERVE":
        return f"OBSERVE ({rec.get('why') or 'no reason recorded'})"
    return "ACT"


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


def flow_figures(cdir: pathlib.Path) -> dict[tuple[str, str], Any]:
    """The two figures flow_numbers.py owns, from its last reading; None (printed UNMEASURED) where it carries none."""
    reading = coord.read_json(cdir / FLOW_CACHE, None)
    reading = reading if isinstance(reading, dict) else {}
    out: dict[tuple[str, str], Any] = {}
    for section, field in FLOW_KEYS:
        sec = reading.get(section)
        v = sec.get(field) if isinstance(sec, dict) else None
        out[(section, field)] = round(v, 1) if isinstance(v, float) else v
    return out


def lines(cdir: pathlib.Path, now: float, rules: dict[str, Any]) -> list[str]:
    """One line per account (module doc), ⛔ and the subjects behind each figure past its threshold."""
    root = cdir / "train-lane"
    hands = hand_count(cdir, now)
    driver = driver_state(cdir, now)
    bounces = open_bounces(cdir, now)
    flow = flow_figures(cdir)
    out = []
    for lane in sorted(p for p in root.iterdir() if p.is_dir()) if root.is_dir() else []:
        h = account_health(cdir, lane.name, now)
        drift = drift_stage(cdir, lane.name, now)
        past: list[str] = []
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
            past.append(f"MAIN RED at {str(red.get('base'))[:12]}: {', '.join(red.get('checks') or []) or 'its own gate, naming no check'} (no train is planned)")
        waiting = []
        if driver != "ACT" and h.stalled:
            waiting.append(h.stalled)
        elif driver.startswith("STOPPED") and h.held:
            waiting.append(f"{h.held} is held")
        if driver.startswith("STOPPED") and h.stamping:     # an observing driver reads a stamp back; a stopped one does not
            waiting.append(f"{len(h.stamping)} stamping")
        if waiting:
            past.append(f"driver {driver} while {' and '.join(waiting)}")
        if bounces:
            past.append("bounce open: " + ", ".join(f"{b} #{n} {m:.0f} min" for b, n, m in bounces))
        flow_txt = " · ".join(f"{v if v is not None else 'UNMEASURED'} {FLOW_KEYS[k]}" for k, v in flow.items())
        text = (f"{h.account} 7d: {h.trains} trains, {h.red} red ({h.red_pct:.0f} %) · wasted {h.wasted_min / 60:.1f} of "
                f"{h.gate_min / 60:.1f} gate-h ({h.wasted_pct:.0f} %) · {h.unobserved} unobserved · "
                f"{h.faults_24h} faults 24h, {len(h.parked)} parked · "
                f"{drift.words()} · "
                f"{hands} hand · stalled max {h.stalled_min:.0f} min · " + (f"held {h.held} · " if h.held else "")
                + f"{len(bounces)} bounce(s) open · {len(h.stamping)} stamping · {flow_txt} · driver {driver}")
        out.append(("⛔ " + text + " — " + "; ".join(past)) if past else text)
    leases = lease_line(cdir, now)
    return (out or ["no train lane journal yet"]) + ([leases] if leases else [])


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    now = time.time()
    rules = coord.rules()["lane_health"]
    if a.json:
        root = cdir / "train-lane"
        print(json.dumps({p.name: {**dataclasses.asdict(account_health(cdir, p.name, now)),
                                   "drift_stage": dataclasses.asdict(drift_stage(cdir, p.name, now))}
                          for p in sorted(root.iterdir()) if p.is_dir()} if root.is_dir() else {}, indent=1))
        return 0
    for line in lines(cdir, now, rules):
        print(line)
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
