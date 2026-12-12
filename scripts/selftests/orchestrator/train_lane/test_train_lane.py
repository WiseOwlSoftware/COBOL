#!/usr/bin/env python3
"""Cases of train_lane.py: the loop's train cycle over planted effects (plan, build, the one gate, release
on GREEN, the bisection of a RED train down to its red member, a gate with no verdict, the hold), the train files it
writes through train.py (a live train carries its members, a shelved one none, a red member's report turns SPLIT), the
landing lane's tick stepping it, and the drift test: every command a loop refusal, wait or train report tells an operator
to run is started by a function of this lane that `step` reaches.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/train_lane/test_train_lane.py"""
from __future__ import annotations

import ast
import inspect
import os
import re
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

tl = selftest_cases.subject(__file__)   # scripts/orchestrator/train_lane.py
import land_lane  # noqa: E402
import owner  # noqa: E402
import reports  # noqa: E402
import train  # noqa: E402

ORCH = Path(tl.__file__).resolve().parent

#: Every planted report is account lane `operator`'s, and so is the reading account.
ACCOUNTS = owner.Accounts("operator", (), {}.get)


def _report(d: Path, wave: int, letter: str, lead: str, status: str, branch: str, head: str) -> reports.Report:
    p = d / f"w{wave}{letter}-{lead}-report.md"
    p.write_text(f"{status}\n# {lead}\n**Status:** {status} · **branch:** `{branch}` · **HEAD:** `{head}` · **account:** `operator`\n\n## Rule\nx\n",
                 encoding="utf-8", newline="\n")
    rep = reports.parse_report(p)
    assert rep is not None
    return rep


class World:
    """Planted effects: READY branches, a gate pool, a gate whose verdict is RED exactly when it holds a red member."""

    def __init__(self, names: list[str], red: set[str] = frozenset(), n: int = 20, docs: frozenset[str] = frozenset(), age_min: float = 30 * 24 * 60,
                 account: str = "operator", cdir: Path | None = None):
        self.d = scratch_dir("train-lane-")
        self.account = account
        self.cdir = cdir if cdir is not None else self.d / "coord"
        self.cdir.mkdir(exist_ok=True)
        self.t = time.time()
        self.readies = []
        for i, b in enumerate(names):
            rep = _report(self.d, 1, chr(ord("a") + i), f"PB{i + 1}", "READY", b, f"{i + 1}" * 12)
            # the report's age is set on the lane's own clock: a shifted clock (the clock proof) moves both
            os.utime(rep.path, (self.t - age_min * 60, self.t - age_min * 60))
            self.readies.append(train.Ready(b, rep, f"{i + 1}" * 12, "operator"))
        self.red, self.n, self.docs = set(red), n, set(docs)
        self.gone: set[str] = set()          # carried by a released train, marked red, or moved on
        self.built: list[tuple[str, list[str]]] = []
        self.launched: list[str] = []
        self.released: list[str] = []
        self.shelved: list[str] = []
        self.marked: list[str] = []
        self.records: list[tuple] = []
        self.built_records: list[tuple] = []
        self.notes: list[str] = []
        self.said: list[str] = []
        self.verdicts: list[str] = []        # planted outcomes, consumed first; then RED/GREEN by membership
        self.refuse_release = False
        self.hangs: list[dict] = []          # the `hung` records a HUNG gate's record carries
        self.members: dict[str, list[str]] = {}

    def effects(self) -> "tl.Effects":
        def build(members, tid):
            self.built.append((tid, [m.branch for m in members]))
            self.members[tid] = [m.branch for m in members]
            return {"branch": f"train-{tid}", "worktree": str(self.d / tid), "head": "c0ffee" + tid, "base": "base",
                    "merged": list(members), "dropped": {}}

        def outcome(g, now):
            if self.verdicts:
                return self.verdicts.pop(0), "planted"
            return ("RED", "run 1: RED") if set(g["members"]) & self.red else ("GREEN", "run 1: GREEN")

        def release(tid):
            if self.refuse_release:
                raise SystemExit("NOT RELEASED: no gate run covers the tip")
            self.released.append(tid)
            self.gone |= set(self.members[tid])
            return f"w1t{len(self.released)}-PB1-report.md"

        def mark_red(branch, why):
            self.marked.append(branch)
            self.gone.add(branch)

        return tl.Effects(
            ready=lambda: [r for r in self.readies if r.branch not in self.gone],
            size=lambda: (self.n, "planted"), docs_only=lambda r: r.branch in self.docs, build=build,
            launch=lambda wt, log: self.launched.append(wt) or 4242, outcome=outcome, release=release,
            shelve=lambda tid, why: self.shelved.append(tid), mark_red=mark_red,
            record=lambda tid, **f: self.records.append((tid, f["outcome"], f["bisect_gates"])),
            record_built=lambda tid, n, merged, dropped: self.built_records.append((tid, n, len(merged))),
            notify=lambda subject, body: self.notes.append(subject), hang=lambda g: list(self.hangs), account=self.account,
            now=lambda: self.t)

    def step(self, k: int = 1) -> None:
        for _ in range(k):
            tl.step(self.cdir, self.effects(), self.said.append)

    def run_out(self, cap: int = 12) -> int:
        """Steps until no train is in flight (at most `cap`); -> the steps taken after the first."""
        self.step()
        k = 0
        while tl.read_cycle(self.cdir, self.account) is not None and k < cap:
            self.step()
            k += 1
        return k


