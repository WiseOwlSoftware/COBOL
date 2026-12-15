#!/usr/bin/env python3
"""Cases of train_lane.py: the loop's train lane as the phases of one journal per train (DESIGN-landing-pipeline.md
section 7) over planted effects: plan by the merge (stale, waits, nobody chosen), build, the one gate, release on GREEN,
the bisection of a RED train down to its red member, MAIN RED (no train planned but the fix of the job that has the
red, which the lane stamps first, rides alone, is named at once when red on the record's checks, and clears the record
when it lands; the record keeps its job until its fix is on main, another account's too, and a parked job, or a fix
the turn-back rule parked, is told once), a gate with no verdict or a hang (gated again in the same
worktree, then held with the train kept; a hang again in its test is a red searched from the base's gate), the guard (a fault journaled, FAULT_MAX parks, a park never holds the lane, a member parked twice waits for its
lane defect; a build that raises anything gives its lease back, and a built train's lease is journaled before the
step's other effects, so a park leaves no lock), the cycle file adopted as a journal, the train files it writes through
train.py, the landing lane's tick
stepping it, the observing half a tick in which the driver does not act runs (one hold, the read inside it, and what the
acting tick will do with it; a stamp in flight read back and none started), the lane's READY stamp (section 5.2:
an unstamped READY report stamped detached and read back, then carried; a red stamp SPLIT under its own heading;
a dead or empty stamp started again once, then PARKED; faults; the read-back alone starting nothing; the journal
holding the tip's whole sha, one round per sha; a branch the survey holds stamped, and its red marked, only once the
hold is released, over the real effects; the stamp's RED the fifth turn-back: the real mark writes it, and a READY
written again at the head it found red stamped again, then PARKED), the verb `step` run by hand (a taker of the landing
lane's tick lock: it steps inside it, waits for a holder that lets go, ends 1 doing nothing when the wait runs out or a
stop stands, and journals one hand event when it acts; two at once launch one gate; `status` removes no hold), and the
drift tests: every command a loop refusal, wait or train report tells an operator to run is started by a function of this
lane that `step` reaches, and every caller of the lane's `real_step` holds the tick lock. The crash sweep and the recorded
incidents are lane_replay's.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/train_lane/test_train_lane.py"""
from __future__ import annotations

import ast
import contextlib
import dataclasses
import datetime as dt
import inspect
import io
import json
import os
import re
import sys
import time
from pathlib import Path
from unittest import mock

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

tl = selftest_cases.subject(__file__)   # scripts/orchestrator/train_lane.py
import jobs  # noqa: E402
import land_lane  # noqa: E402
import lane_health  # noqa: E402  (the writer of a hand verb's line in landing/hand.jsonl)
import owner  # noqa: E402
import probe as probe_mod  # noqa: E402  (scripts/: a planted probe's answers; `probe` names the effect)
import reports  # noqa: E402
import train  # noqa: E402
from pipeline import lane_import  # noqa: E402
from pipeline import subject  # noqa: E402
import train_state as ts  # noqa: E402
from pipeline.capacity import ExclusiveLock  # noqa: E402  (the lock a tick holds: a case plants its holder)

ORCH = Path(tl.__file__).resolve().parent

#: Every planted report is account lane `operator`'s, and so is the reading account.
ACCOUNTS = owner.Accounts("operator", (), {}.get)


def _report(d: Path, wave: int, letter: str, lead: str, status: str, branch: str, head: str,
            stamped: bool = True, account: str = "operator") -> reports.Report:
    """A fix-lane report of `account`; a READY one carries its READY stamp at its HEAD unless `stamped` is False."""
    p = d / f"w{wave}{letter}-{lead}-report.md"
    stamp = f"**ready-check:** `{head}` · audits GREEN · preflight GREEN (9 classes)\n" if status == "READY" and stamped else ""
    p.write_text(f"{status}\n# {lead}\n**Status:** {status} · **branch:** `{branch}` · **HEAD:** `{head}` · **account:** `{account}`\n"
                 f"{stamp}\n## Rule\nx\n", encoding="utf-8", newline="\n")
    rep = reports.parse_report(p)
    assert rep is not None
    return rep


class World:
    """Planted effects, each an ENSURE as the real ones are: READY branches, a merge that may call a branch stale or
    waiting, a gate whose verdict is RED exactly when it holds a red member, and a clock that moves a second per read.
    `survey`: the rows of the landing tick's survey (None: it was not read); `shared`: the pairs of tips that share a
    commit off main; `tips`: a READY branch's tip when it is not the planted one."""

    def __init__(self, names: list[str], red: set[str] = frozenset(), n: int = 20, docs: frozenset[str] = frozenset(), age_min: float = 30 * 24 * 60,
                 account: str = "operator", cdir: Path | None = None, survey: list[dict] | None = None,
                 shared: frozenset[tuple[str, str]] = frozenset(), tips: dict[str, str] | None = None,
                 unstamped: list[str] = (), stamps: dict[str, list[str]] | None = None):
        self.d = scratch_dir("train-lane-")
        self.account = account
        self.cdir = cdir if cdir is not None else self.d / "coord"
        self.cdir.mkdir(exist_ok=True)
        self.t = time.time()
        self.readies = []
        for i, b in enumerate(names):
            tip = (tips or {}).get(b, f"{i + 1}" * 12)
            rep = _report(self.d, 1, chr(ord("a") + i), f"PB{i + 1}", "READY", b, tip)
            # the report's age is set on the lane's own clock: a shifted clock (the clock proof) moves both
            os.utime(rep.path, (self.t - age_min * 60, self.t - age_min * 60))
            self.readies.append(train.Ready(b, rep, tip, "operator"))
        self.survey = survey
        self.shared = set(shared)
        self.survey_reads = 0
        self.shares_asked: list[tuple[str, str]] = []
        # READY but for the stamp at its HEAD: the lane stamps each, and a GREEN stamp makes it a READY branch
        self.unstamped: list = []
        for i, b in enumerate(unstamped, start=len(names)):
            head = f"{i + 1:x}" * 12
            rep = _report(self.d, 1, chr(ord("a") + i), f"PB{i + 1}", "READY", b, head, stamped=False)
            os.utime(rep.path, (self.t - age_min * 60, self.t - age_min * 60))
            self.unstamped.append(train.Ready(b, rep, head, "operator"))
        self.stamp_script = {b: list(v) for b, v in (stamps or {}).items()}   # each stamp's answer in turn, else WRITTEN
        self.stamps: dict[str, dict] = {}     # answer file -> the stamp request: one stamp per answer file
        self.stamp_reads: dict[str, int] = {}
        self.stamp_answers: dict[str, tuple] = {}   # answer file -> its answer, fixed once it ends
        self.stamp_fail = 0                   # stamp starts that raise (OSError)
        self.unstamped_fail = 0               # reads of the unstamped reports that raise (OSError)
        self.red, self.n, self.docs = set(red), n, set(docs)
        self.gone: set[str] = set()          # carried by a released train, marked red, or moved on
        self.held: set[str] = set()          # READY branches the landing survey reads HELD: no starter takes them
        self.landed: set[str] = set()        # members whose released train is on main (no live train carries them)
        self.main_has: set[str] = set()      # the commits origin/main holds (`on_main`): the tips that went to main
        self.stale: dict[str, str] = {}      # branch -> the conflict with the base
        self.waits: dict[str, str] = {}      # branch -> the chosen member it conflicts with
        self.built: list[tuple[str, list[str]]] = []
        self.launched: list[str] = []
        self.launch_times: list[tuple[str, float]] = []
        self.released: list[str] = []
        self.shelved: list[str] = []
        self.marked: list[str] = []
        self.sections: dict[str, str] = {}
        self.whys: dict[str, str] = {}       # branch -> the evidence its SPLIT section carries
        self.records: list[tuple] = []
        self.built_records: dict[str, tuple] = {}
        self.notes: list[str] = []
        self.bodies: list[str] = []          # each notice's body, beside its subject in `notes`
        self.said: list[str] = []
        self.verdicts: list[str] = []        # planted outcomes, consumed first; then RED/GREEN by membership
        self.verdict_checks: list[list[str]] = []   # the failed checks each planted outcome carries, consumed beside it
        self.again: list[list[str]] = []     # the cases each planted outcome observed only the second time, beside it
        self.flaky_filed: set[str] = set()   # cases an open kb/Work defect names in `flaky_cases`
        self.refuse_release = False
        self.hangs: list[dict] = []          # the `hung` records a HUNG gate's record carries
        self.members: dict[str, list[str]] = {}
        self.closed_faults: set[str] = set()
        self.main_red: list[str] = []        # checks that fail at the base `base` (and pass at `moved`)
        self.head = "base"                   # origin/main's head
        self.probes: dict[str, dict] = {}    # answer file -> request
        self.controls: list[str] = []        # the base controls built
        self.filed: set[str] = set()         # checks an open kb/Work defect names
        self.healed: set[str] = set()        # heads where a MAIN RED world's checks pass again (_main_red_world)
        self.absent: dict[str, set[str]] = {}   # head -> the checks it lacks: a probe of it alone answers ABSENT
        self.unseen: dict[str, set[str]] = {}   # head -> the checks a probe of it alone answers UNOBSERVED
        self.worktrees: set[str] = set()     # the worktrees standing (a build or a probe creates one)
        self.leases: dict[str, tuple[str, str]] = {}   # worktree -> (holder, id): the train leases the locks hold
        self.foreign: dict[str, str] = {}    # worktree -> another holder's live lease standing there
        self.nested: set[str] = set()        # worktrees whose train lease lies under a gate or probe still running
        self.presented: list[tuple[str, str | None]] = []   # (worktree, lease) each gate launch presented
        self.lease_n = 0
        self.probe_wt = str(self.d / "lane-probe-operator")

    def now(self) -> float:
        self.t += 1
        return self.t

    def failing(self, members, base) -> list[str]:
        return [c for c in self.main_red if base == "base"] + [f"Unit::{m}.red" for m in sorted(set(members) & self.red)]

    def effects(self) -> "tl.Effects":
        def select(ready, n):
            chosen = []
            waits = {}
            for r in ready:
                if r.branch in self.stale:
                    continue
                if r.branch in self.waits and self.waits[r.branch] in [c.branch for c in chosen]:
                    waits[r.branch] = self.waits[r.branch]
                    continue
                chosen.append(r)
            stale = {b: why for b, why in self.stale.items() if b in [r.branch for r in ready]}
            return train.Selection(self.head, tuple(chosen[:n]), stale, waits, {})

        def lease(wt, holder, why):
            if wt in self.foreign:
                raise tl.worktree_lease.LeaseHeld(f"{wt} is held by {self.foreign[wt]}")
            if wt not in self.worktrees:
                return None
            held = self.leases.get(wt)
            if held is not None and held[0] != holder:
                raise tl.worktree_lease.LeaseHeld(f"{wt} is held by a train lease {held[1]} held by {held[0]}")
            if held is None:
                self.lease_n += 1
                held = self.leases[wt] = (holder, f"L-{self.lease_n}")
            return held[1]

        def unlease(wt, lease_id):
            if wt in self.nested:
                return False
            if self.leases.get(wt, ("", ""))[1] == lease_id:
                del self.leases[wt]
            return True

        def build(sid, members, base):
            wt = str(self.d / sid)
            if wt in self.foreign:
                raise tl.worktree_lease.LeaseHeld(f"{wt} is held by {self.foreign[wt]}")
            if sid not in self.members:
                self.built.append((sid, [m[0] for m in members]))
                self.members[sid] = [m[0] for m in members]
            self.worktrees.add(wt)
            return {"branch": f"train-{sid}", "worktree": wt, "head": "c0ffee" + sid, "base": base,
                    "merged": list(self.members[sid]), "dropped": {}, "lease": lease(wt, sid, "build")}

        def outcome(g, now):
            if self.verdicts:
                return self.verdicts.pop(0), "planted", {"checks": self.verdict_checks.pop(0) if self.verdict_checks else [],
                                                         "again": self.again.pop(0) if self.again else [],
                                                         "run": f"{len(self.launched):06d}-planted",
                                                         "host": "no resource signature"}
            if fails := self.failing(g["members"], g.get("base") or "base"):
                return "RED", "run 1: RED", {"failed": ["Unit RED"], "unjudged": ["host x"], "checks": fails}
            return "GREEN", "run 1: GREEN", {}

        def probe(req, answer):
            self.probes.setdefault(str(answer), req)
            self.worktrees.add(self.probe_wt)
            return 7000 + list(self.probes).index(str(answer))

        def probe_answer(p, now):
            req = self.probes[str(p["answer"])]
            fails = self.failing([m for m, _ in req["merge"]], req["base"])
            lacks = self.absent.get(req["base"], set()) if not req["merge"] else set()
            blind = self.unseen.get(req["base"], set()) if not req["merge"] else set()
            return "DONE", {c: probe_mod.UNOBSERVED if c in blind else probe_mod.ABSENT if c in lacks
                            else probe_mod.FAIL if c in fails else probe_mod.PASS for c in req["checks"]}, "planted"

        def build_control(sid, base):
            wt = str(self.d / sid)
            if wt in self.foreign:
                raise tl.worktree_lease.LeaseHeld(f"{wt} is held by {self.foreign[wt]}")
            if sid not in self.controls:
                self.controls.append(sid)
            self.worktrees.add(wt)
            return {"branch": None, "worktree": wt, "head": base, "base": base, "merged": [], "dropped": {},
                    "lease": lease(wt, sid, "control")}

        def release(sid):
            if self.refuse_release:
                raise train.TrainError(train.TrainError.NOT_GREEN, "NOT RELEASED: no gate run covers the tip")
            if sid not in self.released:
                self.released.append(sid)
                self.gone |= set(self.members[sid])
            return f"w1t{self.released.index(sid) + 1}-PB1-report.md"

        def shelve(sid, why):
            if sid not in self.shelved and sid not in self.released:
                self.shelved.append(sid)

        def mark(branch, section, why):
            if branch not in self.marked:
                self.marked.append(branch)
                self.sections[branch] = section
                self.whys[branch] = why
                self.gone.add(branch)

        def launch(wt, log, lease):
            self.launched.append(wt)
            self.launch_times.append((wt, self.t))
            self.presented.append((wt, lease))
            return 4242

        def record(tid, outcome_, gates):
            self.records = [r for r in self.records if r[0] != tid] + [(tid, outcome_, gates)]

        def survey():
            self.survey_reads += 1
            return (list(self.survey), "") if self.survey is not None else (None, "planted: no survey")

        def shares(base, a, b):
            self.shares_asked.append((a, b))
            return (a, b) in self.shared or (b, a) in self.shared

        def notify(subject, body):
            self.notes.append(subject)
            self.bodies.append(body)

        def unstamped():
            if self.unstamped_fail > 0:
                self.unstamped_fail -= 1
                raise OSError("planted: the reports could not be read")
            return [r for r in self.unstamped if r.branch not in self.gone]

        def stamp(req, answer):
            if self.stamp_fail > 0:
                self.stamp_fail -= 1
                raise OSError("planted: the stamp could not be started")
            self.stamps.setdefault(str(answer), dict(req))
            return 9000 + list(self.stamps).index(str(answer))

        def stamp_answer(started):
            """Each stamp RUNNING at its first read, then its scripted answer, fixed: WRITTEN stamps the report (the
            branch is READY), RED and REFUSED write nothing, DIED is a stamp that ended with no answer file; a scripted
            answer that is a dict is the answer itself (a base control's, say), WRITTEN stamping the report."""
            key = str(started["answer"])
            self.stamp_reads[key] = self.stamp_reads.get(key, 0) + 1
            if self.stamp_reads[key] == 1:
                return "RUNNING", {"why": f"pid {started.get('pid')}"}
            if key not in self.stamp_answers:
                req = self.stamps[key]
                script = self.stamp_script.get(req["branch"]) or []
                verdict = script.pop(0) if script else "WRITTEN"
                if isinstance(verdict, dict):
                    self.stamp_answers[key] = ("DONE", {"worktree": "wt", "fell": [], **verdict})
                    if verdict["verdict"] == "WRITTEN":
                        got = next(r for r in self.unstamped if r.branch == req["branch"])
                        self.unstamped.remove(got)
                        self.readies.append(got)
                elif verdict == "DIED":
                    self.stamp_answers[key] = ("DIED", {"why": "planted: it ended with no answer file"})
                elif verdict == "RED":
                    self.stamp_answers[key] = ("DONE", {
                        "verdict": "RED", "reds": ["=== GATE AUDITS: RED — POINTS RECORD 85 ==="], "worktree": "wt",
                        "findings": ["POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree ==="],
                        "fell": []})
                elif verdict == "REFUSED":
                    self.stamp_answers[key] = ("DONE", {"verdict": "REFUSED", "why": "planted: the tree moved", "fell": []})
                else:
                    self.stamp_answers[key] = ("DONE", {"verdict": "WRITTEN", "line": "**ready-check:** planted",
                                                        "worktree": "wt", "fell": []})
                    got = next(r for r in self.unstamped if r.branch == req["branch"])
                    self.unstamped.remove(got)
                    self.readies.append(got)
            return self.stamp_answers[key]

        return tl.Effects(
            ready=lambda: [r for r in self.readies if r.branch not in self.gone | self.held],
            markable=lambda branch, tip: any(r.branch == branch and r.tip == tip for r in self.readies
                                             if r.branch not in self.gone),
            carried=lambda: {m for s in self.released for m in self.members[s]} - self.landed,
            size=lambda: (self.n, "planted"), docs_only=lambda r: r.branch in self.docs, select=select, build=build,
            record_built=lambda tid, n, built: self.built_records.__setitem__(tid, (n, len(built["merged"]))),
            launch=launch, gate_since=lambda ref, since: any(w == ref["worktree"] and t >= since for w, t in self.launch_times),
            outcome=outcome, hang=lambda g: list(self.hangs),
            unfiled=lambda cases, wt: [c for c in cases if c not in self.flaky_filed], release=release, shelve=shelve,
            mark=mark, record=record,
            notify=notify, lane_fault_closed=lambda k: k in self.closed_faults,
            probe=probe, probe_answer=probe_answer, build_control=build_control, main_head=lambda: self.head,
            on_main=lambda commit: commit in self.main_has,
            flake_filed=lambda c: c in self.filed, changed=lambda base, tip: [], survey=survey, shares=shares,
            lease=lease, unlease=unlease, probe_worktree=self.probe_wt, unstamped=unstamped, stamp=stamp,
            stamp_answer=stamp_answer,
            account=self.account, now=self.now)

    def step(self, k: int = 1) -> None:
        for _ in range(k):
            tl.step(self.cdir, self.effects(), self.said.append)

    def open(self) -> "ts.State | None":
        return tl.open_train(self.cdir, self.account)

    def run_out(self, cap: int = 16) -> int:
        """Ticks until no train is open (at most `cap`); -> the ticks taken after the first."""
        self.step()
        k = 0
        while self.open() is not None and k < cap:
            self.step()
            k += 1
        return k

    def events(self, tid: str) -> list[str]:
        return [e["event"] for e in ts.read(ts.journal_path(tl.lane_dir(self.cdir, self.account), tid))]

    def planned(self) -> dict | None:
        """The `planned` event of the world's first train, or None when the lane planned none."""
        paths = ts.journals(tl.lane_dir(self.cdir, self.account))
        return ts.read(paths[0])[0] if paths else None


def _row(name: str, owner: str = "operator", tip: str = "", carrier: str = "", state: str = "IN FLIGHT") -> dict:
    """A row of the landing tick's survey as land_lane.row_dicts writes it, the fields the partner rule reads."""
    return {"name": name, "state": state, "owner": owner, "tip": tip or f"tip-{name}", "carrier": carrier}


def case_010_nothing_ready_plans_nothing(expect):
    w = World([])
    w.step()
    expect.equal("no READY branch: no train, no gate, no open train, nothing said",
                 (w.built, w.launched, w.open(), w.said), ([], [], None, []))


def case_020_one_young_ready_branch_waits_for_a_second(expect):
    w = World(["b-a"], age_min=5)
    w.step()
    expect.equal("one READY branch, the oldest report young: no train, no journal", (w.built, w.open()), ([], None))
    expect("the wait is said, naming the lone-branch bound", any("wait for a second branch" in s for s in w.said), w.said)


def case_030_two_ready_branches_form_a_train_and_start_its_one_gate(expect):
    w = World(["b-a", "b-b"], age_min=0)
    w.step()
    st = w.open()
    expect.equal("two READY branches: the train is planned, built of both (its worktree born leased to it), recorded "
                 "with the N in force, and ONE gate started; its journal says so in order",
                 (len(w.built), w.built[0][1], list(w.built_records.values()), len(w.launched), st.phase,
                  w.events(st.train)),
                 (1, ["b-a", "b-b"], [(20, 2)], 1, ts.GATING, ["planned", "leased", "built", "gate-launched"]))
    w.verdicts = ["RUNNING"]
    w.step()
    expect.equal("while its gate runs, a tick changes nothing", (len(w.built), len(w.launched), w.open().phase,
                                                                 len(w.events(st.train))), (1, 1, ts.GATING, 4))


def case_040_a_lone_branch_goes_once_it_has_waited_the_bound(expect):
    lone = tl.coord.rules()["train"]["lone_wait_min"]
    w = World(["b-a"], age_min=lone + 1)
    w.step()
    expect.equal("one READY branch past train.lone_wait_min: a train of one",
                 (len(w.built), "lone_wait_min" in w.open().why), (1, True))
    w = World(["b-a"], age_min=30 * 24 * 60)
    docs = tl.coord.rules()["train"]["docs_lone_wait_min"]
    w.step()
    expect.equal("a branch that has waited a month goes: no wait is unbounded", len(w.built), 1)
    expect("the docs-only bound is longer than the code bound, both finite", 0 < lone < docs, (lone, docs))


#: The tips the lone READY branch and the one other branch of its account in flight had: the second built on the first.
JOBS_TIP_20261213T182238Z = "f98ea1e0b077cb82e31a9555900312468fa92608"
PINS_TIP_20261213T182238Z = "1f115cc15884aff09c755210f89a034a27c9f9f0"
#: The rows of the landing tick's survey that planned this train (account `mythos`): every row it read IN FLIGHT but the
#: report-less branches of no owner whose names carry note ids, which read as the two `fin-` rows do. (name, owner, tip,
#: carrier): the carrier is the branch each row's recorded `why` says replays it, which land_lane.row_dicts writes.
SURVEY_20261213T182238Z = [_row(name, owner, tip, carrier) for name, owner, tip, carrier in (
    ("fin-w20262477c-pins", "", "520392e883be63b297792eb302d32d7a8dbcfbed", ""),
    ("fin-w20262486c-jobs", "", "f98ea1e0b077cb82e31a9555900312468fa92608", ""),
    ("train-20261213T013219Z", "", "d577edf7aa2975b98e13de91f4266d97bb8bd19e", "train-20261213T053532Z"),
    ("train-20261213T013219Z-b1", "", "b1c8f1fb10192a50fdc3ceaab92b0678b3b6bcf5", "train-20261213T053532Z"),
    ("train-20261213T013219Z-b3", "", "ebb1de027a51822012976e0553faa120cfe1322a", "train-20261213T053532Z"),
    ("train-20261213T035157Z", "", "c39ff0d3d716b82ee5f9d29c4355309e90893238", "train-20261213T053532Z"),
    ("train-20261213T035157Z-b1", "", "aebace19eb49902c861eef8d89848f403854e4ef", "train-20261213T053532Z"),
    ("w20262477c-pins", "mythos", PINS_TIP_20261213T182238Z, ""),
    ("w20262486c-jobs", "mythos", JOBS_TIP_20261213T182238Z, ""),
    ("worktree-wf_b67b516c-edd-1", "mythos", "9b2d2e12d45ea8c2807958ac026175c080691c09", "worktree-wf_e452c09f-b96-2"),
    ("worktree-wf_b67b516c-edd-2", "mythos", "5f5c67e6ebc422005fbdf7550589ff5020ab3c47", "train-20261213T053532Z"),
    ("worktree-wf_b67b516c-edd-5", "mythos", "95cd2eca231642a734a7d10a314ca8981457860b", "train-20261213T053532Z"),
    ("(detached) pin-r2-be8b678b3", "", "", ""))]
#: The `why` of this train's `planned` event, as its journal recorded it.
WHY_20261213T182238Z = "the one READY branch has waited 41 min (train.lone_wait_min 40)"


def case_041_the_lone_wait_of_train_20261213T182238Z_is_due_at_once(expect):
    """The recorded lone wait: `w20262486c-jobs` READY; the one other branch of its account in flight, `w20262477c-pins`,
    built on it (they share an unlanded commit); three more of its account in flight only as another branch replays them;
    every other row of no owner. The bound alone waited 41 minutes for a partner nothing could provide."""
    jobs = "w20262486c-jobs"
    w = World([jobs], account="mythos", age_min=0, survey=SURVEY_20261213T182238Z,
              shared=frozenset({(JOBS_TIP_20261213T182238Z, PINS_TIP_20261213T182238Z)}),
              tips={jobs: JOBS_TIP_20261213T182238Z})
    w.step()
    planned = w.planned() or {}
    expect.equal("read with its survey, the lone branch's train is planned at the first tick after READY: no branch of "
                 "its account could join, and its planned event says so and names no partner",
                 (planned.get("members"), planned.get("why"), planned.get("partners"), w.built[0][1] if w.built else None),
                 ([[jobs, JOBS_TIP_20261213T182238Z]],
                  "the one READY branch has waited 0 min and no branch of its account could join its train", [], [jobs]))
    expect.equal("the ancestry is asked of pins alone: rules 1 to 3 leave no other row (no owner, a carrier, READY)",
                 w.shares_asked, [(JOBS_TIP_20261213T182238Z, PINS_TIP_20261213T182238Z)])
    unread = World([jobs], account="mythos", age_min=0, tips={jobs: JOBS_TIP_20261213T182238Z})
    unread.step()
    expect.equal("the bound alone, the rule that planned the recorded train (the survey unread), waits at minute 0",
                 (unread.built, unread.open()), ([], None))
    rules = {"lone_wait_min": 40, "docs_lone_wait_min": 120}
    expect.equal("at the recorded figures (READY 41 min, train.lone_wait_min 40) the bound alone gives the recorded why",
                 train.train_due(w.readies, 20, 41, rules, lambda r: False, None), WHY_20261213T182238Z)


def case_042_a_branch_that_could_join_holds_a_lone_branch_to_its_bound(expect):
    lone = tl.coord.rules()["train"]["lone_wait_min"]
    rows = [_row("b-a", tip="1" * 12), _row("b-p")]
    w = World(["b-a"], age_min=5, survey=rows)
    w.step()
    expect.equal("an independent branch of the account in flight by its own work could join: the young lone branch waits",
                 (w.built, w.open()), ([], None))
    expect("the waiting line names the branch it waits for",
           any("1 branch(es) of the account could join: b-p" in s for s in w.said), w.said)
    w = World(["b-a"], age_min=lone + 1, survey=rows)
    w.step()
    planned = w.planned() or {}
    expect.equal("past train.lone_wait_min it goes on the bound, and its planned event names the partner it waited for",
                 (planned.get("why"), planned.get("partners")),
                 (f"the one READY branch has waited {lone + 1} min (train.lone_wait_min {lone})", ["b-p"]))
    many = World(["b-a"], age_min=5, survey=[_row(f"b-p{i}") for i in range(5)])
    many.step()
    expect("five possible partners: the line names three, then the count",
           any("5 branch(es) of the account could join: b-p0, b-p1, b-p2 and 2 more" in s for s in many.said), many.said)
    two = World(["b-a", "b-b"], age_min=0, survey=rows)
    two.step()
    expect.equal("two READY branches form a train as before: no survey read, no partners on the planned event",
                 (two.built[0][1] if two.built else None, two.survey_reads, "partners" in (two.planned() or {})),
                 (["b-a", "b-b"], 0, False))


