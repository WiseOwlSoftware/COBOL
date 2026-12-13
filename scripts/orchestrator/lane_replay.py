#!/usr/bin/env python3
"""lane_replay.py — THE LANES REPLAYED AGAINST PLANTED WORLDS (docs/rearchitecture/DESIGN-landing-pipeline.md section 11).

The train lane runs here through its effects table (`train_lane.Effects`) against a world of planted READY branches and
gates: no git, no gate and no agent. Two uses, both run by its self-test
(scripts/selftests/orchestrator/lane_replay/test_lane_replay.py):

  INCIDENTS  `testdata/lane_replay/<name>.json` beside this script holds a recorded failure: the world at its start (the journal,
             the READY branches, what each gate answers), where a crash is injected, and what must hold at the end (a
             terminal state within its ticks; events that must and must not appear; the gates launched). `incident` runs
             one and returns what failed.
  THE SWEEP  for every phase of the lane and every effect its row of `train_lane.PHASE_EFFECTS` names, `sweep` injects
             each of SystemExit, OSError and a kill, once before the effect and once after it and before its event, into
             every base scenario (SCENARIOS) that calls that effect in that phase, then ticks. It requires: no open train
             at the end; the world's outcome (what was released, shelved, marked SPLIT, recorded, and the gates launched)
             equal to the same scenario run with no crash, so every effect's result is applied once; no phase faulting
             more than FAULT_MAX times in a row. A (phase, effect) pair no scenario reaches is a failure: a phase or an
             effect added to the lane is swept by the table, and needs a scenario only when none reaches it.

A KILL is `Killed`, a KeyboardInterrupt: the guard lets it through as the host lets a killed process die, so the tick
ends with nothing journaled. SystemExit and OSError are what the guard journals as `fault`.
"""
from __future__ import annotations

import dataclasses
import json
import os
import pathlib
import sys
from typing import Any, Callable, Iterable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import reports as reports_mod  # noqa: E402
import train  # noqa: E402
import train_lane as tl  # noqa: E402
import train_state as ts  # noqa: E402

#: The world's clock starts here (train ids are the clock's), and moves TICK_S between ticks and a second per read.
EPOCH = 1_797_000_000.0
TICK_S = 600
TICKS = 40
#: A released train's members land this long after the release (the review and the merge queue).
LAND_S = 2 * TICK_S
KINDS = ("SystemExit", "OSError", "kill")
WHENS = ("before", "after")
PLAN = "plan"


class Killed(KeyboardInterrupt):
    """The process was killed mid-tick: nothing after this point of the tick happened, and nothing journaled it."""


@dataclasses.dataclass
class Injection:
    """Raise `kind` at the `when` of the first call (or `times` calls; 0 for every call) of `effect` in `phase`."""
    phase: str
    effect: str
    when: str
    kind: str
    times: int = 1
    fired: int = 0

    def hits(self, phase: str, effect: str) -> bool:
        return phase == self.phase and effect == self.effect and (self.times == 0 or self.fired < self.times)

    def fire(self) -> None:
        self.fired += 1
        if self.kind == "kill":
            raise Killed(f"killed at {self.when} {self.effect} in {self.phase}")
        if self.kind == "OSError":
            raise OSError(f"injected OSError at {self.when} {self.effect} in {self.phase}")
        if self.kind == "TrainError":
            raise train.TrainError(train.TrainError.MISSING, f"injected at {self.when} {self.effect} in {self.phase}")
        raise SystemExit(f"injected SystemExit at {self.when} {self.effect} in {self.phase}")