def case_010_nothing_ready_plans_nothing(expect):
    w = World([])
    w.step()
    expect.equal("no READY branch: no train, no gate, no cycle, nothing said",
                 (w.built, w.launched, tl.read_cycle(w.cdir, w.account), w.said), ([], [], None, []))


def case_020_one_young_ready_branch_waits_for_a_second(expect):
    w = World(["b-a"], age_min=5)
    w.step()
    expect.equal("one READY branch, the oldest report young: no train, no cycle", (w.built, tl.read_cycle(w.cdir, w.account)), ([], None))
    expect("the wait is said, naming the lone-branch bound", any("wait for a second branch" in s for s in w.said), w.said)


def case_030_two_ready_branches_form_a_train_and_start_its_one_gate(expect):
    w = World(["b-a", "b-b"], age_min=0)
    w.step()
    c = tl.read_cycle(w.cdir, w.account)
    expect.equal("two READY branches: the train is built of both, recorded with the N in force, and ONE gate started",
                 (len(w.built), w.built[0][1], w.built_records[0][1:], len(w.launched)), (1, ["b-a", "b-b"], (20, 2), 1))
    expect.equal("the cycle holds the train and its gate at the built head", (c["members"], c["gate"]["head"].startswith("c0ffee"),
                                                                              c["gate"]["tries"], c["bisect"]), (["b-a", "b-b"], True, 1, None))
    w.verdicts = ["RUNNING"]
    w.step()
    expect.equal("while its gate runs, a step changes nothing", (len(w.built), len(w.launched), tl.read_cycle(w.cdir, w.account) == c), (1, 1, True))


def case_040_a_lone_branch_goes_once_it_has_waited_the_bound(expect):
    rules = tl.coord.rules()["train"]
    lone, docs = rules["lone_wait_min"], rules["docs_lone_wait_min"]
    w = World(["b-a"], age_min=lone - 1)
    w.step()
    expect.equal("one minute inside train.lone_wait_min: it waits", len(w.built), 0)
    w = World(["b-a"], age_min=lone + 1)
    w.step()
    expect.equal("past train.lone_wait_min: the lone branch goes, and the why names the bound",
                 (len(w.built), "lone_wait_min" in tl.read_cycle(w.cdir, w.account)["why"]), (1, True))
    w = World(["b-a"], age_min=24 * 60 * 30)
    w.step()
    expect.equal("a branch that has waited a month goes: no wait is unbounded", len(w.built), 1)
    expect("the docs-only bound is longer than the code bound, both finite", 0 < lone < docs, (lone, docs))


def case_045_a_full_train_builds_at_once(expect):
    w = World(["b-a", "b-b", "b-c"], n=3, age_min=0)
    w.step()
    expect.equal("N READY branches fill the train", (len(w.built), "fill N=3" in tl.read_cycle(w.cdir, w.account)["why"]), (1, True))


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