def case_043_a_branch_that_cannot_join_holds_nobody(expect):
    def due_at_once(label: str, w: World, member: str = "b-a") -> None:
        w.step()
        planned = w.planned() or {}
        expect.equal(label + ": the young lone branch's train is planned at once, naming no partner",
                     (w.built[0][1] if w.built else None, planned.get("partners"),
                      "no branch of its account could join" in str(planned.get("why"))), ([member], [], True))
    due_at_once("a branch of the other account, and one whose owner cannot be read",
                World(["b-a"], age_min=5, survey=[_row("b-x", owner="mythos"), _row("b-u", owner="")]))
    due_at_once("a branch in flight only through its carrier (contained in it or replayed by it)",
                World(["b-a"], age_min=5, survey=[_row("b-c", carrier="train-x")]))
    due_at_once("a branch of the account nobody works on (a DECISION)",
                World(["b-a"], age_min=5, survey=[_row("b-d", state="DECISION")]))
    waits = World(["b-a", "b-clash"], age_min=5, survey=[_row("b-a"), _row("b-clash")])
    waits.waits = {"b-clash": "b-a"}
    due_at_once("a READY branch the selection left out, waiting on the chosen member", waits)
    stale = World(["b-old", "b-a"], age_min=5, survey=[_row("b-old"), _row("b-a")])
    stale.stale = {"b-old": "its merge conflicts in src/C.cs"}
    due_at_once("a READY branch the selection left out as stale against main", stale)
    carried = World(["b-a"], age_min=5, survey=[_row("b-m")])
    carried.members, carried.released = {"T0": ["b-m"]}, ["T0"]
    due_at_once("a member a live train carries (it lands with that train)", carried)
    due_at_once("a branch that shares an unlanded commit with the lone one (built on it, or it on that branch)",
                World(["b-a"], age_min=5, survey=[_row("b-s")], shared=frozenset({("1" * 12, "tip-b-s")})))


def case_044_an_unread_survey_leaves_the_bound_and_says_so(expect):
    lone = tl.coord.rules()["train"]["lone_wait_min"]
    w = World(["b-a"], age_min=5)
    w.step()
    expect.equal("the survey unread: the young lone branch waits its bound, as with a partner", (w.built, w.open()),
                 ([], None))
    expect("the waiting line says the survey was not read, why, and that the bound applies",
           any("the survey was not read (planted: no survey): the bound applies" in s for s in w.said), w.said)
    w = World(["b-a"], age_min=lone + 1)
    w.step()
    planned = w.planned() or {}
    expect.equal("past the bound it goes, its planned event recording that no partner was known (null)",
                 (planned.get("why"), "partners" in planned, planned.get("partners")),
                 (f"the one READY branch has waited {lone + 1} min (train.lone_wait_min {lone})", True, None))


def case_0450_the_lane_reads_the_survey_its_tick_wrote(expect):
    import prune_worktrees  # noqa: PLC0415  (scripts/: the survey's rows, as land_lane imports it)
    d = scratch_dir("train-lane-survey-")
    cdir = d / "coord"
    cdir.mkdir()
    expect.equal("no survey: not read, and said why", tl.tick_survey(cdir), (None, "the landing lane has no survey it can read"))
    path = land_lane.survey_path(cdir)
    path.parent.mkdir(parents=True, exist_ok=True)
    rows = [_row("b-p")]

    def write(at: object, rows_: object) -> tuple:
        tl.coord.write_json(path, {"at": at, "rows": rows_, "landing_order": []})
        return tl.tick_survey(cdir)
    now = land_lane.now_utc()
    expect.equal("the survey of this tick: its rows", write(now.isoformat(timespec="seconds"), rows), (rows, ""))
    old = write((now - dt.timedelta(minutes=land_lane.SURVEY_MAX_AGE_MIN + 5)).isoformat(timespec="seconds"), rows)
    expect("a survey older than land_lane.SURVEY_MAX_AGE_MIN is not read, and the reason says how old",
           old[0] is None and f"{land_lane.SURVEY_MAX_AGE_MIN + 5} min old" in old[1], old)
    bad_at = write("not a time", rows)
    number_at = write(5, rows)
    naive_at = write(now.replace(tzinfo=None).isoformat(timespec="seconds"), rows)
    bad_rows = write(now.isoformat(timespec="seconds"), ["b-p"])
    path.write_text("{not json", encoding="utf-8", newline="\n")
    torn = tl.tick_survey(cdir)
    unreadable = (None, "the landing lane's survey is unreadable")
    expect.equal("a survey that is no JSON (the view reads it as none), whose time is no time (a word, a number, a time "
                 "with no zone), or whose rows are no rows is not read, and the planner does not fault",
                 [(got[0], got[1].split(":")[0]) for got in (torn, bad_at, number_at, naive_at, bad_rows)],
                 [(None, "the landing lane has no survey it can read"), unreadable, unreadable, unreadable,
                  (None, "the landing lane's survey holds rows that are no survey rows")])
    carried = prune_worktrees.Row("b-c", "UNLANDED", [], [], 1, None, None, 0, 5.0, "", None, "IN FLIGHT", tip="c1",
                                  carrier="train-x", owner="operator")
    own = prune_worktrees.Row("b-o", "UNLANDED", [], [], 1, None, None, 0, 5.0, "", None, "IN FLIGHT", tip="o1",
                              owner="operator")
    dicts = land_lane.row_dicts([carried, own], None, cdir)
    expect.equal("the survey's row carries the branch it lands through (land_lane.row_dicts), and the partner rule reads it",
                 ([x["carrier"] for x in dicts], train.possible_partners(dicts, [], [], "l1", "operator", lambda a, b: False)),
                 (["train-x", ""], ["b-o"]))


def case_0451_two_tips_share_an_unlanded_commit_when_a_merge_base_is_off_main(expect):
    d = scratch_dir("train-lane-shares-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"a.txt": "a\n"})
    main = repo.git("rev-parse", "main")
    for name, start in (("lone", "main"), ("stacked", "lone"), ("beside", "main")):
        repo.git("checkout", "-q", "-b", name, start)
        repo.commit(name, {f"{name}.txt": f"{name}\n"})
    repo.git("checkout", "-q", "main")
    tip = {b: repo.git("rev-parse", b) for b in ("lone", "stacked", "beside")}

    def shares(base: str, a: str, b: str) -> bool:
        return subject.shares_unlanded(base, a, b, lambda args: train.git(*args, cwd=repo.path))
    expect.equal("a branch built on the lone one shares its unlanded commit; one cut from main beside it shares none; a "
                 "commit git does not know answers nothing, so the row stays a possible partner",
                 (shares(main, tip["lone"], tip["stacked"]), shares(main, tip["lone"], tip["beside"]),
                  shares(main, tip["lone"], "0" * 40)), (True, False, False))
    repo.git("merge", "-q", "--no-ff", "-m", "land lone", "lone")
    expect.equal("once the lone branch's commit is on main, the branch built on it shares nothing unlanded with it",
                 shares(repo.git("rev-parse", "main"), tip["lone"], tip["stacked"]), False)


def case_0452_a_ready_branch_whose_stamp_the_lane_owes_could_join_a_lone_branch(expect):
    """Rule 2 of section 6.1 and the stamp of section 5.2 together: two branches of the account turn READY minutes apart,
    b-a stamped and b-s not yet. (i) While b-s's stamp is in flight, the young lone b-a waits and its line names b-s;
    once the stamp is GREEN the two ride one train. (ii) A stamp the lane PARKED owes nothing: b-a is due at once. (iii) A
    b-s that shares an unlanded commit with b-a lands after it or with it: b-a is due at once."""
    owed_tip = "2" * 12   # the head World gives the first unstamped branch after one READY branch
    rows = [_row("b-a", tip="1" * 12, state="READY"), _row("b-s", tip=owed_tip, state="READY")]
    w = World(["b-a"], age_min=5, survey=rows, unstamped=["b-s"])
    w.step()
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("(i) tick 1: b-s's stamp is started and runs; the young lone b-a waits for it, no train planned",
                 (ts.stamps(lane)["b-s"].phase, w.built, w.open()), (ts.STAMPING, [], None))
    expect("(i) the waiting line names the READY branch being stamped as the branch that could join",
           any("1 branch(es) of the account could join: b-s" in s for s in w.said), w.said)
    w.step(2)
    expect.equal("(i) the stamp answers GREEN at tick 3 (read RUNNING first): b-s is a READY branch, and the two ride ONE "
                 "train, one gate", (_stamp_events(w, "b-s"), [m for _, m in w.built]),
                 (["stamping", "stamped-by-lane"], [["b-a", "b-s"]]))
    saved = tl.stamps_owed
    tl.stamps_owed = lambda lane_, unstamped: set()
    try:
        bare = World(["b-a"], age_min=5, survey=rows, unstamped=["b-s"])
        bare.step(3)
    finally:
        tl.stamps_owed = saved
    expect.equal("(i) CONTROL, the rule taken out (a READY branch being stamped reads READY, never IN FLIGHT, so no row "
                 "could join): b-a's train is planned alone at tick 1, and b-s, stamped GREEN at tick 3, rides a train of "
                 "its own: two trains and two gates for two branches",
                 ([m for _, m in bare.built], (bare.planned() or {}).get("partners"), _stamp_events(bare, "b-s")),
                 ([["b-a"], ["b-s"]], [], ["stamping", "stamped-by-lane"]))
    parked = World(["b-a"], age_min=5, survey=rows, unstamped=["b-s"], stamps={"b-s": ["DIED", "DIED"]})
    parked.step(4)
    plane = tl.lane_dir(parked.cdir, parked.account)
    expect.equal("(ii) while b-s's stamp is started again after it died, the stamp is still owed and b-a waits",
                 (ts.stamps(plane)["b-s"].phase, ts.stamps(plane)["b-s"].tries, parked.built), (ts.STAMPING, 2, []))
    parked.step()
    planned = parked.planned() or {}
    expect.equal("(ii) the tick that PARKS b-s's stamp (two stamps died) plans b-a at once: a parked stamp owes nothing",
                 (ts.stamps(plane)["b-s"].phase, parked.built[0][1] if parked.built else None, planned.get("partners"),
                  "no branch of its account could join its train" in str(planned.get("why"))),
                 (ts.PARKED, ["b-a"], [], True))
    stacked = World(["b-a"], age_min=5, survey=rows, unstamped=["b-s"], shared=frozenset({("1" * 12, owed_tip)}))
    stacked.step()
    planned = stacked.planned() or {}
    expect.equal("(iii) b-s's stamp is in flight, but b-s shares an unlanded commit with b-a: b-a is due at once, and the "
                 "ancestry was asked of b-s",
                 (ts.stamps(tl.lane_dir(stacked.cdir, stacked.account))["b-s"].phase,
                  stacked.built[0][1] if stacked.built else None, planned.get("partners"), stacked.shares_asked),
                 (ts.STAMPING, ["b-a"], [], [("1" * 12, owed_tip)]))


def case_045_a_full_train_builds_at_once(expect):
    w = World(["b-a", "b-b", "b-c"], n=3, age_min=0)
    w.step()
    expect.equal("N READY branches fill the train", (len(w.built), "fill N=3" in w.open().why), (1, True))


def case_046_a_docs_only_lone_branch_waits_only_for_a_branch_that_could_join_too(expect):
    lone = tl.coord.rules()["train"]["lone_wait_min"]
    docs = tl.coord.rules()["train"]["docs_lone_wait_min"]
    w = World(["b-doc"], docs=frozenset({"b-doc"}), age_min=5, survey=[_row("b-doc")])
    w.step()
    expect.equal("a docs-only lone branch with no possible partner goes at once: no batch can form either",
                 (w.built[0][1] if w.built else None, (w.planned() or {}).get("partners")), (["b-doc"], []))
    w = World(["b-doc"], docs=frozenset({"b-doc"}), age_min=lone + 1, survey=[_row("b-p")])
    w.step()
    expect.equal("with one, it waits its own bound, past the code bound", (w.built, w.open()), ([], None))
    w = World(["b-doc"], docs=frozenset({"b-doc"}), age_min=docs + 1, survey=[_row("b-p")])
    w.step()
    expect.equal("past train.docs_lone_wait_min it goes on that bound",
                 (w.planned() or {}).get("why"),
                 f"the one READY branch has waited {docs + 1} min (docs-only, train.docs_lone_wait_min {docs})")


def case_047_docs_only_branches_batch_into_one_landing(expect):
    docs = tl.coord.rules()["train"]["docs_lone_wait_min"]
    lone = tl.coord.rules()["train"]["lone_wait_min"]
    w = World(["b-doc"], docs=frozenset({"b-doc"}), age_min=lone + 1)
    w.step()
    expect.equal("one docs-only branch past the code bound still waits for a batch", len(w.built), 0)
    w = World(["b-doc"], docs=frozenset({"b-doc"}), age_min=docs + 1)
    w.step()
    expect.equal("past train.docs_lone_wait_min it goes", len(w.built), 1)
    w = World(["b-d1", "b-d2", "b-d3"], docs=frozenset({"b-d1", "b-d2", "b-d3"}), age_min=0)
    w.step()
    expect.equal("three young docs-only branches are ONE train and ONE gate, not three", (w.built[0][1], len(w.launched)),
                 (["b-d1", "b-d2", "b-d3"], 1))
    w = World(["b-doc", "b-code"], docs=frozenset({"b-doc"}), age_min=0)
    w.step()
    expect.equal("a docs-only branch beside a code branch rides its train", w.built[0][1], ["b-doc", "b-code"])
    expect.equal("docs_only judges a diff: kb, DEVLOG and docs only, never empty",
                 (train.docs_only(["kb/Work/PB1.md", "DEVLOG/pending-x.md", "docs/a.md"]), train.docs_only(["kb/a.md", "src/a.cs"]),
                  train.docs_only([]), train.docs_only(["scripts/docs/x.py"])), (True, False, False, False))


def case_048_membership_is_decided_by_the_merge_before_a_train_exists(expect):
    w = World(["b-old", "b-a", "b-clash"])
    w.stale = {"b-old": "its merge conflicts in src/C.cs"}
    w.waits = {"b-clash": "b-a"}
    w.step()
    lane = tl.lane_dir(w.cdir, w.account)
    waits = [e for e in ts.lane_events(lane) if e["event"] == "waits-on"]
    expect.equal("the stale branch turns SPLIT under `## Train merge CONFLICT`; the one that conflicts only with a chosen "
                 "member is no member and stays READY, journaled `waits-on` that member; the train is the clean one",
                 (w.marked, w.sections.get("b-old"), w.built[0][1], [(e["branch"], e["member"]) for e in waits],
                  "b-clash" in [r.branch for r in w.effects().ready()]),
                 (["b-old"], reports.MERGE_CONFLICT, ["b-a"], [("b-clash", "b-a")], True))
    young = World(["b-a", "b-clash"], age_min=0)
    young.waits = {"b-clash": "b-a"}
    young.step(2)
    ylane = tl.lane_dir(young.cdir, young.account)
    expect.equal("a wait already journaled is not journaled again on the next planning tick (no train is due: b-a is young)",
                 (young.built, len([e for e in ts.lane_events(ylane) if e["event"] == "waits-on"])), ([], 1))
    nobody = World(["b-old"], age_min=0)
    nobody.stale = {"b-old": "its merge conflicts in src/C.cs"}
    nobody.step()
    expect.equal("when select chooses nobody, no train is planned: no journal, no build, no hold (a train with no outcome "
                 "cannot be built)",
                 (nobody.built, nobody.open(), ts.journals(tl.lane_dir(nobody.cdir, nobody.account)),
                  (tl.lane_dir(nobody.cdir, nobody.account) / tl.HOLD).exists()), ([], None, [], False))


def case_049_a_waiting_branch_is_offered_when_its_member_lands_not_when_its_train_finishes(expect):
    w = World(["b-a", "b-clash"])
    w.waits = {"b-clash": "b-a"}
    w.run_out()
    w.step(3)
    expect.equal("the train of b-a is released and finished; b-clash, waiting on b-a, rides no train while the released "
                 "train still carries b-a (a merge onto main would not meet b-a yet)",
                 ([m for _, m in w.built], w.records[-1][1], w.open()), ([["b-a"]], "green", None))
    expect("the planner says why it waits", any("b-clash: it waits READY for b-a to land" in s for s in w.said), w.said[-5:])
    w.landed.add("b-a")
    w.run_out()
    expect.equal("once b-a lands, b-clash is offered and select decides it", [m for _, m in w.built], [["b-a"], ["b-clash"]])
    moved = World(["b-a", "b-clash"])
    moved.waits = {"b-clash": "b-a"}
    moved.run_out()
    moved.readies[1] = train.Ready("b-clash", moved.readies[1].report, "9" * 12, "operator")
    moved.waits = {}
    moved.run_out()
    expect.equal("a wait holds only the tip it was journaled at: b-clash at a new head (main merged in) is offered again",
                 [m for _, m in moved.built], [["b-a"], ["b-clash"]])
    left = World(["b-a", "b-clash"])
    left.waits = {"b-clash": "b-a"}
    left.run_out()
    left.released.clear()
    left.waits = {}
    left.run_out()
    expect.equal("a member that left (its train no longer live: shelved or refused) frees the branch waiting on it",
                 [m for _, m in left.built], [["b-a"], ["b-clash"]])


def case_050_a_green_train_is_released_and_recorded(expect):
    w = World(["b-a", "b-b", "b-c"])
    steps = w.run_out()
    tid = w.built[0][0]
    expect.equal("GREEN: released (the review and landing lanes take it, its worktree's lease given back to them), "
                 "recorded green with no bisect gate, the train finished",
                 (steps, w.released, w.records, w.shelved, w.marked, w.open(), w.events(tid)[-4:]),
                 (1, [tid], [(tid, "green", 0)], [], [], None, ["gate-read", "released", "unleased", "finished"]))


def case_055_the_gate_read_carries_the_drift_stage_s_wall_time_from_the_gate_record(expect):
    """DESIGN-landing-pipeline.md sections 5.1 and 10: the gate's record says how long its drift stage ran (its
    `timings`); the gate-read carries those seconds as the record's evidence (`gate_checks`), None when it ran no stage."""
    got = []
    for timings in ({"preflight_s": 251.0, "drift_stage_s": 248.4}, {"preflight_s": 3.1}):
        w = World(["b-a", "b-b"])
        rec = {"verdict": "GREEN — planted", "reasons": [], "timings": timings}
        planted = w.effects

        def effects(planted=planted, rec=rec):
            fx = planted()
            fx.outcome = lambda g, now: ("GREEN", "run 1: GREEN", tl.gate_checks(rec))
            return fx

        w.effects = effects
        w.run_out()
        read = next(e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), w.built[0][0]))
                    if e["event"] == "gate-read")
        got.append(read.get("drift_stage_s", "absent"))
    expect.equal("the stage's seconds from the record's timings, and None from a record of a gate that ran no stage",
                 got, [248.4, None])


def case_059_the_other_accounts_driver_never_steps_a_red_train(expect):
    """A train carries only its own account's branches, and its journal is that account's (`lane_dir`): the other
    account's driver, stepping the same coordination directory, reads no open train and never shelves, bisects or records
    the RED train, so its owner's driver still bisects it down to the red member."""
    mine = World(["m-a", "m-b"], red={"m-a"}, n=2, account="mythos")
    mine.step()
    tid = mine.built[0][0]
    before = mine.events(tid)
    other = World([], account="operator", cdir=mine.cdir)
    other.step(3)
    expect.equal("the other account's driver plans nothing, launches nothing, shelves, marks and records nothing, and leaves "
                 "the RED train's journal as it was",
                 (other.built, other.launched, other.shelved, other.marked, other.records,
                  tl.open_train(mine.cdir, "operator"), mine.events(tid) == before),
                 ([], [], [], [], [], None, True))
    mine.run_out()
    expect.equal("the owner's driver bisects its RED train down to the red member, which turns SPLIT",
                 (mine.marked, [r[:2] for r in mine.records][:1], mine.open()), (["m-a"], [(tid, "red")], None))


def case_060_a_red_train_is_located_by_probes_against_a_base_control(expect):
    w = World(["b-a", "b-b", "b-c", "b-d"], red={"b-c"})
    w.run_out()
    tid = w.built[0][0]
    asked = [(r["target"], r["members"], r["checks"]) for r in w.probes.values()]
    expect.equal("the RED train is shelved, then its failed check is probed at the base first (the control), then with "
                 "each member alone: no subset is gated",
                 (w.shelved, asked[:2], [a[1] for a in asked[1:]], w.controls),
                 ([tid], [("base", [], ["Unit::b-c.red"]), ("member", ["b-a"], ["Unit::b-c.red"])],
                  [["b-a"], ["b-b"], ["b-c"], ["b-d"]], []))
    expect.equal("b-c's report turns SPLIT (its finisher), the account is told, the train is recorded red with no "
                 "whole-population attribution gate, and the rest ride as its REMAINDER train, gated once and released",
                 (w.marked, w.sections.get("b-c"), len(w.notes), w.records[0], w.built[1][1], w.released),
                 (["b-c"], reports.GATE_RED, 1, (tid, "red", 0), ["b-a", "b-b", "b-d"], [w.built[1][0]]))
    lane = tl.lane_dir(w.cdir, w.account)
    first = next(e for e in ts.read(ts.journal_path(lane, tid)) if e["event"] == "gate-read")
    expect.equal("the RED gate-read carries its class, minutes, members, the record's failed and unjudged checks and the "
                 "checks the search probes (DESIGN-landing-pipeline.md sections 4 and 10)",
                 (first["class"], isinstance(first["minutes"], float), first["members"], first["failed"], first["unjudged"],
                  first["checks"]),
                 ("RED", True, ["b-a", "b-b", "b-c", "b-d"], ["Unit RED"], ["host x"], ["Unit::b-c.red"]))
    fin = [e for e in ts.read(ts.journal_path(lane, tid)) if e["event"] == "finished"][0]
    rem = ts.fold(ts.read(ts.journal_path(lane, w.built[1][0])))
    expect.equal("the parent's `finished` names the remainder, whose `planned` names its parent",
                 (fin["remainder"]["train"], rem.parent, [m[0] for m in rem.members]), (w.built[1][0], tid, ["b-a", "b-b", "b-d"]))
    one = World(["b-solo"], red={"b-solo"})
    one.run_out()
    expect.equal("a red train of one is probed too (base, then the member): it is named, with no gate beyond its own",
                 (one.marked, one.records[0][1:], len(one.built), len(one.probes)), (["b-solo"], ("red", 0), 1, 2))


def case_062_two_members_each_red_are_both_named(expect):
    w = World(["b-a", "b-b", "b-c"], red={"b-a", "b-c"})
    w.run_out()
    expect.equal("each member whose probe fails a check of the train is named; the other is the remainder",
                 (sorted(w.marked), w.built[1][1], w.records[0][1:]), (["b-a", "b-c"], ["b-b"], ("red", 0)))


def case_064_main_red_stops_the_line_until_a_probe_at_a_newer_main_passes(expect):
    w = World(["b-a", "b-b"])
    w.main_red = ["Unit::T.main"]
    w.verdicts = []
    fx_outcome_checks = ["Unit::T.main"]
    w.run_out()
    tid = w.built[0][0]
    lane = tl.lane_dir(w.cdir, w.account)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, None)
    expect.equal("the check fails at the base alone: MAIN RED, nobody marked, no remainder, main-red.json written with the "
                 "base and the checks, the account told",
                 (w.marked, rec["base"], rec["checks"], any("MAIN RED" in n for n in w.notes), len(w.built)),
                 ([], "base", fx_outcome_checks, True, 1))
    w.step(3)
    expect.equal("while it stands and main has not moved, no train is planned, and that is said",
                 (len(w.built), any("MAIN RED at base" in s for s in w.said)), (1, True))
    w.head = "moved"
    w.main_red = []
    w.step(3)
    w.run_out()
    events = [e["event"] for e in tl.ts.lane_events(lane)]
    expect.equal("main moved: the checks are probed there, pass, the record clears, and the members ride a train on the "
                 "new base, GREEN",
                 ((lane / tl.MAIN_RED).exists(), "main-red-cleared" in events, len(w.built), [r[1] for r in w.records]),
                 (False, True, 2, ["red", "green"]))
    expect.equal("the clearing probe ran at the new head, with the base's own checks", [
        (r["target"], r["base"], r["checks"]) for r in w.probes.values()][-1], ("base", "moved", ["Unit::T.main"]))


def case_0650_a_record_that_moves_with_main_keeps_only_the_checks_main_still_fails(expect):
    """DESIGN-landing-pipeline.md section 4.1: a MAIN RED record that moves to a newer main keeps only the checks still
    main's there, each one failing there and each one no probe there observed (nothing was learned of it); a check
    passing or ABSENT there leaves it, and the move's `main-red-moved` event names each one with its answer. The
    finisher job started on the wider set keeps the red, the evidence a later brief reads carries the probe of the new
    base, the train of the fix carries the narrowed record, and the next head is asked only its checks. On the code
    before, the record moved with every check."""
    K, P, A, U = "Unit::T.keep", "Unit::T.passes", "Unit::T.deleted", "Unit::T.unseen"
    w = World(["b-a", "b-b", FIX])
    w.gone.add(FIX)                        # the fix is READY only once the case lets it
    w.main_red = [K, P, A, U]

    def failing(members, base):
        broken = [] if FIX in members else w.main_red if base == "base" else [K] if base == "moved" else []
        return list(broken) + [f"Unit::{m}.red" for m in sorted(set(members) & w.red)]
    w.failing = failing
    w.run_out()
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("CONTROL: the four checks fail at the base alone: MAIN RED names them",
                 tl.coord.read_json(lane / tl.MAIN_RED, {}).get("checks"), [K, P, A, U])
    _main_job(w)                           # the finisher job of the base, started on the four: DONE, closed
    w.step()
    w.head = "moved"                       # main moves: K still fails there, P passes, A is gone, U is not observed
    w.absent, w.unseen = {"moved": {A}}, {"moved": {U}}
    w.step(2)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    moved = [e for e in ts.lane_events(lane) if e["event"] == "main-red-moved"]
    expect.equal("one probe at the new head asks the four; the record moves there with K, failing there, and U, which "
                 "no probe observed; P (PASS) and A (ABSENT) leave it, and the move's event names each with its answer",
                 ([r["checks"] for r in w.probes.values() if r["base"] == "moved"], rec.get("base"), rec.get("checks"),
                  [(e["was"], e["base"], e["checks"], e["left"], e["unobserved"]) for e in moved]),
                 ([[K, P, A, U]], "moved", [K, U], [("base", "moved", [K, U], {P: "PASS", A: "ABSENT"}, [U])]))
    expect("the lane says what stays and what left",
           any(f"still failing there: {K}" in s and f"kept: {U}" in s and f"left the record: {P} (PASS), {A} (ABSENT)"
               in s for s in w.said), w.said)
    red = jobs.main_red(rec, jobs.load(w.cdir), w.t, w.account)
    expect.equal("the finisher job started on the four still has the red at the new base: the record keeps its job, "
                 "the one rule reads it (RIDES), and no second job is registered",
                 (rec.get("job"), red.step, [j.id for j in jobs.load(w.cdir)]),
                 (jobs.main_id("base"), "RIDES", [jobs.main_id("base")]))
    evidence = tl.main_red_evidence(rec)
    expect("the evidence a later brief reads ends on the probe of the record's new base, its answers and its log",
           f"the probe of origin/main moved, where the record moved with main: {K} FAIL, {P} PASS, {A} ABSENT, {U} "
           "UNOBSERVED" in evidence.splitlines()[-1] and evidence.splitlines()[-1].endswith(".log"), evidence)
    w.gone.discard(FIX)                    # the jobs step wrote the fix READY
    w.step()
    paths = ts.journals(lane)
    planned = ts.read(paths[-1])[0] if len(paths) == 2 else {}
    expect.equal("the train of its fix alone carries the narrowed record",
                 ([m[0] for m in planned.get("members", [])], (planned.get("fixes") or {}).get("checks")),
                 ([FIX], [K, U]))
    w.run_out()
    w.head, w.landed = "after", w.landed | {FIX}
    w.main_has.add(FIX_TIP)
    w.step(3)
    expect.equal("the fix went to main: the probe at the next head asks the record's two checks alone, both pass, and "
                 "the record clears",
                 ([r["checks"] for r in w.probes.values() if r["base"] == "after"], (lane / tl.MAIN_RED).exists()),
                 ([[K, U]], False))


def case_0651_a_check_one_probe_at_the_new_head_observed_is_not_asked_again(expect):
    """DESIGN-landing-pipeline.md section 4.1: the record reads its probes of a newer main as the search reads repeated
    probes (`train.observed`): a check one probe there observed is not asked again, and one PROBE_TRIES probes there
    could not observe stays in the record when it moves there, while a check that passed there leaves it. On the code
    before, every probe asked every check, and the record moved with all of them."""
    P, U = "Unit::T.passes", "Unit::T.unseen"
    w = World(["b-a", "b-b"])
    w.main_red = [P, U]
    w.run_out()
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("CONTROL: both checks fail at the base alone: MAIN RED names them",
                 tl.coord.read_json(lane / tl.MAIN_RED, {}).get("checks"), [P, U])
    w.head = "moved"                       # nothing fails there: P passes, and no probe there observes U
    w.unseen = {"moved": {U}}
    w.step(4)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    moved = [e for e in ts.lane_events(lane) if e["event"] == "main-red-moved"]
    expect.equal("the first probe there asks both and sees P pass; the second asks U alone, which neither observed: "
                 "the record moves there with U, and P leaves it",
                 ([r["checks"] for r in w.probes.values() if r["base"] == "moved"], rec.get("base"), rec.get("checks"),
                  [(e["left"], e["unobserved"]) for e in moved]),
                 ([[P, U], [U]], "moved", [U], [({P: "PASS"}, [U])]))
    expect("between the two probes the lane says U is taken again",
           any(f"observed nothing of {U}" in s for s in w.said), w.said)
    w.head = "after"                       # main moves again, and U passes there
    w.step(3)
    expect.equal("at the next head the probe asks U alone, it passes, and the record clears",
                 ([r["checks"] for r in w.probes.values() if r["base"] == "after"], (lane / tl.MAIN_RED).exists()),
                 ([[U]], False))


