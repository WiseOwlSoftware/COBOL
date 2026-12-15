#!/usr/bin/env python3
"""lane_replay.py — THE LANES REPLAYED AGAINST PLANTED WORLDS (docs/rearchitecture/DESIGN-landing-pipeline.md section 11).

The train lane runs here through its effects table (`train_lane.Effects`) against a world of planted READY branches and
gates: no git, no gate and no agent. Two uses, both run by its self-test (scripts/selftests/orchestrator/lane_replay/:
the incidents in test_lane_replay.py, THE SWEEP in parts, a case file per kind and point, test_sweep_<kind>_<when>.py):

  INCIDENTS  `testdata/lane_replay/<name>.json` beside this script holds a recorded failure: the world at its start (the journal,
             the READY branches, the READY branches with no stamp and what each stamp answers, what each gate answers),
             where a crash is injected, and what must hold at the end (a terminal state within its ticks; events that
             must and must not appear; the gates launched; the members of the first train; what was stamped and what
             turned SPLIT; of a train the lane keeps, its own gates, its holds and the trains its members ride, `kept`).
             `incident` runs one and returns what failed.
  THE SWEEP  for every phase of the lane, the two stamp steps among them, and every effect its row of
             `train_lane.PHASE_EFFECTS` names, `sweep` injects each of SystemExit, OSError and a kill, once before the
             effect and once after it and before its event, into every base scenario (SCENARIOS) that calls that effect
             in that phase, then ticks. It requires: no open train at the end; the world's outcome (what was released,
             shelved, marked SPLIT, recorded, stamped, the gates launched and the stamps started) equal to the same
             scenario run with no crash, so every effect's result is applied once; no phase of a train's or a stamp's
             journal faulting more than FAULT_MAX times in a row. A (phase, effect) pair no scenario reaches is a failure:
             a phase or an effect added to the lane is swept by the table, and needs a scenario only when none reaches it.
  OBSERVED   every scenario is also run with OBSERVING ticks in which the driver does not act (`train_lane.observe`)
             before each acting tick, so they fall at every point of every train's life; the OBSERVE row's effects (the
             observing half's reads, a stamp's among them) are swept in those runs. `observed_failures` requires of
             each: the end of the run with acting ticks alone (the outcome, no open train, the same faults), one `held`
             per hold and its `hold-ended`, and no effect but the OBSERVE row's called while the driver does not act.

A KILL is `Killed`, a KeyboardInterrupt: the guard lets it through as the host lets a killed process die, so the tick
ends with nothing journaled. SystemExit and OSError are what the guard journals as `fault`; an observing tick journals
none (it says what failed, and the next acting tick meets it).

THE LEASES (DESIGN-landing-pipeline.md section 9.1). The world keeps each worktree's lease as the lock would: the lane's
take resumes its holder's own live lease, takes over one of another boot (a host restart, `reboots`) and is refused by
another holder's live one; a planted SECOND STARTER (`starters`: a finisher, a hand dispatch) tries the same take at its
tick, and holds the worktree or is refused. A gate or probe started while a second starter holds its worktree is
counted (`beside`): the two-takers harm, which the take must make impossible. The outcome carries the leases left held,
so the sweep requires every crash to leave none behind.
"""
from __future__ import annotations

import calendar
import dataclasses
import json
import os
import pathlib
import sys
import time
from typing import Any, Callable, Iterable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import jobs  # noqa: E402  (the finisher job of MAIN RED a scenario plants: jobs.main_id)
import probe  # noqa: E402  (scripts/: the answers the world's probe gives, in the probe's words)
import reports as reports_mod  # noqa: E402
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's reading of a planted report)
from standard_streams import ensure_utf8  # noqa: E402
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
#: The observing ticks before each acting tick of an OBSERVED run (module doc): two, so a hold spans more than one tick
#: and its `held` must be an ensure.
OBSERVING = 2
#: The why an observing tick of the harness passes (`train_lane.observe`).
OBSERVE_WHY = "the replayed driver observes"