def case_050_a_green_train_is_released_and_recorded(expect):
    w = World(["b-a", "b-b", "b-c"])
    steps = w.run_out()
    tid = w.built[0][0]
    expect.equal("GREEN: released (the review and landing lanes take it), recorded green with no bisect gate, the cycle ends",
                 (steps, w.released, w.records, w.shelved, w.marked, tl.read_cycle(w.cdir, w.account)), (1, [tid], [(tid, "green", 0)], [], [], None))


def case_059_the_other_accounts_driver_never_steps_a_red_train(expect):
    """A train carries only its own account's branches, and its state is that account's (`lane_dir`): the other account's
    driver, stepping the same coordination directory, reads no train in flight and never shelves, bisects or records the
    RED train, so its owner's driver still bisects it down to the red member."""
    mine = World(["m-a", "m-b"], red={"m-a"}, n=2, account="mythos")
    mine.step()
    tid = mine.built[0][0]
    before = tl.read_cycle(mine.cdir, "mythos")
    other = World([], account="operator", cdir=mine.cdir)
    other.step(3)
    expect.equal("the other account's driver plans nothing, launches nothing, shelves, marks and records nothing, and leaves the "
                 "RED train's cycle as it was",
                 (other.built, other.launched, other.shelved, other.marked, other.records, tl.read_cycle(mine.cdir, "operator"),
                  tl.read_cycle(mine.cdir, "mythos") == before),
                 ([], [], [], [], [], None, True))
    mine.run_out()
    expect.equal("the owner's driver bisects its RED train down to the red member, which turns SPLIT",
                 (mine.marked, [r[:2] for r in mine.records], tl.read_cycle(mine.cdir, "mythos")), (["m-a"], [(tid, "red")], None))


def case_060_a_red_train_is_bisected_to_its_red_member(expect):
    w = World(["b-a", "b-b", "b-c", "b-d"], red={"b-c"})
    w.run_out()
    tid = w.built[0][0]
    expect.equal("the RED train is shelved, its first half gated as subset b1 (GREEN: released, its members land), then [b-c] "
                 "as b2 (RED: shelved), and the search ends on b-c",
                 (w.built, w.released, w.shelved),
                 ([(tid, ["b-a", "b-b", "b-c", "b-d"]), (f"{tid}-b1", ["b-a", "b-b"]), (f"{tid}-b2", ["b-c"])],
                  [f"{tid}-b1"], [tid, f"{tid}-b2"]))
    expect.equal("the red member's report turns SPLIT (its finisher), the account is told, and the train is recorded red with its "
                 "two bisect gates; the cycle ends, so b-d rides the next train",
                 (w.marked, len(w.notes), w.records, tl.read_cycle(w.cdir, w.account), [r.branch for r in w.effects().ready()]),
                 (["b-c"], 1, [(tid, "red", 2)], None, ["b-d"]))
    w.step()
    expect.equal("the next step builds the next train from what is left", w.built[-1][1], ["b-d"])
    one = World(["b-solo"], red={"b-solo"})
    one.run_out()
    expect.equal("a red train of one is its own red member, with no bisect gate",
                 (one.marked, one.records[0][1:], len(one.built)), (["b-solo"], ("red", 0), 1))


def case_070_a_gate_with_no_verdict_is_regated_once_then_the_lane_holds(expect):
    w = World(["b-a"])
    w.verdicts = ["NONE", "NONE"]
    w.run_out()
    expect.equal("no verdict: gated again once; the second time the report is shelved, the account told, nothing recorded",
                 (len(w.launched), w.shelved, len(w.notes), w.records, w.released, tl.read_cycle(w.cdir, w.account)),
                 (2, [w.built[0][0]], 1, [], [], None))
    w.step()
    expect.equal("the hold: no train is planned while it lasts, and that is said", (len(w.built), any("held until" in s for s in w.said)),
                 (1, True))
    w.t += tl.HOLD_MIN * 60 + 1
    w.step()
    expect.equal("past the hold the lane plans again, with no operator step", len(w.built), 2)


def case_075_a_bisection_subset_with_no_verdict_keeps_the_trains_red(expect):
    w = World(["b-a", "b-b"], red={"b-b"})
    w.step(2)                             # build and gate; the train's own gate reads RED (b-b is in it): the bisection starts
    w.verdicts = ["NONE", "NONE"]         # the first subset tells nothing, twice
    w.run_out()
    expect.equal("the train already gated RED: giving up on its subset records it red with the bisection's gate (PB6398 R1-1)",
                 [r[1] for r in w.records], ["red"])