def case_065_a_main_red_check_the_newer_main_does_not_have_clears_the_record(expect):
    """MAIN RED's probe at a newer main reads ABSENT as the search does (DESIGN-landing-pipeline.md section 4.1): a
    check the new head does not have (its test deleted there: the probe answers ABSENT) is not main's red, so the
    record clears at the first probe there, as it does when the check passes there, and never moves to the new head."""
    w = World(["b-a", "b-b"])
    w.main_red = ["Unit::T.main"]
    w.run_out()
    lane = tl.lane_dir(w.cdir, w.account)
    expect("the check fails at the base alone: MAIN RED", (lane / tl.MAIN_RED).exists())
    w.head = "moved"
    w.main_red = []
    w.absent = {"moved": {"Unit::T.main"}}
    w.step(3)
    w.run_out()
    cleared = [e for e in tl.ts.lane_events(lane) if e["event"] == "main-red-cleared"]
    expect.equal("main moved and has no such check: one probe there, the record clears naming the check absent, and "
                 "the members ride a train on the new base, GREEN",
                 ((lane / tl.MAIN_RED).exists(), [e.get("absent") for e in cleared], len(w.probes), len(w.built),
                  [r[1] for r in w.records]),
                 (False, [["Unit::T.main"]], 2, 2, ["red", "green"]))
    expect("the lane says the check is absent there", any("is not red on Unit::T.main (ABSENT)" in s for s in w.said),
           w.said)


def case_066_a_red_only_in_the_merge_names_the_last_member_of_the_shortest_failing_prefix(expect):
    w = World(["b-a", "b-b", "b-c"])
    base_failing = w.failing

    def failing(members, base):
        return base_failing(members, base) + (["Unit::T.pair"] if {"b-a", "b-c"} <= set(members) else [])
    w.failing = failing
    w.run_out()
    prefixes = [r["members"] for r in w.probes.values() if r["target"] == "prefix"]
    expect.equal("base and every member alone pass, so the prefixes are probed by halves: the whole merge fails, the first "
                 "two pass, and b-c is named red BESIDE b-a and b-b, who are not blamed",
                 (prefixes, w.marked, w.built[1][1]), ([["b-a", "b-b", "b-c"], ["b-a", "b-b"]], ["b-c"], ["b-a", "b-b"]))
    loc = next(e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), w.built[0][0])) if e["event"] == "located")
    expect.equal("the journal says whom it was red beside", loc["beside"], {"b-c": ["b-a", "b-b"]})


def case_070_a_gate_with_no_verdict_is_regated_once_then_held_with_the_train_kept(expect):
    w = World(["b-a"])
    w.verdicts = ["NONE", "NONE"]
    w.step(3)
    st = w.open()
    expect.equal("no verdict: gated again once; the second time the train is HELD, kept with its worktree, its report not "
                 "shelved, the account told once, nothing recorded",
                 (len(w.launched), w.shelved, len(w.notes), w.records, w.released, st.phase),
                 (2, [], 1, [], [], ts.HELD))
    w.step()
    expect.equal("while the hold lasts nothing is launched or planned, and that is said",
                 (len(w.launched), len(w.built), any("held until" in s for s in w.said)), (2, 1, True))
    w.t += tl.HOLD_MIN * 60 + 1
    w.run_out()
    expect.equal("past the hold the SAME train is gated again from try 1 (no new build), and lands GREEN",
                 (len(w.built), len(w.launched), w.released, [r[1] for r in w.records]), (1, 3, [w.built[0][0]], ["green"]))


def case_075_a_halves_subset_with_no_verdict_is_held_and_gated_again(expect):
    w = World(["b-a", "b-b"], red={"b-b"})
    w.verdicts = ["RED"]                  # the train's gate is red naming no check: no probe can answer, the base's gate decides
    w.step(2)                             # build and gate; RED; the base's control is built and gated
    w.verdicts = ["GREEN", "NONE", "NONE"]   # the control GREEN; the first half tells nothing, twice
    w.step(3)
    expect.equal("the half is held, not abandoned: the train stays open in its search", w.open().phase, ts.HELD)
    w.t += tl.HOLD_MIN * 60 + 1
    w.run_out()
    expect.equal("past the hold the half is gated again and the search ends on the red member; the control and two halves "
                 "are the train's three whole-population attribution gates",
                 (w.marked, [r[1:] for r in w.records][:1], len(w.controls)), (["b-b"], [("red", 3)], 1))


HANG = {"name": "Unit", "tests": ["WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage"],
        "modules": ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Tests.Unit"],
        "paths": ["src/WiseOwl.Cobol.Runtime/", "tests/WiseOwl.Cobol.Tests.Unit/", "tests/_shared/"]}


def case_076_a_red_no_probe_and_no_half_reproduces_is_a_flake_naming_nobody(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED"]                  # the train's own gate is red naming no check; every later gate passes
    w.run_out()
    tid = w.built[0][0]
    expect.equal("the base's gate GREEN, [b-a] GREEN, and [b-b], left by elimination, gated alone GREEN: a FLAKE, nobody "
                 "marked, both halves released (their members land), the account told, recorded red with 3 gates "
                 "(kb/Work PB6487 addendum 2026-11-29)",
                 (w.marked, w.released, len(w.notes), "did not reproduce" in w.notes[0], w.records, w.open()),
                 ([], [f"{tid}-b2", f"{tid}-b3"], 1, True, [(tid, "red", 3)], None))
    flake = [e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid)) if e["event"] == "flake"]
    expect.equal("the journal records the flake", [e["recurrent"] for e in flake], [False])


def case_0770_a_hung_base_control_is_gated_again_never_main_red(expect):
    # a HUNG control is a sample, not the base's verdict (DESIGN-landing-pipeline.md section 4, step 4)
    w = World(["b-a", "b-b"])
    w.hangs = [HANG]
    w.verdicts = ["RED", "HUNG", "GREEN", "RED"]   # the train red naming no check (no probe can ask), so the base's
    w.run_out()                                    # control is gated: it hangs, then is GREEN; [b-a] is red
    tid = w.built[0][0]
    lane = tl.lane_dir(w.cdir, w.account)
    events = w.events(tid)
    ctl = [e for e in ts.read(ts.journal_path(lane, tid)) if e["event"] == "control"]
    expect.equal("the hung control is gated again in its own worktree (one control built, launched twice), never "
                 "journaled or cached as HUNG, no MAIN RED; its GREEN then sends the search on to [b-a], the red member",
                 (w.controls, w.launched.count(str(w.d / f"{tid}-c")), [e["class"] for e in ctl],
                  tl.coord.read_json(tl.control_path(lane, "base"), {}).get("class"), (lane / tl.MAIN_RED).exists(),
                  w.marked, "located" in events),
                 ([f"{tid}-c"], 2, ["GREEN"], "GREEN", False, ["b-a"], True))


def case_0771_a_red_control_naming_no_check_stops_the_line_until_main_moves(expect):
    # a control RED on a reason no probe can ask (a leg, a points record) never puts that reason among the
    # checks MAIN RED probes; the record names no check and clears when main moves
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED", "RED"]           # the train and the base's control, each red naming no probe-spelled check
    w.run_out()
    tid = w.built[0][0]
    lane = tl.lane_dir(w.cdir, w.account)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, None)
    ctl = tl.coord.read_json(tl.control_path(lane, "base"), {})
    expect.equal("MAIN RED with no check, nobody marked, no remainder, no probe launched, the account told; the control "
                 "keeps the gate's reasons apart from its checks",
                 (rec["checks"], w.marked, len(w.built), w.probes, any("MAIN RED" in n for n in w.notes),
                  ctl.get("failed"), "reasons" in ctl),
                 ([], [], 1, {}, True, [], True))
    w.step(2)
    expect.equal("while main has not moved no train is planned, and that is said",
                 (len(w.built), any("naming no check" in s for s in w.said)), (1, True))
    w.head = "moved"
    w.run_out()
    events = [e["event"] for e in tl.ts.lane_events(lane)]
    expect.equal("main moved: the record clears with no probe (nothing to ask), and the members ride a GREEN train on "
                 "the new base",
                 ((lane / tl.MAIN_RED).exists(), "main-red-cleared" in events, w.probes, len(w.built),
                  [r[1] for r in w.records]),
                 (False, True, {}, 2, ["red", "green"]))
    expect.equal("the account is told to fix main itself: no finisher job can be told what to fix",
                 any("It names no check a finisher could be told to fix: fix main (--fix-first)" in b for b in w.bodies),
                 True)


#: The lane's branch of the fix of MAIN RED at the world's base `base` (jobs.main_branch).
FIX = jobs.main_branch("base")
#: The tip at which the jobs step closed the fix's finisher job (`Job.closed`): what a train carries to main.
FIX_TIP = "f" * 40


def _main_red_world(fixes: bool = True, stamped: bool = True) -> World:
    """A world whose first train finds Unit::T.main failing at origin/main `base` alone (MAIN RED), with the lane's fix
    branch FIX among its reports, READY only once a case lets it (`w.gone`), and stamped at its head unless `stamped` is
    False (then the lane stamps it, section 5.2); main passes again at the heads of `w.healed`, and a train carrying FIX
    passes too when `fixes`."""
    w = World(["b-a", "b-b", FIX]) if stamped else World(["b-a", "b-b"], unstamped=[FIX])
    w.gone.add(FIX)
    w.main_red = ["Unit::T.main"]

    def failing(members, base):
        broken = [] if base in w.healed or (fixes and FIX in members) else list(w.main_red)
        return broken + [f"Unit::{m}.red" for m in sorted(set(members) & w.red)]
    w.failing = failing
    w.run_out()
    return w


def _main_job(w: World, outcome: str | None = "DONE", closed: bool = True, base: str = "base",
              account: str | None = None) -> None:
    """The finisher job for main at `base`, as the review lane of `account` (the world's) registers it, ended `outcome`,
    closed at FIX_TIP by the jobs step when `closed` (its branch then READY: the case lets it)."""
    jobs.save(w.cdir, jobs.Job(jobs.main_id(base), jobs.main_branch(base), jobs.MAIN, w.t, w.t,
                               worktree=str(w.d / "fix"), branch=jobs.main_branch(base), head=base, pid=1,
                               outcome=outcome, closed=FIX_TIP if closed else None, argv=["claude"], deadline_min=240,
                               account=account or w.account, why="planted"))


def case_0772_while_main_red_stands_the_one_train_is_its_fix_alone_and_its_landing_clears_the_record(expect):
    w = _main_red_world()
    lane = tl.lane_dir(w.cdir, w.account)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    expect.equal("CONTROL: the first train found MAIN RED; the account is told the lane's finisher job for main takes it",
                 (rec.get("checks"), len(w.built), any("The lane's finisher job for main takes it" in b for b in w.bodies)),
                 (["Unit::T.main"], 1, True))
    evidence = tl.main_red_evidence(rec)
    expect.equal("the record's evidence for the job's brief is read from the red train's journal: the probe of the base, "
                 "its answers, its answer file and its log",
                 ("the probe of the base base: Unit::T.main FAIL" in evidence, ".log" in evidence), (True, True))
    w.step(2)
    expect.equal("while no job has the red, no train is planned, and the line says the review lane starts its job",
                 (len(w.built), any("MAIN RED at base" in s and "no job has it" in s for s in w.said)), (1, True))
    _main_job(w)
    w.gone.discard(FIX)                    # the jobs step closed the job's DONE: the lane wrote its branch READY
    w.survey = []                          # a survey that would be read, were a partner asked
    reads = w.survey_reads
    w.step()
    paths = ts.journals(lane)
    planned = ts.read(paths[-1])[0] if len(paths) == 2 else {}
    expect.equal("the plan is the train of the job's branch alone, at once: no partner is asked, the survey is read "
                 "once, for the fix's row (jobs.main_red), and its `planned` carries the record (`fixes`)",
                 ([m[0] for m in planned.get("members", [])], planned.get("fixes"), "partners" in planned,
                  w.survey_reads - reads),
                 ([FIX], {"base": "base", "checks": ["Unit::T.main"], "job": jobs.main_id("base"), "branch": FIX},
                  False, 1))
    expect.equal("the record names the job that has the red",
                 tl.coord.read_json(lane / tl.MAIN_RED, {}).get("job"), jobs.main_id("base"))
    w.run_out()
    expect.equal("its gate is the proof: GREEN and released, and the READY branches that wait ride no train beside it",
                 ([r[1] for r in w.records], w.released, [b for _, b in w.built]),
                 (["red", "green"], [w.built[-1][0]], [["b-a", "b-b"], [FIX]]))
    w.step(2)
    expect.equal("while it is on its way to main no other train is planned, and that is said",
                 (len(w.built), any(f"its fix {FIX} rides a train on its way to main" in s for s in w.said)), (2, True))
    w.head, w.landed = "moved", w.landed | {FIX}
    w.main_has.add(FIX_TIP)
    w.healed.add("moved")
    w.step()
    expect.equal("the fix went to main: while the probe at the new head runs no train is planned, and that is said",
                 (len(w.built), any(f"its fix {FIX} went to main: no train is planned until the probe" in s
                                    for s in w.said)), (2, True))
    w.step(2)
    w.run_out()
    events = [e["event"] for e in ts.lane_events(lane)]
    expect.equal("the fix merged: the probe at the new head passes, the record clears, and the next plan carries the "
                 "READY branches that waited, GREEN on the new base",
                 ((lane / tl.MAIN_RED).exists(), "main-red-cleared" in events, w.built[-1][1], [r[1] for r in w.records]),
                 (False, True, ["b-a", "b-b"], ["red", "green", "green"]))


def case_0773_a_fix_red_on_the_record_s_checks_is_named_at_once_and_turned_back(expect):
    w = _main_red_world(fixes=False)
    lane = tl.lane_dir(w.cdir, w.account)
    _main_job(w)
    w.gone.discard(FIX)
    probes, controls = len(w.probes), len(w.controls)
    w.run_out()
    loc = next((e for e in ts.read(ts.journal_path(lane, w.built[-1][0])) if e["event"] == "located"), {})
    expect.equal("the fix's train is RED on the record's own check: the search names the fix at once, with no probe and "
                 "no base control, and its report turns back to its finisher (a turn-back job of the lane)",
                 (w.built[-1][1], loc.get("named"), loc.get("main_red"), len(w.probes) - probes,
                  len(w.controls) - controls, w.marked, w.sections.get(FIX)),
                 ([FIX], {FIX: ["Unit::T.main"]}, False, 0, 0, [FIX], reports.GATE_RED))
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    expect.equal("... and no second record is written: its base, its checks and its job stand",
                 (rec.get("base"), rec.get("checks"), rec.get("job")), ("base", ["Unit::T.main"], jobs.main_id("base")))


def case_0774_the_record_keeps_its_job_while_main_moves_before_the_fix_lands_and_drops_it_after(expect):
    w = _main_red_world()
    lane = tl.lane_dir(w.cdir, w.account)
    _main_job(w)                           # closed: its branch READY is the next thing the lane writes
    w.step()
    w.head = "moved"                       # main moves, its checks still failing there
    w.step(3)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    expect.equal("main moved before the fix went to main: the record stands at the new head and keeps its job",
                 (rec.get("base"), rec.get("job"), len(w.built)), ("moved", jobs.main_id("base"), 1))
    w.gone.discard(FIX)
    w.run_out()
    expect.equal("... so the fix it waits for is still the one train planned, on the new base",
                 ([b for _, b in w.built][-1], [r[1] for r in w.records][-1]), ([FIX], "green"))
    w.head, w.landed = "after", w.landed | {FIX}       # the fix went to main, and the checks still fail there
    w.main_has.add(FIX_TIP)
    w.step(3)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    red = jobs.main_red(rec, jobs.load(w.cdir), w.t, w.account)
    expect.equal("its fix went to main and did not clear it: the record drops the job, and the red at the new base is a "
                 "new job's (START), said",
                 (rec.get("base"), "job" in rec, red.step, red.job_id,
                  any(f"its fix {FIX} went to main and did not clear it" in s for s in w.said)),
                 ("after", False, "START", jobs.main_id("after"), True))


def case_0775_a_parked_job_is_told_to_the_account_once_and_no_train_is_planned(expect):
    w = _main_red_world()
    lane = tl.lane_dir(w.cdir, w.account)
    _main_job(w, outcome="BLOCKED", closed=False)
    w.gone.discard(FIX)                    # whatever its report says, a parked job's branch rides nothing
    notes = len(w.notes)
    w.step(3)
    told = [e for e in ts.lane_events(lane) if e.get("event") == "main-red-told"]
    expect.equal("its finisher job ended BLOCKED: the account is told once (one notice, one `main-red-told`), the line "
                 "names the parked job, and no train is planned",
                 (w.notes[notes:], [e.get("job") for e in told],
                  any(f"job {jobs.main_id('base')} (main) ended BLOCKED" in s for s in w.said), len(w.built)),
                 (["Train lane: ⛔ MAIN RED at base: its finisher job is parked"], [jobs.main_id("base")], True, 1))


def case_0776_the_fix_the_close_wrote_ready_is_stamped_before_its_train_and_the_line_says_so(expect):
    w = _main_red_world(stamped=False)
    _main_job(w)
    w.gone.discard(FIX)                    # the jobs step closed the job's DONE: READY at its tip, with no stamp there
    w.step()
    expect.equal("the close wrote the fix READY with no stamp: the lane stamps it, no train is planned meanwhile, and "
                 "the line says the fix is being stamped",
                 (len(w.stamps), len(w.built),
                  any(f"its fix {FIX} is READY and the lane stamps it" in s for s in w.said)), (1, 1, True))
    w.step(2)
    paths = ts.journals(tl.lane_dir(w.cdir, w.account))
    planned = ts.read(paths[-1])[0] if len(paths) == 2 else {}
    expect.equal("its stamp GREEN, the fix's train is planned alone, carrying the record",
                 ([b for _, b in w.built], (planned.get("fixes") or {}).get("branch")), ([["b-a", "b-b"], [FIX]], FIX))


def case_0777_a_fix_the_turn_back_rule_parked_is_told_to_the_account_once_and_the_line_says_why(expect):
    w = _main_red_world()
    lane = tl.lane_dir(w.cdir, w.account)
    _main_job(w)                           # closed at FIX_TIP: its branch rode its train, which turned it back
    again = jobs.Job(jobs.turn_back_id(FIX, FIX_TIP, 1), FIX, jobs.TURN_BACK, w.t + 1, w.t + 1,
                     worktree=str(w.d / "fix"), branch=FIX, head=FIX_TIP, pid=1, outcome="DONE", closed=FIX_TIP,
                     argv=["claude"], account=w.account, why="planted")
    jobs.save(w.cdir, again)               # its turn-back finisher returned DONE with the head unchanged, closed READY
    w.survey = [{"name": FIX, "state": "DECISION", "owner": w.account, "tip": FIX_TIP, "report_head": FIX_TIP,
                 "turned_back": reports.GATE_RED, "turn_backs": 2}]   # and a train turned it back again
    notes = len(w.notes)
    w.step(3)
    told = [e.get("job") for e in ts.lane_events(lane) if e.get("event") == "main-red-told"]
    expect.equal("the turn-back rule parked the fix: the account is told once (the turn-back finisher's job named), the "
                 "line says why, and no train is planned",
                 (w.notes[notes:], told,
                  any("returned DONE at this head and a train turned it back again" in s for s in w.said), len(w.built)),
                 (["Train lane: ⛔ MAIN RED at base: its finisher job is parked"], [again.id], True, 1))


def case_0778_a_record_naming_another_account_s_job_drops_it_once_that_fix_is_on_main(expect):
    w = _main_red_world()
    lane = tl.lane_dir(w.cdir, w.account)
    _main_job(w, account="other")          # the other account's lane registered the job of the base first
    w.step()
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    red = jobs.main_red(rec, jobs.load(w.cdir), w.t, w.account)
    expect.equal("CONTROL: another account's job has the red: the record names it (THEIRS), and no train is planned",
                 (rec.get("job"), red.step, len(w.built)), (jobs.main_id("base"), "THEIRS", 1))
    w.head = "after"                       # its fix went to main through that account's train; the checks still fail
    w.main_has.add(FIX_TIP)
    w.step(3)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    red = jobs.main_red(rec, jobs.load(w.cdir), w.t, w.account)
    expect.equal("that fix went to main and did not clear the red: the record drops the older job at the new base, and "
                 "the red there is a new job's (START), said",
                 (rec.get("base"), "job" in rec, red.step, red.job_id,
                  any(f"its fix {FIX} went to main and did not clear it" in s for s in w.said)),
                 ("after", False, "START", jobs.main_id("after"), True))
    _main_job(w, outcome=None, closed=False, base="after", account="other")
    w.step()
    expect.equal("... and once that account's lane registers the job of the new base, the record names it: THEIRS",
                 (tl.coord.read_json(lane / tl.MAIN_RED, {}).get("job"),
                  jobs.main_red(tl.coord.read_json(lane / tl.MAIN_RED, {}), jobs.load(w.cdir), w.t, w.account).step),
                 (jobs.main_id("after"), "THEIRS"))


def _theirs_on_its_way(w: World) -> None:
    """The other account's lane holds MAIN RED at an older base, its record naming its finisher job, which returned DONE
    and was closed at FIX_TIP: the fix is on its way to main (READY, in a train or in the merge queue)."""
    _main_job(w, base="older", account="other")
    tl.lane_dir(w.cdir, "other").mkdir(parents=True, exist_ok=True)
    tl.coord.write_json(tl.lane_dir(w.cdir, "other") / tl.MAIN_RED, {
        "base": "older", "checks": ["Unit::T.main"], "train": "R0", "job": jobs.main_id("older")})


def _born_beside(theirs_landed: bool) -> World:
    """A world whose first train finds Unit::T.main failing at its base alone, while the other account's fix of the
    same red is on its way (`_theirs_on_its_way`), or already on main (`theirs_landed`); main passes again at the
    heads of `w.healed`."""
    w = World(["b-a", "b-b"])
    _theirs_on_its_way(w)
    if theirs_landed:
        w.main_has.add(FIX_TIP)
    w.main_red = ["Unit::T.main"]

    def failing(members, base):
        return ([] if base in w.healed else list(w.main_red)) + [f"Unit::{m}.red" for m in sorted(set(members) & w.red)]
    w.failing = failing
    w.run_out()
    return w


def case_0779_a_record_born_while_another_account_s_fix_is_on_its_way_names_that_job(expect):
    """Section 4.1: one red base has one finisher job, whichever account's lane reads it, from the record's birth until
    its fix is on main. The other account's job closed READY and its fix has not reached main: this lane's record is
    born naming it, so its review lane starts no second job; the fix lands and the probe at the new head clears the
    record. On the code before, the record named no job and the rule read START: a second job."""
    w = _born_beside(theirs_landed=False)
    lane = tl.lane_dir(w.cdir, w.account)
    rec = tl.coord.read_json(lane / tl.MAIN_RED, {})
    red = jobs.main_red(rec, jobs.load(w.cdir), w.t, w.account)
    expect.equal("the record is born naming the other account's job, so the one rule reads THEIRS: this lane's review "
                 "lane starts no second job, and the account's notice says so",
                 (rec.get("base"), rec.get("job"), red.step, red.job_id,
                  any("A finisher job has this red already" in b and jobs.main_id("older") in b for b in w.bodies)),
                 ("base", jobs.main_id("older"), "THEIRS", jobs.main_id("older"), True))
    w.step(2)
    expect.equal("while that fix is on its way, this lane plans no train, and its line names whose job has the red",
                 (len(w.built), any("MAIN RED at base" in s and "account other's job has it" in s for s in w.said)),
                 (1, True))
    w.head = "moved"                       # the other account's train carried the fix to main, and it cleared the red
    w.main_has.add(FIX_TIP)
    w.healed.add("moved")
    w.step(2)
    w.run_out()
    events = [e["event"] for e in ts.lane_events(lane)]
    expect.equal("the fix landed: the probe at the new head passes, the record clears, and the READY branches that "
                 "waited ride a train on the new base, GREEN; no job of this account was ever registered",
                 ((lane / tl.MAIN_RED).exists(), "main-red-cleared" in events, w.built[-1][1],
                  [r[1] for r in w.records], [j.id for j in jobs.load(w.cdir)]),
                 (False, True, ["b-a", "b-b"], ["red", "green"], [jobs.main_id("older")]))
    c = _born_beside(theirs_landed=True)
    crec = tl.coord.read_json(tl.lane_dir(c.cdir, c.account) / tl.MAIN_RED, {})
    expect.equal("CONTROL: a record born after that fix went to main names no job: the red at this base is a new job's "
                 "(START)",
                 ("job" in crec, jobs.main_red(crec, jobs.load(c.cdir), c.t, c.account).step), (False, "START"))


def case_077_a_hang_is_gated_again_in_the_same_worktree_and_never_searched(expect):
    """DESIGN-landing-pipeline.md section 7.2, the UNJUDGED row: a HUNG gate is no verdict about the train (a hang is a
    sample, never a test red), so the train is gated again in the same worktree, where the pass carry runs only the hung
    assembly; nothing is shelved, probed, bisected or gated at the base."""
    # b-a's compiler change makes a program that blocks in the runtime, so the
    # stacks name only src/WiseOwl.Cobol.Runtime/ and the test assembly; the stacks never clear a member
    w = World(["b-a", "b-b"])
    w.hangs = [HANG]
    w.verdicts = ["HUNG", "GREEN"]       # the train hangs; its second gate, in the same worktree, passes
    w.run_out()
    tid = w.built[0][0]
    expect.equal("the hang is gated again in the train's own worktree and nothing else runs: no subset, no base control, "
                 "no probe, no shelve, nobody marked; the second gate's GREEN releases the train",
                 (w.built, w.launched, w.controls, w.probes, w.shelved, w.marked, w.released, w.records),
                 ([(tid, ["b-a", "b-b"])], [str(w.d / tid)] * 2, [], {}, [], [], [tid], [(tid, "green", 0)]))
    expect("the step names the hung test", any("HUNG" in s and "MessagingPeerTests" in s for s in w.said), w.said)
    events = ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid))
    reads = [e for e in events if e["event"] == "gate-read"]
    expect.equal("the journal's gate-read carries the hung test and the code on its stacks, as evidence; the HUNG read "
                 "enters UNJUDGED, and the gate launched after it is try 2",
                 (reads[0]["class"], reads[0]["tests"], reads[0]["paths"][0],
                  [e["try"] for e in events if e["event"] == "gate-launched"]),
                 ("HUNG", HANG["tests"], HANG["paths"][0], [1, 2]))
    upto = events[:events.index(reads[0]) + 1]          # the journal through the HUNG gate-read
    expect.equal("a HUNG gate-read folds to UNJUDGED and is no red read of the train",
                 (ts.fold(upto).phase, ts.fold(upto).red_read), (ts.UNJUDGED, None))


def case_078_a_hang_again_in_the_same_test_is_red_and_searched_from_the_base_s_gate(expect):
    """The second gate of a hung train HUNG again in a test the first hang named is RED — UNJUDGED TWICE (the gate's arm,
    DESIGN-landing-pipeline.md section 3.1): a red that names no check, so no probe can answer it and the base's own gate
    comes first; GREEN there, the train of one is its own red member."""
    w = World(["b-solo"])
    w.hangs = [HANG]
    w.verdicts = ["HUNG", "RED"]          # the hang, then UNJUDGED TWICE; the base's gate then passes
    w.run_out()
    tid = w.built[0][0]
    expect.equal("gated twice in its own worktree, then the base's gate GREEN names the member of a train of one: "
                 "marked, recorded red with the one attribution gate, no probe",
                 (w.launched[:2], w.controls, w.probes, w.marked, w.shelved, w.records),
                 ([str(w.d / tid)] * 2, [f"{tid}-c"], {}, ["b-solo"], [tid], [(tid, "red", 1)]))