class World:
    """The planted world of one account's train lane (module doc). Every effect is an ENSURE as the real ones are, except
    `launch`, which starts a gate every time it is called: a lane that launches twice launches two gates.

    `verdicts`: {"<subset suffix or 'train'>#<launch n>": RED|GREEN|HUNG|NONE|RUNNING}; any other gate is RED when it holds
    a member of `red`, else GREEN. `build_fail`: {suffix: times the build refuses (TrainError GIT)}. `drop`: {suffix:
    {member: why}} a subset's pre-check drops. `refuse_release`: the number of releases refused (TrainError NOT_GREEN); `shelve_fail`, of shelves (OSError).
    `stale`: {branch: conflict} the merge calls stale. `waits`: {branch: member} the merge calls conflicting only with that
    member when it is chosen. A released train's members land (no live train carries them) LAND_S after the release.
    `closed_faults`: the lane-fault keys a closed note carries."""

    def __init__(self, root: pathlib.Path, ready: Iterable[str], *, red: Iterable[str] = (), verdicts: dict[str, str] | None = None,
                 build_fail: dict[str, int] | None = None, drop: dict[str, dict[str, str]] | None = None,
                 refuse_release: int = 0, shelve_fail: int = 0, stale: dict[str, str] | None = None,
                 waits: dict[str, str] | None = None, closed_faults: Iterable[str] = (),
                 members: dict[str, list[str]] | None = None, released: Iterable[str] = (), n: int = 20,
                 account: str = "mythos"):
        self.root, self.cdir, self.account = root, root / "coord", account
        self.cdir.mkdir(parents=True, exist_ok=True)
        rdir = root / "reports"
        rdir.mkdir(exist_ok=True)
        self.t = EPOCH
        self.readies: list[train.Ready] = []
        for i, b in enumerate(ready):
            p = rdir / f"w1{chr(ord('a') + i)}-PB{i + 1}-report.md"
            tip = f"{i + 1:x}" * 12
            p.write_text(f"READY\n# PB{i + 1}\n**Status:** READY · **branch:** `{b}` · **HEAD:** `{tip}` · **account:** "
                         f"`{account}`\n\n## Rule\nx\n", encoding="utf-8", newline="\n")
            os.utime(p, (EPOCH - 30 * 86400, EPOCH - 30 * 86400))
            rep = reports_mod.parse_report(p)
            assert rep is not None
            self.readies.append(train.Ready(b, rep, tip, account))
        self.red, self.n = set(red), n
        self.verdicts = dict(verdicts or {})
        self.build_fail = dict(build_fail or {})
        self.drop = dict(drop or {})
        self.refuse_release = refuse_release
        self.shelve_fail = shelve_fail
        self.stale = dict(stale or {})
        self.waits = dict(waits or {})
        self.lands_at: dict[str, float] = {}
        self.closed_faults = set(closed_faults)
        self.members: dict[str, list[str]] = {k: list(v) for k, v in (members or {}).items()}
        self.dropped: dict[str, dict[str, str]] = {}
        self.released: list[str] = list(released)
        self.gone: set[str] = {m for s in self.released for m in self.members.get(s, [])}
        self.shelved: list[str] = []
        self.marked: list[str] = []
        self.records: dict[str, tuple[str, int]] = {}
        self.launches: list[tuple[str, float]] = []
        self.notes: list[str] = []
        self.said: list[str] = []
        self.injection: Injection | None = None

    # ── the effects ──
    def now(self) -> float:
        self.t += 1
        return self.t

    @staticmethod
    def suffix(sid: str) -> str:
        return sid.rsplit("-", 1)[1] if "-" in sid else "train"

    def _ready(self) -> list[train.Ready]:
        return [r for r in self.readies if r.branch not in self.gone]

    def _select(self, ready: list[train.Ready], n: int) -> train.Selection:
        chosen: list[train.Ready] = []
        waits: dict[str, str] = {}
        for r in ready:
            if r.branch in self.stale:
                continue
            if self.waits.get(r.branch) in {c.branch for c in chosen}:
                waits[r.branch] = self.waits[r.branch]
                continue
            chosen.append(r)
        return train.Selection("base", tuple(chosen[:n]),
                               {b: c for b, c in self.stale.items() if b in {r.branch for r in ready}}, waits, {})

    def _carried(self) -> set[str]:
        return {m for s in self.released if self.t < self.lands_at.get(s, 0.0) for m in self.members.get(s, [])}

    def _build(self, sid: str, members: list[list[str]], base: str) -> dict[str, Any]:
        if sid not in self.members:
            if self.build_fail.get(self.suffix(sid), 0) > 0:
                self.build_fail[self.suffix(sid)] -= 1
                raise train.TrainError(train.TrainError.GIT, f"{sid}: planted build failure")
            dropped = {m: why for m, why in self.drop.get(self.suffix(sid), {}).items() if m in [x[0] for x in members]}
            self.members[sid] = [m[0] for m in members if m[0] not in dropped]
            self.dropped[sid] = dropped
            self.gone |= set(dropped)     # the pre-check's drop marks its member SPLIT
        return {"branch": f"train-{sid}", "worktree": str(self.root / "wt" / sid), "head": "c0ffee" + sid, "base": base,
                "merged": list(self.members[sid]), "dropped": dict(self.dropped.get(sid, {}))}

    def _launch(self, wt: str, log: pathlib.Path) -> int:
        self.launches.append((wt, self.t))
        return 4000 + len(self.launches)

    def _outcome(self, g: dict[str, Any], now: float) -> tuple[str, str, dict[str, list[str]]]:
        n = sum(1 for w, _ in self.launches if w == g["worktree"])     # the gate read is the worktree's latest
        key = f"{self.suffix(g['subject'])}#{max(n, 1)}"
        if key in self.verdicts:
            return self.verdicts[key], f"planted {key}", {}
        if set(g.get("members") or []) & self.red:
            return "RED", "run: RED", {"failed": ["Unit RED"], "unjudged": []}
        return "GREEN", "run: GREEN", {}

    def _release(self, sid: str) -> str:
        if sid not in self.released:
            if self.refuse_release > 0:
                self.refuse_release -= 1
                raise train.TrainError(train.TrainError.NOT_GREEN, f"NOT RELEASED: {sid}: planted refusal")
            self.released.append(sid)
            self.lands_at[sid] = self.t + LAND_S
            self.gone |= set(self.members[sid])
        return f"report-{sid}.md"

    def _shelve(self, sid: str, why: str) -> None:
        if self.shelve_fail > 0:
            self.shelve_fail -= 1
            raise OSError(f"{sid}: planted shelve failure")
        if sid not in self.shelved and sid not in self.released:
            self.shelved.append(sid)

    def _mark(self, branch: str, section: str, why: str) -> None:
        if branch not in self.marked:
            self.marked.append(branch)
            self.gone.add(branch)

    def _record(self, tid: str, outcome: str, gates: int) -> None:
        self.records[tid] = (outcome, gates)

    def phase(self) -> str:
        st = tl.open_train(self.cdir, self.account)
        if st is None:
            return PLAN
        return ts.PARKED if st.faults >= tl.FAULT_MAX else st.phase

    def effects(self) -> tl.Effects:
        def wrap(name: str, fn: Callable[..., Any]) -> Callable[..., Any]:
            def call(*a: Any) -> Any:
                inj = self.injection
                hit = inj is not None and inj.hits(self.phase(), name)
                if hit and inj.when == "before":
                    inj.fire()
                out = fn(*a)
                if hit and inj.when == "after":
                    inj.fire()
                return out
            return call
        raw = {"ready": self._ready, "carried": self._carried, "size": lambda: (self.n, "planted"), "docs_only": lambda r: False, "select": self._select,
               "build": self._build, "record_built": lambda tid, n, built: None, "launch": self._launch,
               "gate_since": lambda ref, since: any(w == ref["worktree"] and t >= since for w, t in self.launches),
               "outcome": self._outcome, "hang": lambda g: [{"tests": ["T.hung"], "paths": ["src/"]}], "release": self._release, "shelve": self._shelve,
               "mark": self._mark, "record": self._record, "notify": lambda s, b: self.notes.append(s),
               "lane_fault_closed": lambda k: k in self.closed_faults}
        return tl.Effects(**{k: wrap(k, v) for k, v in raw.items()}, account=self.account, now=self.now)

    # ── running ──
    def tick(self) -> None:
        try:
            tl.step(self.cdir, self.effects(), self.said.append)
        except Killed as exc:
            self.said.append(f"(killed: {exc})")

    def run(self, ticks: int = TICKS) -> None:
        """Tick up to `ticks` times, stopping once no train is open and no READY branch is left."""
        for _ in range(ticks):
            self.tick()
            self.t += TICK_S
            if tl.open_train(self.cdir, self.account) is None and not self._ready():
                return

    def lane(self) -> pathlib.Path:
        return tl.lane_dir(self.cdir, self.account)

    def outcome(self) -> dict[str, Any]:
        """What the run did to the world, by member set (train ids are the clock's, so a crash may shift them)."""
        def ms(sid: str) -> tuple[str, ...]:
            return tuple(sorted(self.members.get(sid, [sid])))
        launched: dict[tuple[str, ...], int] = {}
        for wt, _ in self.launches:
            launched[ms(pathlib.Path(wt).name)] = launched.get(ms(pathlib.Path(wt).name), 0) + 1
        return {"released": sorted(ms(s) for s in self.released), "shelved": sorted(ms(s) for s in self.shelved),
                "marked": sorted(self.marked), "records": sorted(self.records.values()),
                "launches": sorted(launched.items()),
                "finished": sorted((st.outcome or "none", st.phase) for st in ts.history(self.lane()))}

    def fault_runs(self) -> int:
        """The longest run of `fault` events in one phase of any journal."""
        worst = 0
        for path in ts.journals(self.lane()):
            run, phase = 0, None
            for ev in ts.read(path):
                if ev["event"] == "fault":
                    run = run + 1 if ev.get("phase") == phase else 1
                    phase = ev.get("phase")
                    worst = max(worst, run)
                else:
                    run, phase = 0, None
        return worst