def utc(text: str) -> float:
    """The epoch time of an incident's UTC stamp (`%Y-%m-%dT%H:%M:%SZ`)."""
    return float(calendar.timegm(time.strptime(text, "%Y-%m-%dT%H:%M:%SZ")))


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

    The survey holds one branch of the account in flight by its own work, sharing no commit with any READY branch, so a
    lone READY branch has a possible partner and waits its bound (`train.possible_partners`), which every report, a month
    old, has passed.

    `verdicts`: {"train#<launch n>": RED|GREEN|HUNG|NONE|RUNNING}, the n-th gate of each train's worktree, or
    {"train<k>#<launch n>": ...} of the k-th train built alone (it wins over the first form); any other gate is RED
    exactly when a check fails on its member set (`failing`). THE CHECKS (DESIGN-landing-pipeline.md section 4), each seen the
    same way by a whole gate and by a probe unless said: `red` members each fail `Unit::<member>.red`; `main_red` checks
    fail at the base until main moves (`main_moves`: the tick at which origin/main's head becomes `moved`, where they
    pass), and `main_job` plants the finisher job of that red (jobs.main_id of the base) ended so, which the planner's
    rule of who has the red reads (DESIGN-landing-pipeline.md section 4.1): a DONE one closed, its fix READY nowhere and
    never on main (`on_main` holds no commit); `theirs_job` plants the other account's lane holding the same red at an
    older base, its record naming its finisher job ended so (a DONE one closed, its fix on its way), which this lane's
    record is born naming (train_lane.fix_on_its_way); `merge_only`: {check: [members]} fails only with all of them
    merged; `adds`: {member: [checks]} the checks a member adds (a self-test, a case, an audit of its own): a tree that
    does not merge it does not have them, so no gate there fails them and a probe there answers ABSENT;
    `flaky`: {check: k} fails the whole gate of each of the first k trains and never a probe (a red only the population
    shows, which the re-observation at the train's head passes: a flake); `population`: {check: [members]} fails every
    whole-population gate holding them and never a probe; `unobserved`: the first
    probes that answer UNOBSERVED; `findings`: {member: [check, line]} fails the check wherever the member is merged, and a
    gate holding it itemizes the line under its verdict (a generator's `REFUSED <path>: ...`); `paths`: {member: [the
    paths it changes]}. `build_fail`: {"train": times a train's build refuses (TrainError GIT)}. `drop`: {"train":
    {member: why}} a train's pre-check drops. `refuse_release`: the number of releases refused (TrainError NOT_GREEN);
    `shelve_fail`, of shelves (OSError). `stale`: {branch: conflict} the merge calls stale. `waits`: {branch: member} the
    merge calls conflicting only with that member when it is chosen. A released train's members land (no live train
    carries them) LAND_S after the release. `closed_faults`: the lane-fault keys a closed note carries; `filed`: the
    checks an open kb/Work defect names; a flake the lane files (`file_flake`, kept in `flake_files`) is named from then on.
    `again`: {"train#<n>": [cases]} a GREEN gate observed and passed only the
    second time (its record's `observed_again`); `filed_at`: {case: the tick from which an open defect names it in
    `flaky_cases`}. Every gate read carries its run (`<n>-<subject>`) and its host's reading. `gate_s` and `probe_s`:
    every gate and every probe RUNS this long after its launch (a recorded gate's own time), then answers.
    `reboots`: the ticks at which the host restarts (every lease then held is another boot's); `starters`:
    [{at, worktree, holder, for}] a second starter that tries to take the worktree `worktree` (`train`, the first
    train's, or `probe`) at tick `at` and, when the take is its, holds it `for`
    ticks (module doc, THE LEASES). The host and the second starters move at every tick, acting or observing.
    THE STAMP (section 5.2): `ready` branches are READY and stamped at their HEAD; `unstamped` ones are READY with no
    stamp, and the lane stamps each: `stamps`: {branch: each stamp's answer in turn, a verdict (WRITTEN, RED, REFUSED,
    or DIED for a stamp that ends with no answer) or a recorded answer dict}, WRITTEN when none is left. A stamp runs
    once per answer file (an ensure, as ready.launch is); it reads RUNNING the first time and its answer, fixed, after;
    a WRITTEN answer stamps the report, so the branch is READY from then on.

    `observe_tick` is a tick in which the driver does not act (`train_lane.observe`): while it runs the world's phase is
    OBSERVE, and every effect it reaches is kept in `observed_effects`."""

    def __init__(self, root: pathlib.Path, ready: Iterable[str], *, red: Iterable[str] = (), verdicts: dict[str, str] | None = None,
                 build_fail: dict[str, int] | None = None, drop: dict[str, dict[str, str]] | None = None,
                 refuse_release: int = 0, shelve_fail: int = 0, stale: dict[str, str] | None = None,
                 waits: dict[str, str] | None = None, closed_faults: Iterable[str] = (),
                 members: dict[str, list[str]] | None = None, released: Iterable[str] = (), n: int = 20,
                 account: str = "mythos", main_red: Iterable[str] = (), main_moves: int | None = None,
                 merge_only: dict[str, list[str]] | None = None, adds: dict[str, list[str]] | None = None,
                 flaky: dict[str, int] | None = None,
                 unobserved: int = 0, filed: Iterable[str] = (), population: dict[str, list[str]] | None = None,
                 findings: dict[str, list[str]] | None = None, paths: dict[str, list[str]] | None = None,
                 again: dict[str, list[str]] | None = None, filed_at: dict[str, int] | None = None,
                 gate_s: float = 0.0, probe_s: float = 0.0,
                 reboots: Iterable[int] = (), starters: list[dict[str, Any]] | None = None,
                 unstamped: Iterable[str] = (), stamps: dict[str, list[Any]] | None = None,
                 main_job: str | None = None, theirs_job: str | None = None):
        self.root, self.cdir, self.account = root, root / "coord", account
        self.cdir.mkdir(parents=True, exist_ok=True)
        if theirs_job is not None:
            other = next(p for p in ("operator", "mythos") if p != account)
            jobs.save(self.cdir, jobs.Job(jobs.main_id("older"), jobs.main_branch("older"), jobs.MAIN, EPOCH, EPOCH,
                                          pid=1, outcome=theirs_job, argv=["claude"], account=other, why="planted",
                                          closed="c" * 40 if theirs_job == "DONE" else None))
            tl.lane_dir(self.cdir, other).mkdir(parents=True, exist_ok=True)
            tl.coord.write_json(tl.lane_dir(self.cdir, other) / tl.MAIN_RED,
                                {"base": "older", "checks": list(main_red), "train": "T0",
                                 "job": jobs.main_id("older")})
        if main_job is not None:
            jobs.save(self.cdir, jobs.Job(jobs.main_id("base"), jobs.main_branch("base"), jobs.MAIN, EPOCH, EPOCH,
                                          pid=1, outcome=main_job, argv=["claude"], account=account, why="planted",
                                          closed="c" * 40 if main_job == "DONE" else None))
        rdir = root / "reports"
        rdir.mkdir(exist_ok=True)
        self.t = EPOCH
        self.readies: list[train.Ready] = []
        self.unstamped: list[train.Ready] = []
        for i, (b, stamped) in enumerate([*((b, True) for b in ready), *((b, False) for b in unstamped)]):
            p = rdir / f"w1{chr(ord('a') + i)}-PB{i + 1}-report.md"
            tip = f"{i + 1:x}" * 12
            stamp = f"**ready-check:** `{tip}` · audits GREEN · preflight GREEN (9 classes)\n" if stamped else ""
            p.write_text(f"READY\n# PB{i + 1}\n**Status:** READY · **branch:** `{b}` · **HEAD:** `{tip}` · **account:** "
                         f"`{account}`\n{stamp}\n## Rule\nx\n", encoding="utf-8", newline="\n")
            os.utime(p, (EPOCH - 30 * 86400, EPOCH - 30 * 86400))
            rep = reports_mod.parse_report(p)
            assert rep is not None and lane_import.ready(rep) == stamped and lane_import.unstamped(rep) != stamped
            (self.readies if stamped else self.unstamped).append(train.Ready(b, rep, tip, account))
        self.stamp_script: dict[str, list[Any]] = {b: list(v) for b, v in (stamps or {}).items()}
        self.stamp_runs: dict[str, dict[str, Any]] = {}     # answer file -> the stamp request: one run per answer file
        self.stamp_reads: dict[str, int] = {}
        self.stamp_answers: dict[str, tuple[str, dict[str, Any]]] = {}   # answer file -> its answer, fixed once it ends
        self.stamped: list[str] = []                         # the branches a stamp left stamped, in order
        self.mark_text: dict[str, str] = {}                  # branch -> its SPLIT section's heading and its evidence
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
        self.records: dict[str, str] = {}
        self.launches: list[tuple[str, float]] = []
        self.notes: list[str] = []
        self.said: list[str] = []
        self.injection: Injection | None = None
        self.main_red = list(main_red)
        self.main_moves = None if main_moves is None else EPOCH + main_moves * TICK_S
        self.merge_only = {k: list(v) for k, v in (merge_only or {}).items()}
        self.adds = {k: list(v) for k, v in (adds or {}).items()}
        self.flaky = dict(flaky or {})
        self.population = {k: list(v) for k, v in (population or {}).items()}
        self.unobserved = unobserved
        self.filed = set(filed)
        self.findings = {k: list(v) for k, v in (findings or {}).items()}
        self.paths = {k: list(v) for k, v in (paths or {}).items()}
        self.again = {k: list(v) for k, v in (again or {}).items()}
        self.filed_at = {c: EPOCH + k * TICK_S for c, k in (filed_at or {}).items()}
        self.bases: dict[str, str] = {}                  # train -> the base it was built on (a head probe's tree)
        self.flake_files: list[tuple[str, str, tuple[str, ...]]] = []   # (train, base, checks) each `file_flake` filed
        self.probes: dict[str, dict[str, Any]] = {}     # answer file -> the probe request: one run per answer file
        self.answers: dict[str, dict[str, str]] = {}    # answer file -> its answers, fixed when first read
        self.probe_wt = str(root / "wt" / "lane-probe")
        self.worktrees: set[str] = set()                # the worktrees standing (a build or a probe creates one)
        self.leases: dict[str, tuple[str, str, int]] = {}   # worktree -> (holder, lease id, boot): the locks
        self.boot = 0
        self.lease_n = 0
        self.reboots = sorted(set(reboots))
        self.starters = [dict(x, took=None, done=False, refused=0, whys=[]) for x in (starters or [])]
        self.stolen: list[tuple[str, str, str]] = []    # (worktree, the stale lease's holder, its taker)
        self.beside: list[str] = []                     # gates and probes started while a second starter held the worktree
        self.presented: list[tuple[str, str | None]] = []   # (worktree, lease) each gate launch presented
        self.gate_s, self.probe_s = float(gate_s), float(probe_s)
        self.observing = False                         # an observing tick runs (`observe_tick`)
        self.observed_effects: list[str] = []           # every effect an observing tick reached, in order

    # ── the effects ──
    def now(self) -> float:
        self.t += 1
        return self.t

    def _ready(self) -> list[train.Ready]:
        return [r for r in self.readies if r.branch not in self.gone]

    def _markable(self, branch: str, tip: str) -> bool:
        return any(r.branch == branch and r.tip == tip for r in self._ready())

    def head(self) -> str:
        """origin/main's head: `base` until main moves, then `moved`, where the main reds pass."""
        return "moved" if self.main_moves is not None and self.t >= self.main_moves else "base"

    def failing(self, members: Iterable[str], base: str, whole_train: str | None = None, gate: bool = False) -> list[str]:
        """The checks that fail on `base` with `members` merged (class doc); `gate`: a whole-population gate (a
        `population` red shows only there), `whole_train`: the train whose own gate it is (a flaky red shows only there)."""
        ms = set(members)
        out = [c for c in self.main_red if base == "base"]
        out += [f"Unit::{m}.red" for m in sorted(ms & self.red)]
        out += [self.findings[m][0] for m in sorted(ms & set(self.findings))]
        out += [c for c, need in self.merge_only.items() if set(need) <= ms]
        out += [c for c, need in self.population.items() if gate and set(need) <= ms]
        if whole_train is not None:
            trains = list(self.members)
            k = trains.index(whole_train) if whole_train in trains else len(trains)
            out += [c for c, times in self.flaky.items() if k < times]
        lacks = self.lacks(ms)
        return [c for c in out if c not in lacks]

    def lacks(self, members: Iterable[str]) -> set[str]:
        """The checks a tree with `members` merged does not have: each one a member it does not merge adds (`adds`)."""
        ms = set(members)
        return {c for m, cs in self.adds.items() if m not in ms for c in cs}

    def _probe(self, req: dict[str, Any], answer: pathlib.Path) -> int:
        if str(answer) not in self.probes:
            self._beside(self.probe_wt)
        self.probes.setdefault(str(answer), dict(req))
        self.worktrees.add(self.probe_wt)
        return 7000 + list(self.probes).index(str(answer))

    def _probe_answer(self, p: dict[str, Any], now: float) -> tuple[str, dict[str, str], str]:
        key = str(p["answer"])
        if now < (end := float(p.get("launched") or 0) + self.probe_s):
            return "RUNNING", {}, f"planted probe runs until {ts.now_iso(end)}"
        if key not in self.answers:
            req = self.probes[key]
            if self.unobserved > 0:
                self.unobserved -= 1
                self.answers[key] = {c: probe.UNOBSERVED for c in req["checks"]}
            else:
                head = req.get("target") == train.HEAD
                merged = list(req.get("members") or []) if head else [m for m, _ in req.get("merge") or []]
                base = self.bases.get(str(req.get("subject")), "base") if head else req["base"]
                fails, lacks = set(self.failing(merged, base)), self.lacks(merged)
                self.answers[key] = {c: probe.ABSENT if c in lacks else probe.FAIL if c in fails else probe.PASS
                                     for c in req["checks"]}
        return "DONE", dict(self.answers[key]), "planted probe"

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
        return train.Selection(self.head(), tuple(chosen[:n]),
                               {b: c for b, c in self.stale.items() if b in {r.branch for r in ready}}, waits, {})

    def _carried(self) -> set[str]:
        return {m for s in self.released if self.t < self.lands_at.get(s, 0.0) for m in self.members.get(s, [])}

    def _build(self, sid: str, members: list[list[str]], base: str) -> dict[str, Any]:
        wt = str(self.root / "wt" / sid)
        if sid not in self.members:
            if self.build_fail.get("train", 0) > 0:
                self.build_fail["train"] -= 1
                raise train.TrainError(train.TrainError.GIT, f"{sid}: planted build failure")
            dropped = {m: why for m, why in self.drop.get("train", {}).items() if m in [x[0] for x in members]}
            self.members[sid] = [m[0] for m in members if m[0] not in dropped]
            self.dropped[sid] = dropped
            self.bases[sid] = base
            self.gone |= set(dropped)     # the pre-check's drop marks its member SPLIT
        lease = self._take(wt, sid)
        self.worktrees.add(wt)
        return {"branch": f"train-{sid}", "worktree": wt, "head": "c0ffee" + sid, "base": base,
                "merged": list(self.members[sid]), "dropped": dict(self.dropped.get(sid, {})), "lease": lease}

    def _launch(self, wt: str, log: pathlib.Path, lease: str | None) -> int:
        self._beside(wt)
        self.launches.append((wt, self.t))
        self.presented.append((wt, lease))
        return 4000 + len(self.launches)

    # ── the leases (module doc, THE LEASES) ──
    def _take(self, wt: str, holder: str) -> str:
        """The take as the lock answers it: the holder's own live lease resumed, one of another boot taken over (`stolen`),
        another holder's live lease LeaseHeld, naming it."""
        held = self.leases.get(wt)
        if held is not None and held[2] == self.boot:
            if held[0] == holder:
                return held[1]
            raise tl.worktree_lease.LeaseHeld(f"{wt} is held by a lease {held[1]} held by {held[0]}")
        if held is not None:
            self.stolen.append((wt, held[0], holder))
        self.lease_n += 1
        self.leases[wt] = (holder, f"L-{self.lease_n}", self.boot)
        return self.leases[wt][1]

    def _lease(self, wt: str, holder: str, why: str) -> str | None:
        return self._take(wt, holder) if wt in self.worktrees else None

    def _unlease(self, wt: str, lease_id: str) -> bool:
        if self.leases.get(wt, ("", "", 0))[1] == lease_id:
            del self.leases[wt]
        return True

    def _lane_leases(self) -> list[str]:
        """The worktrees whose lease the lane holds (a second starter's are not the lane's)."""
        return [wt for wt, (holder, _, _) in self.leases.items() if holder not in {x["holder"] for x in self.starters}]

    def _beside(self, wt: str) -> None:
        """A gate or probe starts in `wt`: counted when a second starter holds it (module doc)."""
        if any(x["took"] is not None and not x["done"] and self._starter_wt(x) == wt
               and self.leases.get(wt, ("",))[0] == x["holder"] for x in self.starters):
            self.beside.append(wt)

    def _starter_wt(self, x: dict[str, Any]) -> str | None:
        if x["worktree"] == "probe":
            return self.probe_wt
        trains = ts.history(self.lane())
        if not trains:
            return None
        tid = trains[0].train
        return str(self.root / "wt" / tid)

    def _moves(self) -> None:
        """What happens beside the lane at this tick: a host restart, a second starter's lease ending, a second starter's
        take (module doc)."""
        k = int((self.t - EPOCH) // TICK_S)
        if k in self.reboots:
            self.boot += 1
        for x in self.starters:
            wt = self._starter_wt(x)
            if x["done"] or wt is None or k < int(x["at"]):
                continue
            if x["took"] is not None:
                if k >= x["took"] + int(x.get("for", 1)):
                    if self.leases.get(wt, ("",))[0] == x["holder"]:
                        del self.leases[wt]
                    x["done"] = True
                continue
            try:
                self._take(wt, x["holder"])
                self.worktrees.add(wt)
                x["took"] = k
            except tl.worktree_lease.LeaseHeld as exc:
                x["refused"] += 1
                x["whys"].append(str(exc))

    def _outcome(self, g: dict[str, Any], now: float) -> tuple[str, str, dict[str, Any]]:
        n = sum(1 for w, _ in self.launches if w == g["worktree"])     # the gate read is the worktree's latest
        trains = list(self.members)
        k = trains.index(g["subject"]) + 1 if g["subject"] in trains else 0
        key = next((x for x in (f"train{k}#{max(n, 1)}", f"train#{max(n, 1)}") if x in self.verdicts),
                   f"train#{max(n, 1)}")
        if now < (end := float(g.get("launched") or 0) + self.gate_s):
            return "RUNNING", f"planted {key}: runs until {ts.now_iso(end)}", {}
        read = {"run": f"{max(n, 1):06d}-{g['subject']}", "host": "no resource signature", "again": self.again.get(key, [])}
        if key in self.verdicts:
            return self.verdicts[key], f"planted {key}", read
        sid = g["subject"]
        fails = self.failing(g.get("members") or [], str(g.get("base") or "base"), sid, gate=True)
        if fails:
            lines = [self.findings[m][1] for m in sorted(set(g.get("members") or []) & set(self.findings))]
            return "RED", "run: RED", {**read, "failed": ["Unit RED"], "unjudged": [], "checks": fails, "findings": lines}
        return "GREEN", "run: GREEN", read

    def _changed(self, base: str, tip: str) -> list[str]:
        return next((self.paths.get(r.branch, []) for r in self.readies if r.tip == tip), [])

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

    def _mark(self, branch: str, heading: str, why: str) -> None:
        if branch not in self.marked:
            self.marked.append(branch)
            self.mark_text[branch] = f"{heading}\n{why}"
            self.gone.add(branch)

    def _unstamped(self) -> list[train.Ready]:
        return [r for r in self.unstamped if r.branch not in self.gone]

    def _stamp(self, req: dict[str, Any], answer: pathlib.Path) -> int:
        self.stamp_runs.setdefault(str(answer), dict(req))
        return 9000 + list(self.stamp_runs).index(str(answer))

    def _stamp_answer(self, started: dict[str, Any]) -> tuple[str, dict[str, Any]]:
        key = str(started["answer"])
        self.stamp_reads[key] = self.stamp_reads.get(key, 0) + 1
        if key not in self.stamp_answers and self.stamp_reads[key] == 1:
            return "RUNNING", {"why": f"planted pid {started.get('pid')}"}
        if key not in self.stamp_answers:
            branch = self.stamp_runs[key]["branch"]
            script = self.stamp_script.get(branch) or []
            got = script.pop(0) if script else "WRITTEN"
            got = got if isinstance(got, dict) else {"verdict": got}
            if got["verdict"] == "DIED":
                self.stamp_answers[key] = ("DIED", {"why": "planted: the stamp ended with no answer file"})
            else:
                self.stamp_answers[key] = ("DONE", {"worktree": f"wt/{branch}", "fell": [], **got,
                                                    "head": self.stamp_runs[key]["head"]})
            if got["verdict"] == "WRITTEN":
                ready = next(r for r in self.unstamped if r.branch == branch)
                self.unstamped.remove(ready)
                self.readies.append(ready)
                self.stamped.append(branch)
        state, answer = self.stamp_answers[key]
        return state, dict(answer)

    def _record(self, tid: str, outcome: str) -> None:
        self.records[tid] = outcome

    def _file_flake(self, tid: str, base: str, checks: list[str], why: str) -> dict[str, str]:
        """The lane files a flake (`train_lane.file_flake`): an ensure, one note per check, named open from then on."""
        if not any(t == tid for t, _, _ in self.flake_files):
            self.flake_files.append((tid, base, tuple(checks)))
        self.filed |= set(checks)
        return {c: f"PB{9000 + sorted(self.filed).index(c)}" for c in checks}

    def phase(self) -> str:
        """The PHASE_EFFECTS row of the call being made: OBSERVE while the driver does not act (`observe_tick`),
        else the row of the innermost step on the stack (STAMP_STEPS, or a phase's STEPS: a step's effects stay its
        row's after it finishes the train, as the drift case reads them), else the open train's phase, else PLAN."""
        if self.observing:
            return ts.OBSERVE
        rows = {fn.__code__: row for row, fn in [*tl.STAMP_STEPS.items(), *tl.STEPS.items()]}
        frame = sys._getframe(1)
        while frame is not None:
            if frame.f_code in rows:
                return rows[frame.f_code]
            frame = frame.f_back
        st = tl.open_train(self.cdir, self.account)
        if st is None:
            return PLAN
        return ts.PARKED if st.faults >= tl.FAULT_MAX else st.phase

    def effects(self) -> tl.Effects:
        def wrap(name: str, fn: Callable[..., Any]) -> Callable[..., Any]:
            def call(*a: Any) -> Any:
                if self.observing:
                    self.observed_effects.append(name)
                inj = self.injection
                hit = inj is not None and inj.hits(self.phase(), name)
                if hit and inj.when == "before":
                    inj.fire()
                out = fn(*a)
                if hit and inj.when == "after":
                    inj.fire()
                return out
            return call
        raw = {"ready": self._ready, "markable": self._markable, "carried": self._carried, "size": lambda: (self.n, "planted"), "docs_only": lambda r: False, "select": self._select,
               "build": self._build, "record_built": lambda tid, n, built: None, "launch": self._launch,
               "gate_since": lambda ref, since: any(w == ref["worktree"] and t >= since for w, t in self.launches),
               "outcome": self._outcome, "hang": lambda g: [{"tests": ["T.hung"], "paths": ["src/"]}], "release": self._release, "shelve": self._shelve,
               "mark": self._mark, "record": self._record, "notify": lambda s, b: self.notes.append(s),
               "lane_fault_closed": lambda k: k in self.closed_faults, "probe": self._probe,
               "probe_answer": self._probe_answer, "file_flake": self._file_flake, "main_head": self.head,
               "on_main": lambda commit: False,
               "flake_filed": lambda c: c in self.filed, "changed": self._changed,
               "survey": lambda: ([{"name": "in-flight", "state": "IN FLIGHT", "owner": self.account, "tip": "f" * 12}], ""),
               "shares": lambda base, a, b: False, "lease": self._lease, "unlease": self._unlease,
               "unfiled": lambda cases, wt: [c for c in cases if self.t < self.filed_at.get(c, float("inf"))],
               "unstamped": self._unstamped, "stamp": self._stamp, "stamp_answer": self._stamp_answer}
        return tl.Effects(**{k: wrap(k, v) for k, v in raw.items()}, probe_worktree=self.probe_wt, account=self.account,
                          now=self.now)

    # ── running ──
    def tick(self) -> None:
        self._moves()
        try:
            tl.step(self.cdir, self.effects(), self.said.append)
        except Killed as exc:
            self.said.append(f"(killed: {exc})")

    def observe_tick(self, why: str = OBSERVE_WHY) -> None:
        """A tick in which the driver does not act (class doc)."""
        self._moves()
        self.observing = True
        try:
            tl.observe(self.cdir, self.effects(), why, self.said.append)
        except Killed as exc:
            self.said.append(f"(killed: {exc})")
        finally:
            self.observing = False

    def pending(self) -> bool:
        """Work is left: a train is open, a READY branch waits, a stamp runs, an unstamped branch is not yet stamped,
        marked, or PARKED with its account told, the lane still holds a lease (an ended train's is given back by the
        next acting tick's planner), or a second starter has still to take or to give back its worktree."""
        if tl.open_train(self.cdir, self.account) is not None or self._ready():
            return True
        if self._lane_leases() or not all(x["done"] for x in self.starters):
            return True
        rounds = ts.stamps(self.lane())
        if any(st.phase == ts.STAMPING for st in rounds.values()):
            return True
        return any(not ((st := rounds.get(r.branch)) is not None and st.head == r.tip
                        and st.phase == ts.PARKED and "parked" in st.notified) for r in self._unstamped())

    def run(self, ticks: int = TICKS, observing: int = 0) -> None:
        """Tick up to `ticks` times, each acting tick after `observing` observing ticks, stopping once nothing is
        left to happen (`pending`)."""
        for _ in range(ticks):
            for _ in range(observing):
                self.observe_tick()
                self.t += TICK_S
            self.tick()
            self.t += TICK_S
            if not self.pending():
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
                "flakes": sorted((ms(t), c) for t, _, c in self.flake_files),
                "launches": sorted(launched.items()),
                "probes": sorted((r.get("target"), tuple(r.get("members") or []),
                                  "the train's head" if r.get("target") == train.HEAD else r.get("base"), tuple(r["checks"]))
                                 for r in self.probes.values()),
                "main_red": (tl.lane_dir(self.cdir, self.account) / tl.MAIN_RED).is_file(),
                "finished": sorted((st.outcome or "none", st.phase) for st in ts.history(self.lane())),
                "leases": sorted(ms(pathlib.Path(wt).name) for wt in self._lane_leases()),
                "stamps": sorted((req["branch"], req["try"]) for req in self.stamp_runs.values()),
                "stamped": sorted(self.stamped),
                "stamp_phases": sorted((b, st.phase) for b, st in ts.stamps(self.lane()).items())}

    def faults(self) -> int:
        """The `fault` events of every journal, a train's or a branch's stamp journal."""
        return sum(1 for path in [*ts.journals(self.lane()), *ts.stamp_journals(self.lane()).values()]
                   for ev in ts.read(path) if ev["event"] == "fault")

    def holds(self) -> list[str]:
        """What is wrong with the OBSERVE holds of every journal: a hold journaled twice (no ensure), an end with no
        hold, or a hold still open in a train that went on."""
        out = []
        for path in ts.journals(self.lane()):
            open_ = False
            for ev in ts.read(path):
                if ev["event"] == "held" and ev.get("cause") == ts.OBSERVE:
                    if open_:
                        out.append(f"{path.stem}: a second `held` inside one hold (seq {ev['seq']})")
                    open_ = True
                elif ev["event"] == ts.HOLD_ENDED:
                    if not open_:
                        out.append(f"{path.stem}: `hold-ended` with no hold (seq {ev['seq']})")
                    open_ = False
                elif open_ and ev["event"] not in ("gate-read", "probe"):
                    out.append(f"{path.stem}: `{ev['event']}` inside a hold: only a read back is journaled while the "
                               f"driver does not act (seq {ev['seq']})")
        return out

    def fault_runs(self) -> int:
        """The longest run of `fault` events in one phase of any journal, a train's or a branch's stamp journal (an
        OBSERVE hold ends no run, as in the fold)."""
        worst = 0
        for path in [*ts.journals(self.lane()), *ts.stamp_journals(self.lane()).values()]:
            run, phase = 0, None
            for ev in ts.read(path):
                if ev["event"] == "fault":
                    run = run + 1 if ev.get("phase") == phase else 1
                    phase = ev.get("phase")
                    worst = max(worst, run)
                elif not ts.observe_hold(ev):
                    run, phase = 0, None
        return worst


# ── the sweep ──────────────────────────────────────────────────────────────────────────────────────────────────────
#: The base scenarios the sweep injects into: between them they call every effect of every row of PHASE_EFFECTS.
SCENARIOS: dict[str, dict[str, Any]] = {
    "green": {"ready": ["a", "b"]},
    "lone": {"ready": ["a"]},
    "red": {"ready": ["a", "b", "c"], "red": ["c"]},
    "red-beside": {"ready": ["a", "b", "c"], "merge_only": {"Unit::T.pair": ["a", "c"]}},
    "main-red": {"ready": ["a", "b"], "main_red": ["Unit::T.main"], "main_moves": 8},
    "main-red-parked": {"ready": ["a", "b"], "main_red": ["Unit::T.main"], "main_moves": 8, "main_job": "BLOCKED"},
    "main-red-rides": {"ready": ["a", "b"], "main_red": ["Unit::T.main"], "main_moves": 8, "main_job": "DONE"},
    "main-red-theirs": {"ready": ["a", "b"], "main_red": ["Unit::T.main"], "main_moves": 8, "theirs_job": "DONE"},
    "unobserved": {"ready": ["a", "b"], "red": ["b"], "unobserved": 2},
    "flake": {"ready": ["a", "b"], "flaky": {"Unit::T.flaky": 1}},
    "flake-recurs": {"ready": ["a", "b", "c", "d"], "n": 2, "flaky": {"Unit::T.flaky": 2}},
    "unreproduced": {"ready": ["a", "b"], "verdicts": {"train#1": "RED"}},
    "unjudged": {"ready": ["a"], "verdicts": {"train#1": "NONE", "train#2": "NONE"}},
    "hung": {"ready": ["a", "b"], "verdicts": {"train#1": "HUNG"}, "again": {"train#2": ["T.hung"]},
             "filed_at": {"T.hung": 4}},
    "unbuilt": {"ready": ["a", "b"], "build_fail": {"train": 1}},
    "dropped": {"ready": ["a", "b", "c"], "drop": {"train": {"a": "planted audit red"}}},
    "park-unshelved": {"ready": ["a"], "refuse_release": tl.FAULT_MAX, "shelve_fail": 1},
    "parked-twice": {"ready": ["a"], "refuse_release": 2 * tl.FAULT_MAX, "closed_faults": ["GREEN:TrainError"]},
    "stale": {"ready": ["a", "b", "c"], "stale": {"c": "its merge conflicts in src/C.cs"}},
    "waits": {"ready": ["a", "b"], "waits": {"b": "a"}},
    "refused": {"ready": ["a", "b"], "paths": {"a": ["src/A.cs"], "b": ["conformance-suite/cases/1-B/b.cob"]},
                "findings": {"b": ["audit::POINTS RECORD 85", "REFUSED cases/1-B/b.cob:4: planted"]}},
    "slow": {"ready": ["a", "b", "c"], "red": ["c"], "gate_s": 1.5 * TICK_S, "probe_s": 1.5 * TICK_S},
    "leased-elsewhere": {"ready": ["a"], "verdicts": {"train#1": "NONE"}, "reboots": [1],
                         "starters": [{"at": 1, "worktree": "train", "holder": "review-lane F1", "for": 2}]},
    "stamp-green": {"ready": ["a"], "unstamped": ["b"]},
    "stamp-red": {"ready": ["a"], "unstamped": ["b"], "stamps": {"b": ["RED"]}},
    "stamp-died": {"ready": [], "unstamped": ["b"], "stamps": {"b": ["DIED", "WRITTEN"]}},
    "stamp-parked": {"ready": [], "unstamped": ["b"], "stamps": {"b": ["DIED", "REFUSED"]}},
}


def world(root: pathlib.Path, scenario: dict[str, Any]) -> World:
    return World(root, scenario["ready"], red=scenario.get("red", ()), verdicts=scenario.get("verdicts"),
                 build_fail=scenario.get("build_fail"), drop=scenario.get("drop"),
                 refuse_release=int(scenario.get("refuse_release", 0)), shelve_fail=int(scenario.get("shelve_fail", 0)),
                 stale=scenario.get("stale"), waits=scenario.get("waits"), closed_faults=scenario.get("closed_faults", ()),
                 n=int(scenario.get("n", 20)), main_red=scenario.get("main_red", ()), main_moves=scenario.get("main_moves"),
                 merge_only=scenario.get("merge_only"), flaky=scenario.get("flaky"),
                 unobserved=int(scenario.get("unobserved", 0)), filed=scenario.get("filed", ()),
                 population=scenario.get("population"), findings=scenario.get("findings"), paths=scenario.get("paths"),
                 again=scenario.get("again"), filed_at=scenario.get("filed_at"),
                 gate_s=float(scenario.get("gate_s", 0)), probe_s=float(scenario.get("probe_s", 0)),
                 reboots=scenario.get("reboots", ()), starters=scenario.get("starters"),
                 unstamped=scenario.get("unstamped", ()), stamps=scenario.get("stamps"),
                 main_job=scenario.get("main_job"), theirs_job=scenario.get("theirs_job"))


def calls(root: pathlib.Path, scenario: dict[str, Any], observing: int = 0) -> set[tuple[str, str]]:
    """The (phase, effect) pairs the scenario calls when nothing is injected (`observing`: as `World.run`)."""
    w = world(root, scenario)
    seen: set[tuple[str, str]] = set()

    class Spy(Injection):
        def hits(self, phase: str, effect: str) -> bool:
            seen.add((phase, effect))
            return False
    w.injection = Spy("", "", "before", "kill")
    w.run(observing=observing)
    return seen


def observed_failures(w: World, base: dict[str, Any], base_faults: int, label: str) -> list[str]:
    """What an OBSERVED run (module doc) did that the run with acting ticks alone did not: an open train, another
    outcome, another count of faults (an observing tick journals none), a hold journaled twice or never ended, or an
    effect outside the OBSERVE row reached while the driver did not act."""
    out = []
    if (st := tl.open_train(w.cdir, w.account)) is not None:
        out.append(f"{label}: train {st.train} still open in {st.phase} after {TICKS} acting ticks")
    if (got := w.outcome()) != base:
        diff = {k: (got[k], base[k]) for k in got if got[k] != base[k]}
        out.append(f"{label}: the world differs from the run with acting ticks alone: {diff}")
    if w.faults() != base_faults:
        out.append(f"{label}: {w.faults()} fault(s), {base_faults} with acting ticks alone")
    out += [f"{label}: {line}" for line in w.holds()]
    if starts := sorted(set(w.observed_effects) - set(tl.PHASE_EFFECTS[ts.OBSERVE])):
        out.append(f"{label}: {', '.join(starts)} called while the driver did not act")
    return out


def sweep(root: pathlib.Path, kinds: Iterable[str] = KINDS, whens: Iterable[str] = WHENS) -> tuple[int, list[str]]:
    """THE SWEEP and the OBSERVED runs (module doc) -> (the runs made, a line per failure)."""
    failures: list[str] = []
    table = {(phase, eff) for phase, effs in tl.PHASE_EFFECTS.items() for eff in effs}
    reached: dict[str, set[tuple[str, str]]] = {}
    baseline: dict[str, dict[str, Any]] = {}
    base_faults: dict[str, int] = {}
    for name, sc in SCENARIOS.items():
        reached[name] = calls(root / f"{name}-spy", sc) | calls(root / f"{name}-spy-observed", sc, OBSERVING)
        w = world(root / f"{name}-base", sc)
        w.run()
        baseline[name], base_faults[name] = w.outcome(), w.faults()
        if tl.open_train(w.cdir, w.account) is not None:
            failures.append(f"{name}: the scenario leaves a train open with nothing injected")
        o = world(root / f"{name}-observed", sc)
        o.run(observing=OBSERVING)
        failures += observed_failures(o, baseline[name], base_faults[name], f"{name} observed")
        failures += [f"{name} observed: {s}" for s in o.said if "the observing read of" in s]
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
                    w.run(observing=OBSERVING if phase == ts.OBSERVE else 0)
                    label = f"{name}: {kind} {when} {eff} in {phase}"
                    if not w.injection.fired:
                        unfired.add((phase, eff, kind, when))    # the effect itself raised in this scenario
                        continue
                    fired.add((phase, eff, kind, when))
                    if phase == ts.OBSERVE:
                        failures += observed_failures(w, baseline[name], base_faults[name], label)
                        continue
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


def stamped_as_expected(w: World, exp: dict[str, Any]) -> list[str]:
    """The stamp's expectations of an incident: `stamped` (the branches a stamp left stamped), `stamps` ({branch: the
    stamps started}), `stamp_events` ({branch: its stamp journal's events, in order}), `stamp_marked` ({branch: what its
    SPLIT section must say})."""
    out = []
    if "stamped" in exp and sorted(w.stamped) != sorted(exp["stamped"]):
        out.append(f"stamped {sorted(w.stamped)}, expected {sorted(exp['stamped'])}")
    started: dict[str, int] = {}
    for req in w.stamp_runs.values():
        started[req["branch"]] = started.get(req["branch"], 0) + 1
    for branch, n in exp.get("stamps", {}).items():
        if started.get(branch, 0) != n:
            out.append(f"{branch}: {started.get(branch, 0)} stamp(s) started, expected {n}")
    for branch, events in exp.get("stamp_events", {}).items():
        got = [e["event"] for e in ts.read(ts.stamp_path(w.lane(), branch))]
        if got != events:
            out.append(f"{branch}: its stamp journal holds {got}, expected {events}")
    for branch, says in exp.get("stamp_marked", {}).items():
        text = w.mark_text.get(branch)
        if text is None:
            out.append(f"{branch}: its report was not turned SPLIT")
        out += [f"{branch}: its SPLIT section does not say {s!r}" for s in says if text is not None and s not in text]
    return out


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
    """Replay one recorded incident (module doc) -> a line per expectation it fails. An incident with a `schedule`
    replays the recorded ticks at their recorded times (UTC stamps; `act`, or `observe`: a tick in which the driver did
    not act), and its journal events may carry their recorded `at`."""
    spec = json.loads(path.read_text(encoding="utf-8"))
    w = World(root, spec["ready"], red=spec.get("red", ()), verdicts=spec.get("verdicts"),
              members=spec.get("members"), released=spec.get("released", ()), refuse_release=int(spec.get("refuse_release", 0)),
              account=spec.get("account", "mythos"), stale=spec.get("stale"), main_red=spec.get("main_red", ()),
              main_moves=spec.get("main_moves"), merge_only=spec.get("merge_only"), adds=spec.get("adds"),
              flaky=spec.get("flaky"),
              n=int(spec.get("n", 20)), findings=spec.get("findings"), paths=spec.get("paths"),
              again=spec.get("again"), filed_at=spec.get("filed_at"), gate_s=float(spec.get("gate_s", 0)),
              reboots=spec.get("reboots", ()), starters=spec.get("starters"),
              unstamped=spec.get("unstamped", ()), stamps=spec.get("stamps"))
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
            ev = {"worktree": str(root / "wt" / ev["subject"]), "head": "c0ffee" + ev["subject"], **ev,
                  "launched": utc(ev["launched"]) if isinstance(ev.get("launched"), str) else EPOCH - 1}
        if kind == "leased":
            ev = {"worktree": str(root / "wt" / ev["subject"]), "holder": ev["subject"], **ev}
            w.leases[ev["worktree"]] = (ev["holder"], ev["lease"], w.boot)
        if kind == "built":
            w.worktrees.add(ev["worktree"])
        t = utc(ev.pop("at")) if "at" in ev else t + 1
        ts.append(ts.journal_path(w.lane(), spec["train"]), t, kind, **ev)
    if crash := spec.get("crash"):
        w.injection = Injection(crash["phase"], crash["effect"], crash["when"], crash["kind"], int(crash.get("times", 1)))
    if schedule := spec.get("schedule"):
        for how, at in schedule:
            w.t = utc(at)
            if how == "act":
                w.tick()
            else:
                w.observe_tick(spec.get("observe_why", OBSERVE_WHY))
    else:
        w.run(int(spec.get("ticks", TICKS)))
    exp = spec["expect"]
    out: list[str] = stamped_as_expected(w, exp)
    if exp.get("no_train"):
        return [*out, *no_train(w, exp)]
    if exp.get("trains") == 0:
        return [*out, *([f"trains were planned: {[s.train for s in ts.history(w.lane())]}"] if ts.history(w.lane()) else [])]
    # an incident replayed from its start (no journal planted) names its train by the world's clock: the first one planned
    tid = spec["train"] if spec.get("journal") else (ts.history(w.lane()) or [ts.State(train=spec["train"])])[0].train
    events = ts.read(ts.journal_path(w.lane(), tid))
    st = ts.fold(events)
    if st is None or st.phase != exp["phase"]:
        out.append(f"train {tid} ends {st.phase if st else 'unread'}, expected {exp['phase']}")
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
    if "marked" in exp and sorted(w.marked) != sorted(exp["marked"]):
        out.append(f"marked SPLIT {sorted(w.marked)}, expected {sorted(exp['marked'])}")
    started = next((i for i, e in enumerate(events) if e["event"] in ("probe-launched", "located")), len(events))
    whole = sum(1 for e in events[started:] if e["event"] == "gate-launched")
    if "attribution_gates" in exp and whole != exp["attribution_gates"]:
        out.append(f"{whole} whole-population gate(s) spent on attribution, expected {exp['attribution_gates']}")
    loc = next((e for e in events if e["event"] == "located"), None)
    for key, want in (exp.get("located") or {}).items():
        got_loc = None if loc is None else sorted(loc.get(key) or []) if key != "main_red" else bool(loc.get(key))
        if got_loc != (sorted(want) if isinstance(want, list) else want):
            out.append(f"the `located` event's {key} is {got_loc}, expected {want}")
    if "probe_targets" in exp:
        got_t = [[p["target"], *(p.get("members") or [])] for p in (e for e in events if e["event"] == "probe")]
        if got_t != exp["probe_targets"]:
            out.append(f"the probes asked {got_t}, expected {exp['probe_targets']}")
    if "flakes_filed" in exp and sorted(c for _, _, cs in w.flake_files for c in cs) != sorted(exp["flakes_filed"]):
        out.append(f"the lane filed flakes {[c for _, _, cs in w.flake_files for c in cs]}, expected {exp['flakes_filed']}")
    if "probes" in exp and len(w.probes) != exp["probes"]:
        out.append(f"{len(w.probes)} probe(s), expected {exp['probes']}")
    if "train_members" in exp and (st is None or sorted(m[0] for m in st.members) != sorted(exp["train_members"])):
        out.append(f"train {tid} carries {sorted(m[0] for m in st.members) if st else None}, expected "
                   f"{sorted(exp['train_members'])}")
    if "main_red" in exp and w.outcome()["main_red"] != exp["main_red"]:
        out.append(f"main-red.json {'stands' if w.outcome()['main_red'] else 'is absent'}, expected the opposite")
    if exp.get("lane_free") and tl.open_train(w.cdir, w.account) is not None:
        out.append("a train is still open: the lane is held")
    for branch in exp.get("planned_again", []):
        if not any(branch in [m[0] for m in s.members] for s in ts.history(w.lane()) if s.train != tid):
            out.append(f"{branch} rode no later train: the park held the lane")
    if "refused" in exp and names.count("lease-refused") != exp["refused"]:
        out.append(f"{names.count('lease-refused')} `lease-refused` event(s) in its journal, expected {exp['refused']}")
    if "beside" in exp and len(w.beside) != exp["beside"]:
        out.append(f"{len(w.beside)} gate(s) or probe(s) started beside a second starter ({w.beside}), expected "
                   f"{exp['beside']}")
    for what, got in (("starters_refused", sum(x["refused"] for x in w.starters)),
                      ("starters_took", sum(1 for x in w.starters if x["took"] is not None)), ("stolen", len(w.stolen))):
        if what in exp and got != exp[what]:
            out.append(f"{what}: {got}, expected {exp[what]}")
    for x in w.starters:
        holder = tl.lane_holder(w.account) if x["worktree"] == "probe" else tid
        out += [f"{x['holder']} was refused by {why!r}, which does not name the lane's holder {holder}"
                for why in x["whys"] if holder not in why]
    if "leases_left" in exp and w.outcome()["leases"] != exp["leases_left"]:
        out.append(f"the lane's leases left held: {w.outcome()['leases']}, expected {exp['leases_left']}")
    if "read" in exp:
        out += read_back(events, exp["read"])
    out += w.holds()
    return out + kept(w, tid, events, exp)


def read_back(events: list[dict[str, Any]], exp: dict[str, Any]) -> list[str]:
    """When the train's first gate was read back (an incident's `read`): its `class`; journaled within `within_s` of
    `at`, with its `minutes`; and, `by` observe, inside a hold, by a tick in which the driver did not act."""
    i = next((k for k, e in enumerate(events) if e["event"] == "gate-read"), None)
    if i is None:
        return ["no `gate-read`: the gate was never read back"]
    ev, out = events[i], []
    if ev.get("class") != exp["class"]:
        out.append(f"the gate read back {ev.get('class')}, expected {exp['class']}")
    lo = utc(exp["at"])
    if not lo <= float(ev["t"]) <= lo + float(exp.get("within_s", 60)):
        out.append(f"the gate's end was journaled at {ev['at']}, expected within {exp.get('within_s', 60)} s of {exp['at']}")
    if "minutes" in exp and abs(float(ev.get("minutes") or 0) - float(exp["minutes"])) > 0.2:
        out.append(f"the gate's minutes are {ev.get('minutes')}, expected {exp['minutes']}")
    if exp.get("by") == ts.OBSERVE:
        held = [k for k, e in enumerate(events[:i]) if e["event"] == "held" and e.get("cause") == ts.OBSERVE]
        ended = [k for k, e in enumerate(events) if e["event"] == ts.HOLD_ENDED]
        if not held or not any(k > i for k in ended) or any(held[-1] < k < i for k in ended):
            out.append("the gate's end was not journaled inside a hold: an acting tick read it, not the observing one")
    return out


def kept(w: World, tid: str, events: list[dict[str, Any]], exp: dict[str, Any]) -> list[str]:
    """The expectations of a train the lane keeps (DESIGN-landing-pipeline.md section 7.2, the UNJUDGED row): `own_gates`,
    the gates of the train's own worktree; `sequence`, event names that follow one another in its journal; `counts`,
    {event: how many}; `rides`, {branch: the trains whose members it is}; `hold_s`, the length of every hold, from the
    `gate-read` that entered UNJUDGED; and every gate launched after a hold launched once the hold ended. Of a release
    held for a case observed only the second time (section 3.1): `notices`, the notices the account was sent;
    `released_not_before`, the tick its defect was filed; `unobserved`, {case: [the numbers of the runs that could not
    judge it, then of the run that passed it]}, read from its `unobserved` events. An OBSERVE hold's events are none of
    these (`train_state.observe_hold`): they bound the ticks in which the driver did not act."""
    out: list[str] = []
    events = [e for e in events if not ts.observe_hold(e)]
    names = [e["event"] for e in events]
    own = sum(1 for wt, _ in w.launches if pathlib.Path(wt).name == tid)
    if "own_gates" in exp and own != exp["own_gates"]:
        out.append(f"{own} gate(s) of the train's own worktree, expected {exp['own_gates']}")
    seq = list(exp.get("sequence") or [])
    if seq and not any(names[i:i + len(seq)] == seq for i in range(len(names))):
        out.append(f"no run of {seq} in its journal ({names})")
    for name, n in (exp.get("counts") or {}).items():
        if names.count(name) != n:
            out.append(f"{names.count(name)} `{name}` event(s), expected {n}")
    for branch, n in (exp.get("rides") or {}).items():
        got = sum(1 for s in ts.history(w.lane()) if branch in [m[0] for m in s.members])
        if got != n:
            out.append(f"{branch} rode {got} train(s), expected {n}")
    read_t, until = 0.0, None
    for e in events:
        if e["event"] == "gate-read":
            read_t = float(e["t"])
        elif e["event"] == "held":
            until = float(e["until"])
            if "hold_s" in exp and until - read_t != exp["hold_s"]:
                out.append(f"a hold of {until - read_t:.0f} s from its gate-read, expected {exp['hold_s']}")
        elif e["event"] == "gate-launched" and until is not None:
            if float(e["t"]) < until:
                out.append(f"a gate launched at {e['at']}, inside the hold that ends {ts.now_iso(until)}")
            until = None
    if "notices" in exp and len(w.notes) != exp["notices"]:
        out.append(f"{len(w.notes)} notice(s) to the account ({w.notes}), expected {exp['notices']}")
    if "released_not_before" in exp:
        early = [e for e in events if e["event"] == "released" and float(e["t"]) < EPOCH + exp["released_not_before"] * TICK_S]
        if early:
            out.append(f"released at {early[0]['at']}, before its defect was filed (tick {exp['released_not_before']})")
    got = {e["case"]: [str(r.get("run")).split("-")[0] for r in [*(e.get("lost") or []), e.get("observed") or {}]]
           for e in events if e["event"] == "unobserved"}
    if "unobserved" in exp and got != exp["unobserved"]:
        out.append(f"the `unobserved` events name {got}, expected {exp['unobserved']}")
    return out


# ── the recorded red trains, searched again ────────────────────────────────────────────────────────────────────────
#: The measured mechanism of a red train (the measurement's `classified.jsonl`, by its first letter) and the world that
#: plants it: A, a member's own red (a probe with that member fails its check); C, a red common to unrelated trains (main
#: was red: the base fails it); D and E, a host or harness non-observation or the lane's own infrastructure (no probe
#: reproduces it, and the re-observation at the train's head passes it: a flake the lane files).
MECHANISM_PLANT = {"A": "member", "C": "main", "D": "population", "E": "population"}


def plant(train_rec: dict[str, Any], mechanism: str) -> dict[str, Any]:
    """The scenario that replays one recorded red train (MECHANISM_PLANT), its first gate's class kept."""
    members, red = list(train_rec["members"]), train_rec.get("red_member")
    first = (train_rec.get("gates") or [{}])[0]
    sc: dict[str, Any] = {"ready": members, "n": max(1, len(members))}
    how = MECHANISM_PLANT.get(mechanism[:1], "population")
    if first.get("v_kind") == "HUNG":
        sc["verdicts"] = {"train#1": "HUNG"}
    if how == "main":
        sc["main_red"] = ["Unit::recorded.main"]
    elif how == "member" and red:
        sc["red"] = [red]
    elif red:
        sc["population"] = {"Unit::recorded.population": [red]}
    else:
        sc["flaky"] = {"Unit::recorded.population": 1}
    return sc


def recorded(measure: pathlib.Path, root: pathlib.Path) -> dict[str, Any]:
    """Every recorded red train of the measurement (`trains.jsonl`, `classified.jsonl` in `measure`) searched again by
    this lane over its planted world (`plant`) -> the acceptance figure of the attribution (DESIGN-pipeline.md 5.2:
    attribution never re-runs the population): the whole-population gates the retired search spent on attribution and
    their gate-hours (the measurement's recorded `bisect_subsets`), the whole-population gates this search spends on it
    (a gate the train's journal launches once its attribution started, which must stay zero), the probes it runs, the members
    named with no probe of the base, the trains it ends MAIN RED, as a flake, and split."""
    trains = [json.loads(ln) for ln in (measure / "trains.jsonl").read_text(encoding="utf-8").splitlines() if ln.strip()]
    mech = {c["base"]: c["mechanism"] for ln in (measure / "classified.jsonl").read_text(encoding="utf-8").splitlines()
            if ln.strip() and (c := json.loads(ln))["train"] == c["base"]}
    out = {"red_trains": 0, "before_gates": 0, "before_hours": 0.0, "after_gates": 0, "probes": 0,
           "named_without_control": 0, "main_red": 0, "flake": 0, "split": 0, "by_mechanism": {}}
    for t in trains:
        if t.get("outcome") != "red" or not t.get("members"):
            continue
        sub = [g for s in t.get("bisect_subsets") or [] for g in s.get("gates") or []]
        w = world(root / t["train"], plant(t, mech.get(t["train"], "?")))
        tid = _first_train(w)
        events = ts.read(ts.journal_path(w.lane(), tid))
        started = next((i for i, e in enumerate(events) if e["event"] in ("probe-launched", "located")), len(events))
        located = next((e for e in events if e["event"] == "located"), {})
        controlled = any(e["event"] == "probe" and e.get("target") == train.BASE for e in events)
        after = sum(1 for e in events[started:] if e["event"] == "gate-launched")
        out["red_trains"] += 1
        out["before_gates"] += len(sub)
        out["before_hours"] += sum(float(g.get("gate_min") or 0) for g in sub) / 60
        out["after_gates"] += after
        out["probes"] += sum(1 for e in events if e["event"] == "probe")
        out["named_without_control"] += len(located.get("named") or {}) if not controlled else 0
        out["main_red"] += bool(located.get("main_red"))
        out["flake"] += bool(located.get("flake")) and not located.get("split") and not located.get("named")
        out["split"] += bool(located.get("split"))
        m = out["by_mechanism"].setdefault(mech.get(t["train"], "?")[:1], {"trains": 0, "before": 0, "after": 0, "probes": 0})
        m["trains"] += 1
        m["before"] += len(sub)
        m["after"] += after
        m["probes"] += sum(1 for e in events if e["event"] == "probe")
    out["before_hours"] = round(out["before_hours"], 1)
    return out


def _first_train(w: World) -> str:
    """Tick the world until its first train ends (or TICKS); -> that train's id."""
    for _ in range(TICKS):
        w.tick()
        w.t += TICK_S
        past = ts.history(w.lane())
        if past and past[0].terminal:
            return past[0].train
    return ts.history(w.lane())[0].train


def main(argv: list[str] | None = None) -> int:
    import argparse  # noqa: PLC0415
    import tempfile  # noqa: PLC0415
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("recorded", help="search every recorded red train again; print the acceptance figure of the search")
    r.add_argument("measure", type=pathlib.Path, help="the measurement directory (trains.jsonl, classified.jsonl)")
    a = ap.parse_args(argv)
    got = recorded(a.measure, pathlib.Path(tempfile.mkdtemp(prefix="lane-replay-recorded-")))
    print(json.dumps(got, indent=1))
    print(f"=== RECORDED RED TRAINS: {got['red_trains']}: whole-population attribution gates {got['before_gates']} "
          f"({got['before_hours']} h) before, {got['after_gates']} after; {got['probes']} probes; "
          f"{got['named_without_control']} named with no control probe; {got['main_red']} MAIN RED; {got['flake']} "
          f"flake(s); {got['split']} split ===")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