def case_079_a_hang_that_comes_back_in_another_test_holds_the_train_and_keeps_it(expect):
    """A second hang in a name the first did not name is HUNG again (a first observation of that name): no verdict twice,
    so the train is HELD HOLD_MIN with its worktree and members (section 7.2), then gated again from try 1."""
    w = World(["b-a", "b-b"])
    w.hangs = [{"name": "Unit", "tests": [], "modules": [], "paths": []}]   # an awaited test: no test frame, no code
    w.verdicts = ["HUNG", "HUNG"]
    w.step(3)
    st = w.open()
    expect.equal("two gates with no verdict, both in the train's worktree: HELD, the train kept (no shelve, no subset, no "
                 "base gate, nobody marked, nothing recorded), the account told once",
                 (st.phase, w.launched, w.shelved, w.controls, w.marked, w.records, len(w.notes)),
                 (ts.HELD, [str(w.d / st.train)] * 2, [], [], [], [], 1))
    reads = [e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), st.train)) if e["event"] == "gate-read"]
    expect.equal("a hang whose stacks name no test is journaled as such", reads[0]["tests"],
                 ["(no test frame on its stacks)"])
    w.t += tl.HOLD_MIN * 60 + 1
    w.run_out()
    expect.equal("past the one hold the SAME train is gated again from try 1 in its worktree, and lands GREEN; no other "
                 "train was planned meanwhile",
                 (len(w.built), w.launched, w.released, [r[1] for r in w.records]),
                 (1, [str(w.d / st.train)] * 3, [st.train], ["green"]))


def case_080_a_release_the_gate_record_refuses_faults_then_parks_without_holding_the_lane(expect):
    w = World(["b-a"])
    w.refuse_release = True
    w.step(2)
    st = w.open()
    expect.equal("GREEN read but the release refused it (TrainError NOT_GREEN): journaled as a fault, the train stays GREEN "
                 "and is not gated again",
                 (st.phase, st.faults, st.last_fault["type"], len(w.launched), w.released), (ts.GREEN, 1, "TrainError", 1, []))
    w.step(3)
    tid = w.built[0][0]
    expect.equal(f"FAULT_MAX ({tl.FAULT_MAX}) faults in a row park the train: its report shelved, the account told, the "
                 "journal ended (its lease given back by the planner the step after)",
                 (w.events(tid)[-2:], w.shelved, any("PARKED" in n for n in w.notes), w.open() is None or w.open().train != tid),
                 (["parked", "unleased"], [tid], True, True))
    w.refuse_release = False
    w.run_out()
    expect.equal("a park never holds the lane: its member is READY again and the next train carries it",
                 (len(w.built), w.released), (2, [w.built[1][0]]))


def case_082_a_parked_train_whose_shelve_keeps_failing_never_stops_the_planner(expect):
    w = World(["b-a"])
    w.refuse_release = True
    w.step(4)
    real = w.effects

    def failing() -> "tl.Effects":
        fx = real()
        fx.shelve = lambda sid, why: (_ for _ in ()).throw(OSError(f"{sid}: report MALFORMED"))
        return fx
    w.effects = failing
    w.step(4)
    tid = w.built[0][0]
    expect.equal("the park's own shelve failed: the train is PARKED with the shelve error and nothing shelved (its lease "
                 "given back by the planner)", (w.events(tid)[-2:], w.shelved), (["parked", "unleased"], []))
    w.refuse_release = False
    w.readies.append(train.Ready("b-new", w.readies[0].report, "7" * 12, "operator"))
    w.gone.add("b-a")                       # the unshelved pending report still carries b-a (lane_import.carried_by_trains)
    w.run_out()
    lane = tl.lane_dir(w.cdir, w.account)
    faults = [e for e in ts.lane_events(lane) if e["event"] == "reshelve-fault"]
    expect.equal("every planning tick tries the shelve again and journals `reshelve-fault`, never a `plan-fault`; the planner "
                 "goes on and trains the other READY branch",
                 (bool(faults), faults[0]["train"], [e for e in ts.lane_events(lane) if e["event"] == "plan-fault"],
                  [m for _, m in w.built][-1], w.records[-1][1]), (True, tid, [], ["b-new"], "green"))
    w.effects = real
    w.step()
    parked = sorted(st.train for st in ts.history(lane) if st.phase == ts.PARKED)
    expect.equal("once the shelve works, the planner shelves every parked train's report (the park of b-a and, the release "
                 "still refused meanwhile, its next train's)", (sorted(w.shelved), w.events(tid)[-1], tid in parked),
                 (parked, "shelved", True))


def case_085_anything_a_step_raises_is_a_fault_never_the_ticks_end(expect):
    w = World(["b-a", "b-b"])
    fx = w.effects()

    def exit_(*_a):
        raise SystemExit("train b: 0 unreleased report(s) in reports, expected one")
    w.step()
    fx.release = exit_
    tl.step(w.cdir, fx, w.said.append)
    st = w.open()
    expect.equal("a SystemExit inside a step (the 12-12 wedge's escape) is journaled `fault` with its type and the tick ends "
                 "normally", (st.faults, st.last_fault["type"], st.phase), (1, "SystemExit", ts.GREEN))
    try:
        fx.release = lambda sid: (_ for _ in ()).throw(KeyboardInterrupt())
        tl.step(w.cdir, fx, w.said.append)
        interrupted = False
    except KeyboardInterrupt:
        interrupted = True
    expect("a KeyboardInterrupt is the one thing the guard lets through", interrupted)
    w.run_out()
    expect.equal("the next tick with a working effect finishes the train GREEN", [r[1] for r in w.records], ["green"])


def case_087_members_parked_twice_at_one_fault_wait_for_its_lane_defect(expect):
    w = World(["b-a"])
    w.refuse_release = True
    for _ in range(2):
        w.step(1 + tl.FAULT_MAX + 1)
    expect.equal("two parks of b-a's trains at GREEN with TrainError", [s.phase for s in ts.history(tl.lane_dir(w.cdir, w.account))],
                 [ts.PARKED, ts.PARKED])
    w.refuse_release = False
    built = len(w.built)
    w.step()
    expect.equal("b-a rides no train while no closed note carries the lane fault key, and that is said",
                 (len(w.built), any("lane_fault: GREEN:TrainError" in s for s in w.said)), (built, True))
    w.closed_faults = {"GREEN:TrainError"}
    w.run_out()
    expect.equal("once the note with `lane_fault: GREEN:TrainError` is closed, b-a rides again and lands",
                 (len(w.built), [r[1] for r in w.records]), (built + 1, ["green"]))


def case_0900_a_red_member_the_survey_holds_is_marked_from_the_trains_record(expect):
    """DESIGN-landing-pipeline.md sections 4 and 7.5: the search names a red member from the train's own record, and a
    mark starts nothing, so a member the landing survey reads HELD when the search ends is marked as any other. Only a
    member whose newest report is not the one the train gated (READY at a new tip) is passed over."""
    import dataclasses  # noqa: PLC0415

    def run(change) -> World:
        w = World(["b-a", "b-b", "b-c"], red={"b-c"})
        w.step(1)                # built, its gate launched
        change(w)
        w.run_out()
        return w

    def skips(w: World) -> list[list[bool]]:
        """Each train built, in order: whether each `marked` event of its journal is a skip."""
        journals = [ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), sid)) for sid, _ in w.built]
        return [[bool(e.get("skipped")) for e in events if e["event"] == "marked"] for events in journals]

    def held(w: World) -> None:
        w.held.add("b-c")        # the survey reads b-c HELD from here on: no starter takes it

    def newer_tip(w: World) -> None:
        w.readies = [dataclasses.replace(r, tip="e" * 12) if r.branch == "b-c" else r for r in w.readies]

    w = run(held)
    expect.equal("the probes name b-c and the survey holds it: the first train marks it (not a skip) and is recorded red, "
                 "and the rest ride as the remainder, which is gated green",
                 (w.marked, skips(w), [m for _, m in w.built], [r[1] for r in w.records]),
                 (["b-c"], [[False], []], [["b-a", "b-b", "b-c"], ["b-a", "b-b"]], ["red", "green"]))
    w = run(newer_tip)
    expect.equal("CONTROL: b-c is READY at a newer tip, which the first train did not gate: that train does not mark it "
                 "(a skip) and is recorded red, the rest ride as the remainder, and b-c rides a third train, the one "
                 "that gates its newer tip, which marks it",
                 (w.marked, skips(w), [m for _, m in w.built], [r[1] for r in w.records]),
                 (["b-c"], [[True], [], [False]], [["b-a", "b-b", "b-c"], ["b-a", "b-b"], ["b-c"]],
                  ["red", "green", "red"]))


class RedWorld:
    """The real effects (`train_lane.real_effects`) over a scratch repository holding a train whose search ended on its
    last member: one branch per member, each member's READY report stamped at its tip, the landing survey's file, and
    the LOCATED journal. The branches, the reports, the survey, `ready`, `markable` and the mark are real; the gate and
    the probes are over (the journal records them), and the notify and the record are planted. Entered, `train.REPO`
    is the scratch repository."""

    TRAIN = "20261201T000000Z"

    def __init__(self, tag: str, members: tuple[str, ...] = ("b-ok", "b-red")):
        import coord  # noqa: PLC0415
        self.d = scratch_dir(f"train-lane-red-{tag}-")
        self.repo = ScratchRepo.init(self.d / "repo")
        self.repo.commit("base", {"src/A.cs": "a\n"})
        self.tips: dict[str, str] = {}
        for b in members:                       # each branch carries a commit of its own
            self.repo.git("checkout", "-q", "-b", b, "main")
            self.repo.commit(b, {f"src/{b}.cs": f"{b}\n"})
            self.tips[b] = self.repo.git("rev-parse", b)
        self.repo.git("checkout", "-q", "main")
        self.cdir = self.d / "coord"
        self.rdir = coord.reports_dir(str(self.cdir))
        self.rdir.mkdir(parents=True)
        self.reports = {b: _report(self.rdir, 1, chr(ord("a") + i), f"PB{i + 1}", "READY", b, self.tips[b],
                                   account="mythos").path for i, b in enumerate(members)}
        self.red = members[-1]
        self.lane = tl.lane_dir(self.cdir, "mythos")
        self.journal = ts.journal_path(self.lane, self.TRAIN)
        t = time.time()
        ts.append(self.journal, t, "planned", train=self.TRAIN, members=[[b, tip] for b, tip in self.tips.items()],
                  base="b" * 40, why="the train's gate failed", n=len(members))
        ts.append(self.journal, t, "built", subject=self.TRAIN, branch=f"train-{self.TRAIN}", worktree="", head="c" * 40,
                  base="b" * 40, merged=list(members), dropped={})
        ts.append(self.journal, t, "located", red=self.red, named={self.red: ["Unit::Red"]}, beside={}, main=[],
                  main_red=False, flake=[], unreproduced=False, why="the shortest failing prefix ended on this branch")
        self.marks: list[tuple[str, str]] = []
        self.notes: list[str] = []
        self.records: list[tuple[str, str]] = []
        self.saved = train.REPO

    def __enter__(self) -> "RedWorld":
        train.REPO = self.repo.path
        return self

    def __exit__(self, *exc) -> None:
        train.REPO = self.saved

    def survey(self, rows: list[dict]) -> None:
        """The landing tick's survey, as the train lane reads it: `rows`, and a READY row for every member's branch
        they do not name (the survey has a row for each branch with a report, and the lane offers a train only to a
        branch whose row reads READY, `train_lane.offered`)."""
        import coord  # noqa: PLC0415
        named = {row["name"] for row in rows}
        rows = [*rows, *({"name": b, "state": "READY"} for b in self.tips if b not in named)]
        path = land_lane.survey_path(self.cdir)
        path.parent.mkdir(parents=True, exist_ok=True)
        coord.write_json(path, {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "rows": rows})

    def effects(self, said: list[str]) -> "tl.Effects":
        import dataclasses  # noqa: PLC0415
        real = tl.real_effects(self.cdir, self.repo.path, said.append)

        def mark(branch: str, heading: str, why: str) -> None:
            self.marks.append((branch, heading))
            real.mark(branch, heading, why)
        return dataclasses.replace(real, mark=mark, notify=lambda subject, body: self.notes.append(subject),
                                   record=lambda tid, outcome, gates: self.records.append((tid, outcome)))

    def tick(self, calls: int = 16) -> list[str]:
        """The LOCATED step (`ensure_marked`) over the real effects: `calls` times at most, fewer when the train has
        finished and the lane's next train is open."""
        said: list[str] = []
        fx = self.effects(said)
        for _ in range(calls):
            st = ts.open_train(self.lane)
            if st is None or st.phase != ts.LOCATED:
                break
            tl.ensure_marked(self.lane, st, fx, said.append)
        return said

    def events(self) -> list[str]:
        return [e["event"] for e in ts.read(self.journal)]

    def marked(self) -> list[dict]:
        return [e for e in ts.read(self.journal) if e["event"] == "marked"]

    def report(self, branch: str) -> "reports.Report":
        rep = reports.parse_report(self.reports[branch])
        assert rep is not None
        return rep


def case_0901_a_red_member_the_survey_holds_is_marked_by_the_real_effects_once(expect):
    """DESIGN-landing-pipeline.md sections 4, 7.4 and 7.5, over the real effects: the survey holds the member the train's
    probes named, so the starters' list (`ready`) omits it, and the lane marks it all the same, once: its report is SPLIT
    under `## Train gate RED` (TURNED BACK: the survey reads it so once the hold ends, and its finisher job starts then),
    the member that is not red rides on as the remainder. The controls, not marked: a member READY at a newer tip, one
    that landed, and one a hand integration carries (section 6.2: a turned-back branch is no carried one, so the mark
    would start the finisher of a branch the integration lands)."""
    held = {"name": "b-red", "state": "HELD", "why": "HELD by b-other: both carry PB2, and b-other's evidence ranks higher"}
    with RedWorld("held") as w:
        w.survey([held])
        fx = w.effects([])
        expect.equal("the survey holds b-red: the starters' list omits it, and the mark's question still answers yes at "
                     "the tip the train merged (and no at another tip)",
                     ([r.branch for r in fx.ready()], fx.markable("b-red", w.tips["b-red"]),
                      fx.markable("b-red", w.tips["b-ok"])), (["b-ok"], True, False))
        w.tick(1)
        rep = w.report("b-red")
        expect.equal("one step of LOCATED turns b-red's report SPLIT under the gate's heading, though the survey holds it",
                     (rep.status, rep.turned_back, rep.turn_backs, w.marks, w.events()),
                     ("SPLIT", reports.GATE_RED, 1, [("b-red", reports.GATE_RED)], ["planned", "built", "located", "marked"]))
        w.survey([held])
        w.tick()
        text = w.reports["b-red"].read_text(encoding="utf-8")
        expect.equal("the next tick, the hold standing, marks nothing again: one heading, one `marked` event that is not "
                     "a skip, the account told, the train recorded red",
                     (w.marks, reports.turn_backs(text), [bool(e.get("skipped")) for e in w.marked()], w.notes,
                      w.records, w.events()[-3:]),
                     ([("b-red", reports.GATE_RED)], [reports.GATE_RED], [False],
                      [f"Train lane: b-red named red in train {w.TRAIN}"], [(w.TRAIN, "red")],
                      ["marked", "notified", "finished"]))
        expect("the section names the train, its failed check and the journal", all(
            s in text for s in (f"train {w.TRAIN}'s gate failed (RED): Unit::Red", str(w.journal))), text)
        nxt = ts.open_train(w.lane)
        expect.equal("b-ok, not named, is untouched and rides as the remainder",
                     (w.report("b-ok").status, w.report("b-ok").turned_back, nxt.members if nxt else None,
                      nxt.parent if nxt else None), ("READY", None, [["b-ok", w.tips["b-ok"]]], w.TRAIN))
    with RedWorld("newer") as w:       # b-red's implementer resumed: a newer report, stamped, at a new tip
        w.repo.git("checkout", "-q", "b-red")
        w.repo.commit("b-red again", {"src/b-red.cs": "again\n"})
        newer = w.repo.git("rev-parse", "b-red")
        w.repo.git("checkout", "-q", "main")
        newest = _report(w.rdir, 2, "a", "PB2", "READY", "b-red", newer, account="mythos").path
        w.survey([])
        w.tick()
        expect.equal("CONTROL, READY at a newer tip: the train's red is the old tip's, so nothing is marked and both "
                     "reports stand; the member is journaled as skipped",
                     (w.marks, reports.parse_report(newest).status, reports.parse_report(w.reports["b-red"]).status,
                      [bool(e.get("skipped")) for e in w.marked()]), ([], "READY", "READY", [True]))
    with RedWorld("landed") as w:      # b-red's commit reached origin/main some other way
        w.repo.git("update-ref", "refs/remotes/origin/main", w.tips["b-red"])
        w.survey([])
        w.tick()
        expect.equal("CONTROL, landed: its work is on main, so nothing is marked and the report stands",
                     (w.marks, w.report("b-red").status, [bool(e.get("skipped")) for e in w.marked()]),
                     ([], "READY", [True]))
    carrier = {"name": "b-red", "state": "IN FLIGHT", "carrier": "integration-x",
               "why": "contained in integration-x (a hand integration, READY), which lands it"}
    with RedWorld("carried") as w:     # a hand integration carries b-red (section 6.2)
        w.survey([carrier])
        fx = w.effects([])
        expect.equal("CONTROL, a hand integration carries b-red: the starters' list omits it and the lane may not turn it "
                     "back, though it is READY at the tip the train merged",
                     ([r.branch for r in fx.ready()], fx.markable("b-red", w.tips["b-red"])), (["b-ok"], False))
        w.tick()
        nxt = ts.open_train(w.lane)
        expect.equal("the search that named it marks nothing, since a turned-back branch is no carried one: the report "
                     "stands, the member is journaled as skipped, and the rest ride as the remainder",
                     (w.marks, w.report("b-red").status, [bool(e.get("skipped")) for e in w.marked()],
                      nxt.members if nxt else None), ([], "READY", [True], [["b-ok", w.tips["b-ok"]]]))


def case_090_a_named_member_that_moved_on_is_not_marked(expect):
    w = World(["b-a", "b-b", "b-c"], red={"b-c"})
    w.step(1)                # built, its gate launched
    w.gone.add("b-c")        # its implementer resumed: no READY branch any more
    w.run_out()
    tid = w.built[0][0]
    marked = [e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid)) if e["event"] == "marked"]
    expect.equal("the probes name b-c, but its tip is no longer READY: it is not marked (journaled as skipped), the train "
                 "is recorded red, and the rest ride as the remainder",
                 (w.marked, [bool(e.get("skipped")) for e in marked], [r[1] for r in w.records][:1], w.built[1][1]),
                 ([], [True], ["red"], ["b-a", "b-b"]))


def case_0910_a_half_red_only_on_another_check_does_not_reproduce_the_red(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED", "GREEN", "RED", "GREEN"]
    w.verdict_checks = [["Unit::X"], [], ["Unit::Other"], []]
    w.run_out()
    tid = w.built[0][0]
    expect.equal("no probe reproduces Unit::X; the base's gate is GREEN; half [b-a] is red only on Unit::Other, which is no "
                 "answer to this search (kb/Work PB6643): b-a is not named, [b-b] is gated alone, GREEN, and the red is a flake; b-a "
                 "rides the next train",
                 (w.marked, w.shelved, w.released[:1], ts.fold(ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid))).flake),
                 ([], [tid, f"{tid}-b2"], [f"{tid}-b3"], ["Unit::X"]))


