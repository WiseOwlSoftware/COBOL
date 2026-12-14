#!/usr/bin/env python3
"""lane_measure.py — THE TRAIN LANE'S MEASUREMENT (docs/rearchitecture/DESIGN-landing-pipeline.md sections 1 and 10).

    python scripts/orchestrator/lane_measure.py [--account mythos] [--since 20261129T000000Z] [--until <train id>] [--json]

The measurement the landing-pipeline design was decided on, as a command: per account, the trains built and their outcomes, the gates
by verdict class with their gate-hours, the whole-population gates spent on attribution (the halves' subsets `-b<k>` and the
base's control `-c`, section 4), the probes the search ran, the members it named with no control probe at the base, and the
red rate by train size.

Two readings, one result. A train with a journal (`<coord>/train-lane/<account>/trains/<id>.jsonl`, train_state.py) is
read from it: its members from `built` (or `bisect`), its outcome from `finished`, each gate from `gate-read` (class and
minutes from launch to verdict). A train older than the journal is read from the lane's record of that time (the retired
`history.jsonl`, never written again) and its gate logs (`<coord>/logs/train-lane-<id>[-b<k>]-gate<n>.log`: the verdict
line, the run's start stamp to the log's last write). The self-test plants one train in both forms and holds the two
readings equal.

THE PHASES OF A JOB (section 10.1). After an account's trains the command prints where its jobs' wall time went, per role
and the conflict finisher first: the gaps between a job's consecutive facts (jobs.py, THE FACTS OF A JOB), each under
the phase the earlier fact begins (PHASE), so a job's phases sum to its wall time. Per phase: the jobs that had it, its
median and 90th percentile in minutes, and its share of the role's wall time. The jobs are the account's that ended
and were registered in the window: from `--since` when it is given, else over the last jobs.RETAIN_DAYS days, the
retired store read inside it (jobs.load_retired). A job with fewer than two facts (one registered before the facts
were recorded) has no phase and is counted apart.
"""
from __future__ import annotations

import argparse
import collections
import dataclasses
import datetime as dt
import json
import pathlib
import re
import statistics
import sys
import time
from typing import Any, Iterable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import jobs  # noqa: E402  (a job's facts: the phases of its wall time)
import train_state as ts  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402

LEGACY_HISTORY = "history.jsonl"
LOGS = "logs"
GATE_LOG = re.compile(r"^train-lane-(\d{8}T\d{6}Z)(?:-(b\d+))?-gate(\d+)\.log$")
RUN_STAMP = re.compile(r"run directory .*?[\\/]\d{6}-(\d{8}T\d{6}Z)")
VERDICT = "=== BUILD-LOCAL GATE:"
#: The verdict classes of a gate, as `gate-read` names them; a log's verdict line is read into the same names.
CLASSES = ("GREEN", "RED", "HUNG", "NONE")


@dataclasses.dataclass(frozen=True)
class Gate:
    subject: str          # the train id, `<id>-b<k>` for a half, `<id>-c` for the base's control
    cls: str              # one of CLASSES
    minutes: float

    @property
    def subset(self) -> bool:
        """A whole-population gate spent on attribution: a half or the base's control (never a train's own gate)."""
        return "-b" in self.subject or self.subject.endswith("-c")


@dataclasses.dataclass
class Train:
    train: str
    members: list[str]
    outcome: str | None   # green | red | None (no `finished`)
    gates: list[Gate]
    source: str           # journal | legacy
    probes: int = 0       # the search's probes (journal only)
    unprobed_names: int = 0   # members named with no control probe at the base nor a base gate (journal only)


#: What a job was doing in the gap that FOLLOWS each kind of fact (module doc, THE PHASES OF A JOB).
PHASE = {jobs.REGISTERED: "waiting for its start", jobs.START: "at work, before its first recorded act",
         jobs.MERGE: "after its merge", jobs.GATE_START: "gating", jobs.GATE_END: "after a gate",
         jobs.PUSH: "after its push", jobs.FINISH: "after its finish", jobs.END: "ended, waiting for the lane",
         jobs.CLOSE: "after its close"}
#: The role the phases print first: the largest block of agent time on a landing.
FIRST_ROLE = "conflict"


def phases(job: jobs.Job, now: float | None = None) -> dict[str, float]:
    """THE PHASES OF ONE JOB (module doc): the seconds between each fact of it and the next in time, summed under the
    phase the earlier fact begins, so they sum to the time from its first fact to its last. With `now`, a job in
    flight: the gap after its newest fact runs to `now`."""
    facts = sorted((float(at), i, str(kind)) for i, (kind, at) in enumerate(job.facts))
    if now is not None and facts:
        facts.append((max(now, facts[-1][0]), len(facts), ""))
    out: dict[str, float] = collections.defaultdict(float)
    for (t0, _, kind), (t1, _, _) in zip(facts, facts[1:]):
        out[PHASE[kind]] += t1 - t0
    return dict(out)