# ── the sweep ──────────────────────────────────────────────────────────────────────────────────────────────────────
#: The base scenarios the sweep injects into: between them they call every effect of every row of PHASE_EFFECTS.
SCENARIOS: dict[str, dict[str, Any]] = {
    "green": {"ready": ["a", "b"]},
    "lone": {"ready": ["a"]},
    "red": {"ready": ["a", "b", "c"], "red": ["c"]},
    "unreproduced": {"ready": ["a", "b"], "verdicts": {"train#1": "RED"}},
    "unjudged": {"ready": ["a"], "verdicts": {"train#1": "NONE", "train#2": "NONE"}},
    "hung": {"ready": ["a", "b"], "verdicts": {"train#1": "HUNG"}},
    "unbuilt": {"ready": ["a", "b"], "build_fail": {"train": 1}},
    "dropped": {"ready": ["a", "b", "c"], "red": ["c"], "drop": {"b1": {"a": "planted audit red"}}},
    "park-unshelved": {"ready": ["a"], "refuse_release": tl.FAULT_MAX, "shelve_fail": 1},
    "parked-twice": {"ready": ["a"], "refuse_release": 2 * tl.FAULT_MAX, "closed_faults": ["GREEN:TrainError"]},
    "stale": {"ready": ["a", "b", "c"], "stale": {"c": "its merge conflicts in src/C.cs"}},
    "waits": {"ready": ["a", "b"], "waits": {"b": "a"}},
}