def case_0911_a_recurring_flake_is_not_searched_until_a_defect_names_it(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED", "GREEN", "GREEN", "GREEN"]
    w.run_out()
    lane = tl.lane_dir(w.cdir, w.account)
    first = ts.history(lane)[0]
    expect.equal("a red naming no check that nothing reproduces is a flake of the train's gate", first.flake,
                 ["(the train's gate)"])
    w2 = World(["b-c"], cdir=w.cdir)
    w2.t = w.t + 60
    flaky = "Unit::T.Flaky"
    ts.append(ts.journal_path(lane, "20000101T000000Z"), 1.0, "planned", train="20000101T000000Z", members=[], base="base")
    ts.append(ts.journal_path(lane, "20000101T000000Z"), 2.0, "flake", checks=[flaky], recurrent=False)
    ts.append(ts.journal_path(lane, "20000101T000000Z"), 3.0, "finished", outcome="red")
    w2.verdicts = []
    outcome_checks = [flaky]
    base_failing = w2.failing
    w2.failing = lambda members, base: base_failing(members, base) + (outcome_checks if members == ["b-c"] else [])
    w2.step(3)
    tid = w2.built[0][0]
    loc = next(e for e in ts.read(ts.journal_path(lane, tid)) if e["event"] == "located")
    expect.equal("a later train that fails only a check an earlier train journaled `flake`, which no open kb/Work defect "
                 "names, is not searched: no probe, no control, nobody named, the planner held",
                 (loc.get("recurrent"), loc["named"], w2.probes, w2.controls, w2.marked, tl.held(lane, w2.t) is not None),
                 (True, {}, {}, [], [], True))
    w3 = World(["b-d"], cdir=w.cdir)
    w3.t = w2.t + 60
    w3.filed = {flaky}
    w3.failing = lambda members, base: [flaky] if members == ["b-d"] else []
    (lane / tl.HOLD).unlink()
    w3.step(3)
    expect.equal("once an open defect names the check, the next train that fails it is searched again (probes)",
                 [r["target"] for r in w3.probes.values()][:1], ["base"])


def case_0912_the_base_control_is_cached_for_every_train_on_its_base(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED"]
    w.run_out()
    w2 = World(["b-c", "b-d"], cdir=w.cdir)
    w2.t = w.t + 60
    w2.verdicts = ["RED"]
    w2.run_out()
    expect.equal("the second train on the same base takes the base's gate from the cache: no second control is built",
                 (len(w.controls), len(w2.controls)), (1, 0))
    tid = w2.built[0][0]
    ctl = [e for e in ts.read(ts.journal_path(tl.lane_dir(w2.cdir, w2.account), tid)) if e["event"] == "control"]
    expect.equal("its journal says the control was cached", [e.get("cached") for e in ctl], [True])


def case_0913_the_search_itself(expect):
    """`train.locate` over planted probe answers (the search's test list): main red, one member, two members, red only
    in the merge, a flake, a different red in a probe, an unobserved probe."""
    P = lambda target, members, answers: {"target": target, "members": members, "answers": answers}  # noqa: E731
    F, M = ["Unit::X"], ["a", "b", "c"]
    base_ok = [P("base", [], {"Unit::X": "PASS"})]
    alone = lambda failing: [P("member", [m], {"Unit::X": "FAIL" if m in failing else "PASS"}) for m in M]  # noqa: E731
    expect.equal("the control comes first", train.locate(F, M, [])["probe"]["target"], "base")
    expect.equal("a check that fails at the base is MAIN RED and no member is probed",
                 train.locate(F, M, [P("base", [], {"Unit::X": "FAIL"})])["located"]["main"], ["Unit::X"])
    expect.equal("one member", train.locate(F, M, base_ok + alone({"b"}))["located"]["named"], {"b": ["Unit::X"]})
    expect.equal("two members", sorted(train.locate(F, M, base_ok + alone({"a", "c"}))["located"]["named"]), ["a", "c"])
    merge = base_ok + alone(set()) + [P("prefix", M, {"Unit::X": "FAIL"}), P("prefix", M[:2], {"Unit::X": "FAIL"})]
    got = train.locate(F, M, merge)["located"]
    expect.equal("red only in the merge: the shortest failing prefix's last member, beside the earlier ones",
                 (got["named"], got["beside"]), ({"b": ["Unit::X"]}, {"b": ["a"]}))
    flake = base_ok + alone(set()) + [P("prefix", M, {"Unit::X": "PASS"})]
    expect.equal("no probe reproduces: the base's whole-population gate", train.locate(F, M, flake), {"control": True})
    expect.equal("... GREEN there sends a longer train to halves", train.locate(F, M, flake, {"class": "GREEN"}),
                 {"halves": True})
    expect.equal("... and RED there is MAIN RED", train.locate(F, M, flake, {"class": "RED", "failed": ["Unit::X"]})
                 ["located"]["main"], ["Unit::X"])
    got = train.locate(F, M, flake, {"class": "RED", "failed": []})["located"]
    expect.equal("... a RED control naming no check is MAIN RED with no check to probe, never a placeholder string",
                 (got["main"], got["main_red"], got["named"]), ([], True, {}))
    try:
        train.locate(F, M, flake, {"class": "HUNG", "failed": []})
        hung = "answered"
    except ValueError:
        hung = "refused"
    expect.equal("... a HUNG control is no answer: the lane gates it again, the search refuses it", hung, "refused")
    other = base_ok + [P("member", ["a"], {"Unit::X": "PASS", "Unit::Other": "FAIL"})] + alone(set())[1:]
    expect.equal("a different red in a probe decides nothing: a is not named for Unit::Other",
                 train.locate(F, M, other)["probe"]["target"], "prefix")
    once = [P("base", [], {"Unit::X": "UNOBSERVED"})]
    expect.equal("an unobserved probe is taken again once", train.locate(F, M, once)["probe"]["target"], "base")
    expect.equal("a second sends the search to the base's gate", train.locate(F, M, once * 2), {"control": True})
    expect.equal("a train of one whose red the base's gate does not show, confirmed, names its member",
                 train.locate(F, ["a"], base_ok + [P("member", ["a"], {"Unit::X": "PASS"})], {"class": "GREEN"})
                 ["located"]["named"], {"a": ["Unit::X"]})


def case_0914_a_probe_s_answers_and_the_red_gate_s_checks(expect):
    import json
    import probe
    d = scratch_dir("train-lane-probe-")
    trx = d / "probe-Unit.trx"
    ns = "http://microsoft.com/schemas/VisualStudio/TeamTest/2010"
    trx.write_text(f'<TestRun xmlns="{ns}"><TestDefinitions><UnitTest id="1" name="N.T.Pass"/><UnitTest id="2" '
                   f'name="N.T.Fail"/></TestDefinitions><Results><UnitTestResult testId="1" outcome="Passed"/>'
                   f'<UnitTestResult testId="2" outcome="Failed"/></Results></TestRun>', encoding="utf-8", newline="\n")
    expect.equal("a trx file's outcomes by case name", probe.trx_outcomes(trx), {"N.T.Pass": "PASS", "N.T.Fail": "FAIL"})
    run = d / "run"
    run.mkdir()
    (run / "Unit.trx").write_text(trx.read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
    (run / "preflight-RepoDrift.trx").write_text(trx.read_text(encoding="utf-8").replace("N.T.", "R.D."), encoding="utf-8", newline="\n")
    expect.equal("a red gate's checks: each failed case of its trx files (the preflight's included) and each red audit, in "
                 "the probe's spelling",
                 tl.gate_checks({"reasons": ["Unit RED"], "unjudged": {"Unit:T.M": "aborted"}, "audit_reds": ["CITATIONS RED"]},
                                run),
                 {"failed": ["Unit RED"], "findings": [], "unjudged": ["Unit:T.M"],
                  "checks": ["RepoDrift::R.D.Fail", "Unit::N.T.Fail", "audit::CITATIONS"], "drift_stage_s": None})
    text = "--- audit CITATIONS (2.0s) ---\nbad\n=== CITATIONS: RED (see above) ===\n--- audit LINE ENDINGS (1.0s) ---\nok\n"
    expect.equal("an audits-only run's answers: RED is FAIL, a printed block PASS, an audit that never printed unanswered",
                 probe.audit_outcomes(text, ["CITATIONS", "LINE ENDINGS", "WORK"]), {"CITATIONS": "FAIL", "LINE ENDINGS": "PASS"})
    ans = d / "a.json"
    expect.equal("a probe that died with no answer file answers nothing (every check UNOBSERVED to the search)",
                 probe.answer({"answer": str(ans), "pid": None})[:2], ("DONE", {}))
    ans.write_text(json.dumps({"answers": {"Unit::N.T.Fail": "FAIL"}, "detail": "d"}), encoding="utf-8", newline="\n")
    expect.equal("its answer file, once written", probe.answer({"answer": str(ans), "pid": None})[:2],
                 ("DONE", {"Unit::N.T.Fail": "FAIL"}))
    try:
        probe.split("no-separator")
        bad = False
    except ValueError:
        bad = True
    expect("a check with no `::` is refused", bad)


def case_0915_a_red_whose_finding_names_a_member_s_path_names_it_with_no_probe(expect):
    """Step 0 of the search (DESIGN-landing-pipeline.md section 4): a real gate record whose verdict
    itemizes two generator refusals, each a path relative to conformance-suite/ of a case one member added."""
    flag = "cases/7.3.15-FLAG-14/pb6679-flag14-national-no-picture.cob"
    deflt = "cases/13.18.17-DEFAULT/pb5577-validate-condition-reads-default.cob"
    rec = {"reasons": ["POINTS RECORD 85 RED"], "audit_reds": ["POINTS RECORD 85 RED"],
           "line": ("=== BUILD-LOCAL GATE: RED — GENERATED TARGET RED — GenerationFailed: conformance-suite: "
                    "`conformance-suite/harness/generate.py --out {out}` exited 1:\n"
                    f"  REFUSED {deflt}:5: accept lists every edition from 2002 on: write {{from: 2002}}\n"
                    f"  REFUSED {flag}:4: accept lists every edition from 2023 on: write {{from: 2023}}\n"
                    "=== CONFORMANCE SUITE: RED — 2 refusal(s) over 12000 test(s) === — printer lanes: auto lane ===")}
    got = tl.gate_checks(rec)
    expect.equal("the verdict's itemized lines are the red's findings; its first line and its closing line are not (the "
                 "first names generate.py, which no refusal blames)",
                 (got["findings"], got["checks"]),
                 ([f"REFUSED {deflt}:5: accept lists every edition from 2002 on: write {{from: 2002}}",
                   f"REFUSED {flag}:4: accept lists every edition from 2023 on: write {{from: 2023}}"],
                  ["audit::POINTS RECORD 85"]))
    paths = {"lanes": ["scripts/orchestrator/train.py", "conformance-suite/harness/generate.py"],
             "edd-5": [f"conformance-suite/{flag}", "kb/Work/PB6679.md"],
             "8e0-1": [f"conformance-suite/{deflt}"], "b96-1": ["src/A.cs"]}
    off = train.path_offenders(got["findings"], paths)
    expect.equal("each refusal names the member that added its case, spelled relative to conformance-suite/",
                 {m: p for m, (p, _) in off.items()},
                 {"edd-5": f"conformance-suite/{flag}", "8e0-1": f"conformance-suite/{deflt}"})
    M = ["lanes", "edd-5", "8e0-1", "b96-1"]
    loc = train.locate(["audit::POINTS RECORD 85"], M, [], offenders=off)
    expect.equal("the search names both at once, with no probe and no gate, the line quoted",
                 (sorted(loc["located"]["named"]), loc["located"]["main"], flag in loc["located"]["why"]),
                 (["8e0-1", "edd-5"], [], True))
    expect.equal("a red no finding explains is searched by probe, the control first",
                 train.locate(["audit::POINTS RECORD 85"], M, [], offenders={})["probe"]["target"], "base")
    expect.equal("a red that names no check (a host lost twice) has nothing a probe can ask: the base's gate first",
                 train.locate([], M, [], offenders={}), {"control": True})


def case_0916_a_check_the_base_does_not_have_is_left_to_the_members_with_no_control(expect):
    """The search reads the probe's ABSENT (the probed tree does not have the check) as an observation
    (DESIGN-landing-pipeline.md section 4): at the base the check is not main's and goes to the members, with no control
    asked for it, and with a member or a prefix that tree does not fail it. THE REPLAY: a train of two whose red is a
    self-test its second member adds, the search driven as the lane drives it and each probe answered by the planted
    trees (ABSENT at the base and with the first member alone, FAIL with the second): the second member is named from
    three probes, and the base is neither probed again nor gated whole."""
    S, X = "selftest::scripts/selftests/planted/test_second.py", "Unit::X"

    def drive(failed, members, answer):
        """The search run to its end as the lane runs it -> (the probes it asked, its last answer)."""
        probes: list[dict] = []
        while len(probes) < 12:
            nxt = train.locate(failed, members, probes)
            if "probe" not in nxt:
                return [(p["target"], p["members"]) for p in probes], nxt
            ask = nxt["probe"]
            probes.append({**ask, "answers": {c: answer(c, ask["target"], ask["members"]) for c in ask["checks"]}})
        return [(p["target"], p["members"]) for p in probes], {"unended": True}

    added = lambda c, target, ms: "FAIL" if "second" in ms else "ABSENT"  # noqa: E731
    asked, got = drive([S], ["first", "second"], added)
    loc = got.get("located") or {}
    expect.equal("THE REPLAY: the base and each member alone probed once, the second member named, no control asked",
                 (asked, loc.get("named"), loc.get("main"), loc.get("main_red")),
                 ([("base", []), ("member", ["first"]), ("member", ["second"])], {"second": [S]}, [], False))
    expect.equal("its why names the check absent at the base, never passing", loc.get("why"),
                 f"a probe reproduced the red: {S} is absent at the base and fails with second")
    both = lambda c, target, ms: "FAIL" if "second" in ms else "ABSENT" if c == S else "PASS"  # noqa: E731
    expect.equal("a check that passes at the base and one the base does not have, both failing with one member: the "
                 "why says each as the base answered it",
                 drive([X, S], ["first", "second"], both)[1]["located"]["why"],
                 f"a probe reproduced the red: {X} passes at the base and fails with second; {S} is absent at the base "
                 "and fails with second")
    merged = lambda c, target, ms: "FAIL" if target == "prefix" and len(ms) >= 2 else "ABSENT"  # noqa: E731
    asked, got = drive([S], ["first", "second", "third"], merged)
    expect.equal("ABSENT at the base and with every member alone takes the path a check passing alone takes: the "
                 "prefixes by halves name the last member of the shortest failing one, beside the earlier ones",
                 (asked[4:], got["located"]["named"], got["located"]["beside"], got["located"]["why"]),
                 ([("prefix", ["first", "second", "third"]), ("prefix", ["first", "second"])], {"second": [S]},
                  {"second": ["first"]},
                  f"a probe reproduced the red: {S} is absent at the base and fails with second merged after first"))
    adds = lambda c, target, ms: "PASS" if "first" in ms else "ABSENT"  # noqa: E731
    asked, got = drive([S], ["first", "second"], adds)
    expect.equal("... and when no prefix fails it, the halves: no control is asked, the base has no check of the red",
                 (asked, got), ([("base", []), ("member", ["first"]), ("member", ["second"]),
                                 ("prefix", ["first", "second"])], {"halves": True}))
    asked, got = drive([S], ["only"], lambda c, target, ms: "ABSENT" if target == "base" else "PASS")
    expect.equal("a train of one whose check the base does not have and no probe fails names its member, no control "
                 "asked",
                 (asked, got["located"]["named"], got["located"]["why"]),
                 ([("base", []), ("member", ["only"])], {"only": [S]},
                  f"no probe reproduced the red; the base does not have {S} (ABSENT), so the red is not main's, and "
                  "this train of one is RED: its member"))
    expect.equal("a check that passes at the base beside one it does not have, neither reproduced: the base's control "
                 "is asked for the one that could be main's",
                 drive([X, S], ["first", "second"], lambda c, target, ms: "ABSENT" if c == S and not ms else "PASS")[1],
                 {"control": True})
    probes = [{"target": "base", "members": [], "answers": {S: "ABSENT"}},
              {"target": "member", "members": ["only"], "answers": {S: "PASS"}}]
    expect.equal("a control the lane already gated is read: GREEN names the train of one's member as it did",
                 train.locate([S], ["only"], probes, {"class": "GREEN"})["located"]["why"],
                 "no probe reproduced the red; the base's whole-population gate is GREEN, and this train of one is "
                 "RED: its member")


def case_095_a_cycle_file_is_adopted_as_the_open_trains_journal(expect):
    w = World([])
    lane = tl.lane_dir(w.cdir, w.account)
    lane.mkdir(parents=True)
    tl.coord.write_json(lane / tl.LEGACY_CYCLE, {
        "train": "T9", "n": 4, "members": ["m1", "m2"], "bisect": {"members": ["m1", "m2"], "lo": 0, "hi": 2, "confirmed": True},
        "bisect_gates": 1, "why": "2 READY branches form a train",
        "gate": {"id": "T9-b1", "branch": "train-T9-b1", "worktree": str(w.d / "T9-b1"), "head": "e" * 40, "base": "b" * 40,
                 "members": ["m1"], "launched": w.t, "pid": 1, "log": "l", "tries": 1}})
    tl.adopt_cycle(w.cdir, w.account, w.t, w.said.append)
    st = w.open()
    expect.equal("the train in flight keeps its subset's gate and its bisection; the cycle file is gone",
                 (st.train, st.phase, st.subject, st.bisect_gates, st.gate["try"], (lane / tl.LEGACY_CYCLE).exists()),
                 ("T9", ts.GATING, "T9-b1", 1, 1, False))


def case_097_a_torn_last_line_is_ignored_and_a_journal_folds_the_same_after_a_rewrite(expect):
    d = scratch_dir("train-journal-")
    jp = ts.journal_path(d, "T1")
    ts.append(jp, 1.0, "planned", train="T1", members=[["b", "1" * 12]], base="b")
    ts.append(jp, 2.0, "built", subject="T1", branch="train-T1", worktree="w", head="h", base="b", merged=["b"], dropped={})
    with jp.open("a", encoding="utf-8", newline="\n") as fh:
        fh.write('{"seq": 3, "event": "gate-la')      # a writer killed mid-line
    expect.equal("a torn last line is ignored: the phase is the last whole event's", ts.fold(ts.read(jp)).phase, ts.BUILT)
    ts.append(jp, 3.0, "gate-launched", subject="T1", **{"try": 1}, pid=1, launched=3.0, worktree="w", head="h", members=["b"])
    expect.equal("the next append cuts the torn line and numbers on", [e["seq"] for e in ts.read(jp)], [1, 2, 3])
    jp.write_text(jp.read_text(encoding="utf-8").replace('"event": "built"', '"event": "bulit"'), encoding="utf-8", newline="\n")
    try:
        ts.read(jp)
        bad = False
    except ts.JournalError:
        bad = True
    expect("a malformed line anywhere but the last is a JournalError, never skipped", bad)


def case_100_a_live_train_carries_its_members_until_shelved_and_a_red_member_turns_split(expect):
    d = scratch_dir("train-lane-files-")
    rdir = d / "reports"
    rdir.mkdir()
    a = _report(rdir, 1, "a", "PB1", "READY", "b-a", "1" * 12)
    b = _report(rdir, 1, "b", "PB2", "READY", "b-b", "2" * 12)
    members = [train.Ready("b-a", a, "1" * 12, "operator"), train.Ready("b-b", b, "2" * 12, "operator")]
    name, text = train.train_report("T1", "train-T1", str(d / "wt"), "f" * 40, "e" * 40, 1, "PB1", 1, members, {})
    (rdir / name).write_text(text, encoding="utf-8", newline="\n")
    tips = {"train-T1": "e" * 40, "b-a": "1" * 12, "b-b": "2" * 12}
    expect.equal("a pending train whose branch exists unlanded carries every member",
                 lane_import.carried_by_trains(rdir, tips.get, lambda br: False), {"b-a": "T1", "b-b": "T1"})
    expect.equal("a landed train branch, or a gone one, carries nothing",
                 (lane_import.carried_by_trains(rdir, tips.get, lambda br: True), lane_import.carried_by_trains(rdir, {}.get, lambda br: False)), ({}, {}))
    reps = reports.load_reports(rdir)
    got = lane_import.readiness(reps, tips.get, lambda br: False, lane_import.carried_by_trains(rdir, tips.get, lambda br: False),
                                accounts=ACCOUNTS)
    ready, refused = got.ready, got.refused
    expect.equal("a carried branch is no READY branch, named with its train",
                 ([r.branch for r in ready], refused.get("b-a", "")[:22]), ([], "carried by train T1: i"))
    expect.equal("the solo refusal does not count a carried branch as waiting",
                 train.waiting_ready(reps, tips.get, lambda br: False, carried={"b-a": "T1", "b-b": "T1"}, accounts=ACCOUNTS), [])
    out = train.shelve(rdir / name, "run 3: RED [Unit]")
    expect.equal("a shelved train is <name>.red, carries its gate's RED, and carries no member",
                 (out.name, "RED: run 3: RED [Unit]" in out.read_text(encoding="utf-8"), (rdir / name).exists(),
                  lane_import.carried_by_trains(rdir, tips.get, lambda br: False)), ("w1t1-PB1-report.md.red", True, False, {}))
    train.mark_red(a, "the bisection ended here")
    again = reports.parse_report(a.path)
    expect.equal("the red member's report is SPLIT (the wave planner's finisher), with the evidence, and no longer READY",
                 (again.status, lane_import.ready(again), again.branch,
                  "## Train gate RED\nthe bisection ended here" in a.path.read_text(encoding="utf-8")),
                 ("SPLIT", False, "b-a", True))
    train.mark_red(again, "twice")
    expect.equal("marking it again under the same section is an ensure: the report is left as it was",
                 a.path.read_text(encoding="utf-8").count("## Train gate RED"), 1)
    try:
        train.mark_red(again, "twice", reports.AUDIT_RED)
        kind = None
    except train.TrainError as exc:
        kind = exc.kind
    expect.equal("a report that no longer says READY is refused another section (TrainError NOT_READY), never rewritten",
                 kind, "NOT_READY")
    expect.equal("shelving a shelved train is an ensure: the shelved report is the result",
                 train.shelve_train("T1", "again", rdir), out)


def case_1050_a_try_after_a_settle_reads_the_settle_commit_it_measured(expect):
    """A try whose gate settled the train's head and ended with no verdict leaves the worktree at the settle commit; the
    next try is launched at the train's built head, measures the settle commit with nothing left to settle and records
    no `settled_from`. Its GREEN is the train's (`reports.answers_for`), so the lane releases the tip instead of
    reading NONE past the start grace, holding the train and launching try 1 again for ever; a commit over the head
    that changes a file no settler owns answers for nothing, whatever its subject."""
    import json
    d = scratch_dir("train-lane-settled-try-")
    baseline = "scripts/spec/data/cite-resolve-baseline/x.cs.json"
    entry = {"citation": "§2023:1.2", "kind": "RESOLVE"}
    now = time.time()

    def train_worktree(name: str, settle: dict[str, str]) -> tuple[ScratchRepo, str, str]:
        wt = ScratchRepo.init(d / name)
        wt.commit("the train's merges", {"a.txt": "a\n", baseline: json.dumps([entry, {**entry, "citation": "§2023:3.4"}])})
        built = wt.git("rev-parse", "HEAD")
        wt.commit("settle: citation-baseline", settle)
        return wt, built, wt.git("rev-parse", "HEAD")

    def run(wt: ScratchRepo, n: int, at: float, verdict: str, **fields: str) -> None:
        r = wt.path / "TestResults" / "build-local" / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(at))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} ===",
                                                    **fields}), encoding="utf-8", newline="\n")
    wt, built, settled = train_worktree("wt", {baseline: json.dumps([entry])})
    run(wt, 1, now - 1000, "NOT RUN [host] — the test host died", head=settled, settled_from=built)
    try1 = {"worktree": str(wt.path), "head": built, "launched": now - 1200, "pid": None}
    try2 = {**try1, "launched": now - tl.START_GRACE_S - 100}
    expect.equal("try 1: its settle commit's NOT RUN is no verdict", tl.gate_outcome(try1, now)[0], "NONE")
    run(wt, 2, now - 10, "GREEN — 72000 passed", head=settled)
    state, detail, _checks = tl.gate_outcome(try2, now)
    expect("try 2, launched at the built head and read past the start grace, reads the GREEN it measured at the settle "
           "commit (no settled_from)", state == "GREEN" and "000002" in detail, detail)
    hand, hand_built, hand_tip = train_worktree("hand", {baseline: json.dumps([entry]), "a.txt": "edited\n"})
    run(hand, 1, now - 10, "GREEN — 72000 passed", head=hand_tip)
    expect.equal("a GREEN of a commit over the head that also changes a file no settler owns is not the train's",
                 tl.gate_outcome({**try2, "worktree": str(hand.path), "head": hand_built}, now)[0], "NONE")


def case_105_the_gate_outcome_is_read_from_this_launch_s_own_record(expect):
    import json
    d = scratch_dir("train-lane-outcome-")
    wt = ScratchRepo.init(d / "wt")
    wt.commit("base", {"a.txt": "a\n"})
    head = wt.git("rev-parse", "HEAD")
    root = d / "wt" / "TestResults" / "build-local"
    now = time.time()

    def run(n: int, at: float, verdict: str, **heads: str) -> None:
        r = root / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(at))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} ===",
                                                    "head": head, **heads}), encoding="utf-8", newline="\n")
    run(1, now - 900, "NOT RUN [interpreter] — no python")     # the previous launch's record, at the same head
    g = {"worktree": str(d / "wt"), "head": head, "launched": now - 30, "pid": None}
    expect.equal("a relaunch whose run has no record yet is starting, never the previous launch's NOT RUN",
                 tl.gate_outcome(g, now)[0], "RUNNING")
    expect.equal("past the start grace with no record of its own and no live launcher: no verdict",
                 tl.gate_outcome({**g, "launched": now - tl.START_GRACE_S - 60}, now)[0], "NONE")
    expect.equal("... and the previous launch's record counts for the launch that made it",
                 tl.gate_outcome({**g, "launched": now - 960}, now)[0], "NONE")
    run(2, now - 10, "RED — 3 failed [Unit]")
    expect.equal("this launch's RED record is RED", tl.gate_outcome(g, now)[0], "RED")
    expect.equal("a gate record's failed reasons and unjudged cases are the gate-read's evidence (no run directory: no checks)",
                 tl.gate_checks({"reasons": ["Unit RED"], "unjudged": {"Unit:T.M": "aborted"}}),
                 {"failed": ["Unit RED"], "findings": [], "unjudged": ["Unit:T.M"], "checks": [], "drift_stage_s": None})
    run(3, now - 5, "GREEN — 72000 passed")
    expect.equal("this launch's newest record decides: GREEN", tl.gate_outcome(g, now)[0], "GREEN")
    run(4, now - 2, "HUNG — Unit HUNG: N.T.M; … (kb/Work PB6487)")
    expect.equal("this launch's HUNG record is HUNG, its own verdict class (kb/Work PB6487)", tl.gate_outcome(g, now)[0], "HUNG")
    run(5, now - 1, "GREEN — 72000 passed", head="1" * 40, settled_from=head)
    expect.equal("a record of the settle commit the gate made over the train's head is this launch's (its settled_from "
                 "is the head): GREEN", tl.gate_outcome(g, now)[0], "GREEN")
    expect.equal("a record of another head is not this train's",
                 tl.gate_outcome({**g, "head": "0" * 40, "launched": now - tl.START_GRACE_S - 60}, now)[0], "NONE")


def case_106_a_green_from_a_second_observation_waits_for_its_defect(expect):
    """THE RELEASE RULE OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1), read from real gate records: a
    NOT RUN [unobserved] is no verdict (the lane gates the same tree again); a GREEN whose record observed and passed a
    case an earlier gate of the tree could not observe is GREEN and names it (`again`), with its run and its host's
    reading; and `unfiled_flakes` holds the case until an open kb/Work defect, in the lane's register or the gated
    worktree's, names it in `flaky_cases`."""
    import json
    d = scratch_dir("train-lane-flaky-")
    wt = ScratchRepo.init(d / "wt")
    wt.commit("base", {"a.txt": "a\n"})
    head = wt.git("rev-parse", "HEAD")
    root = d / "wt" / "TestResults" / "build-local"
    now = time.time()

    def run(n: int, at: float, verdict: str, **more) -> str:
        r = root / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(at))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} ===",
                                                    "head": head, **more}), encoding="utf-8", newline="\n")
        return r.name
    g = {"worktree": str(d / "wt"), "head": head, "launched": now - 30, "pid": None}
    run(1, now - 20, "NOT RUN [unobserved] — UNOBSERVED: 1 case(s)", unobserved={"RepoDrift": ["N.Flaky.A"]})
    expect.equal("a NOT RUN [unobserved] is no verdict about the train: the lane gates the same tree again",
                 tl.gate_outcome(g, now)[0], "NONE")
    second = run(2, now - 10, "GREEN — 72000 passed", observed_again={"RepoDrift": ["N.Flaky.A"], "Unit": ["Unit host died"]},
                 exhausted=[], peak_commit_bytes=40 * 2 ** 30)
    state, _detail, checks = tl.gate_outcome(g, now)
    expect.equal("a GREEN that observed a case and a host only the second time is GREEN and names both, with its run and "
                 "its host's reading",
                 (state, checks["again"], checks["run"], checks["host"]),
                 ("GREEN", ["N.Flaky.A", "Unit host died"], second, "no resource signature; peak commit 40.0 GiB"))
    expect.equal("no defect names them: both hold the release",
                 tl.unfiled_flakes(checks["again"], d / "wt"), ["N.Flaky.A", "Unit host died"])
    note = d / "wt" / "kb" / "Work" / "PB1.md"
    note.parent.mkdir(parents=True)
    frontmatter = "---\nid: PB1\nkind: defect\nstatus: {}\nflaky_cases: [\"N.Flaky.A\", \"Unit host died\"]\n---\n# PB1\n"
    note.write_text(frontmatter.format("open"), encoding="utf-8", newline="\n")
    expect.equal("an open defect in the gated worktree naming each in `flaky_cases` releases it",
                 tl.unfiled_flakes(checks["again"], d / "wt"), [])
    note.write_text(frontmatter.format("landed"), encoding="utf-8", newline="\n")
    expect.equal("a landed defect no longer stands for the cases: held again",
                 tl.unfiled_flakes(checks["again"], d / "wt"), ["N.Flaky.A", "Unit host died"])


def case_107_a_held_release_journals_its_evidence_is_told_once_and_waits_for_its_defect(expect):
    """DESIGN-landing-pipeline.md section 3.1: a GREEN composed from a second observation journals `unobserved` for each
    case (the case, the run that could not judge it and the run that passed it, each with its host's reading, the
    members), tells the account once however many ticks it waits, waits in GREEN with no fault, and is released on the
    tick an open defect names every case."""
    w = World(["b-a", "b-b"])
    w.verdicts = ["NONE", "GREEN"]
    w.again = [[], ["N.Flaky.A"]]
    w.step(3)
    st = w.open()
    tid = st.train
    events = ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid))
    unobs = [e for e in events if e["event"] == "unobserved"]
    expect.equal("one `unobserved` event: the case, the run that could not judge it, the run that passed it (each with "
                 "its host's reading) and the members",
                 [(e["case"], [x["run"] for x in e["lost"]], e["observed"]["run"], e["observed"]["host"], e["members"])
                  for e in unobs],
                 [("N.Flaky.A", ["000001-planted"], "000002-planted", "no resource signature", ["b-a", "b-b"])])
    w.step(4)
    expect.equal("it waits in GREEN, unreleased, with no fault; the account is told once over five ticks",
                 (w.open().phase, w.released, w.open().faults, len(w.notes), "HELD" in w.notes[0]),
                 (ts.GREEN, [], 0, 1, True))
    expect("each tick says the release is held and what releases it",
           sum("release HELD" in s and "N.Flaky.A" in s for s in w.said) >= 4, w.said)
    w.flaky_filed.add("N.Flaky.A")
    w.run_out()
    expect.equal("an open defect naming the case releases it; the train finishes green, the event written once",
                 (w.released, [r[1] for r in w.records],
                  sum(1 for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid)) if e["event"] == "unobserved")),
                 ([tid], ["green"], 1))


def case_108_a_gate_that_ends_at_its_preflight_with_nothing_judged_is_gated_again(expect):
    """DESIGN-landing-pipeline.md section 3.1: a gate whose preflight's failed cases the table leaves unjudged ends there
    NOT RUN [host-exhausted] or NOT RUN [unobserved], its record holding no red case. The lane reads that record of its
    launch through `gate_outcome`, the loop's own reader, as no verdict: the gate-read is NONE with what the gate could not
    judge, and the same tree is gated again in the same worktree (`regate`), never searched as a red."""
    import dataclasses
    import json
    for verdict, more in (("NOT RUN [host-exhausted]", {"exhausted": ["cpu"], "unjudged": {"preflight-RepoDrift": ["R.DriftTests.A"]}}),
                          ("NOT RUN [unobserved]", {"exhausted": [], "unobserved": {"RepoDrift": ["R.DriftTests.A"]}})):
        d = scratch_dir("train-lane-preflight-end-")
        repo = ScratchRepo.init(d / "wt")
        repo.commit("base", {"a.txt": "a\n"})
        head = repo.git("rev-parse", "HEAD")
        w = World(["b-a"])
        planted = w.effects
        w.effects = lambda: dataclasses.replace(planted(), outcome=lambda g, now: tl.gate_outcome(
            {**g, "worktree": str(d / "wt"), "head": head}, now))
        w.step()
        run = d / "wt" / "TestResults" / "build-local" / f"000001-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(w.t))}"
        run.mkdir(parents=True)
        line = (f"=== BUILD-LOCAL GATE: {verdict} — 1 case(s) ... — in the PREFLIGHT: the whole population did NOT run · "
                f"slot 1 of 2 · toolchain planted (run {run.name}) ===")
        (run / "verdict.json").write_text(json.dumps({
            "verdict": verdict, "line": line, "head": head, "reasons": [], "unobserved": {}, "unjudged": {},
            "preflight": {"verdict": verdict, "red": [], "reasons": []}, **more}), encoding="utf-8", newline="\n")
        w.step()
        st = w.open()
        reads = [e for e in ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), st.train)) if e["event"] == "gate-read"]
        expect.equal(f"a {verdict} at the preflight is no verdict: the gate-read is NONE, with the unjudged host it names; "
                     "the same worktree is gated again and nothing is searched",
                     ([(e["class"], e["unjudged"], e["run"]) for e in reads], len(w.launched), len(set(w.launched)),
                      w.probes, st.phase),
                     ([("NONE", sorted(more.get("unjudged") or {}), run.name)], 2, 1, {}, ts.GATING))


def case_110_the_landing_lane_tick_steps_the_trains_after_its_stops(expect):
    d = scratch_dir("train-lane-tick-")
    cdir = d / "coord"
    (cdir / "scratch").mkdir(parents=True)
    calls: list[Path] = []
    said: list[str] = []
    survey = lambda repo, c: ([], [], None)  # noqa: E731
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=lambda c, r, s: calls.append(c))
    expect.equal("every tick steps the train lane", calls, [cdir])
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=lambda c, r, s: 1 / 0)
    expect("a failed step is said, and the tick goes on", any("train lane: the step failed (ZeroDivisionError" in s for s in said), said)

    def exits(c, r, s):
        raise SystemExit("0 unreleased report(s)")
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=exits)
    expect("a SystemExit that escapes the lane is said too, and the tick's landings go on (the 12-12 wedge ended them)",
           any("train lane: the step failed (SystemExit" in s for s in said), said)
    (cdir / "STOP").write_text("", encoding="utf-8", newline="\n")
    observed: list[tuple[Path, str]] = []
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=lambda c, r, s: calls.append(c),
                   observer=lambda c, r, why, s: observed.append((c, why)))
    expect.equal("under a stop the train lane is not stepped: its observing half runs, with the stop as its why (a gate "
                 "that ended is read back, nothing starts)",
                 (calls, [(c, "the loop's STOP" in why) for c, why in observed]), ([cdir], [(cdir, True)]))
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=lambda c, r, s: calls.append(c),
                   observer=lambda c, r, why, s: 1 / 0)
    expect("a failed observing read is said, and the tick goes on",
           any("train lane: the observing read failed (ZeroDivisionError" in s for s in said), said)


def case_112_a_tick_in_which_the_driver_does_not_act_holds_the_train_and_reads_its_gate_back(expect):
    """Section 9.2: an observing tick (`observe`) holds the open train once (an ensure, not once per tick), reads its gate
    back and journals the end itself, and starts nothing; the first acting tick ends the hold, and the train goes on from
    the phase the read left it in."""
    w = World(["a", "b"])
    w.verdicts = ["RUNNING", "GREEN"]
    w.step()                                      # planned, built, its one gate launched
    tid = w.open().train
    for _ in range(2):
        tl.observe(w.cdir, w.effects(), "the loop's STOP (planted)", w.said.append)
    st = w.open()
    expect.equal("two observing ticks: HELD over GATING and then over GREEN, one `held`, the gate's end journaled inside "
                 "the hold, nothing released and no second gate",
                 (st.phase, st.held_phase, st.hold["why"], w.events(tid)[-2:], w.events(tid).count("held"), w.released,
                  len(w.launched)),
                 (ts.HELD, ts.GREEN, "the loop's STOP (planted)", ["held", "gate-read"], 1, [], 1))
    w.step()
    expect.equal("the first acting tick ends the hold and goes on from GREEN: released, its worktree's lease handed "
                 "over, and finished in that tick",
                 (w.events(tid)[-4:], w.released, w.open()), (["hold-ended", "released", "unleased", "finished"], [tid], None))