def phase_now(job: jobs.Job) -> str | None:
    """The phase a job in flight is in: the one its newest fact begins; None for a job with no fact."""
    facts = sorted((float(at), i, str(kind)) for i, (kind, at) in enumerate(job.facts))
    return PHASE[facts[-1][2]] if facts else None


def percentile90(xs: list[float]) -> float:
    """The 90th percentile by the nearest rank: the smallest value at or above nine tenths of them."""
    ordered = sorted(xs)
    return ordered[max(0, -(-9 * len(ordered) // 10) - 1)]


def phase_table(js: Iterable[jobs.Job]) -> dict[str, dict[str, Any]]:
    """{role: its ended jobs' phases} (module doc): `jobs` that have phases, `unmeasured` that have none, `wall_min`,
    and per phase the jobs that had it, its median and 90th percentile in minutes and its share of the wall time."""
    by_role: dict[str, list[dict[str, float]]] = collections.defaultdict(list)
    unmeasured: dict[str, int] = collections.Counter()
    for j in js:
        if j.outcome is None:
            continue
        ph = phases(j)
        if ph:
            by_role[j.role].append(ph)
        else:
            unmeasured[j.role] += 1
    table: dict[str, dict[str, Any]] = {}
    for role in sorted({*by_role, *unmeasured}):
        measured = by_role.get(role, [])
        wall = sum(sum(ph.values()) for ph in measured)
        rows = {}
        for name in PHASE.values():
            mins = [ph[name] / 60 for ph in measured if name in ph]
            if mins:
                rows[name] = {"jobs": len(mins), "median_min": round(statistics.median(mins), 1),
                              "p90_min": round(percentile90(mins), 1),
                              "share": round(60 * sum(mins) / wall, 3) if wall else 0.0}
        table[role] = {"jobs": len(measured), "unmeasured": unmeasured.get(role, 0), "wall_min": round(wall / 60, 1),
                       "phases": rows}
    return table


def render_phases(table: dict[str, dict[str, Any]]) -> list[str]:
    out = []
    for role in sorted(table, key=lambda r: (r != FIRST_ROLE, -table[r]["wall_min"], r)):
        t = table[role]
        out.append(f"  phases, {role}: {t['jobs']} job(s), {t['wall_min'] / 60:.1f} h of wall time"
                   + (f"; {t['unmeasured']} more with no facts" if t["unmeasured"] else ""))
        out += [f"    {name}: {p['jobs']} job(s), median {p['median_min']} min, p90 {p['p90_min']} min, "
                f"{100 * p['share']:.0f} % of the wall time" for name, p in t["phases"].items()]
    return out


def window_jobs(cdir: pathlib.Path, account: str, since: float, until: float) -> list[jobs.Job]:
    """The account's jobs registered in [since, until], the retired store's among them (jobs.load_retired)."""
    return [j for j in [*jobs.load_retired(cdir, since), *jobs.load(cdir)]
            if j.account == account and since <= j.started <= until]


def stamp(s: str) -> float:
    return dt.datetime.strptime(s, "%Y%m%dT%H%M%SZ").replace(tzinfo=dt.timezone.utc).timestamp()


def log_class(text: str) -> str:
    """A gate log's verdict class: its last verdict line, GREEN, RED or HUNG; NOT RUN, no line or anything else is NONE."""
    lines = [ln for ln in text.splitlines() if ln.startswith(VERDICT)]
    if not lines:
        return "NONE"
    v = lines[-1]
    return next((c for c in ("GREEN", "RED", "HUNG") if f"GATE: {c}" in v), "NONE")


def log_gates(logs: pathlib.Path) -> dict[str, list[Gate]]:
    """Every train gate log, by base train id, in gate order."""
    by: dict[str, list[tuple[str, int, Gate]]] = collections.defaultdict(list)
    for p in sorted(logs.glob("train-lane-*-gate*.log")) if logs.is_dir() else []:
        m = GATE_LOG.match(p.name)
        if not m:
            continue
        text = p.read_text(encoding="utf-8", errors="replace")
        rm = RUN_STAMP.search(text)
        minutes = round((p.stat().st_mtime - stamp(rm.group(1))) / 60, 1) if rm else 0.0
        subject = m.group(1) + (f"-{m.group(2)}" if m.group(2) else "")
        by[m.group(1)].append((subject, int(m.group(3)), Gate(subject, log_class(text), minutes)))
    return {k: [g for _, _, g in sorted(v, key=lambda x: (x[0], x[1]))] for k, v in by.items()}


def legacy_trains(history: pathlib.Path, logs: dict[str, list[Gate]]) -> list[Train]:
    """The trains of the retired history file, each with its gate logs (module doc)."""
    if not history.is_file():
        return []
    by: dict[str, list[dict[str, Any]]] = collections.OrderedDict()
    for line in history.read_text(encoding="utf-8").splitlines():
        if line.strip():
            ev = json.loads(line)
            if ev.get("train"):
                by.setdefault(str(ev["train"]).split("-b")[0], []).append(ev)
    out = []
    for tid, evs in by.items():
        built = next((e for e in evs if e["event"] == "built" and e["train"] == tid), None)
        fin = next((e for e in evs if e["event"] == "finished"), None)
        # the legacy search had no control at the base: every member it named was named without one
        out.append(Train(tid, list(built["members"]) if built else [], fin["outcome"] if fin else None,
                         logs.get(tid, []), "legacy", unprobed_names=1 if fin and fin.get("red") else 0))
    return out


def journal_train(path: pathlib.Path) -> Train | None:
    events = ts.read(path)
    st = ts.fold(events)
    if st is None:
        return None
    built = next((e for e in events if e["event"] == "built" and e.get("subject") == st.train), None)
    gates = [Gate(str(e["subject"]), str(e["class"]), float(e.get("minutes") or 0)) for e in events if e["event"] == "gate-read"]
    controlled = any((e["event"] == "probe" and e.get("target") == "base") or e["event"] == "control" for e in events)
    named = sum(len(e.get("named") or ({e["red"]: 0} if e.get("red") else {})) for e in events if e["event"] == "located")
    return Train(st.train, list(built["merged"]) if built else [], st.outcome if st.terminal else None, gates, "journal",
                 probes=sum(1 for e in events if e["event"] == "probe"), unprobed_names=0 if controlled else named)


def trains(cdir: pathlib.Path, account: str) -> list[Train]:
    """Every train of the account: its journal when it has one, else the legacy record (module doc)."""
    lane = cdir / "train-lane" / account
    journaled = {t.train: t for p in ts.journals(lane) if (t := journal_train(p)) is not None}
    legacy = [t for t in legacy_trains(lane / LEGACY_HISTORY, log_gates(cdir / LOGS)) if t.train not in journaled]
    return sorted([*legacy, *journaled.values()], key=lambda t: t.train)


def measure(ts_: Iterable[Train]) -> dict[str, Any]:
    """The headline tables of the design's section 1 over the trains."""
    tl = list(ts_)
    built = [t for t in tl if t.members]
    gates = [g for t in tl for g in t.gates]
    subsets = [g for g in gates if g.subset]
    by_size: dict[int, list[int]] = collections.defaultdict(lambda: [0, 0])
    for t in built:                       # red of built, as the baseline measured it: a train with no outcome is not red
        by_size[len(t.members)][0] += t.outcome == "red"
        by_size[len(t.members)][1] += 1
    hours = lambda gs: round(sum(g.minutes for g in gs) / 60, 1)  # noqa: E731
    return {
        "trains": len(tl), "built": len(built),
        "green": sum(t.outcome == "green" for t in tl), "red": sum(t.outcome == "red" for t in tl),
        "no_outcome": sum(t.outcome is None for t in built),
        "gates": len(gates), "by_class": dict(collections.Counter(g.cls for g in gates)),
        "gate_hours": hours(gates), "not_green_hours": hours([g for g in gates if g.cls != "GREEN"]),
        "subset_gates": len(subsets), "subset_hours": hours(subsets),
        "subset_green": sum(g.cls == "GREEN" for g in subsets),
        "probes": sum(t.probes for t in tl), "named_without_control": sum(t.unprobed_names for t in tl),
        "red_by_size": {str(k): f"{v[0]}/{v[1]}" for k, v in sorted(by_size.items())},
        "sources": dict(collections.Counter(t.source for t in tl)),
    }


def render(account: str, m: dict[str, Any]) -> list[str]:
    return [f"{account}: {m['built']} trains built ({m['trains']} records): {m['green']} green, {m['red']} red, "
            f"{m['no_outcome']} with no outcome",
            f"  {m['gates']} gates {m['by_class']}: {m['gate_hours']} gate-h, {m['not_green_hours']} not green",
            f"  attribution: {m['subset_gates']} subset gates, {m['subset_hours']} h, {m['subset_green']} green; "
            f"{m['probes']} probes; {m['named_without_control']} named with no control probe",
            f"  red by size: {m['red_by_size']}",
            f"  read from: {m['sources']}"]


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    ap.add_argument("--account", default=None, help="one account's lane (default: every lane)")
    ap.add_argument("--since", default="", help="the first train id counted (a stamp, e.g. 20261129T000000Z)")
    ap.add_argument("--until", default="", help="the last train id counted")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    root = cdir / "train-lane"
    accounts = [a.account] if a.account else sorted(p.name for p in root.iterdir() if p.is_dir()) if root.is_dir() else []
    out: dict[str, Any] = {}
    since = stamp(a.since) if a.since else time.time() - jobs.RETAIN_DAYS * 86400
    until = stamp(a.until) if a.until else float("inf")
    for acct in accounts:
        sel = [t for t in trains(cdir, acct) if t.train >= a.since and (not a.until or t.train <= a.until)]
        out[acct] = {**measure(sel), "phases": phase_table(window_jobs(cdir, acct, since, until))}
    if a.json:
        print(json.dumps(out, indent=1))
    else:
        for acct, m in out.items():
            print("\n".join([*render(acct, m), *render_phases(m["phases"])]))
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