HANG = {"name": "Unit", "tests": ["WiseOwl.Cobol.Tests.Unit.MessagingPeerTests.AReceive_GetsTheMessage"],
        "modules": ["WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Tests.Unit"],
        "paths": ["src/WiseOwl.Cobol.Runtime/", "tests/WiseOwl.Cobol.Tests.Unit/", "tests/_shared/"]}


def case_076_a_red_no_subset_reproduces_names_nobody(expect):
    w = World(["b-a", "b-b"])
    w.verdicts = ["RED"]                  # the train's own gate is red; every subset gate then passes
    w.run_out()
    tid = w.built[0][0]
    expect.equal("the train RED, [b-a] GREEN, and [b-b], left by elimination, gated alone GREEN: NOT REPRODUCED, nobody "
                 "marked, both subsets released (their members land), the account told, recorded red with 2 gates "
                 "(kb/Work PB6487 addendum 2026-11-29)",
                 (w.marked, w.released, len(w.notes), "did not reproduce" in w.notes[0], w.records, tl.read_cycle(w.cdir, w.account)),
                 ([], [f"{tid}-b1", f"{tid}-b2"], 1, True, [(tid, "red", 2)], None))


def case_077_a_hang_is_bisected_whatever_code_its_stacks_name(expect):
    # b-a's compiler change makes a program that blocks in the runtime, so the
    # stacks name only src/WiseOwl.Cobol.Runtime/ and the test assembly; the stacks never clear a member
    w = World(["b-a", "b-b"])
    w.hangs = [HANG]
    w.verdicts = ["HUNG", "HUNG"]         # the train hangs, and so does [b-a] alone
    w.run_out()
    tid = w.built[0][0]
    expect.equal("the train's hang is a sample: [b-a] is gated, hangs again, and is the red member; b-b rides on",
                 (w.built, w.marked, w.shelved, w.records, [r.branch for r in w.effects().ready()]),
                 ([(tid, ["b-a", "b-b"]), (f"{tid}-b1", ["b-a"])], ["b-a"], [tid, f"{tid}-b1"], [(tid, "red", 1)], ["b-b"]))
    expect("the step names the hung test", any("HUNG" in s and "MessagingPeerTests" in s for s in w.said), w.said)
    w.step()
    expect.equal("the next train is built at once (no hold) from what is left", w.built[-1][1], ["b-b"])


def case_078_a_hang_that_does_not_come_back_blames_nobody(expect):
    w = World(["b-solo"])
    w.hangs = [HANG]
    w.verdicts = ["HUNG"]                 # the train of one hangs once (a main defect that hangs now and then)
    w.run_out()
    tid = w.built[0][0]
    expect.equal("a train of one that hung is gated again alone; GREEN there: released (it lands), NOT REPRODUCED, nobody "
                 "marked, the account told, recorded red with that one gate",
                 (w.built[1:], w.released, w.marked, len(w.notes), w.records, tl.read_cycle(w.cdir, w.account)),
                 ([(f"{tid}-b1", ["b-solo"])], [f"{tid}-b1"], [], 1, [(tid, "red", 1)], None))


def case_079_a_hang_whose_stacks_name_no_code_is_bisected_too(expect):
    w = World(["b-a"], red={"b-a"})
    w.hangs = [{"name": "Unit", "tests": [], "modules": [], "paths": []}]
    w.verdicts = ["HUNG"]
    w.run_out()
    expect.equal("a hang whose stacks name no code (no stack tool, an awaited test) is searched the same way: its member "
                 "alone RED names it",
                 (w.marked, [r[1:] for r in w.records]), (["b-a"], [("red", 1)]))


def case_080_a_release_the_gate_record_refuses_is_no_verdict(expect):
    w = World(["b-a"])
    w.refuse_release = True
    w.step(2)
    expect.equal("GREEN read but the release refused it: the train is gated again, nothing released or recorded",
                 (len(w.launched), w.released, w.records), (2, [], []))