def case_114_an_observed_tick_counts_no_fault_and_runs_no_deadline(expect):
    """Section 7.2: a deadline counts only ticks in which the driver acts. A probe that runs on through a hold longer than
    PROBE_MAX_S is no fault when the driver acts again; an observing read that fails is said and journals no fault; a
    hold neither counts a run of faults nor ends one."""
    w = World(["a", "b"], red={"b"})
    running = lambda p, now: ("RUNNING", {}, "planted: runs")  # noqa: E731
    for _ in range(2):
        fx = w.effects()
        fx.probe_answer = running
        tl.step(w.cdir, fx, w.said.append)
    tid = w.open().train
    expect.equal("the red train waits on its running probe", w.open().phase, ts.PROBING)
    for _ in range(2):
        fx = w.effects()
        fx.probe_answer = running
        tl.observe(w.cdir, fx, "the quota line (planted)", w.said.append)
        w.t += tl.PROBE_MAX_S
    fx = w.effects()
    fx.probe_answer = running
    tl.step(w.cdir, fx, w.said.append)
    expect.equal("past twice PROBE_MAX_S held, the acting tick reads the probe running and faults nothing: the hold "
                 "counted no time", ("fault" in w.events(tid), w.open().phase), (False, ts.PROBING))

    def fails(p, now):
        raise OSError("planted: the answer file is unreadable")
    fx = w.effects()
    fx.probe_answer = fails
    tl.step(w.cdir, fx, w.said.append)
    tl.observe(w.cdir, fx, "the quota line (planted)", w.said.append)
    expect("an observing read that fails is said, and journals no fault",
           w.events(tid).count("fault") == 1 and any("the observing read of PROBING failed (OSError" in s for s in w.said),
           w.events(tid))
    tl.step(w.cdir, fx, w.said.append)
    expect.equal("the hold between two acting faults neither ends their run nor adds to it",
                 (w.events(tid)[-4:], w.open().faults), (["fault", "held", "hold-ended", "fault"], 2))


def case_116_the_fold_keeps_the_phase_under_an_observe_hold(expect):
    """train_state.fold: `held` with cause OBSERVE enters HELD over the phase it holds (a second one is the same hold), a
    read back moves the phase under it, `hold-ended` returns the train to it with the hold's time taken from its acting
    time, and neither event touches the run of faults; the gate's own hold (`held` with `until`) is unchanged."""
    def ev(t, event, **f):
        return {"seq": int(t), "t": float(t), "event": event, **f}
    head = [ev(0, "planned", train="T1", members=[["a", "1" * 12]], base="b"), ev(10, "built", subject="T1"),
            ev(20, "gate-launched", subject="T1", launched=20.0)]
    hold = [ev(25, "fault", phase=ts.GATING, type="OSError", text="x"), ev(30, "held", cause=ts.OBSERVE, why="w"),
            ev(35, "held", cause=ts.OBSERVE, why="w")]
    st = ts.fold(head + hold)
    expect.equal("under the hold: HELD over GATING since its first `held`; the acting time frozen at its start; the "
                 "fault kept", (st.phase, st.held_phase, st.hold["since"], st.acting_s(1000.0), st.faults),
                 (ts.HELD, ts.GATING, 30.0, 10.0, 1))
    st = ts.fold(head + hold + [ev(90, ts.HOLD_ENDED, cause=ts.OBSERVE), ev(95, "fault", phase=ts.GATING, type="OSError",
                                                                             text="x")])
    expect.equal("the hold ended: back in GATING as entered, its 60 s held taken from the acting time; two faults in a row",
                 (st.phase, st.entered, st.held_s, st.acting_s(100.0), st.hold, st.faults),
                 (ts.GATING, 20.0, 60.0, 20.0, None, 2))
    st = ts.fold(head + [ev(30, "held", cause=ts.OBSERVE, why="w"), ev(40, "gate-read", subject="T1", **{"class": "RED"}),
                         ev(100, ts.HOLD_ENDED, cause=ts.OBSERVE)])
    expect.equal("a gate read back under the hold: RED from its read, and only the hold's time after it is held",
                 (st.phase, st.entered, st.held_s, st.acting_s(110.0)), (ts.RED, 40.0, 60.0, 10.0))
    st = ts.fold(head + [ev(30, "gate-read", subject="T1", **{"class": "NONE"}), ev(40, "held", until=4000.0, why="w")])
    expect.equal("the gate's own hold is no OBSERVE hold", (st.phase, st.held_until, st.hold), (ts.HELD, 4000.0, None))


def case_117_an_observing_read_starts_no_gate_journals_only_the_read_and_says_what_the_acting_tick_does(expect):
    """Sections 9.2 and 3.1: an observing tick that reads a HUNG gate journals the read (UNJUDGED under the hold) and
    launches no second gate; one that reads a GREEN composed from a second observation journals the read and nothing of
    the held release (no `unobserved`, no notice, no release). Each says what the first acting tick does, and that tick
    does it. A held release that an OBSERVE hold then holds is told once, not again when the driver acts."""
    why = "the loop's STOP (planted)"
    w = World(["a", "b"])
    w.verdicts = ["HUNG", "GREEN"]
    w.again = [[], ["N.Flaky.A"]]
    w.step()                                      # planned, built, its one gate launched
    tid = w.open().train
    tl.observe(w.cdir, w.effects(), why, w.said.append)
    expect.equal("the HUNG gate read back while the driver does not act: journaled, UNJUDGED under the hold, no second "
                 "gate", (w.events(tid)[-2:], w.open().held_phase, len(w.launched)), (["held", "gate-read"], ts.UNJUDGED, 1))
    expect("it says that the first acting tick gates it again",
           any(f"read back while the driver does not act ({why}); the first acting tick gates it again in the same "
               f"worktree (try 2 of {tl.GATE_TRIES})" in s for s in w.said), w.said)
    w.step()
    expect.equal("the acting tick does it: the hold ends and the second gate launches in the same worktree",
                 (w.events(tid)[-2:], len(w.launched), len(set(w.launched))), (["hold-ended", "gate-launched"], 2, 1))
    tl.observe(w.cdir, w.effects(), why, w.said.append)
    expect.equal("the GREEN of a second observation read back while the driver does not act: the read alone, with no "
                 "`unobserved`, no notice and nothing released",
                 (w.events(tid)[-2:], w.open().held_phase, "unobserved" in w.events(tid), w.notes, w.released),
                 (["held", "gate-read"], ts.GREEN, False, [], []))
    expect("it says that the first acting tick records the second observation and holds the release for its defect",
           any("the first acting tick journals `unobserved` for N.Flaky.A, then releases it once an open kb/Work defect "
               "names each in `flaky_cases`" in s for s in w.said), w.said)
    w.step()
    expect.equal("the acting tick does it: `unobserved`, the account told once, the release held in GREEN",
                 (w.events(tid)[-3:], len(w.notes), w.open().phase, w.released),
                 (["hold-ended", "unobserved", "notified"], 1, ts.GREEN, []))
    tl.observe(w.cdir, w.effects(), why, w.said.append)
    w.step()
    expect.equal("an OBSERVE hold over the held release keeps its notice: the account is not told again, and the release "
                 "still waits in GREEN", (w.events(tid)[-2:], len(w.notes), w.open().phase), (["held", "hold-ended"], 1, ts.GREEN))
    w.flaky_filed.add("N.Flaky.A")
    w.run_out()
    expect.equal("an open defect naming the case releases it", (w.released, [r[1] for r in w.records]), ([tid], ["green"]))


def case_118_drift_every_phase_an_observing_read_enters_has_the_acting_ticks_words(expect):
    """OBSERVE_NEXT names, for each phase an observing read can leave a train in, what the first acting tick does: a
    `gate-read` enters the phases of READ_PHASE, and a probe's answers enter RED. A read entering a phase with no words
    would leave the observing tick unable to say what comes next."""
    expect.equal("the observing reads are GATING's and PROBING's", sorted(tl.OBSERVE_READS), sorted([ts.GATING, ts.PROBING]))
    expect.equal("OBSERVE_NEXT has words for exactly the phases those reads enter", sorted(tl.OBSERVE_NEXT),
                 sorted(set(ts.READ_PHASE.values()) | {ts.ENTERS["probe"]}))


def case_119_a_stamp_that_ends_while_the_driver_observes_is_read_back_and_none_is_started(expect):
    """Sections 5.2 and 9.2: b's stamp runs when the driver turns to OBSERVE, and c is reported READY with no stamp after
    it started. The observing ticks read b's stamp back and journal its answer (`stamped-by-lane`), and start none for c,
    journal no fault and tell nobody: starting a stamp is acting work. The first acting tick starts c's. Teeth: an
    observing tick that also runs `ensure_stamps` is caught either way it can: over the effects `observe` hands its
    reads (`observed`) its reading of the unstamped reports is refused, a `stamp-fault` journaled at every observing tick;
    over the tick's own effects it starts c's stamp while the driver does not act."""
    why = "the loop's STOP (planted)"

    def run(extra=None):
        w = World([], unstamped=["b", "c"])
        late = w.unstamped.pop()                  # c is reported READY once b's stamp runs
        w.step()                                  # b's stamp started, try 1
        w.unstamped.append(late)
        lane = tl.lane_dir(w.cdir, w.account)
        before = (len(ts.lane_events(lane)), len(w.notes), len(w.marked))
        for _ in range(2):                        # b's stamp runs, then ends, while the driver does not act
            fx = w.effects()
            tl.observe(w.cdir, fx, why, w.said.append)
            if extra is not None:
                extra(lane, fx, w.said.append)
        seen = (_stamp_events(w, "b"), _stamp_events(w, "c"), len(w.stamps),
                [e["event"] for e in ts.lane_events(lane)][before[0]:], w.notes[before[1]:], w.marked[before[2]:])
        w.step()
        return w, lane, seen

    def wrong(w, lane, seen):
        """What the run did against sections 5.2 and 9.2, a line each."""
        b, c, started, lane_events, notes, marked = seen
        out = []
        if b != ["stamping", "stamped-by-lane"]:
            out.append(f"b's stamp journal after the observing ticks is {b}, not its start and its answer read back")
        if c or started != 1:
            out.append(f"{started} stamp(s) started and c's journal {c} while the driver did not act")
        if lane_events or notes or marked:
            out.append(f"the observing ticks journaled {lane_events} in the lane journal, told {notes}, marked {marked}")
        if _stamp_events(w, "c") != ["stamping"] or len(w.stamps) != 2:
            out.append(f"the first acting tick left c's stamp journal {_stamp_events(w, 'c')} ({len(w.stamps)} started)")
        return out

    w, lane, seen = run()
    expect.equal("the observing ticks read b's stamp back and start none for c; the first acting tick starts c's",
                 wrong(w, lane, seen), [])
    expect("the observing read says what it read: b's stamp answered WRITTEN",
           any("b: its stamp at" in s and "answered WRITTEN" in s for s in w.said), w.said)
    observed_too = wrong(*run(lambda lane, fx, say: tl.ensure_stamps(lane, tl.observed(fx), say)))
    expect("CONTROL: `ensure_stamps` over the observed effects is refused its reading and journals `stamp-fault` each "
           "observing tick", any("['stamp-fault', 'stamp-fault']" in f for f in observed_too), observed_too)
    acting_too = wrong(*run(lambda lane, fx, say: tl.ensure_stamps(lane, fx, say)))
    expect("CONTROL: `ensure_stamps` over the tick's own effects starts c's stamp while the driver does not act",
           any("2 stamp(s) started and c's journal ['stamping']" in f for f in acting_too), acting_too)


def _calls(fn) -> set[str]:
    """The module functions `fn` calls or names (`step` reaches a phase's step through STEPS)."""
    names = {n.func.id for n in ast.walk(ast.parse(inspect.getsource(fn).lstrip())) if isinstance(n, ast.Call) and isinstance(n.func, ast.Name)}
    if "STEPS" in inspect.getsource(fn):
        names |= {f.__name__ for f in tl.STEPS.values()}
    return names


def case_120_drift_every_command_a_loop_refusal_names_is_started_by_the_loop(expect):
    train_src = (ORCH / "train.py").read_text(encoding="utf-8")
    texts = [train.solo_refusal("worktree-x", ["worktree-y"], False, None, False), train.GATE_PLACEHOLDER,
             *land_lane.WAITS.values(), *[ln for ln in train_src.splitlines() if "gate it ONCE" in ln or "train.py release" in ln],
             lane_import.UNSTAMPED]
    named = {m.group(0) for t in texts for m in re.finditer(r"train\.py [a-z]+|build-local\.ps1|ready\.py stamp", t)}
    expect("the messages name the commands the old loop never ran (the gate, the release, the READY stamp)",
           {"build-local.ps1", "train.py release", "ready.py stamp"} <= named, sorted(named))
    reach, todo = set(), ["step"]
    while todo:
        f = todo.pop()
        if f in reach or not hasattr(tl, f):
            continue
        reach.add(f)
        todo.extend(_calls(getattr(tl, f)))
    for cmd in sorted(named | set(tl.STARTED_BY)):
        fn, does = tl.STARTED_BY.get(cmd, (None, None))
        expect(f"`{cmd}`, which a refusal or wait names, has a starter in the train lane", fn is not None, sorted(named))
        if fn:
            expect(f"`{cmd}`'s starter {fn} is reached from step and runs it ({does})",
                   fn in reach and does in inspect.getsource(getattr(tl, fn)), sorted(reach))
    real = inspect.getsource(tl.real_effects) + inspect.getsource(tl.launch_detached_gate)
    expect("the loop's own effects run the commands: the gate, the release, the record, the stamp",
           all(k in real for k in ("build-local.ps1 -Priority BelowNormal", "launch=launch_detached_gate",
                                   "train.release_train(", "train.record_outcome(", "train.build(", "train.select(",
                                   "ready_mod.launch(", "stamp_answer=ready_mod.answer")))
    expect("the probe's and the stamps' worktrees are named by the one rule the survey reads (lane_worktree)",
           'lane_worktree(repo, "probe", account)' in real and 'lane_worktree(repo, "stamp", account)' in real
           and 'f"lane-' not in real)
    tick_src = inspect.getsource(land_lane.tick)
    expect("the landing lane's tick steps the train lane after its stops and before its landings, and under a stop or "
           "OBSERVE runs its observing half instead",
           tick_src.index("if why:") < tick_src.index("observe_trains(") < tick_src.index("step_trains(")
           < tick_src.index("candidates("))
    expect("its step is the train lane's real one, which runs `step`",
           "train_lane.real_step" in inspect.getsource(land_lane.step_trains) and "step" in _calls(tl.real_step))
    expect("its observing half is the train lane's real one, which runs `observe`",
           "train_lane.real_observe" in inspect.getsource(land_lane.observe_trains) and "observe" in _calls(tl.real_observe))
    import landing_driver  # noqa: PLC0415  (the one runner of the landing lane's tick)
    land_step = dict(landing_driver.cycle_steps(Path("c"), Path("r"), []))["land"]
    expect("the landing driver's `land` step ticks the landing lane, so the train lane steps within its cycle",
           Path(land_step[1]).name == "land_lane.py" and "tick" in land_step)


#: The functions of scripts/orchestrator/*.py allowed to raise SystemExit below `main`: the library functions the train
#: lane never reaches that still stop their command with a message. The list is held exact: a function converted to a
#: typed error leaves it, and a new SystemExit outside `main` fails here (DESIGN-landing-pipeline.md section 7.3).
EXIT_ALLOWED = {
    ("alloc.py", "devlog_top"): "the allocation command's library, not the lanes'",
    ("clusters.py", "load_fix_clusters"): "the planner's library, not the lanes'",
    ("clusters.py", "load_notes"): "the planner's library, not the lanes'",
    ("clusters.py", "run_fix_clusters"): "the planner's library, not the lanes'",
    ("compact_notes.py", "foldable"): "the compaction command's library",
    ("coord.py", "coord_dir"): "an unusable coordination directory stops every command at its start",
    ("coord.py", "coord_path"): "an unusable coordination directory stops every command at its start",
    ("coord.py", "locked"): "a lock held past its wait; the train lane's guard journals it as a fault",
    ("groups.py", "choose_model"): "the planner's library, not the lanes'",
    ("run_probe.py", "suite_environment"): "the probe command's adapter check",
    ("lane_replay.py", "fire"): "the replay harness injects a SystemExit into the lane on purpose",
}


def case_140_no_exit_in_library(expect):
    found: set[tuple[str, str]] = set()
    for path in sorted(ORCH.glob("*.py")):
        tree = ast.parse(path.read_text(encoding="utf-8"))

        def visit(node: ast.AST, fn: str | None) -> None:
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                fn = node.name
            exits = (isinstance(node, ast.Raise) and node.exc is not None
                     and ((isinstance(node.exc, ast.Call) and getattr(node.exc.func, "id", None) == "SystemExit")
                          or getattr(node.exc, "id", None) == "SystemExit")) or \
                    (isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr == "exit"
                     and getattr(node.func.value, "id", None) == "sys")
            if exits and fn is not None and fn != "main" and not fn.startswith("_self_test"):
                found.add((path.name, fn))
            for child in ast.iter_child_nodes(node):
                visit(child, fn)
        visit(tree, None)
    expect.equal("no function of scripts/orchestrator/ but `main` and the listed ones raises SystemExit or calls sys.exit: a "
                 "lane function raises a typed error (train.TrainError) the tick's guard journals",
                 sorted(found - set(EXIT_ALLOWED)), [])
    expect.equal("every listed function still raises it (a converted one leaves the list)", sorted(set(EXIT_ALLOWED) - found), [])
    expect.equal("the train lane's own modules are not on the list", [k for k in EXIT_ALLOWED if k[0] in
                                                                       ("train.py", "train_lane.py", "train_state.py", "land_lane.py")], [])


def case_150_each_phase_step_calls_only_the_effects_its_row_names(expect):
    """PHASE_EFFECTS is the table the replay harness sweeps: a step that calls an effect its row does not name would go
    unswept, so the row is held to the step's source (and to what the functions it calls reach)."""
    def effects_of(fn, seen=None) -> set[str]:
        seen = seen if seen is not None else set()
        if fn.__name__ in seen:
            return set()
        seen.add(fn.__name__)
        src = inspect.getsource(fn)
        out = set(re.findall(r"fx\.([a-z_]+)", src)) - {"now", "account", "probe_worktree"}
        for name in _calls(fn) & {n for n in dir(tl) if inspect.isfunction(getattr(tl, n))} - {"step"}:
            if getattr(tl, name).__module__ == tl.__name__:
                out |= effects_of(getattr(tl, name), seen)
        return out
    for phase, fn in [*tl.STEPS.items(), *tl.STAMP_STEPS.items()]:
        expect.equal(f"{phase}'s step ({fn.__name__}) calls exactly the effects PHASE_EFFECTS names",
                     sorted(effects_of(fn)), sorted(tl.PHASE_EFFECTS[phase]))
    expect.equal("the stamp's read-back starts, marks and tells nothing (an observing tick runs it)",
                 tl.PHASE_EFFECTS[tl.STAMP_READ], ("stamp_answer",))
    expect.equal("the planner's row", sorted(effects_of(tl.plan)), sorted(tl.PHASE_EFFECTS["plan"]))
    expect.equal("the park's row", sorted(effects_of(tl.park)), sorted(tl.PHASE_EFFECTS[ts.PARKED]))
    expect.equal("every non-terminal phase has a step, and only those", sorted(tl.STEPS),
                 sorted(p for p in ts.PHASES if p not in ts.TERMINAL))
    for phase, fn in tl.OBSERVE_READS.items():
        expect(f"{phase}'s observing read is the read its acting step is ({fn.__name__}), so the two read alike",
               fn is tl.STEPS[phase])
    expect("the observing tick reads each stamp in flight as the acting read does (`read_stamp`), and starts none",
           "read_stamp" in _calls(tl.observe_stamps) and "read_stamp" in _calls(tl.read_stamps)
           and "observe_stamps" in _calls(tl.observe) and "ensure_stamps" not in _calls(tl.observe), _calls(tl.observe))
    expect.equal("the OBSERVE row is exactly the observing reads' effects, the stamps' read among them",
                 sorted(set().union(*(effects_of(fn) for fn in (*tl.OBSERVE_READS.values(), tl.observe_stamps)))),
                 sorted(tl.PHASE_EFFECTS[ts.OBSERVE]))
    fx = World(["a"]).effects()
    seen = tl.observed(fx)
    refused = []
    for f in tl.dataclasses.fields(tl.Effects):
        if f.name in ("account", "now"):
            continue
        try:
            getattr(seen, f.name)(*([None] * 4))
        except tl.Fault:
            refused.append(f.name)
        except Exception:  # noqa: BLE001  (a read let through, called with nothing to read)
            pass
    expect.equal("`observed` refuses every effect but the OBSERVE row's: an observing tick starts nothing",
                 sorted(refused), sorted(f.name for f in tl.dataclasses.fields(tl.Effects)
                                         if f.name not in (*tl.PHASE_EFFECTS[ts.OBSERVE], "account", "now")))


# ── the lease (DESIGN-landing-pipeline.md section 9.1) ────────────────────────────────────────────────────────────
def _journal(w: World, tid: str) -> list[dict]:
    return ts.read(ts.journal_path(tl.lane_dir(w.cdir, w.account), tid))


def case_160_every_act_is_done_under_the_subject_s_lease_held_across_its_phases(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RUNNING"]
    w.step(2)
    tid = w.built[0][0]
    wt = str(w.d / tid)
    ev = _journal(w, tid)
    leased = [e for e in ev if e["event"] == "leased"]
    expect.equal("the build is leased to the train before `built`, its gate presents that lease, and while the gate "
                 "runs the lease stays held",
                 ([e["event"] for e in ev], [(e["worktree"], e["holder"]) for e in leased], w.presented,
                  [e.get("lease") for e in ev if e["event"] == "gate-launched"], w.leases),
                 (["planned", "leased", "built", "gate-launched"], [(wt, tid)], [(wt, leased[0]["lease"])],
                  [leased[0]["lease"]], {wt: (tid, leased[0]["lease"])}))
    w.run_out()
    ev = _journal(w, tid)
    expect.equal("the release hands the worktree over: `unleased` right after `released`, and nothing stays leased",
                 ([e["event"] for e in ev][-3:], next(e["lease"] for e in ev if e["event"] == "unleased"), w.leases),
                 (["released", "unleased", "finished"], leased[0]["lease"], {}))


def case_161_a_red_train_holds_each_worktree_it_acts_in_until_it_ends_then_the_planner_gives_them_back(expect):
    w = World(["b-a", "b-b", "b-c", "b-d"], red={"b-c"})
    w.run_out()
    tid = w.built[0][0]
    ev = _journal(w, tid)
    names = [e["event"] for e in ev]
    leased = {e["worktree"]: e["holder"] for e in ev if e["event"] == "leased"}
    given = [e["worktree"] for e in ev[names.index("finished"):] if e["event"] == "unleased"]
    probed = [r.get("lease") for r in w.probes.values() if r["subject"] == tid]
    expect.equal("the train's worktree is the train's, the probe worktree the lane's (the first probe creates it, the "
                 "next ones run under the lane's lease)",
                 (leased, probed[0], len(set(probed[1:])), probed[1] == next(
                     e["lease"] for e in ev if e["event"] == "leased" and e["worktree"] == w.probe_wt)),
                 ({str(w.d / tid): tid, w.probe_wt: tl.lane_holder("operator")}, None, 1, True))
    expect.equal("the RED train held both until it ended; the planner gave each back the step after its end, and no "
                 "train holds a lease when the lane is idle",
                 (sorted(given), w.leases, w.marked), (sorted(leased), {}, ["b-c"]))


def case_162_a_lane_killed_between_its_take_and_its_act_resumes_under_the_same_lease(expect):
    w = World(["b-a", "b-b", "b-c", "b-d"], red={"b-c"})
    w.worktrees.add(w.probe_wt)            # the probe worktree stands: the first probe's take is a new lease
    real = w.effects
    killed: list[str] = []

    def killing() -> "tl.Effects":
        fx = real()
        take = fx.lease

        def lease(wt, holder, why):
            got = take(wt, holder, why)
            if wt == w.probe_wt and not killed:
                killed.append(got)
                raise KeyboardInterrupt("killed after the take, before its event and its probe")
            return got
        fx.lease = lease
        return fx
    w.effects = killing
    for _ in range(20):
        try:
            w.step()
        except KeyboardInterrupt:
            continue
        if w.open() is None:
            break
    tid = w.built[0][0]
    ev = _journal(w, tid)
    probe_leases = [e["lease"] for e in ev if e["event"] == "leased" and e["worktree"] == w.probe_wt]
    expect.equal("the kill came after the take; the next tick resumed that lease (its own, by its holder): one `leased`, "
                 "the same id every probe presented, never refused, and the search ended as with no kill",
                 (len(killed), probe_leases, {r.get("lease") for r in w.probes.values()},
                  "lease-refused" in [e["event"] for e in ev], w.marked),
                 (1, killed, set(killed), False, ["b-c"]))


def case_163_another_holder_s_lease_is_journaled_once_and_waited_on_never_taken(expect):
    w = World(["b-a"])
    w.verdicts = ["NONE"]
    w.step()                                           # built and gated; the next tick reads no verdict: UNJUDGED
    tid = w.built[0][0]
    wt = str(w.d / tid)
    first = w.leases[wt][1]
    del w.leases[wt]                                   # a host restart freed it, and a finisher took the worktree
    w.foreign[wt] = "a job lease L-F1 held by review-lane F1 since 2026-12-12T23:40:00+00:00 (a findings finisher)"
    w.step(4)
    ev = _journal(w, tid)
    names = [e["event"] for e in ev]
    expect.equal("the regate's take is refused: journaled once over four ticks, said, no gate started beside the "
                 "finisher, no fault; the train waits in UNJUDGED",
                 (names.count("lease-refused"), "L-F1" in next(e["text"] for e in ev if e["event"] == "lease-refused"),
                  len(w.launched), "fault" in names, w.open().phase, any("waits" in s for s in w.said)),
                 (1, True, 1, False, ts.UNJUDGED, True))
    del w.foreign[wt]
    w.run_out()
    ev = _journal(w, tid)
    second = [e["lease"] for e in ev if e["event"] == "leased"][-1]
    expect.equal("once the finisher's lease ends, the lane takes the worktree anew and gates it under that lease; GREEN, "
                 "released, given back",
                 (second != first, w.presented[-1], w.released, w.leases), (True, (wt, second), [tid], {}))
    b = World(["b-a"])
    real = b.effects
    refusals = [2]

    def held() -> "tl.Effects":
        fx = real()
        build = fx.build

        def refusing(sid, members, base):
            if refusals[0] > 0:
                refusals[0] -= 1
                raise tl.worktree_lease.LeaseHeld(f"{b.d / sid} is held by a hand lease L-H1 held by operator")
            return build(sid, members, base)
        fx.build = refusing
        return fx
    b.effects = held
    b.step(2)
    st = b.open()
    expect.equal("a build whose worktree another holder holds is refused at its take: journaled once, PLANNED, no fault",
                 (b.events(st.train).count("lease-refused"), st.phase, st.faults, b.built), (1, ts.PLANNED, 0, []))
    b.run_out()
    expect.equal("then built once the holder is gone", (len(b.built), b.released), (1, [b.built[0][0]]))


def case_164_a_parked_train_s_lease_is_given_back_by_the_planner(expect):
    w = World(["b-a"])
    w.refuse_release = True
    w.step(5)
    tid = w.built[0][0]
    names = w.events(tid)
    expect.equal("PARKED holding its worktree's lease: the planner gives it back the step after the park",
                 (names[names.index("parked"):][:2], str(w.d / tid) in w.leases), (["parked", "unleased"], False))


def case_165_a_lease_under_a_gate_still_running_is_given_back_once_it_ends(expect):
    w = World(["b-a"])
    w.step()
    tid = w.built[0][0]
    wt = str(w.d / tid)
    w.nested.add(wt)                                   # the gate's own lease still lies over the train's
    w.step()
    names = w.events(tid)
    expect.equal("the release cannot give back a lease under a gate still running: the train finishes holding it, and "
                 "says so", (names[-2:], wt in w.leases, any("still running" in s for s in w.said)),
                 (["released", "finished"], True, True))
    w.step()
    expect.equal("while that gate runs the planner leaves it", (w.events(tid)[-1], wt in w.leases), ("finished", True))
    w.nested.discard(wt)
    w.step()
    expect.equal("once it ends the planner gives it back", (w.events(tid)[-1], wt in w.leases), ("unleased", False))


def case_166_the_real_effects_take_present_and_give_back_the_lease(expect):
    from pipeline import worktree_lease as wl
    import detached
    d = scratch_dir("train-lane-lease-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n"})
    base = repo.git("rev-parse", "HEAD")
    cdir = d / "coord"
    cdir.mkdir()
    saved = (train.REPO, os.environ.get("CLAUDE_CONFIG_DIR"))
    train.REPO = repo.path
    try:
        fx = tl.real_effects(cdir, repo.path, lambda line: None)
        built = fx.build_control("T1-c", base)
        wt = built["worktree"]
        expect.equal("the control's worktree is created born leased to its subject, kind train, and the lease reported",
                     ((lease := wl.Lease.parse(wl.read_reason(wt))) is not None and (lease.kind, lease.holder, lease.id),
                      fx.lease(wt, "T1-c", "the gate")), (("train", "T1-c", built["lease"]), built["lease"]))
        again = fx.build_control("T1-c", base)
        expect.equal("an ensure: built again, the worktree and its lease are adopted", again["lease"], built["lease"])
        try:
            fx.lease(wt, "T2", "another train")
            expect("another holder's take is refused", False)
        except wl.LeaseHeld as e:
            expect("another holder's take is refused, naming the holder", "T1-c" in str(e), str(e))
        expect.equal("given back: the worktree is unlocked; the probe worktree is the account's; a path that is no "
                     "worktree holds nothing",
                     (fx.unlease(wt, built["lease"]), wl.read_reason(wt), fx.probe_worktree,
                      fx.lease(str(d / "nowhere"), "T1", "x")),
                     (True, None, str(repo.path / ".claude" / "worktrees" / "lane-probe-mythos"), None))
        stale = wl.Lease("L-old", "train", "T1-c", (wl.boot_time() or 0) - 86400, "2026-12-12T09:00:00+00:00",
                         "before the host restarted", {})
        repo.git("worktree", "lock", "--reason", stale.reason(), wt)
        taken = fx.lease(wt, "T1-c", "after the restart")
        ev = [__import__("json").loads(ln) for ln in (cdir / "landing" / "leases.jsonl").read_text().splitlines()]
        expect.equal("after a host restart its own lease is another boot's: taken over, journaled lease-stolen in the "
                     "coordination directory's lease journal",
                     (taken != "L-old", [(e["event"], e["holder"], "L-old" in e["stale"]) for e in ev]),
                     (True, [("lease-stolen", "T1-c", True)]))
        fx.unlease(wt, taken)
    finally:
        train.REPO = saved[0]
    seen: list[list[str]] = []
    spawn = detached.spawn_detached
    detached.spawn_detached = lambda argv, log, cwd=None: seen.append(argv) or 4242
    try:
        tl.launch_detached_gate("wt", d / "gate.log", "L-abc")
        tl.launch_detached_gate("wt", d / "gate.log", None)
    finally:
        detached.spawn_detached = spawn
    expect.equal("the gate the lane starts presents the train's lease in its environment, before build-local runs",
                 [f"$env:{wl.PRESENT_ENV} = 'L-abc'; & ./scripts/build-local.ps1" in argv[-1] for argv in seen],
                 [True, False])