def world(root: pathlib.Path, scenario: dict[str, Any]) -> World:
    return World(root, scenario["ready"], red=scenario.get("red", ()), verdicts=scenario.get("verdicts"),
                 build_fail=scenario.get("build_fail"), drop=scenario.get("drop"),
                 refuse_release=int(scenario.get("refuse_release", 0)), shelve_fail=int(scenario.get("shelve_fail", 0)),
                 stale=scenario.get("stale"), waits=scenario.get("waits"),
                 closed_faults=scenario.get("closed_faults", ()))


def calls(root: pathlib.Path, scenario: dict[str, Any]) -> set[tuple[str, str]]:
    """The (phase, effect) pairs the scenario calls when nothing is injected."""
    w = world(root, scenario)
    seen: set[tuple[str, str]] = set()

    class Spy(Injection):
        def hits(self, phase: str, effect: str) -> bool:
            seen.add((phase, effect))
            return False
    w.injection = Spy("", "", "before", "kill")
    w.run()
    return seen


def sweep(root: pathlib.Path, kinds: Iterable[str] = KINDS, whens: Iterable[str] = WHENS) -> tuple[int, list[str]]:
    """THE SWEEP (module doc) -> (the runs made, a line per failure)."""
    failures: list[str] = []
    table = {(phase, eff) for phase, effs in tl.PHASE_EFFECTS.items() for eff in effs}
    reached: dict[str, set[tuple[str, str]]] = {}
    baseline: dict[str, dict[str, Any]] = {}
    for name, sc in SCENARIOS.items():
        reached[name] = calls(root / f"{name}-spy", sc)
        w = world(root / f"{name}-base", sc)
        w.run()
        baseline[name] = w.outcome()
        if tl.open_train(w.cdir, w.account) is not None:
            failures.append(f"{name}: the scenario leaves a train open with nothing injected")
    for pair in sorted(table - set().union(*reached.values())):
        failures.append(f"{pair[0]} / {pair[1]}: no scenario calls this effect in this phase: it is unswept")
    runs = 0
    fired: set[tuple[str, str, str, str]] = set()
    unfired: set[tuple[str, str, str, str]] = set()
    for name, sc in SCENARIOS.items():
        for phase, eff in sorted(reached[name] & table):
            for kind in kinds:
                for when in whens:
                    runs += 1
                    w = world(root / f"{name}-{phase}-{eff}-{kind}-{when}", sc)
                    w.injection = Injection(phase, eff, when, kind)
                    w.run()
                    label = f"{name}: {kind} {when} {eff} in {phase}"
                    if not w.injection.fired:
                        unfired.add((phase, eff, kind, when))    # the effect itself raised in this scenario
                        continue
                    fired.add((phase, eff, kind, when))
                    if (st := tl.open_train(w.cdir, w.account)) is not None:
                        failures.append(f"{label}: train {st.train} still open in {st.phase} after {TICKS} ticks")
                    if (got := w.outcome()) != baseline[name]:
                        diff = {k: (got[k], baseline[name][k]) for k in got if got[k] != baseline[name][k]}
                        failures.append(f"{label}: the world differs from the run with no crash: {diff}")
                    if w.fault_runs() > tl.FAULT_MAX:
                        failures.append(f"{label}: {w.fault_runs()} faults in a row in one phase, past FAULT_MAX")
    for phase, eff, kind, when in sorted(unfired - fired):
        failures.append(f"{kind} {when} {eff} in {phase}: no scenario fired it (the effect raised in every one)")
    return runs, failures