def case_090_a_bisection_whose_member_moved_on_ends_without_naming_a_red_branch(expect):
    w = World(["b-a", "b-b", "b-c"], red={"b-c"})
    w.step()
    w.gone.add("b-a")        # its implementer resumed: no READY branch any more
    w.run_out()
    expect.equal("the bisection ends, recorded red, no member marked: the rest ride the next train",
                 (w.marked, [r[1] for r in w.records], tl.read_cycle(w.cdir, w.account), len(w.built)), ([], ["red"], None, 1))


def case_100_live_trains_carry_members_until_shelved_and_a_red_member_turns_split(expect):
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
                 train.live_trains(rdir, tips.get, lambda br: False), {"b-a": "T1", "b-b": "T1"})
    expect.equal("a landed train branch, or a gone one, carries nothing",
                 (train.live_trains(rdir, tips.get, lambda br: True), train.live_trains(rdir, {}.get, lambda br: False)), ({}, {}))
    reps = reports.load_reports(rdir)
    ready, refused = train.ready_branches(reps, tips.get, lambda br: False, train.live_trains(rdir, tips.get, lambda br: False), accounts=ACCOUNTS)
    expect.equal("a carried branch is no READY branch, named with its train",
                 ([r.branch for r in ready], refused.get("b-a", "")[:22]), ([], "carried by train T1: i"))
    expect.equal("the solo refusal does not count a carried branch as waiting",
                 train.waiting_ready(reps, tips.get, lambda br: False, carried={"b-a": "T1", "b-b": "T1"}, accounts=ACCOUNTS), [])
    out = train.shelve(rdir / name, "run 3: RED [Unit]")
    expect.equal("a shelved train is <name>.red, carries its gate's RED, and carries no member",
                 (out.name, "RED: run 3: RED [Unit]" in out.read_text(encoding="utf-8"), (rdir / name).exists(),
                  train.live_trains(rdir, tips.get, lambda br: False)), ("w1t1-PB1-report.md.red", True, False, {}))
    train.mark_red(a, "the bisection ended here")
    again = reports.parse_report(a.path)
    expect.equal("the red member's report is SPLIT (the wave planner's finisher), with the evidence, and no longer READY",
                 (again.status, again.ready, again.branch, "## Train gate RED\nthe bisection ended here" in a.path.read_text(encoding="utf-8")),
                 ("SPLIT", False, "b-a", True))
    try:
        train.mark_red(again, "twice")
        refused_twice = False
    except SystemExit:
        refused_twice = True
    expect("a report that no longer says READY is refused, never rewritten", refused_twice)


def case_105_the_gate_outcome_is_read_from_this_launch_s_own_record(expect):
    import json
    d = scratch_dir("train-lane-outcome-")
    wt = ScratchRepo.init(d / "wt")
    wt.commit("base", {"a.txt": "a\n"})
    head = wt.git("rev-parse", "HEAD")
    root = d / "wt" / "TestResults" / "build-local"
    now = time.time()

    def run(n: int, at: float, verdict: str) -> None:
        r = root / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(at))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} ===",
                                                    "head": head}), encoding="utf-8", newline="\n")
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
    run(3, now - 5, "GREEN — 72000 passed")
    expect.equal("this launch's newest record decides: GREEN", tl.gate_outcome(g, now)[0], "GREEN")
    run(4, now - 2, "HUNG — Unit HUNG: N.T.M; … (kb/Work PB6487)")
    expect.equal("this launch's HUNG record is HUNG, its own verdict class (kb/Work PB6487)", tl.gate_outcome(g, now)[0], "HUNG")
    expect.equal("a record of another head is not this train's",
                 tl.gate_outcome({**g, "head": "0" * 40, "launched": now - tl.START_GRACE_S - 60}, now)[0], "NONE")