def case_167_a_worktree_removed_under_its_lease_is_given_back_by_the_next_take(expect):
    w = World(["b-a", "b-b", "b-c", "b-d"], red={"b-c"})
    w.worktrees.add(w.probe_wt)            # the probe worktree stands: the first probe's take leases it
    real = w.effects

    def removing() -> "tl.Effects":
        fx = real()
        probe = fx.probe

        def removed_after_the_first(req, answer):
            pid = probe(req, answer)
            if len(w.probes) == 1:         # removed by hand after the first probe, its lock with it (remove -f -f)
                w.worktrees.discard(w.probe_wt)
                w.leases.pop(w.probe_wt, None)
            return pid
        fx.probe = removed_after_the_first
        return fx
    w.effects = removing
    w.run_out()
    tid = w.built[0][0]
    on = [(e["event"], e["lease"], e.get("gone")) for e in _journal(w, tid)
          if e["event"] in ("leased", "unleased") and e["worktree"] == w.probe_wt]
    asked = [r.get("lease") for r in w.probes.values() if r["subject"] == tid]
    expect.equal("the next probe's take finds no worktree: the lease went with it, journaled `unleased` gone; that probe "
                 "creates the worktree under no lease of the lane's, the one after leases it anew; the search ends as "
                 "with no removal, and nothing stays leased",
                 (on[:3], asked[:3], w.marked, w.leases),
                 ([("leased", "L-2", None), ("unleased", "L-2", True), ("leased", "L-3", None)], ["L-2", None, "L-3"],
                  ["b-c"], {}))


def case_168_a_build_that_raises_anything_else_gives_its_lease_back_and_the_train_parks_with_no_lock(expect):
    """THE LEASE over the real build effect: a build that raises something other than a TrainError after its worktree is
    born leased (an OSError of its settle, here) gives the lease back however it ends, so FAULT_MAX of them park the
    train with no lock on its worktree; the base control's build likewise. The lease reaches the journal only through
    the build's answer, so a build that gives it back on a TrainError alone leaves `train-<id>` locked until a host
    restart."""
    import types
    from pipeline import worktree_lease as wl
    d = scratch_dir("train-lane-build-raises-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n"})
    start = repo.git("rev-parse", "HEAD")   # the World's base is a name; the stub builds from the repository's commit
    coord_dir = d / "coord"
    (coord_dir / "scratch" / "reports").mkdir(parents=True)
    real = tl.real_effects(coord_dir, repo.path, lambda line: None)
    raised: list[str] = []

    def resolve(branches, reps, account, tip_of):
        return [types.SimpleNamespace(report=types.SimpleNamespace(wave=1))]

    def built_then_raised(members, sid, wt, wave, k, rdir, base=None, lease=None, **_):
        repo.git("worktree", "add", "-q", "--lock", "--reason", lease.reason(), "-b", f"{train.TRAIN_PREFIX}{sid}", str(wt), start)
        raised.append(sid)
        raise OSError("planted: the settle could not write its file")

    def head_unread(a, b):
        raise OSError("planted: the control's head could not be read")

    w = World(["b-a"])
    fakes = w.effects

    def effects() -> "tl.Effects":
        fx = fakes()
        fx.build = real.build
        return fx
    w.effects = effects
    lane = tl.lane_dir(w.cdir, w.account)
    saved = (train.REPO, train.resolve_members, train.build, tl.same_commit)
    train.REPO, train.resolve_members, train.build = repo.path, resolve, built_then_raised
    try:
        for _ in range(2 * tl.FAULT_MAX):
            w.step()
            if any(s.phase == ts.PARKED for s in ts.history(lane)):
                break
        tl.same_commit = head_unread
        try:
            real.build_control("T9-c", start)
            control = "built"
        except OSError as e:
            control = str(e)
    finally:
        train.REPO, train.resolve_members, train.build, tl.same_commit = saved
    worktrees = repo.path / ".claude" / "worktrees"
    sid = raised[0] if raised else "(none)"
    expect.equal("FAULT_MAX builds that raise an OSError park the train, and no lock is left on its worktree",
                 (ts.history(lane)[0].phase, raised[:tl.FAULT_MAX],
                  {t: wl.read_reason(worktrees / f"{train.TRAIN_PREFIX}{t}") for t in raised}),
                 (ts.PARKED, [sid] * tl.FAULT_MAX, {t: None for t in raised}))
    expect.equal("a control's build that raises after its worktree is born leased leaves no lock either",
                 (control, wl.read_reason(worktrees / f"{train.TRAIN_PREFIX}T9-c")),
                 ("planted: the control's head could not be read", None))


def case_169_a_built_train_whose_record_cannot_be_written_holds_a_journaled_lease_the_planner_gives_back(expect):
    """The build's lease is journaled `leased` before the step's other effects: a train built and leased whose record
    cannot be written (an OSError of `record_built`) faults with its lease already the train's, so its park gives the
    lease back. A record written before the `leased` event parks the train, after FAULT_MAX of them, with its lease
    never journaled."""
    w = World(["b-a"])
    fakes = w.effects

    def effects() -> "tl.Effects":
        fx = fakes()

        def unwritable(tid, n, built):
            raise OSError("planted: the train record could not be written")
        fx.record_built = unwritable
        return fx
    w.effects = effects
    lane = tl.lane_dir(w.cdir, w.account)
    for _ in range(2 * tl.FAULT_MAX + 1):
        w.step()
        if any(s.phase == ts.PARKED for s in ts.history(lane)):
            w.effects = fakes
            w.step()                     # the planner's step after the park gives back what the train holds
            break
    tid = w.built[0][0]
    names = w.events(tid)
    expect.equal("parked on its faults, its lease journaled before them, and given back by the planner the step after",
                 (names.count("leased"), names[names.index("parked"):][:2] if "parked" in names else names[-2:],
                  str(w.d / tid) in w.leases), (1, ["parked", "unleased"], False))


def _stamp_events(w: World, branch: str) -> list[str]:
    return [e["event"] for e in ts.read(ts.stamp_path(tl.lane_dir(w.cdir, w.account), branch))]


def _run_ticks(w: World, cap: int = 24) -> None:
    """Ticks until no train is open and nothing is READY or being stamped (at most `cap`)."""
    for _ in range(cap):
        w.step()
        if w.open() is None and not [r for r in w.readies if r.branch not in w.gone] and not [
                r for r in w.unstamped if r.branch not in w.gone]:
            return


def case_200_an_unstamped_ready_report_is_stamped_by_the_lane_then_carried(expect):
    w = World(["a"], unstamped=["b"])
    w.step()
    lane = tl.lane_dir(w.cdir, w.account)
    st = ts.stamps(lane)["b"]
    expect.equal("tick 1: the lane starts b's stamp (one start, journaled `stamping`, try 1), reads nothing back in the "
                 "tick it started it, and plans a's train without b: the planner counts only stamped members",
                 (st.phase, st.tries, len(w.stamps), w.stamp_reads, w.built[0][1] if w.built else None),
                 (ts.STAMPING, 1, 1, {}, ["a"]))
    w.step()
    expect.equal("tick 2: the stamp runs: it is waited for, never started again beside itself",
                 (ts.stamps(lane)["b"].phase, len(w.stamps)), (ts.STAMPING, 1))
    _run_ticks(w)
    expect.equal("GREEN: `stamped-by-lane`, and b rides a train of its own once a's has finished",
                 (_stamp_events(w, "b"), [m for _, m in w.built]), (["stamping", "stamped-by-lane"], [["a"], ["b"]]))


def case_205_a_red_stamp_turns_the_report_split_under_its_own_heading(expect):
    w = World([], unstamped=["b"], stamps={"b": ["RED"]})
    head = w.unstamped[0].tip
    w.step(3)
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("RED: the report is SPLIT under `Ready stamp RED at <head>`, journaled `marked`; no train is planned",
                 (w.marked, w.sections.get("b"), _stamp_events(w, "b"), w.built),
                 (["b"], reports.stamp_red_heading(head), ["stamping", "stamp-red", "marked"], []))
    why = w.whys.get("b", "")
    expect("its evidence carries the red verdict, the red audit's findings and the stamp journal",
           "=== GATE AUDITS: RED — POINTS RECORD 85 ===" in why and "generate.py refuses the tree" in why
           and str(ts.stamp_path(lane, "b")) in why, why)
    w.step(2)
    expect.equal("marked once: the SPLIT report is no READY report, so nothing more is started",
                 (w.marked, len(w.stamps), _stamp_events(w, "b")), (["b"], 1, ["stamping", "stamp-red", "marked"]))


#: The answer of a stamp whose base control found the red green at the merge base: the branch brought it.
CONTROLLED_RED = {"verdict": "RED", "reds": ["=== GATE AUDITS: RED — POINTS RECORD 85 ==="],
                  "findings": ["POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree ==="],
                  "merge_base": "c" * 40, "control": {"audit::POINTS RECORD 85": "PASS"},
                  "why": "not stamped: the red is the branch's: the base control at cccccccccccc: audit::POINTS RECORD 85 "
                         "PASS"}
#: The answer of a stamp whose every red fails at the merge base too: the base's stamp written.
BASE_STAMPED = {"verdict": "WRITTEN", "merge_base": "c" * 40, "control": {"audit::WORK REGISTER": "FAIL"},
                "line": "**ready-check:** `planted` · audits RED · preflight GREEN (9 classes) · red at its base "
                        "`cccccccccccc` too: audit::WORK REGISTER",
                "why": "every red of the head fails at its merge base too"}


def case_206_a_red_its_base_control_decided_is_turned_back_naming_the_control(expect):
    """DESIGN-landing-pipeline.md section 5.2: a RED the stamp's base control decided (the red check PASS at the
    branch's merge base) is turned back as a red a path names is: the report SPLIT under the stamp's heading, its section
    naming each red check and its answer at the base, the journal's `stamp-red` carrying the control."""
    w = World([], unstamped=["b"], stamps={"b": [CONTROLLED_RED]})
    w.step(3)
    lane = tl.lane_dir(w.cdir, w.account)
    why = w.whys.get("b", "")
    expect.equal("RED: marked once, no train", (w.marked, _stamp_events(w, "b"), w.built),
                 (["b"], ["stamping", "stamp-red", "marked"], []))
    expect("its section names the merge base and each red check's control there",
           "Its base control" in why and "`audit::POINTS RECORD 85`: PASS at the base" in why and "c" * 12 in why, why)
    red = next(e for e in ts.read(ts.stamp_path(lane, "b")) if e["event"] == "stamp-red")
    expect.equal("the journal's answer carries the control and the merge base",
                 (red.get("control"), red.get("merge_base")), (CONTROLLED_RED["control"], "c" * 40))


def case_207_a_red_that_fails_at_the_base_too_is_stamped_and_carried(expect):
    """DESIGN-landing-pipeline.md section 5.2: a stamp whose every red fails at the branch's merge base too writes the
    base's stamp (WRITTEN): `stamped-by-lane` with its control, and the branch rides a train like any stamped one; no
    park, no notice, no turn-back."""
    w = World([], unstamped=["b"], stamps={"b": [BASE_STAMPED]})
    _run_ticks(w)
    lane = tl.lane_dir(w.cdir, w.account)
    stamped = next(e for e in ts.read(ts.stamp_path(lane, "b")) if e["event"] == "stamped-by-lane")
    expect.equal("stamped by the base's stamp, carried, nothing parked, told or marked",
                 (_stamp_events(w, "b"), [m for _, m in w.built], w.notes, w.marked, stamped.get("control")),
                 (["stamping", "stamped-by-lane"], [["b"]], [], [], BASE_STAMPED["control"]))


def case_210_a_dead_stamp_is_started_again_once_then_the_branch_is_parked(expect):
    w = World([], unstamped=["b"], stamps={"b": ["DIED", "WRITTEN"]})
    _run_ticks(w)
    expect.equal("dead once: started again, then stamped and carried",
                 (_stamp_events(w, "b"), len(w.stamps), [m for _, m in w.built]),
                 (["stamping", "stamp-died", "stamping", "stamped-by-lane"], 2, [["b"]]))
    w = World([], unstamped=["b"], stamps={"b": ["DIED", "DIED"]})
    w.step(8)
    expect.equal("dead twice: PARKED and its account told once; no third stamp, no train",
                 (_stamp_events(w, "b"), len(w.stamps), w.notes, w.built),
                 (["stamping", "stamp-died", "stamping", "stamp-died", "parked", "notified"], 2,
                  ["Train lane: the READY stamp of b PARKED"], []))
    expect("a parked stamp is said every tick, never passed over unsaid",
           sum("is PARKED" in s for s in w.said) >= 2, w.said)
    lane = tl.lane_dir(w.cdir, w.account)
    moved = _report(w.d, 2, "b", "PB2", "READY", "b", "c" * 12, stamped=False)
    os.utime(moved.path, (w.t - 30 * 86400, w.t - 30 * 86400))   # past the lone-branch bound, as the first report was
    w.unstamped = [train.Ready("b", moved, "c" * 12, "operator")]
    _run_ticks(w)
    expect.equal("READY at a new head is a new round: stamped from try 1 and carried",
                 (ts.stamps(lane)["b"].head, ts.stamps(lane)["b"].phase, ts.stamps(lane)["b"].tries,
                  [m for _, m in w.built]), ("c" * 12, ts.STAMPED, 1, [["b"]]))


def case_215_a_stamp_that_stamped_nothing_is_started_again(expect):
    w = World([], unstamped=["b"], stamps={"b": ["REFUSED", "WRITTEN"]})
    _run_ticks(w)
    expect.equal("a tree that moved during the stamp (REFUSED, nothing stamped): started again, stamped, carried",
                 (_stamp_events(w, "b"), [m for _, m in w.built]),
                 (["stamping", "stamp-refused", "stamping", "stamped-by-lane"], [["b"]]))


def case_220_a_stamp_that_faults_is_parked_and_the_trains_go_on(expect):
    w = World(["a"], unstamped=["b"])
    w.stamp_fail = 3
    w.step(4)
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("a stamp start that raises is a `fault` of b's round; FAULT_MAX in a row park it and tell the account; "
                 "a's train is planned and built meanwhile",
                 (_stamp_events(w, "b"), w.notes, [m for _, m in w.built]),
                 (["fault", "fault", "fault", "parked", "notified"], ["Train lane: the READY stamp of b PARKED"], [["a"]]))
    expect("the park names the fault", "OSError" in str((ts.stamps(lane)["b"].parked or {}).get("why")),
           ts.stamps(lane)["b"].parked)
    w = World(["a"], unstamped=["b"])
    w.unstamped_fail = 1
    w.step()
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("the unstamped reports unreadable: the lane's `stamp-fault`, and the train's steps go on",
                 ([e["event"] for e in ts.lane_events(lane)], [m for _, m in w.built], w.stamps),
                 (["stamp-fault"], [["a"]], {}))
    w.step()
    expect.equal("the next tick reads them and starts the stamp", ts.stamps(lane)["b"].phase, ts.STAMPING)


def case_225_the_read_back_alone_starts_nothing(expect):
    w = World([], unstamped=["b"], stamps={"b": ["DIED"]})
    w.step()
    lane, fx = tl.lane_dir(w.cdir, w.account), w.effects()
    tl.read_stamps(lane, fx, w.said.append)
    tl.read_stamps(lane, fx, w.said.append)
    expect.equal("an observing tick's half (`read_stamps`): the death journaled, no stamp started again, nobody told",
                 (_stamp_events(w, "b"), len(w.stamps), w.notes, w.marked), (["stamping", "stamp-died"], 1, [], []))


def case_230_the_lanes_own_worktrees_read_as_the_lanes_in_the_survey(expect):
    import prune_worktrees as pw  # noqa: PLC0415
    repo = Path(scratch_dir("train-lane-trees-"))
    named = {use: tl.lane_worktree(repo, use, "mythos") for use in tl.LANE_WORKTREE_USES}
    expect.equal("each use's worktree reads back as that use; a branch's worktree whose name only resembles one does not",
                 ({u: tl.lane_worktree_use(p) for u, p in named.items()},
                  [tl.lane_worktree_use(repo / ".claude" / "worktrees" / n) for n in ("lane-stamp-fix", "pb7078-lane-stamp",
                                                                                      "lane-probe-nobody")]),
                 ({"probe": "probe", "stamp": "stamp"}, [None, None, None]))

    def row(path):
        return pw.Row(f"(detached) {path.name}", "DETACHED", [], [], 0, str(path), None, 0, 999.0, "abc 2026-12-13")
    got = {p.name: pw.lifecycle(row(p), in_flight_slugs=set(), min_age=60)
           for p in [*named.values(), repo / ".claude" / "worktrees" / "pin-a1b2c3"]}
    expect.equal("idle, the lane's own worktrees are IN FLIGHT, the lane's and never a decision (no `decide` unit is "
                 "spent on them); another idle detached worktree is still a DECISION",
                 {k: (s, "the train lane's own" in w) for k, (s, w) in got.items()},
                 {"lane-probe-mythos": ("IN FLIGHT", True), "lane-stamp-mythos": ("IN FLIGHT", True),
                  "pin-a1b2c3": ("DECISION", False)})


def case_235_status_names_the_stamps_running_and_parked(expect):
    cdir = Path(scratch_dir("train-lane-status-"))
    lane = tl.lane_dir(cdir, owner.mine(cdir))
    t = time.time()
    ts.append(ts.stamp_path(lane, "b-run"), t - 60, "stamping", head="1" * 40, pid=7, answer="a.json", launched=t - 60,
              report="r.md", **{"try": 1})
    parked = ts.stamp_path(lane, "b/parked")
    for k in (1, 2):
        ts.append(parked, t - 50 + k, "stamping", head="2" * 40, pid=8, answer=f"b{k}.json", launched=t, report="r.md",
                  **{"try": k})
        ts.append(parked, t - 40 + k, "stamp-died", head="2" * 40, why="no answer")
    ts.append(parked, t - 30, "parked", head="2" * 40, why="2 stamps started and none left it stamped", tries=2)
    done = ts.stamp_path(lane, "b-done")
    ts.append(done, t - 20, "stamping", head="3" * 40, pid=9, answer="c.json", launched=t, report="r.md", **{"try": 1})
    ts.append(done, t - 10, "stamped-by-lane", head="3" * 40, verdict="WRITTEN")
    said: list[str] = []
    expect.equal("`status` exits 0", tl.status(cdir, said.append), 0)
    expect.equal("it names each stamp running and each one parked, with its try and the park's reason; a stamp that "
                 "stamped is not named",
                 [line for line in said if "stamp of" in line],
                 [f"  stamp of b-run at {'1' * 12}: STAMPING (try 1 of {tl.STAMP_TRIES})",
                  f"  stamp of b/parked at {'2' * 12}: PARKED (try 2 of {tl.STAMP_TRIES}): 2 stamps started and none "
                  "left it stamped"])


def case_240_a_round_is_the_events_that_carry_one_tip(expect):
    """DESIGN-landing-pipeline.md section 5.2: every event of a stamp journal carries its round's head, the branch tip's
    whole sha; the events that carry one sha fold into one `Stamp`, and an event naming another sha starts the next
    round, with its own tries."""
    lane = Path(scratch_dir("train-lane-rounds-"))
    path = ts.stamp_path(lane, "b")
    old, new = "a1" * 20, "b2" * 20
    for k in (1, 2):
        ts.append(path, 100.0 + 10 * k, "stamping", head=old, pid=7, answer=f"a{k}.json", launched=100.0, report="r.md",
                  **{"try": k})
        ts.append(path, 105.0 + 10 * k, "stamp-died", head=old, why="no answer")
    ts.append(path, 130.0, "parked", head=old, why="2 stamps started and none left it stamped", tries=2)
    ts.append(path, 131.0, "notified", head=old, key="parked")
    first = ts.fold_stamp("b", ts.read(path))
    expect.equal("one round's events fold into one Stamp: its sha, both its tries, PARKED and its account told",
                 (first.head, first.tries, first.phase, first.notified), (old, 2, ts.PARKED, {"parked"}))
    ts.append(path, 200.0, "stamping", head=new, pid=8, answer="b1.json", launched=200.0, report="r.md", **{"try": 1})
    ts.append(path, 210.0, "stamped-by-lane", head=new, verdict="WRITTEN")
    second = ts.fold_stamp("b", ts.read(path))
    expect.equal("an event naming another whole sha starts the next round: the fold is that round alone, with its own "
                 "try, phase and notices",
                 (second.head, second.tries, second.phase, second.parked, second.notified, second.entered),
                 (new, 1, ts.STAMPED, None, set(), 210.0))


def case_241_a_round_parked_on_a_retired_answer_is_reopened_and_decided_by_one_stamp(expect):
    """DESIGN-landing-pipeline.md section 5.2: a round the lane parked on a red no path explained, before the stamp's
    base control (`stamp-unattributed`, train_state.RETIRED, then `parked` and its notice), folds REOPENED: no phase, so
    the survey lists the branch READY and the lane owes its stamp, its one stamp counted. The next acting tick starts
    the round's second stamp, its answer file numbered after the retired one's, and that stamp decides it: here the base
    control stamps it, and it rides a train; no second park and no second notice."""
    w = World([], unstamped=["b"], stamps={"b": [BASE_STAMPED]})
    lane = tl.lane_dir(w.cdir, w.account)
    head = w.unstamped[0].tip
    path = ts.stamp_path(lane, "b")
    path.parent.mkdir(parents=True, exist_ok=True)
    retired = lane / ts.STAMPS / f"{ts.stamp_slug('b')}-{head[:12]}-1.json"
    events = [("stamping", {"pid": 7, "answer": str(retired), "launched": 1.0, "report": "r.md", "try": 1}),
              ("stamp-unattributed", {"verdict": "UNATTRIBUTED", "reds": ["=== GATE AUDITS: RED — WORK REGISTER ==="],
                                      "why": "not stamped: the red is not shown to be the branch's"}),
              ("parked", {"why": "the red is not shown to be the branch's", "tries": 1}), ("notified", {"key": "parked"})]
    path.write_text("".join(json.dumps({"seq": i, "at": "2026-12-14T00:00:00Z", "t": float(i), "event": e, "head": head,
                                        **f}) + "\n" for i, (e, f) in enumerate(events, start=1)),
                    encoding="utf-8", newline="\n")
    st = ts.stamps(lane)["b"]
    expect.equal("folded reopened: no phase and no park, its one stamp counted; its next act START, a stamp the lane owes",
                 (st.phase, st.parked, st.tries, tl.stamp_next(st), tl.stamps_owed(lane, w.unstamped)),
                 ("", None, 1, "START", {"b"}))
    _run_ticks(w)
    expect.equal("one stamp, the round's second, decides it: stamped by the base's stamp and carried, nobody told again",
                 (_stamp_events(w, "b")[4:], [r["try"] for r in w.stamps.values()], [m for _, m in w.built], w.notes),
                 (["stamping", "stamped-by-lane"], [2], [["b"]], []))
    expect("the second stamp's answer file is its own, never the retired one's",
           [a for a in w.stamps] == [str(lane / ts.STAMPS / f"{ts.stamp_slug('b')}-{head[:12]}-2.json")], list(w.stamps))


def case_245_the_stamp_journal_holds_the_tips_whole_sha_never_the_reports_spelling(expect):
    """DESIGN-landing-pipeline.md section 5.2: a READY report may spell its HEAD in 9 characters; the round's head is
    the branch tip's whole sha, which lane_import.readiness proved the report's HEAD names. Every event of the stamp journal
    and the stamp's request carry the tip; its answer file and the RED heading carry the tip's first 12 characters."""
    w = World([], stamps={"b": ["RED"]})
    tip = "9f3c2a71b" * 4 + "abcd"                                         # a whole sha; the report writes its first 9
    rep = _report(w.d, 1, "a", "PB1", "READY", "b", tip[:9], stamped=False)
    os.utime(rep.path, (w.t - 30 * 86400, w.t - 30 * 86400))
    w.unstamped.append(train.Ready("b", rep, tip, "operator"))
    expect.equal("the report spells its HEAD in 9 characters and is READY with no stamp at it",
                 (len(tip), rep.head, lane_import.unstamped(rep)), (40, tip[:9], True))
    w.step(3)
    lane = tl.lane_dir(w.cdir, w.account)
    events = ts.read(ts.stamp_path(lane, "b"))
    expect.equal("every event of the round carries the tip's whole sha, and so does the fold",
                 ([e["event"] for e in events], {e["head"] for e in events}, ts.stamps(lane)["b"].head),
                 (["stamping", "stamp-red", "marked"], {tip}, tip))
    expect.equal("the stamp's request names the tip, its answer file the tip's first 12 characters",
                 [(req["head"], Path(answer).name) for answer, req in w.stamps.items()],
                 [(tip, f"{ts.stamp_slug('b')}-{tip[:12]}-1.json")])
    expect.equal("the RED heading names the tip's first 12 characters", w.sections.get("b"),
                 f"{reports.STAMP_RED} at {tip[:12]}")