def no_train(w: World, exp: dict[str, Any]) -> list[str]:
    """An incident whose every READY branch is stale against main: no train is planned, each branch's report turns
    SPLIT, and the lane journal records each with its conflict (`stale`)."""
    out = []
    if trains := [s.train for s in ts.history(w.lane())]:
        out.append(f"trains were planned ({trains}); a branch stale against main rides none")
    if sorted(w.marked) != sorted(exp["stale"]):
        out.append(f"marked SPLIT {sorted(w.marked)}, expected {sorted(exp['stale'])}")
    got = {e["branch"]: e.get("conflict") for e in ts.lane_events(w.lane()) if e.get("event") == "stale"}
    for branch, conflict in exp["stale"].items():
        if conflict not in str(got.get(branch)):
            out.append(f"{branch}: the lane journal records {got.get(branch)!r}, not its conflict {conflict!r}")
    return out


# ── the incidents ──────────────────────────────────────────────────────────────────────────────────────────────────
def incident(root: pathlib.Path, path: pathlib.Path) -> list[str]:
    """Replay one recorded incident (module doc) -> a line per expectation it fails."""
    spec = json.loads(path.read_text(encoding="utf-8"))
    w = World(root, spec["ready"], red=spec.get("red", ()), verdicts=spec.get("verdicts"),
              members=spec.get("members"), released=spec.get("released", ()), refuse_release=int(spec.get("refuse_release", 0)),
              account=spec.get("account", "mythos"), stale=spec.get("stale"))
    for wt in spec.get("launched", []):
        w.launches.append((str(root / "wt" / wt), EPOCH - 1))
    t = EPOCH - 100
    for ev in spec.get("journal", []):
        ev = dict(ev)
        kind = ev.pop("event")
        if kind == "built":
            ev = {"branch": f"train-{ev['subject']}", "worktree": str(root / "wt" / ev["subject"]), "head": "c0ffee" + ev["subject"],
                  "base": "base", "dropped": {}, **ev}
        if kind == "gate-launched":
            ev = {"worktree": str(root / "wt" / ev["subject"]), "head": "c0ffee" + ev["subject"], "launched": EPOCH - 1, **ev}
        t += 1
        ts.append(ts.journal_path(w.lane(), spec["train"]), t, kind, **ev)
    if crash := spec.get("crash"):
        w.injection = Injection(crash["phase"], crash["effect"], crash["when"], crash["kind"], int(crash.get("times", 1)))
    w.run(int(spec.get("ticks", TICKS)))
    exp = spec["expect"]
    out: list[str] = []
    if exp.get("no_train"):
        return [*out, *no_train(w, exp)]
    events = ts.read(ts.journal_path(w.lane(), spec["train"]))
    st = ts.fold(events)
    if st is None or st.phase != exp["phase"]:
        out.append(f"train {spec['train']} ends {st.phase if st else 'unread'}, expected {exp['phase']}")
    if "outcome" in exp and (st is None or st.outcome != exp["outcome"]):
        out.append(f"its outcome is {st.outcome if st else None}, expected {exp['outcome']}")
    names = [e["event"] for e in events]
    for name in exp.get("events", []):
        if name not in names:
            out.append(f"no `{name}` event in its journal ({names})")
    for name in exp.get("not_events", []):
        if name in names:
            out.append(f"a `{name}` event in its journal, which must not appear ({names})")
    for subject, n in exp.get("launches", {}).items():
        got = sum(1 for wt, _ in w.launches if pathlib.Path(wt).name == subject) - spec.get("launched", []).count(subject)
        if got != n:
            out.append(f"{got} gate(s) of {subject} launched, expected {n}")
    if "released" in exp and sorted(w.released) != sorted(exp["released"]):
        out.append(f"released {sorted(w.released)}, expected {sorted(exp['released'])}")
    if w.fault_runs() > tl.FAULT_MAX:
        out.append(f"{w.fault_runs()} faults in a row in one phase, past FAULT_MAX {tl.FAULT_MAX}")
    if exp.get("lane_free") and tl.open_train(w.cdir, w.account) is not None:
        out.append("a train is still open: the lane is held")
    for branch in exp.get("planned_again", []):
        if not any(branch in [m[0] for m in s.members] for s in ts.history(w.lane()) if s.train != spec["train"]):
            out.append(f"{branch} rode no later train: the park held the lane")
    return out