def case_106_a_green_from_a_second_observation_waits_for_its_defect(expect):
    """THE RELEASE RULE OF A SECOND OBSERVATION (DESIGN-landing-pipeline.md section 3.1): a GREEN whose record observed and passed a case an
    earlier gate of the tree could not observe is released only once an open kb/Work defect names it in `flaky_cases`;
    a NOT RUN [unobserved] is no verdict, so the lane gates the same tree again (`no_verdict`)."""
    import json
    d = scratch_dir("train-lane-flaky-")
    wt = ScratchRepo.init(d / "wt")
    wt.commit("base", {"a.txt": "a\n"})
    head = wt.git("rev-parse", "HEAD")
    root = d / "wt" / "TestResults" / "build-local"
    now = time.time()

    def run(n: int, at: float, verdict: str, **more) -> None:
        r = root / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(at))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": verdict, "line": f"=== BUILD-LOCAL GATE: {verdict} ===",
                                                    "head": head, **more}), encoding="utf-8", newline="\n")
    g = {"worktree": str(d / "wt"), "head": head, "launched": now - 30, "pid": None}
    run(1, now - 20, "NOT RUN [unobserved] — UNOBSERVED: 1 case(s)", unobserved={"RepoDrift": ["N.Flaky.A"]})
    expect.equal("a NOT RUN [unobserved] is no verdict about the train: the lane gates the same tree again",
                 tl.gate_outcome(g, now)[0], "NONE")
    run(2, now - 10, "GREEN — 72000 passed", observed_again={"RepoDrift": ["N.Flaky.A"]})
    state, detail = tl.gate_outcome(g, now)
    expect("a GREEN that observed the case only the second time is HELD, naming the case and what releases it",
           state == "RUNNING" and "release HELD" in detail and "N.Flaky.A" in detail and "flaky_cases" in detail, detail)
    note = d / "wt" / "kb" / "Work" / "PB9999.md"
    note.parent.mkdir(parents=True)
    frontmatter = "---\nid: PB9999\nkind: defect\nstatus: {}\nflaky_cases: [\"N.Flaky.A\"]\n---\n# PB9999\n"
    note.write_text(frontmatter.format("open"), encoding="utf-8", newline="\n")
    expect.equal("an open defect naming the case in `flaky_cases` releases it: GREEN", tl.gate_outcome(g, now)[0], "GREEN")
    note.write_text(frontmatter.format("landed"), encoding="utf-8", newline="\n")
    expect.equal("a landed defect no longer stands for the case: HELD again", tl.gate_outcome(g, now)[0], "RUNNING")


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
    (cdir / "STOP").write_text("", encoding="utf-8", newline="\n")
    land_lane.tick(cdir, d, survey=survey, say=said.append, trains=lambda c, r, s: calls.append(c))
    expect.equal("under a stop the train lane is not stepped (a running gate finishes)", calls, [cdir])


def _calls(fn) -> set[str]:
    return {n.func.id for n in ast.walk(ast.parse(inspect.getsource(fn).lstrip())) if isinstance(n, ast.Call) and isinstance(n.func, ast.Name)}


def case_120_drift_every_command_a_loop_refusal_names_is_started_by_the_loop(expect):
    train_src = (ORCH / "train.py").read_text(encoding="utf-8")
    texts = [train.solo_refusal("worktree-x", ["worktree-y"], False, None, False), train.GATE_PLACEHOLDER,
             *land_lane.WAITS.values(), *[ln for ln in train_src.splitlines() if "gate it ONCE" in ln or "train.py release" in ln]]
    named = {m.group(0) for t in texts for m in re.finditer(r"train\.py [a-z]+|build-local\.ps1", t)}
    expect("the messages name the commands the old loop never ran (the gate and the release)",
           {"build-local.ps1", "train.py release"} <= named, sorted(named))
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
    expect("the loop's own effects run the commands: the gate, the release, the record",
           all(k in real for k in ("build-local.ps1 -Priority BelowNormal", "launch=launch_detached_gate",
                                   "train.release_train(", "train.record_outcome(", "train.build(")))
    tick_src = inspect.getsource(land_lane.tick)
    expect("the landing lane's tick steps the train lane after its stops and before its landings",
           tick_src.index("if why:") < tick_src.index("step_trains(") < tick_src.index("candidates("))
    expect("its step is the train lane's real one, which runs `step`",
           "train_lane.real_step" in inspect.getsource(land_lane.step_trains) and "step" in _calls(tl.real_step))
    import landing_driver  # noqa: PLC0415  (the one runner of the landing lane's tick)
    land_step = dict(landing_driver.cycle_steps(Path("c"), Path("r"), []))["land"]
    expect("the landing driver's `land` step ticks the landing lane, so the train lane steps within its cycle",
           Path(land_step[1]).name == "land_lane.py" and "tick" in land_step)


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