def _stamp_kept_off(off: dict, off_word: str, on_word: str) -> tuple[list[str], list[tuple[str, object, object]]]:
    """THE STAMP OF A BRANCH THE SURVEY KEEPS OFF THE LANE'S LISTS (`offered`, the one test of `ready` and
    `unstamped`): with the landing tick's survey reading the branch as `off` (`off_word`), an unstamped READY branch gets
    no stamp, said once in the tick however many of its steps read the list; the first tick after the survey reads it
    READY again (`on_word`) starts the stamp. A stamp that answers RED while the branch is off leaves the round RED and
    unmarked, and the first tick after it is on again turns the report SPLIT under the stamp's heading. The reports, the
    branch, its tip and the survey are real; the stamp, its answer and the mark are planted. -> (the lines of the tick
    that kept it off, the four readings as (what, got, want) for the case to expect)."""
    import coord  # noqa: PLC0415
    import dataclasses  # noqa: PLC0415
    b = off["name"]               # the real reader reads a branch name of two characters or more (reports.BRANCH_FIELD)
    d = scratch_dir("train-lane-held-stamp-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n"})
    repo.git("branch", b)
    tip = repo.git("rev-parse", b)
    cdir = d / "coord"
    rdir = coord.reports_dir(str(cdir))
    rdir.mkdir(parents=True)
    _report(rdir, 1, "a", "PB1", "READY", b, tip, stamped=False, account="mythos")
    survey = land_lane.survey_path(cdir)
    survey.parent.mkdir(parents=True, exist_ok=True)
    released = {"name": b, "state": "READY", "why": "READY with no ready-check at its HEAD"}
    lane = tl.lane_dir(cdir, "mythos")
    started: list[dict] = []
    marks: list[tuple[str, str]] = []

    def stamp(req: dict, answer: Path) -> int:
        started.append(req)
        return 9000 + len(started)

    def tick(row: dict) -> list[str]:
        """One tick of the stamp steps over the real effects, the survey reading `row`, and the planner's own read of
        the list after them (`lone_partners`) -> the lines that said the branch rides nothing."""
        coord.write_json(survey, {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "rows": [row]})
        said: list[str] = []
        red = {"verdict": "RED", "reds": ["=== GATE AUDITS: RED — POINTS RECORD 85 ==="], "worktree": "wt",
               "findings": [], "fell": []}
        fx = dataclasses.replace(tl.real_effects(cdir, repo.path, said.append), stamp=stamp,
                                 stamp_answer=lambda st: ("DONE", red),
                                 mark=lambda branch, heading, why: marks.append((branch, heading)),
                                 notify=lambda subject, body: None)
        for step in tl.STAMP_STEPS.values():
            step(lane, fx, said.append)
        fx.unstamped()
        return [s for s in said if "rides no train" in s]

    def journal() -> list[str]:
        return [e["event"] for e in ts.read(ts.stamp_path(lane, b))]

    saved = train.REPO
    train.REPO = repo.path
    try:
        said_off = tick(off)
        readings = [(f"{off_word}: no stamp is started, and why is said once in the tick that read the list twice",
                     (len(said_off), list(started), journal()), (1, [], []))]
        readings.append((f"{on_word}: the next tick starts the branch's stamp at its tip",
                         (tick(released), [(r["branch"], r["head"], r["try"]) for r in started], journal()),
                         ([], [(b, tip, 1)], ["stamping"])))
        readings.append((f"{off_word} again while the stamp answers RED: read back, the round RED and unmarked, "
                         "nothing turned", (tick(off), journal(), list(marks)), (said_off, ["stamping", "stamp-red"], [])))
        readings.append((f"{on_word}: the round's red turns the report SPLIT under the stamp's heading, journaled "
                         "`marked`", (tick(released), journal(), list(marks)),
                         ([], ["stamping", "stamp-red", "marked"], [(b, reports.stamp_red_heading(tip))])))
    finally:
        train.REPO = saved
    return said_off, readings


def case_250_a_branch_the_survey_holds_gets_no_stamp_until_its_hold_is_released(expect):
    """DESIGN-landing-pipeline.md sections 5.2 and 7.5: a stamp is a starter, so the real `unstamped` effect asks the
    survey through `offered`, as the real `ready` does: a branch the survey reads HELD (`_stamp_kept_off`)."""
    holds = {"name": "b-held", "state": "HELD", "why": "HELD by c: both carry PB1, and c's evidence ranks higher"}
    said, readings = _stamp_kept_off(holds, "held", "released")
    for what, got, want in readings:
        expect.equal(what, got, want)
    expect.equal("the line names the hold", said, [f"train lane: b-held: rides no train: {holds['why']}"])


def case_252_a_branch_a_hand_integration_carries_gets_no_stamp_until_the_integration_is_abandoned(expect):
    """DESIGN-landing-pipeline.md sections 5.2 and 6.2: a READY branch a hand integration carries rides no train, so a
    stamp of it is a heavy run for nothing. `offered`, the one test of both lists, keeps it off the stamp list while
    the survey reads it carried (IN FLIGHT); once the integration is abandoned the survey reads it READY and it is
    stamped, and a stamp that answered RED while it was carried turns it back then (`_stamp_kept_off`). A landed
    integration leaves it LANDED, never listed again."""
    carried = {"name": "b-part", "state": "IN FLIGHT", "carrier": "integration-all",
               "why": "contained in integration-all (a hand integration, DECISION), which lands it; idle 4.0 h"}
    said, readings = _stamp_kept_off(carried, "carried", "abandoned")
    for what, got, want in readings:
        expect.equal(what, got, want)
    expect.equal("the line is the row's own evidence", said, [f"train lane: b-part: rides no train: {carried['why']}"])


def case_253_an_abandoned_branch_ready_at_its_tip_is_offered_no_train_and_no_stamp(expect):
    """DESIGN-landing-pipeline.md sections 5.2 and 7.5: the lane offers a train or a stamp only to a branch the landing
    lane's survey reads READY (`offered`, the one test of both lists). A branch the landing lane's record abandons
    (land_lane.step_held, once the branch that held it landed) reads DECISION in the survey whatever its report says
    (prune_worktrees.hold_rows), so READY at its tip it is in neither list: stamped, no train; unstamped, no stamp; each
    said once in the tick with its row's own evidence, however many times the tick reads the lists. CONTROL: the same
    branches read READY are each in its list. The reports, the branches and their tips are real; the rows are planted
    as the survey writes them."""
    import coord  # noqa: PLC0415
    d = scratch_dir("train-lane-abandoned-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n"})
    cdir = d / "coord"
    rdir = coord.reports_dir(str(cdir))
    rdir.mkdir(parents=True)
    branches = {"b-gone-stamped": True, "b-gone-unstamped": False}
    for i, (b, stamped) in enumerate(branches.items(), start=1):
        repo.git("checkout", "-q", "-b", b, "main")
        repo.commit(f"{b} works", {f"src/B{i}.cs": f"b{i}\n"})
        _report(rdir, 1, "ab"[i - 1], f"PB{i}", "READY", b, repo.git("rev-parse", "HEAD"), stamped=stamped,
                account="mythos")
    repo.git("checkout", "-q", "main")
    survey = land_lane.survey_path(cdir)
    survey.parent.mkdir(parents=True, exist_ok=True)

    def lists(state: str, why: str) -> tuple[list[str], list[str], list[str]]:
        """Both lists of one tick's real effects, each read twice, with every branch's row reading `state` -> (the
        `ready` branches, the `unstamped` ones, the lines that said a branch rides nothing)."""
        rows = [{"name": b, "state": state, "why": why.format(b=b)} for b in branches]
        coord.write_json(survey, {"at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "rows": rows})
        said: list[str] = []
        fx = tl.real_effects(cdir, repo.path, said.append)
        got = ([r.branch for r in fx.ready()], [r.branch for r in fx.unstamped()])
        fx.ready(), fx.unstamped()
        return *got, [s for s in said if "rides no train" in s]

    gone = ("ABANDONED (land-lane/abandoned/{b}.md): `prune_worktrees.py --apply --abandon {b}` removes it; {b}: "
            "READY at its tip")
    saved = train.REPO
    train.REPO = repo.path
    try:
        abandoned = lists("DECISION", gone)
        control = lists("READY", "{b}: READY, waits for a train")
    finally:
        train.REPO = saved
    expect.equal("abandoned: the stamped branch rides no train, the unstamped one gets no stamp, and each is said once "
                 "with its row's evidence", abandoned,
                 ([], [], [f"train lane: {b}: rides no train: {gone.format(b=b)}" for b in branches]))
    expect.equal("CONTROL: read READY, the stamped branch is offered a train and the unstamped one a stamp, nothing said",
                 control, (["b-gone-stamped"], ["b-gone-unstamped"], []))


def case_254_a_branch_a_reported_carrier_carries_gets_no_stamp_until_the_carrier_carries_it_no_more(expect):
    """DESIGN-landing-pipeline.md sections 5.2 and 7.4: a READY branch the survey reads carried is its carrier's,
    whoever the carrier is. A branch a report names (here a successor that merged it, WAITING FOR REVIEW) lands it as a
    hand integration does, so `offered` keeps it off both lists the same way, saying the row's own why; once the survey
    reads it READY again it is stamped (`_stamp_kept_off`). A filter of a hand integration's parts alone starts its
    stamp in the first tick."""
    carried = {"name": "b-pred", "state": "IN FLIGHT", "carrier": "b-succ",
               "why": "contained in b-succ (WAITING FOR REVIEW), which lands it; idle 2.0 h"}
    said, readings = _stamp_kept_off(carried, "carried", "carried no more")
    for what, got, want in readings:
        expect.equal(what, got, want)
    expect.equal("the line is the row's own why, which names the carrier", said,
                 [f"train lane: b-pred: rides no train: {carried['why']}"])


def case_255_a_ready_written_again_at_the_head_the_stamp_found_red_is_stamped_again(expect):
    """DESIGN-landing-pipeline.md sections 5.2 and 7.4: the stamp's RED is a turn-back, and its finisher job's close
    writes READY at the tip even when the finisher pushed nothing. That READY, at the head whose red the lane marked, is
    stamped again (the round's second try), never left unstamped; a second RED there parks the round, its account told
    once, with no second mark."""
    w = World([], unstamped=["b"], stamps={"b": ["RED", "RED"]})
    w.step(3)
    expect.equal("the stamp's RED turns the report SPLIT under its heading, once",
                 (_stamp_events(w, "b"), w.marked), (["stamping", "stamp-red", "marked"], ["b"]))
    w.gone.discard("b")                  # the turn-back's job closed DONE with nothing pushed: READY at the same head
    w.step(5)
    lane = tl.lane_dir(w.cdir, w.account)
    expect.equal("READY again at that head: the second stamp is started; RED again, the round is PARKED and its "
                 "account told once, the report marked once",
                 (_stamp_events(w, "b"), len(w.stamps), w.marked, w.notes),
                 (["stamping", "stamp-red", "marked", "stamping", "stamp-red", "parked", "notified"], 2, ["b"],
                  ["Train lane: the READY stamp of b PARKED"]))
    expect("the park names the stamp's reds", "POINTS RECORD 85" in str((ts.stamps(lane)["b"].parked or {}).get("why")),
           ts.stamps(lane)["b"].parked)


def case_260_the_real_mark_of_a_stamp_red_turns_the_report_back_under_its_heading(expect):
    """DESIGN-landing-pipeline.md section 7.4: the stamp's heading is the fifth turn-back (`reports.is_turn_back`), so
    the real `mark` effect (train.mark_red, `turn_split`) writes it and raises nothing; the report reads TURNED BACK by
    its heading, and a second mark at the same head is an ensure."""
    import coord  # noqa: PLC0415
    d = scratch_dir("train-lane-stamp-mark-")
    cdir = d / "coord"
    rdir = coord.reports_dir(str(cdir))
    rdir.mkdir(parents=True)
    head = "5" * 40
    rep = _report(rdir, 1, "a", "PB1", "READY", "b-red", head, stamped=False, account="mythos")
    fx = tl.real_effects(cdir, d / "repo", lambda line: None)
    heading = f"## Ready stamp RED at {head[:12]}"      # section 5.2's spelling, the one `ensure_stamp` writes
    why = "The train lane's READY stamp (`ready.py stamp`) ran and is not GREEN: === GATE AUDITS: RED — X ==="
    fx.mark("b-red", heading, why)
    text = rep.path.read_text(encoding="utf-8")
    marked = reports.parse_report(rep.path)
    expect.equal("the report is SPLIT under the stamp's heading, its section the stamp's words; the heading is a "
                 "turn-back", (marked.status, marked.turned_back, marked.turn_backs, f"\n{heading}\n{why}\n" in text,
                               reports.is_turn_back(heading)), ("SPLIT", heading, 1, True, True))
    fx.mark("b-red", heading, why)
    expect.equal("marked again at the same head: the report is left as it is", rep.path.read_text(encoding="utf-8"),
                 text)
    resembling = ("## Ready stamp RED", "## Ready stamp RED at 5555", f"{heading} again")
    expect.equal("the stamp writes that heading; one that only resembles it is none: no head, a short head, words "
                 "after it", (reports.stamp_red_heading(head), [reports.is_turn_back(h) for h in resembling]),
                 (heading, [False, False, False]))


# ── the verb `step` and the tick lock (DESIGN-landing-pipeline.md section 9.3) ──────────────────────────────────────
#: The landing ticks the driver's `steps.jsonl` recorded holding the tick lock: one let go 85 s into a wait, one held it
#: past any wait (`None`: it never lets go).
RECORDED_UNDER = ("land_lane.py tick (pid 484948, 2026-12-12 08:27:14Z)", 85.0)
RECORDED_PAST = ("land_lane.py tick (pid 175508, 2026-12-10 10:00:41Z)", None)


def _lock_clock(holder, release_after: float | None, as_it_lets_go=lambda: None):
    """The clock and the sleep a tick lock's wait runs on (`land_lane.take_tick_lock`), so no case sleeps: each sleep moves
    the clock, and the planted `holder` lets go once the clock reaches `release_after` seconds (None: it keeps the lock
    past any wait), after `as_it_lets_go()` has run."""
    now = [0.0]

    def sleep(s: float) -> None:
        now[0] += s
        if release_after is not None and now[0] >= release_after:
            as_it_lets_go()
            holder.release()
    return (lambda: now[0]), sleep


@contextlib.contextmanager
def _hand_run():
    """The environment of a verb run by hand: without the landing driver's `COBOL_LANE_ACTOR` mark, which a gate the driver
    started carries into the self-tests it runs (`lane_health.hand_event` journals nothing under it)."""
    with mock.patch.dict(os.environ):
        os.environ.pop(lane_health.ACTOR_ENV, None)
        yield


def _hand_lines(cdir: Path) -> list[dict]:
    """The lines of `landing/hand.jsonl` under the coordination directory."""
    path = cdir / lane_health.HAND
    return [json.loads(x) for x in path.read_text(encoding="utf-8").splitlines()] if path.exists() else []


def _tick_lock(cdir: Path) -> Path:
    return land_lane.lane_dir(cdir) / land_lane.TICK_LOCK


def _held_by(cdir: Path) -> str | None:
    """The label of whoever holds the landing lane's tick lock now, or None when it is free (a probe takes it and lets go)."""
    probe = ExclusiveLock.try_take(_tick_lock(cdir), "probe")
    if probe is None:
        return ExclusiveLock.holder(_tick_lock(cdir))
    probe.release()
    return None


def case_270_the_verb_step_steps_inside_the_landing_lanes_tick_lock(expect):
    """Section 9.3: `train_lane.py step` by hand takes the landing lane's tick lock, the lock every tick steps this lane
    inside (one writer of a journal at a time, section 7.1), steps while it holds it, and lets it go when the step ends."""
    cdir = Path(scratch_dir("train-lane-verb-"))
    seen: list[tuple[Path, str | None]] = []
    with contextlib.redirect_stdout(io.StringIO()):
        with mock.patch.object(tl, "real_step", lambda c, repo, say: seen.append((c, _held_by(c)))):
            rc = tl.main(["--coord", str(cdir), "step"])
    expect.equal("the verb steps once over the coordination directory and exits 0", (rc, [c for c, _ in seen]), (0, [cdir]))
    held = [h for _, h in seen]
    expect("while it steps the verb holds the tick lock, under its own label",
           len(held) == 1 and (held[0] or "").startswith(f"train_lane.py step (pid {os.getpid()}, "), held)
    expect("it lets the lock go when the step has ended", _held_by(cdir) is None)


def case_271_a_lock_held_past_the_bound_is_named_and_nothing_is_written(expect):
    """Section 9.3: a step that finds the tick lock held waits the bound and then does nothing: it says how long it waited
    and who held the lock, exits 1, and writes no journal, record or event. The holder is the landing tick the driver
    recorded holding the lock past the bound."""
    label, release_after = RECORDED_PAST
    cdir = Path(scratch_dir("train-lane-verb-"))
    holder = ExclusiveLock.try_take(_tick_lock(cdir), label)
    clock, sleep = _lock_clock(holder, release_after)
    calls: list[str] = []
    said: list[str] = []
    try:
        with mock.patch.object(tl, "real_step", lambda c, repo, say: calls.append("stepped")):
            rc = tl.hand_step(cdir, Path("repo"), said.append, clock=clock, sleep=sleep)
        held_after = ExclusiveLock.holder(_tick_lock(cdir))
    finally:
        holder.release()
    bound = f"{land_lane.TICK_LOCK_WAIT_S:.0f}"
    expect.equal("it steps nothing, exits 1, and says who held the lock and how long it waited",
                 (rc, calls, said),
                 (1, [], [f"train lane: a tick is already running ({label}); waited {bound} s, past the {bound} s bound: "
                          "nothing done"]))
    expect.equal("it wrote nothing: the coordination directory holds the lock file and no journal, hold or event",
                 sorted(p.relative_to(cdir).as_posix() for p in cdir.rglob("*") if p.is_file()),
                 [f"{land_lane.lane_dir(cdir).name}/{land_lane.TICK_LOCK}"])
    expect("the holder keeps its lock and its label", held_after == label, held_after)


def case_272_a_holder_that_lets_go_inside_the_bound_is_waited_for(expect):
    """Section 9.3: a step waits for a holder that lets go inside the bound, says who it waited for, then steps inside the
    lock it took. The holder is the landing tick the driver recorded letting go 85 s into a wait."""
    label, release_after = RECORDED_UNDER
    cdir = Path(scratch_dir("train-lane-verb-"))
    holder = ExclusiveLock.try_take(_tick_lock(cdir), label)
    clock, sleep = _lock_clock(holder, release_after)
    held: list[str | None] = []
    said: list[str] = []
    try:
        with mock.patch.object(tl, "real_step", lambda c, repo, say: held.append(_held_by(c))):
            rc = tl.hand_step(cdir, Path("repo"), said.append, clock=clock, sleep=sleep)
    finally:
        holder.release()
    expect("the bound is longer than the holder's hold", release_after < land_lane.TICK_LOCK_WAIT_S)
    expect.equal("it exits 0 and says it waited the holder's 85 s", (rc, said),
                 (0, [f"train lane: waited 85 s for the tick lock ({label})"]))
    expect("it stepped once, holding the lock under its own label",
           len(held) == 1 and (held[0] or "").startswith(f"train_lane.py step (pid {os.getpid()}, "), held)
    expect("it lets the lock go when the step has ended", _held_by(cdir) is None)


def case_273_two_steps_at_once_launch_one_gate(expect):
    """THE REPLAY: two `train_lane.py step` at once over one coordination directory, the second begun at the instant the
    first is about to start the train's gate. The second finds the tick lock held and, its wait set to zero, ends 1 doing
    nothing: the train's journal holds ONE `gate-launched` and the lane started one gate. With no lock the second finds
    no gate launched, starts one of its own, and the first starts another: two gates for one train."""
    w = World(["b-a", "b-b"], age_min=0)
    second: list[int] = []
    begun: list[bool] = []

    def planted(cdir, repo, say):
        fx = w.effects()
        launch = fx.launch

        def launch_as_the_second_begins(wt, log, lease):
            if not begun:
                begun.append(True)
                second.append(tl.main(["--coord", str(w.cdir), "step"]))
            return launch(wt, log, lease)
        tl.step(cdir, dataclasses.replace(fx, launch=launch_as_the_second_begins), say)
    out = io.StringIO()
    with _hand_run(), contextlib.redirect_stdout(out):
        with mock.patch.object(tl, "real_step", planted), mock.patch.object(land_lane, "TICK_LOCK_WAIT_S", 0.0):
            first = tl.main(["--coord", str(w.cdir), "step"])
    expect.equal("the first step exits 0 and the second, begun inside it, exits 1", (first, second), (0, [1]))
    st = w.open()
    events = w.events(st.train) if st else []
    expect.equal("the train's journal holds one `gate-launched`, after its plan, lease and build", events,
                 ["planned", "leased", "built", "gate-launched"])
    expect.equal("one gate was started for the train", len(w.launched), 1)
    expect("the second says it found a tick running, who held the lock, and that it did nothing",
           f"train lane: a tick is already running (train_lane.py step (pid {os.getpid()}, " in out.getvalue()
           and "past the 0 s bound: nothing done" in out.getvalue(), out.getvalue())
    expect("both steps have let the lock go", _held_by(w.cdir) is None)
    expect.equal("the first step journaled one hand event, and the refused second none",
                 [r["command"] for r in _hand_lines(w.cdir)], ["train_lane.py step"])


def case_274_status_reads_a_hold_and_removes_none(expect):
    """`status` takes no tick lock because it writes nothing: an expired hold stays for the planner's read (`held`, run
    inside the lock) to remove, so a hold the lane writes in between is never removed from under it. A hold in force is
    told."""
    cdir = Path(scratch_dir("train-lane-hold-"))
    lane = tl.lane_dir(cdir, owner.mine(cdir))
    lane.mkdir(parents=True, exist_ok=True)
    t = time.time()
    tl.hold(lane, t - 5, "planted: a build failed")
    said: list[str] = []
    expect.equal("`status` exits 0", tl.status(cdir, said.append), 0)
    expect("it tells no hold and leaves the expired one in place", (lane / tl.HOLD).is_file()
           and not any("held until" in line for line in said), said)
    expect("the planner's read finds none and removes it", tl.held(lane, t) is None and not (lane / tl.HOLD).exists())
    tl.hold(lane, t + 600, "planted: a build failed")
    said.clear()
    tl.status(cdir, said.append)
    expect("a hold in force is told, and `status` leaves it", (lane / tl.HOLD).is_file()
           and any("held until" in line and "planted: a build failed" in line for line in said), said)


def case_275_drift_every_caller_of_the_lanes_step_holds_the_tick_lock(expect):
    """Section 9.3: the one writer of a train journal is a taker of the landing lane's tick lock. `real_step` takes no
    lock, so each caller of it is a function that holds one: the landing tick's `step_trains` (called inside `tick`'s
    lock) and the verb's `hand_step`. A new caller fails here until it takes the lock the same way."""
    callers: set[tuple[str, str]] = set()
    for path in sorted(ORCH.glob("*.py")):
        for fn in ast.walk(ast.parse(path.read_text(encoding="utf-8"))):
            if not isinstance(fn, (ast.FunctionDef, ast.AsyncFunctionDef)):
                continue
            for node in ast.walk(fn):
                own = path.name == "train_lane.py" and isinstance(node, ast.Name) and node.id == "real_step"
                other = (isinstance(node, ast.Attribute) and node.attr == "real_step"
                         and getattr(node.value, "id", None) == "train_lane")
                if own or other:
                    callers.add((path.name, fn.name))
    expect.equal("the callers of the train lane's `real_step` are the landing tick's step and the verb's",
                 sorted(callers), [("land_lane.py", "step_trains"), ("train_lane.py", "hand_step")])
    verb = inspect.getsource(tl.hand_step)
    expect("the verb takes the lock by the one mechanism, before it steps",
           "land_lane.take_tick_lock(" in verb and verb.index("take_tick_lock(") < verb.index("real_step("), verb)
    expect("it reads the tick's stops by the tick's own reader before it takes the lock and again inside it, and journals "
           "its hand event by the one writer of every hand verb's line after the second read, before the step",
           verb.count("land_lane.stop_reason(") == 1 and verb.count("if stopped():") == 2
           and "lane_health.hand_event(" in verb and verb.index("if stopped():") < verb.index("take_tick_lock(")
           < verb.rindex("if stopped():") < verb.index("lane_health.hand_event(") < verb.index("real_step("), verb)
    tick_src = inspect.getsource(land_lane.tick)
    expect("the landing tick takes it the same way and steps the trains inside it",
           "take_tick_lock(" in tick_src and tick_src.index("take_tick_lock(") < tick_src.index("with lock:")
           < tick_src.index("step_trains("), tick_src)
    expect("`main` runs the verb `step` through `hand_step` and steps nothing itself",
           "hand_step" in _calls(tl.main) and not {"real_step", "step"} & _calls(tl.main), _calls(tl.main))


def case_276_a_step_that_acts_journals_one_hand_event_and_a_refused_one_none(expect):
    """Section 10: a lane verb run by hand appends one `hand` event to `landing/hand.jsonl`, by `lane_health.hand_event`, the
    writer of every hand verb's line. A step that acts is one line, in the shape of another hand verb's; a step the lock
    refuses, or a stop, is none."""
    with _hand_run():
        cdir = Path(scratch_dir("train-lane-hand-"))
        with contextlib.redirect_stdout(io.StringIO()):
            with mock.patch.object(tl, "real_step", lambda c, repo, say: None):
                rc = tl.main(["--coord", str(cdir), "step"])
        other = Path(scratch_dir("train-lane-hand-"))
        lane_health.hand_event(other, "land_lane.py rearm b")
        rows = _hand_lines(cdir)
        expect.equal("one step that acts is one line, with the keys of another hand verb's line",
                     (rc, [r["command"] for r in rows], [sorted(r) for r in rows], [r["pid"] for r in rows]),
                     (0, ["train_lane.py step"], [sorted(_hand_lines(other)[0])], [os.getpid()]))
        label, release_after = RECORDED_PAST
        held = Path(scratch_dir("train-lane-hand-"))
        holder = ExclusiveLock.try_take(_tick_lock(held), label)
        clock, sleep = _lock_clock(holder, release_after)
        try:
            rc_held = tl.hand_step(held, Path("repo"), lambda _m: None, clock=clock, sleep=sleep)
        finally:
            holder.release()
        expect("a step the lock refuses journals none", rc_held == 1 and not (held / lane_health.HAND).exists())
        stopped = Path(scratch_dir("train-lane-hand-"))
        stop = tl.coord.global_stop(str(stopped))
        stop.parent.mkdir(parents=True)
        stop.write_text("stop\n", encoding="utf-8", newline="\n")
        with contextlib.redirect_stdout(io.StringIO()):
            rc_stopped = tl.main(["--coord", str(stopped), "step"])
        expect("a step a stop refuses journals none", rc_stopped == 1 and not (stopped / lane_health.HAND).exists())


def case_277_a_stop_stops_the_step_before_the_lock_and_inside_it(expect):
    """Section 9.3: a step by hand obeys the stops a tick does, read by the tick's own reader (`land_lane.stop_reason`):
    one that stands is said with its file and the step ends 1, having taken no lock and written nothing; one written while
    the step waits for the lock stops it once it holds it, and the lock is let go."""
    with _hand_run():
        for what, where in (("the owner's global stop", lambda c: tl.coord.global_stop(str(c))),
                            ("the queue's HALT", lambda c: land_lane.lane_dir(c) / tl.coord.LAND_HALT)):
            cdir = Path(scratch_dir("train-lane-stop-"))
            stop = where(cdir)
            stop.parent.mkdir(parents=True, exist_ok=True)
            stop.write_text("stop\n", encoding="utf-8", newline="\n")
            calls: list[str] = []
            said: list[str] = []
            with mock.patch.object(tl, "real_step", lambda c, repo, say: calls.append("stepped")):
                rc = tl.hand_step(cdir, Path("repo"), said.append)
            expect(f"{what} stands: the step ends 1, says the stop and its file, and steps nothing",
                   rc == 1 and calls == [] and len(said) == 1 and str(stop) in said[0] and "nothing done" in said[0],
                   f"{rc} {calls} {said}")
            expect(f"it took no lock and wrote nothing: {what}'s file is all the directory holds",
                   sorted(p.relative_to(cdir).as_posix() for p in cdir.rglob("*") if p.is_file())
                   == [stop.relative_to(cdir).as_posix()])
        label, release_after = RECORDED_UNDER
        cdir = Path(scratch_dir("train-lane-stop-"))
        stop = tl.coord.global_stop(str(cdir))
        holder = ExclusiveLock.try_take(_tick_lock(cdir), label)

        def written_as_the_holder_lets_go() -> None:
            stop.parent.mkdir(parents=True, exist_ok=True)
            stop.write_text("stop\n", encoding="utf-8", newline="\n")
        clock, sleep = _lock_clock(holder, release_after, written_as_the_holder_lets_go)
        calls = []
        said = []
        try:
            with mock.patch.object(tl, "real_step", lambda c, repo, say: calls.append("stepped")):
                rc = tl.hand_step(cdir, Path("repo"), said.append, clock=clock, sleep=sleep)
        finally:
            holder.release()
        expect("a stop written while the step waited for the lock stops it inside the lock: it waited, took the lock, found "
               "the stop, stepped nothing, and says so",
               rc == 1 and calls == [] and f"train lane: waited 85 s for the tick lock ({label})" in said
               and any(str(stop) in m and "nothing done" in m for m in said), f"{rc} {calls} {said}")
        expect("it journaled no hand event and let the lock go", not (cdir / lane_health.HAND).exists() and _held_by(cdir) is None)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
