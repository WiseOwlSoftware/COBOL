#!/usr/bin/env python3
"""Cases of ready.py stamp (DESIGN-landing-pipeline.md sections 5.1 and 5.2): two GREEN verdicts at the report's clean HEAD write one `ready-check` line
that the fold reads (lane_import.ready), a later stamp replaces it; a red check, a run that printed no verdict, a dirty tree, a head
that is not the report's, or a report that is not READY writes nothing; a commit after the stamp leaves the report
unstamped; a worktree whose only change is the harness's own settings file is clean. The train lane's form
(`lane_stamp`) runs under the worktree's lease and a gate slot, in the report's own worktree or else in the lane's
stamp worktree, waits for a lease another holder keeps, answers with the red audits' findings, and is read back by its
answer file and its process (`answer`, `launch`). A red is RED (the report turned back) where a red audit's finding
names a path the branch changes; any other red is run again, alone, at the branch's merge base (THE BASE CONTROL): the
recorded POINTS RECORD 85 red passes there and is turned back naming its control, the recorded census pin fails there
too and the report is stamped by the base's stamp, a self-test the base has no file of is the branch's, a control
that did not judge refuses, is started again and parked, seven branches and one red they all share are stamped on one
control kept by its base, and a round main's lane parked on a red it did not decide is reopened and decided by one
stamp. The audits a red stopped are run at the head by name before the control. A check that did not judge the head
(the recorded preflight's NOT RUN [host-exhausted], a run that printed no verdict line) stamps nothing and turns
nothing back: the stamp is REFUSED, the train lane's round starts it again and then parks it, its account told once,
the report READY throughout; a red beside it names it after the red line. The checks are planted runners and the holds
a planted Host (its control planted, or the probe's own observation where the base has no file of a check), so no
gate, preflight, lease or slot of the machine runs.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/ready/test_ready.py"""
from __future__ import annotations

import dataclasses
import json
import pathlib
import subprocess
import sys

from pipeline import capacity
import selftest_cases
from pipeline import worktree_lease
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's reading of a report)

rd = selftest_cases.subject(__file__)   # scripts/orchestrator/ready.py

AUDITS_GREEN = "...\n=== GATE AUDITS: GREEN - 41 audit(s) ===\n"
PREFLIGHT_GREEN = "preflight: ...\n=== PREFLIGHT: GREEN - 812 class(es) of 6 target(s) passed (the declared ones) ===\n"


#: What main holds in every world: the harness's own settings file is tracked, as in the repository. The work file
#: has the name of a file of the repository's own root, and the fixture's git reads it in the scratch repository.
MAIN = {"README.md": "r\n", ".claude/settings.local.json": "{}\n"}


def _main(repo) -> None:
    """main's one commit, MAIN, each file added whatever an ignore rule of the host says (the repository tracks the
    harness's settings file, which a host's own ignore file may name), and origin/main naming it."""
    repo.write(MAIN)
    repo.git("add", "-f", *MAIN)
    repo.git("commit", "-q", "-m", "main")
    repo.git("update-ref", "refs/remotes/origin/main", "HEAD")


def _write_report(report: pathlib.Path, status: str, branch: str, worktree, head: str, lead: str) -> None:
    report.write_text(f"# {status}\n\n**Status:** {status}\n**branch:** `{branch}` · **worktree:** `{worktree}`\n"
                      f"**base:** `{'0' * 12}` · **HEAD:** `{head[:12]}`\n\n## {lead}\n\nbody\n", encoding="utf-8",
                      newline="\n")


def _world(name: str, status: str = "READY", worktree=None, files=None):
    """A worktree whose head the report names, one commit (writing `files`, default `a.txt`) past main, which
    origin/main names, and the report (naming `worktree` in place of the repository's path)."""
    isolate()
    root = scratch_dir(f"ready-{name}-")
    repo = ScratchRepo.init(root / "worktrees" / "w9990a")
    _main(repo)
    repo.commit("work", files or {"a.txt": "a\n"})
    report = root / "w9990a-PB9990-report.md"
    _write_report(report, status, "w9990a-x", worktree or repo.path, repo.git("rev-parse", "HEAD"), "PB9990")
    return repo, report


def _branches(name: str, changes: dict[str, dict[str, str]]):
    """READY reports of several branches of one repository, each in its own worktree one commit past main, which
    origin/main names (`changes`: {branch: the files its commit writes}) -> (the repository, the root its reports and
    worktrees are in, [(each report, its tip)])."""
    isolate()
    root = scratch_dir(f"ready-{name}-")
    repo = ScratchRepo.init(root / "main")
    _main(repo)
    out = []
    for i, (branch, files) in enumerate(changes.items(), start=1):
        out.append(_branch(repo, root, i, branch, files))
    return repo, root, out


def _branch(repo, root: pathlib.Path, i: int, branch: str, files: dict[str, str]) -> tuple[pathlib.Path, str]:
    """The `i`th branch of `_branches`: its worktree, its commit and its READY report -> (the report, its tip)."""
    wt = repo.worktree(root / "worktrees" / branch, branch=branch, start="main")
    wt.commit(f"{branch} works", files)
    tip = wt.git("rev-parse", "HEAD")
    report = root / f"w1{chr(96 + i)}-PB{i}-report.md"
    _write_report(report, "READY", branch, wt.path, tip, f"PB{i}")
    return report, tip


def _runner(audits: str = AUDITS_GREEN, preflight: str = PREFLIGHT_GREEN, ran=None):
    def run(wt, argv):
        if ran is not None:
            ran.append((wt, tuple(argv)))
        return audits if "--audits-only" in argv else preflight
    return run


def case_a_two_greens_stamp_the_head(expect):
    repo, report = _world("green")
    ran = []
    line = rd.stamp(report, runner=_runner(ran=ran), say=lambda s: None)
    head = repo.git("rev-parse", "HEAD")
    expect.equal("the stamp line", line, f"**ready-check:** `{head[:12]}` · audits GREEN · preflight GREEN (812 classes)")
    expect("both checks ran, in the report's worktree",
           [a for _, a in ran] == [("scripts/gate.py", "--audits-only"), ("scripts/preflight.py",)]
           and all(w == repo.path for w, _ in ran), ran)
    r = rd.reports.parse_report(report)
    expect("the fold reads it READY at its HEAD (lane_import.ready), and the status is still READY", lane_import.ready(r) and r.status == "READY", r)
    lines = report.read_text(encoding="utf-8").splitlines()
    expect("it sits right under the status line", lines[3].startswith("**ready-check:**"), lines)
    rd.stamp(report, runner=_runner(preflight=PREFLIGHT_GREEN.replace("812", "813")), say=lambda s: None)
    text = report.read_text(encoding="utf-8")
    expect("a second stamp replaces the first", text.count("**ready-check:**") == 1 and "(813 classes)" in text, text)


def case_b_a_red_or_missing_verdict_writes_nothing(expect):
    for name, runner in (("red-audits", _runner(audits="=== GATE AUDITS: RED - work.py check ===\n")),
                         ("red-preflight", _runner(preflight="=== PREFLIGHT: RED - 1 of 9 class(es) red: X ===\n")),
                         ("died", _runner(preflight="Traceback (most recent call last):\n"))):
        repo, report = _world(name)
        before = report.read_text(encoding="utf-8")
        try:
            rd.stamp(report, runner=runner, say=lambda s: None)
            expect(f"{name}: refused", False)
        except rd.Refused as e:
            expect(f"{name}: refused, naming the red", "not stamped" in str(e), str(e))
        expect(f"{name}: the report is unchanged", report.read_text(encoding="utf-8") == before)


def case_c_only_a_clean_committed_ready_head_is_stamped(expect):
    repo, report = _world("dirty")
    (repo.path / "b.txt").write_text("uncommitted\n", encoding="utf-8", newline="\n")
    ran = []
    try:
        rd.stamp(report, runner=_runner(ran=ran), say=lambda s: None)
        expect("a dirty tree is refused", False)
    except rd.Refused as e:
        expect("a dirty tree is refused before any check runs", "not clean" in str(e) and not ran, str(e))

    repo, report = _world("moved")
    repo.commit("after the report", {"c.txt": "c\n"})
    try:
        rd.stamp(report, runner=_runner(), say=lambda s: None)
        expect("a head that is not the report's is refused", False)
    except rd.Refused as e:
        expect("a head that is not the report's is refused", "is not the worktree's head" in str(e), str(e))

    repo, report = _world("split", status="SPLIT")
    try:
        rd.stamp(report, runner=_runner(), say=lambda s: None)
        expect("a SPLIT report is refused", False)
    except rd.Refused as e:
        expect("a SPLIT report is refused", "not READY" in str(e), str(e))


def case_d_a_commit_after_the_stamp_unstamps_the_report(expect):
    repo, report = _world("later")
    rd.stamp(report, runner=_runner(), say=lambda s: None)
    repo.commit("after the stamp", {"d.txt": "d\n"})
    text = report.read_text(encoding="utf-8").replace(
        rd.reports.parse_report(report).head, repo.git("rev-parse", "HEAD")[:12], 1)
    report.write_text(text, encoding="utf-8", newline="\n")
    r = rd.reports.parse_report(report)
    expect("the report's new HEAD is not the stamp's: unstamped",
           not lane_import.ready(r) and r.ready_check is not None, r)


def case_e_the_tree_moving_during_the_checks_writes_nothing(expect):
    repo, report = _world("racing")

    def runner(wt, argv):
        if "--audits-only" not in argv:
            (repo.path / "late.txt").write_text("written while the preflight ran\n", encoding="utf-8", newline="\n")
        return AUDITS_GREEN if "--audits-only" in argv else PREFLIGHT_GREEN
    before = report.read_text(encoding="utf-8")
    try:
        rd.stamp(report, runner=runner, say=lambda s: None)
        expect("a tree that changed while the checks ran is refused", False)
    except rd.Refused as e:
        expect("a tree that changed while the checks ran is refused", "changed while" in str(e), str(e))
    expect("and the report is unchanged", report.read_text(encoding="utf-8") == before)


# ── the train lane's form ──────────────────────────────────────────────────────────────────────────────────────────
#: The audits of a member whose tree generate.py refuses, as the record
#: E:\COBOL-coord\logs\train-lane-20261213T013219Z-b1-gate1.log printed them (lines 893-898, the audits of the subset gate
#: that held worktree-wf_b67b516c-edd-5), closed by the verdict line `gate.py --audits-only` prints for a red run, its
#: figures the same log's: its lane, its base, its 43 audits and the red audit's seconds.
RECORDED_AUDITS_RED = (
    "--- audit WORK REGISTER (31.8s) ---\n"
    "✓ 6081 work items, all well-formed\n"
    "--- audit POINTS RECORD 85 (32.0s) ---\n"
    "=== CONFORMANCE SUITE: RED — 1 refusal(s) over 11992 test(s) ===\n"
    "=== POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` and fix it first ===\n"
    "=== POINTS RECORD 85: RED (see above) ===\n"
    "=== GATE AUDITS: RED — POINTS RECORD 85 — the gate's 43 audit(s) (full lane, base cb55149c0a0d) in 32.0s; "
    "fix it before READY: the train's gate would be RED on it ===\n")


#: A Host's control that observes for real (probe.observe, every process in no slot): a check the base has no file of
#: is answered ABSENT with nothing run.
OBSERVED = "observed"


class _Host:
    """A planted Host. Each take of a worktree answers from `takes` ({path: [answer, ...]}, then "ok": "ok" a lease,
    "none" no linked worktree, any other word a live lock of that kind that refuses the take); every hold, run, control
    and wait is logged in order. `control`: each check's planted answer at the base ({check: answer}; a check not
    planted is UNOBSERVED), or OBSERVED for the probe's own observation. `on_sleep` and `on_slot` act while the stamp
    waits (an implementer stamping, a report moving)."""

    def __init__(self, repo, runner=None, takes=None, on_sleep=None, on_slot=None, control=None):
        self.repo, self.runner = repo, runner or _runner()
        self.takes = {str(k): list(v) for k, v in (takes or {}).items()}
        self.kinds: dict[str, str] = {}
        self.log: list[tuple] = []
        self.on_sleep, self.on_slot = on_sleep, on_slot
        self.answers = control if control == OBSERVED else dict(control or {})

    def host(self):
        return rd.Host(take=self.take, release=self.release, lock_kind=lambda wt: self.kinds.get(str(wt)),
                       create=self.create, checkout=self.checkout, slot=self.slot, run=self.run, control=self.control,
                       sleep=self.sleep)

    def control(self, slot, wt, checks):
        self.log.append(("control", str(wt), tuple(checks)))
        if self.answers == OBSERVED:
            import probe  # noqa: PLC0415  (scripts/)
            return probe.observe(wt, list(checks), lambda **kw: kw, lambda line: None)
        got = {c: self.answers.get(c, "UNOBSERVED") for c in checks}
        return got, "planted: " + ", ".join(f"{c} {a}" for c, a in got.items())

    def take(self, wt, holder):
        queue = self.takes.get(str(wt)) or []
        what = queue.pop(0) if queue else "ok"
        self.log.append(("take", str(wt), what))
        if what == "ok":
            return ("lease", str(wt))
        if what == "none":
            return None
        self.kinds[str(wt)] = what
        raise worktree_lease.LeaseHeld(f"{wt} is held by a live {what} lock")

    def release(self, held):
        self.log.append(("release", held[1]))

    def create(self, wt, head):
        self.log.append(("create", str(wt)))
        self.repo.worktree(wt, detach=True, start=head)
        return None

    def checkout(self, wt, head):
        self.log.append(("checkout", str(wt), head))
        self.repo.git("checkout", "-q", "--detach", head, cwd=wt)
        return None

    def slot(self, wt, label, abandon):
        self.log.append(("slot", str(wt)))
        if self.on_slot is not None:
            self.on_slot()
            if abandon():
                self.log.append(("abandoned", str(wt)))
                raise capacity.QueueAbandoned(label)
        log = self.log

        class Slot:
            def release(self):
                log.append(("slot-release", str(wt)))
        return Slot()

    def run(self, slot, wt, argv):
        self.log.append(("run", str(wt), argv[0]))
        return self.runner(wt, argv)

    def sleep(self, seconds):
        self.log.append(("sleep", seconds))
        if self.on_sleep is not None:
            self.on_sleep()


def _lane(name: str, files=None):
    """A READY report, its own worktree (its commit writing `files`, `_world`), and where the lane's stamp worktree goes
    (absent)."""
    repo, report = _world(name, files=files)
    return repo, report, report.parent / "worktrees" / "lane-stamp-operator"


def _checks_in(wt) -> list[tuple]:
    """The log of a slot taken in `wt` with both checks run inside it."""
    return [("slot", wt), ("run", wt, "scripts/gate.py"), ("run", wt, "scripts/preflight.py"), ("slot-release", wt)]


def _control_in(fb: str, base: str, checks: list[str], made: bool) -> list[tuple]:
    """The log of the base control in the lane's stamp worktree `fb` (`made`: created at the base first): leased,
    checked out at the base, then the checks observed alone inside a slot."""
    return [*([("create", fb)] if made else []), ("take", fb, "ok"), ("checkout", fb, base), ("slot", fb),
            ("control", fb, tuple(checks)), ("slot-release", fb), ("release", fb)]


def _controls(report) -> pathlib.Path:
    """The store of the base controls of a world's lane: beside its reports."""
    return report.parent / "controls"


def _lane_stamp(report, fallback, h: "_Host") -> dict:
    """The train lane's form over the planted Host `h`, its controls kept beside the report."""
    return rd.lane_stamp(report, fallback, h.host(), controls=_controls(report), say=lambda s: None)


def _set_status(report, status: str) -> None:
    text = report.read_text(encoding="utf-8").replace("# READY", f"# {status}", 1).replace(
        "**Status:** READY", f"**Status:** {status}", 1)
    report.write_text(text, encoding="utf-8", newline="\n")


def case_f_the_lane_form_stamps_the_own_worktree_under_its_lease_and_a_slot(expect):
    repo, report, fallback = _lane("lane-own")
    h = _Host(repo)
    got = _lane_stamp(report, fallback, h)
    head, own = repo.git("rev-parse", "HEAD"), str(repo.path)
    expect.equal("WRITTEN in the report's own worktree, nothing passed over",
                 (got["verdict"], got["worktree"], got["fell"], got["line"]),
                 (rd.WRITTEN, own, [], f"**ready-check:** `{head[:12]}` · audits GREEN · preflight GREEN (812 classes)"))
    expect.equal("the lease first, then the slot, both checks inside the slot, the slot given back before the lease; "
                 "the lane's stamp worktree is never made", h.log,
                 [("take", own, "ok"), *_checks_in(own), ("release", own)])
    expect("the report is READY for a train: stamped at its HEAD", lane_import.ready(rd.reports.parse_report(report)))
    again = _Host(repo)
    got = _lane_stamp(report, fallback, again)
    expect.equal("a stamped report answers WRITTEN with nothing taken or run",
                 (got["verdict"], got.get("already"), again.log), (rd.WRITTEN, True, []))


def case_g_an_own_worktree_that_cannot_prove_the_head_falls_back_to_the_lanes_stamp_worktree(expect):
    def dirty(repo):
        (repo.path / "b.txt").write_text("uncommitted\n", encoding="utf-8", newline="\n")
        return {}

    def racing(repo):
        def runner(wt, argv):
            if wt == repo.path and "--audits-only" not in argv:
                (repo.path / "late.txt").write_text("written while the preflight ran\n", encoding="utf-8", newline="\n")
            return AUDITS_GREEN if "--audits-only" in argv else PREFLIGHT_GREEN
        return {"runner": runner}

    for name, plant, why, checks_own in (
            ("gone", None, None, False),
            ("dirty", dirty, "the tree is not clean", False),
            ("moved", lambda repo: {"runner": racing(repo)["runner"]}, "the tree changed while the checks ran", True),
            ("agent-lock", lambda repo: {"takes": {repo.path: ["agent"]}}, "held by a live agent lock", False),
            ("unlinked", lambda repo: {"takes": {repo.path: ["none"]}}, "no linked worktree", False)):
        repo, report, fallback = _lane(f"lane-{name}")
        own, fb = str(repo.path), str(fallback)
        if plant is None:   # the report names a worktree that is gone
            gone = report.parent / "worktrees" / "w9990a-gone"
            report.write_text(report.read_text(encoding="utf-8").replace(f"`{own}`", f"`{gone}`"), encoding="utf-8",
                              newline="\n")
            h = _Host(repo)
        else:
            h = _Host(repo, **plant(repo))
        got = _lane_stamp(report, fallback, h)
        head = repo.git("rev-parse", "HEAD")
        expect.equal(f"{name}: WRITTEN in the lane's stamp worktree, made at the report's HEAD",
                     (got["verdict"], got["worktree"], ScratchRepo(fallback).git("rev-parse", "HEAD")),
                     (rd.WRITTEN, fb, head))
        expect(f"{name}: the own worktree is named with why it was passed over",
               (got["fell"] == [] if why is None else
                len(got["fell"]) == 1 and got["fell"][0]["worktree"] == own and why in got["fell"][0]["why"]), got["fell"])
        tail = [("create", fb), ("take", fb, "ok"), ("checkout", fb, head[:12]), *_checks_in(fb), ("release", fb)]
        expect(f"{name}: the lane's stamp worktree is made, leased, checked out at the HEAD, then checked in a slot"
               + ("; the own one's checks ran first" if checks_own else "; no slot was taken for the own one"),
               h.log[-len(tail):] == tail and (any(e[0] == "slot" and e[1] == own for e in h.log) == checks_own), h.log)
        expect(f"{name}: the report is stamped", lane_import.ready(rd.reports.parse_report(report)))


def case_h_a_lease_another_holder_keeps_is_waited_for_and_the_report_is_read_again(expect):
    repo, report, fallback = _lane("lane-wait")
    own = str(repo.path)
    h = _Host(repo, takes={repo.path: ["lease", "lease"]})
    got = _lane_stamp(report, fallback, h)
    expect.equal("an implementer's live lease is waited for, then the stamp runs in its worktree",
                 (got["verdict"], got["worktree"], h.log),
                 (rd.WRITTEN, own, [("take", own, "lease"), ("sleep", rd.LEASE_POLL_S), ("take", own, "lease"),
                                    ("sleep", rd.LEASE_POLL_S), ("take", own, "ok"), *_checks_in(own), ("release", own)]))

    repo, report, fallback = _lane("lane-stamped-meanwhile")
    own, head = str(repo.path), repo.git("rev-parse", "HEAD")
    h = _Host(repo, takes={repo.path: ["lease"]},
              on_sleep=lambda: rd.write_stamp(report, rd.STAMP.format(head=head[:12], classes=9)))
    got = _lane_stamp(report, fallback, h)
    expect.equal("the implementer stamps it while the lane's stamp waits: WRITTEN, nothing run",
                 (got["verdict"], got.get("already"), h.log),
                 (rd.WRITTEN, True, [("take", own, "lease"), ("sleep", rd.LEASE_POLL_S)]))

    repo, report, fallback = _lane("lane-split-meanwhile")
    h = _Host(repo, takes={repo.path: ["lease"]}, on_sleep=lambda: _set_status(report, "SPLIT"))
    got = _lane_stamp(report, fallback, h)
    expect("the report stops being READY while it waits: REFUSED, nothing run",
           got["verdict"] == rd.REFUSED and "does not say READY" in got["why"] and h.log[-1][0] == "sleep", got)

    repo, report, fallback = _lane("lane-abandoned")
    own, head = str(repo.path), repo.git("rev-parse", "HEAD")
    h = _Host(repo, on_slot=lambda: rd.write_stamp(report, rd.STAMP.format(head=head[:12], classes=9)))
    got = _lane_stamp(report, fallback, h)
    expect.equal("stamped while it waits for a slot: the wait is abandoned, the lease given back, nothing run",
                 (got["verdict"], got.get("already"), h.log),
                 (rd.WRITTEN, True, [("take", own, "ok"), ("slot", own), ("abandoned", own), ("release", own)]))


#: A refusal line in the shape generate.py prints it for a case it refuses: the case's path relative to
#: conformance-suite/, which train.names_path reads as the repository's path.
REFUSED_CASE = ("REFUSED cases/7.3.15-FLAG-14/flag14-national-no-picture.cob:4: accept lists every edition from 2023 on: "
                "write {from: 2023}")


def _with_finding(audits: str, block: str, line: str) -> str:
    """`audits` with `line` printed in the block of the audit `block`."""
    head = f"--- audit {block} ("
    at = audits.index("\n", audits.index(head)) + 1
    return audits[:at] + line + "\n" + audits[at:]


#: THE RECORDED CENSUS PIN (scripts/orchestrator/testdata/lane_replay/census-pin-red-on-main-20261212T074209Z.json): the
#: Unit drift case main had moved under, which failed at its train's base (that train's MAIN RED probe), its class.
CENSUS_PIN = "WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families.CilAdmissionCensusDriftTests.EveryFactAdmissionReads_IsPinned"
CENSUS_CLASS = CENSUS_PIN.rsplit(".", 1)[0]
TRX_NS = "http://microsoft.com/schemas/VisualStudio/TeamTest/2010"


def _census_pin_red() -> str:
    """What scripts/preflight.py prints over a Unit preflight host whose trx fails the census pin and passes another case
    of its class: its red case line, then its verdict line. Printed by preflight.py itself, so the lines are the shape
    it prints, never a copy."""
    import preflight  # noqa: PLC0415  (scripts/)
    cases = {CENSUS_PIN: "Failed", f"{CENSUS_CLASS}.EveryFactAdmission_IsListed": "Passed"}

    def host(asm, env, results):
        rows = "".join(f'<UnitTest name="{n}" id="{i}"><TestMethod className="{CENSUS_CLASS}"/></UnitTest>'
                       for i, n in enumerate(cases))
        outcomes = "".join(f'<UnitTestResult testId="{i}" outcome="{o}"/>' for i, o in enumerate(cases.values()))
        (results / f"preflight-{asm}.trx").write_text(
            f'<?xml version="1.0"?><TestRun xmlns="{TRX_NS}"><Results>{outcomes}</Results>'
            f'<TestDefinitions>{rows}</TestDefinitions></TestRun>', encoding="utf-8", newline="\n")
        return 1
    said: list[str] = []
    _, line = preflight.preflight({"Unit": (CENSUS_CLASS,)}, scratch_dir("ready-census-pin-"), host, lambda: True, None,
                                  said.append)
    return "\n".join([*said, line]) + "\n"


def case_i_a_red_no_path_explains_is_decided_at_the_branch_s_merge_base(expect):
    """DESIGN-landing-pipeline.md section 5.2: a red check is the branch's red (RED, its report turned back) when a red
    audit's finding line names a path the branch changes against its merge base with origin/main (train.audit_offenders,
    the attribution a train's audit pre-check makes). Any other red is decided by THE BASE CONTROL: the same check run
    again, alone, at the branch's merge base in the lane's stamp worktree. THE RECORDED RED of the stamp's incident:
    POINTS RECORD 85's block names no path the member changes, and the bisection's gates of the train without the
    member were green on it, so it passes at the base: RED, its control named. THE RECORDED CENSUS PIN fails at the base
    too (its train's MAIN RED): the red is the base's, and the report is stamped by the base's stamp. A
    red self-test the base has no file of is the branch's own."""
    repo, report, fallback = _lane("lane-red")
    own, fb = str(repo.path), str(fallback)
    main = repo.git("rev-parse", "origin/main")
    before = report.read_text(encoding="utf-8")
    check = "audit::POINTS RECORD 85"
    h = _Host(repo, runner=_runner(audits=RECORDED_AUDITS_RED), control={check: "PASS"})
    got = _lane_stamp(report, fallback, h)
    verdict_line = RECORDED_AUDITS_RED.strip().splitlines()[-1]
    expect.equal("the member whose tree generate.py refuses (train 20261213T013219Z), its audit block naming no path, "
                 "POINTS RECORD 85 passing at its merge base: RED with the verdict line, the red audit's findings (read "
                 "by train.parse_audits), the merge base and the control",
                 (got["verdict"], got["reds"], got["findings"], got["merge_base"], got["control"], got["worktree"],
                  got["fell"]),
                 (rd.RED, [verdict_line],
                  ["POINTS RECORD 85: === CONFORMANCE SUITE: RED — 1 refusal(s) over 11992 test(s) ===",
                   "POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` "
                   "and fix it first ==="], main, {check: "PASS"}, own, []))
    expect("its why says the red is the branch's and names the control",
           "the red is the branch's" in got["why"] and f"{check} PASS" in got["why"], got)
    expect.equal("the head's checks in the own worktree, its holds given back; then the lane's stamp worktree made at the "
                 "merge base, leased, checked out there, and the one red check observed alone in a slot of its own; "
                 "nothing written to the report",
                 (h.log, report.read_text(encoding="utf-8") == before),
                 ([("take", own, "ok"), *_checks_in(own), ("release", own), *_control_in(fb, main, [check], True)], True))
    expect.equal("the control's answer is kept by its base and its check", rd.kept(_controls(report), main, check), "PASS")

    case = "conformance-suite/cases/7.3.15-FLAG-14/flag14-national-no-picture.cob"
    repo, report, fallback = _lane("lane-red-own-case", files={case: "       IDENTIFICATION DIVISION.\n"})
    h = _Host(repo, runner=_runner(audits=_with_finding(RECORDED_AUDITS_RED, "POINTS RECORD 85", REFUSED_CASE)))
    got = _lane_stamp(report, fallback, h)
    expect.equal("the same red whose block prints the refusal naming the case the branch adds: RED by its path, the "
                 "finding among the findings and the evidence in its why, and no control runs",
                 (got["verdict"], f"POINTS RECORD 85: {REFUSED_CASE}" in got["findings"], f"names {case}" in got["why"],
                  got["control"], any(e[0] == "control" for e in h.log)),
                 (rd.RED, True, True, {}, False))

    repo, report, fallback = _lane("lane-census-pin")
    head, main = repo.git("rev-parse", "HEAD"), repo.git("rev-parse", "origin/main")
    pin = f"Unit::{CENSUS_PIN}"
    red_preflight = _census_pin_red()
    h = _Host(repo, runner=_runner(preflight=red_preflight), control={pin: "FAIL"})
    got = _lane_stamp(report, fallback, h)
    line = (f"**ready-check:** `{head[:12]}` · audits GREEN · preflight RED · red at its base `{main[:12]}` too: {pin}")
    expect.equal("the recorded census pin red in the preflight, failing at the merge base too (train 20261212T074209Z's "
                 "MAIN RED): WRITTEN by the base's stamp, which names the base and the check, its control in the answer",
                 (got["verdict"], got["line"], got["control"], got["merge_base"]), (rd.WRITTEN, line, {pin: "FAIL"}, main))
    expect.equal("the report is stamped at its HEAD, READY for a train, and the case was observed alone at the base",
                 (lane_import.ready(rd.reports.parse_report(report)), [e for e in h.log if e[0] == "control"]),
                 (True, [("control", str(fallback), (pin,))]))

    test = "scripts/selftests/x/test_new.py"
    red_test = (f"--- audit SELF-TESTS (30.0s) ---\nself-test {test}: RED (exit 1) in 30.0s — re-run: 1 input(s) changed "
                f"since the newest PASS — {test}\n=== SELF-TESTS: RED (see above) ===\n=== GATE AUDITS: RED — SELF-TESTS "
                "— planted ===\n")
    raised = _raised(_world("red-self-test", files={test: "print(1)\n"})[1], _runner(audits=red_test))
    expect.equal("by hand, a red self-test no path explains (gate_audits.TEST_RUNS attributes nobody) is refused for the "
                 "lane's base control, which this form does not run", raised[0], "Uncontrolled")
    repo, report, fallback = _lane("lane-red-self-test", files={test: "print(1)\n"})
    h = _Host(repo, runner=_runner(audits=red_test), control=OBSERVED)
    got = _lane_stamp(report, fallback, h)
    expect.equal("by the lane, the branch's new self-test, red: its file stands nowhere at the base, so the probe's own "
                 "observation answers ABSENT with nothing run, and the red is the branch's: RED",
                 (got["verdict"], got["control"]), (rd.RED, {f"selftest::{test}": "ABSENT"}))


def case_j_the_lane_reads_a_stamp_back_by_its_answer_file_and_its_process(expect):
    isolate()
    root = scratch_dir("ready-answer-")
    ans = root / "stamps" / "w9990a-x-0123456789ab-1.json"
    ans.parent.mkdir(parents=True)
    report, fallback = root / "w9990a-PB9990-report.md", root / "lane-stamp-operator"
    # The sleeper says `ready` once Python runs, and the case waits for it: Popen returns when execve closes the child's
    # close-on-exec pipe, before Linux has set the new image's argument area, so /proc/<pid>/cmdline can still read
    # empty, and an unreadable command line reads as alive: the stranger below would read RUNNING.
    proc = subprocess.Popen([sys.executable, "-c", "import time; print('ready', flush=True); time.sleep(120)", str(ans)],
                            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, text=True)
    try:
        proc.stdout.readline()
        expect.equal("its process runs (its command line names the answer file): RUNNING",
                     rd.answer({"pid": proc.pid, "answer": str(ans)})[0], "RUNNING")
        expect.equal("a process on the pid that names another answer file is a stranger: DIED",
                     rd.answer({"pid": proc.pid, "answer": str(ans.with_name("other.json"))})[0], "DIED")
        ans.with_suffix(".pid").write_text(str(proc.pid), encoding="utf-8", newline="\n")
        expect.equal("launching it again while it runs is that launch: its pid, nothing started",
                     (rd.launch(report, ans, fallback, root / "controls"), ans.with_suffix(".log").exists()), (proc.pid, False))
        ans.write_text(json.dumps({"verdict": rd.RED, "head": "0123456789ab", "reds": ["x"]}), encoding="utf-8",
                       newline="\n")
        expect.equal("its answer file, once written, is the answer: DONE",
                     rd.answer({"pid": proc.pid, "answer": str(ans)}), ("DONE", {"verdict": rd.RED, "head": "0123456789ab",
                                                                                 "reds": ["x"]}))
    finally:
        proc.kill()
        proc.wait()
        proc.stdout.close()
    expect.equal("an answered stamp launched again is that launch even with its process gone",
                 (rd.launch(report, ans, fallback, root / "controls"), ans.with_suffix(".log").exists()), (proc.pid, False))
    ans.unlink()
    state, detail = rd.answer({"pid": proc.pid, "answer": str(ans)})
    expect("a process that ended with no answer file: DIED, naming its log", state == "DIED" and ".log" in detail["why"],
           detail)


def case_k_the_lane_form_writes_its_answer_whole_and_a_crash_writes_none(expect):
    repo, report, fallback = _lane("lane-main")
    ans = report.parent / "stamps" / "w9990a-x-1.json"
    ans.parent.mkdir()
    h = _Host(repo)
    seen = []
    real = rd.real_host
    try:
        rd.real_host = lambda say, lock: seen.append(lock) or h.host()
        code = rd.main(["stamp", str(report), "--answer", str(ans), "--fallback", str(fallback), "--controls",
                        str(_controls(report))])
        got = json.loads(ans.read_text(encoding="utf-8"))
        expect.equal("exit 0 with the answer file written whole: WRITTEN in the own worktree; no partial file is left",
                     (code, got["verdict"], got["worktree"], ans.with_suffix(".tmp").exists()),
                     (0, rd.WRITTEN, str(repo.path), False))
        expect.equal("the lane's stamp worktree is created under a lock beside the answers",
                     seen, [ans.parent / "lane-stamp-operator.lock"])
        crashed = report.parent / "stamps" / "w9990a-x-2.json"

        def broken(wt, holder):
            raise RuntimeError("the stamp died")
        rd.real_host = lambda say, lock: rd.Host(**{**vars(h.host()), "take": broken})
        _set_status(report, "READY")
        report.write_text("\n".join(l for l in report.read_text(encoding="utf-8").splitlines()
                                    if not l.startswith("**ready-check:**")) + "\n", encoding="utf-8", newline="\n")
        try:
            rd.main(["stamp", str(report), "--answer", str(crashed), "--fallback", str(fallback), "--controls",
                     str(_controls(report))])
            died = False
        except RuntimeError:
            died = True
        expect.equal("a stamp that dies writes no answer file: the lane reads it DIED", (died, crashed.exists()), (True, False))
    finally:
        rd.real_host = real
    refused = []
    for argv in (["--answer", str(ans)], ["--answer", str(ans), "--fallback", str(fallback)],
                 ["--fallback", str(fallback), "--controls", str(_controls(report))]):
        try:
            rd.main(["stamp", str(report), *argv])
            refused.append(False)
        except SystemExit as exc:
            refused.append(exc.code == 2)
    expect.equal("the lane's form takes --answer with --fallback and --controls, and the hand form neither",
                 refused, [True, True, True])


def case_l_the_real_host_creates_the_stamp_worktree_as_the_probe_creates_its_own(expect):
    """Section 5.2: the real host's stamp worktree, absent, is created by the probe's own creation (`probe.create`,
    detached at the head) under the create lock, and checked out at a later head by the probe's checkout; a create of a
    worktree that stands creates nothing. CONTROL: the probe's checkout alone creates no worktree, so a host that
    created by it would leave the stamp worktree absent and every stamp that falls back unrun."""
    import probe  # noqa: PLC0415  (scripts/)
    isolate()
    root = scratch_dir("ready-real-host-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("one", {"a.txt": "1\n"})
    one = repo.git("rev-parse", "HEAD")
    repo.commit("two", {"a.txt": "2\n"})
    two = repo.git("rev-parse", "HEAD")

    def head_of(wt):
        return ScratchRepo(wt).git("rev-parse", "HEAD") if (wt / ".git").exists() else None

    saved = probe.REPO
    probe.REPO = repo.path
    try:
        host = rd.real_host(lambda line: None, root / "create.lock")
        wt = root / "lane-stamp-operator"
        made = host.create(wt, one)
        at_create = head_of(wt)
        moved = host.checkout(wt, two)
        expect.equal("created detached at the head, then checked out at the later head",
                     (made, at_create, moved, head_of(wt)), (None, one, None, two))
        expect.equal("a create of the worktree that stands creates nothing and leaves it at its head",
                     (host.create(wt, one), head_of(wt)), (None, two))
        absent = root / "lane-stamp-control"
        try:
            got = probe.checkout(absent, one, [], lambda line: None)
        except OSError as exc:
            got = f"{type(exc).__name__}: {exc}"
        expect("CONTROL: the probe's checkout of an absent worktree creates none",
               got is not None and head_of(absent) is None, got)
    finally:
        probe.REPO = saved


# ── a check that did not judge the head ────────────────────────────────────────────────────────────────────────────
#: The run of the audits that died before its verdict line.
AUDITS_DIED = "gate audits: full lane ...\nTraceback (most recent call last):\n  ...\nMemoryError\n"
RED_PREFLIGHT = "=== PREFLIGHT: RED - 1 of 9 class(es) red: X ===\n"


def _recorded_not_run() -> str:
    """The verdict line scripts/preflight.py prints over a recorded preflight host's trx and log
    (scripts/testdata/gate/000002-20261213T180817Z): the drift stage's four failed cases, each explained by the host's
    starved-child signature, so the run judged nothing. Printed by preflight.py itself, so the line is the shape it
    prints, never a copy."""
    import preflight  # noqa: PLC0415  (scripts/)
    recorded = pathlib.Path(preflight.__file__).resolve().parent / "testdata" / "gate" / "000002-20261213T180817Z"

    def host(asm, env, results):
        for suffix in (".trx", ".log"):
            (results / f"preflight-{asm}{suffix}").write_text(
                (recorded / f"preflight-RepoDrift{suffix}").read_text(encoding="utf-8"), encoding="utf-8", newline="\n")
        return 1
    declared = {"RepoDrift": ("WiseOwl.Cobol.Tests.RepoDrift.ArchReviewFleetDriftTests",
                              "WiseOwl.Cobol.Tests.RepoDrift.TrackedTreeScopeDriftTests")}
    return preflight.preflight(declared, scratch_dir("ready-recorded-preflight-"), host, lambda: True, None,
                               lambda line: None)[1] + "\n"


class _StampLane:
    """THE TRAIN LANE'S STAMP ROUNDS over READY reports (`add`: a report and its tip) whose stamps run the checks through
    the planted Host's runner (`host.runner`) and its control (`control`): each `tick` runs the lane's two stamp steps in
    their order
    (train_lane.STAMP_STEPS) over the effects of their rows; each stamp the lane starts runs whole in this process as the
    detached one does (`ready.main`, its holds the planted Host), and is read back by `ready.answer`; the mark is the real
    one (`train.mark_red`). The stamps' answers and the account's notices are kept in order."""

    def __init__(self, repo, root: pathlib.Path, runner, control=None):
        import train_lane as tl  # noqa: PLC0415
        self.host = _Host(repo, runner=runner, control=control)
        self.fallback = root / "worktrees" / "lane-stamp-operator"
        self.lane = tl.lane_dir(root / "coord", "operator")
        self.lane.mkdir(parents=True)
        self.controls = self.lane / tl.CONTROLS     # where the lane's effect keeps its base controls (train_lane.real_effects)
        self.reports: dict[pathlib.Path, str] = {}
        self.answers: list[dict] = []
        self.notes: list[str] = []
        self.bodies: list[str] = []
        self.clock = 1_797_000_000.0
        used = {"unstamped": self.unstamped, "stamp": self.stamp, "stamp_answer": rd.answer, "now": self.now,
                "mark": self.mark, "notify": self.notify}

        def unused(field):
            def call(*args):
                raise AssertionError(f"the stamp steps call no `{field}`")
            return call
        self.fx = tl.Effects(**{f.name: used.get(f.name, unused(f.name)) for f in dataclasses.fields(tl.Effects)
                                if f.name not in ("probe_worktree", "account")}, probe_worktree="", account="operator")

    def add(self, report: pathlib.Path, tip: str) -> None:
        self.reports[report] = tip

    def unstamped(self) -> list:
        import train  # noqa: PLC0415
        return [train.Ready(rep.branch, rep, tip, "operator") for report, tip in self.reports.items()
                if lane_import.unstamped(rep := rd.reports.parse_report(report))]

    def stamp(self, req, answer) -> int:
        answer.parent.mkdir(parents=True, exist_ok=True)
        real = rd.real_host
        rd.real_host = lambda say, lock: self.host.host()
        try:
            rd.main(["stamp", req["report"], "--answer", str(answer), "--fallback", str(self.fallback), "--controls",
                 str(self.controls)])
        finally:
            rd.real_host = real
        self.answers.append(json.loads(answer.read_text(encoding="utf-8")))
        return 9000 + len(self.answers)

    def mark(self, branch: str, heading: str, why: str) -> None:
        import train  # noqa: PLC0415
        report = next(p for p in self.reports if rd.reports.parse_report(p).branch == branch)
        train.mark_red(rd.reports.parse_report(report), why, heading)

    def notify(self, subject: str, body: str) -> None:
        self.notes.append(subject)
        self.bodies.append(body)

    def now(self) -> float:
        self.clock += 1
        return self.clock

    def tick(self) -> dict[str, dict]:
        """One tick -> {branch: its round's journal, its report's status, turn-back headings and stamp}."""
        import train_lane as tl  # noqa: PLC0415
        import train_state as ts  # noqa: PLC0415
        for step in tl.STAMP_STEPS.values():
            step(self.lane, self.fx, lambda line: None)
        out = {}
        for report in self.reports:
            rep = rd.reports.parse_report(report)
            out[rep.branch] = {"journal": [e["event"] for e in ts.read(ts.stamp_path(self.lane, rep.branch))],
                               "status": rep.status, "stamped": lane_import.ready(rep),
                               "turn_backs": rd.reports.turn_backs(report.read_text(encoding="utf-8"))}
        return out


def _lane_round(name: str, runner, ticks: int, control=None) -> list[dict]:
    """THE TRAIN LANE'S ROUND over one READY report whose stamps run the checks through `runner` and the base control
    through `control` (`_StampLane`). Returns, after each tick: the round's journal, the stamps' answers, the report's
    status and turn-back headings, its stamp, the account's notices, and the controls run."""
    repo, report, _ = _lane(name)
    lane = _StampLane(repo, report.parent, runner, control)
    lane.add(report, repo.git("rev-parse", "HEAD"))
    after = []
    for _ in range(ticks):
        (branch, got), = lane.tick().items()
        after.append({**got, "answers": [a["verdict"] for a in lane.answers], "notes": list(lane.notes),
                      "branch": branch, "controls": [e for e in lane.host.log if e[0] == "control"]})
    return after


def _hand_stamp(name: str, runner) -> tuple[str, str]:
    """The hand form's stamp of a READY report whose checks run through `runner` -> (what it raised, its text)."""
    repo, report = _world(f"{name}-hand")
    try:
        rd.stamp(report, runner=runner, say=lambda s: None)
    except rd.Refused as exc:
        return type(exc).__name__, str(exc)
    return "nothing", ""


#: A round whose checks judge nothing, after its second tick: (the answers, the journal, the report's status, its
#: turn-back headings, whether it is stamped, the notices); after its fourth: (the journal, the notices, the status, the
#: turn-back headings).
def _second_tick(tick: dict) -> tuple:
    return tick["answers"], tick["journal"], tick["status"], tick["turn_backs"], tick["stamped"], tick["notes"]


def _fourth_tick(tick: dict) -> tuple:
    return tick["journal"], tick["notes"], tick["status"], tick["turn_backs"]


#: The round's journal once two stamps refused: PARKED and its account told.
PARKED_JOURNAL = ["stamping", "stamp-refused", "stamping", "stamp-refused", "parked", "notified"]


def case_m_a_preflight_that_did_not_judge_the_head_stamps_nothing_and_turns_nothing_back(expect):
    """DESIGN-landing-pipeline.md section 5.2: GREEN audits beside the recorded preflight's NOT RUN [host-exhausted]: the
    stamp refuses and is no Red; the lane's round starts its second stamp with the report READY, then parks it and
    tells its account once, and the report is never turned back."""
    recorded = _recorded_not_run()
    expect("the recorded preflight's line is its NOT RUN [host-exhausted], no verdict either way",
           recorded.startswith("=== PREFLIGHT: NOT RUN [host-exhausted] - HOST EXHAUSTED (processor time exhausted): 4 "
                               "case(s) UNJUDGED") and "no verdict, red or green" in recorded, recorded)
    runner = _runner(preflight=recorded)
    expect.equal("the stamp refuses, and the refusal is no Red: no check is red, the stamp is run again",
                 _hand_stamp("not-run", runner),
                 ("Refused", f"not stamped: {recorded.strip()}: no check is red, the stamp is run again"))
    ticks = _lane_round("lane-not-run", runner, 4)
    expect.equal("the lane's form answers REFUSED; at the next tick the round's second stamp is started, the report READY "
                 "with no stamp and never SPLIT", _second_tick(ticks[1]),
                 ([rd.REFUSED, rd.REFUSED], ["stamping", "stamp-refused", "stamping"], "READY", [], False, []))
    expect.equal("a second such answer PARKS the round and tells its account once (a tick after the park tells nobody "
                 "again); the report stays READY and is never turned back", _fourth_tick(ticks[3]),
                 (PARKED_JOURNAL, [f"Train lane: the READY stamp of {ticks[3]['branch']} PARKED"], "READY", []))


def case_n_a_check_that_printed_no_verdict_line_stamps_nothing_and_turns_nothing_back(expect):
    """DESIGN-landing-pipeline.md section 5.2: the audits died before their verdict line, beside a GREEN preflight: the
    same as a check that read NOT RUN."""
    runner = _runner(audits=AUDITS_DIED)
    expect.equal("the stamp refuses, and the refusal is no Red: no check is red, the stamp is run again",
                 _hand_stamp("died", runner),
                 ("Refused", "not stamped: === GATE AUDITS: printed no verdict line (the run died): no check is red, the "
                             "stamp is run again"))
    ticks = _lane_round("lane-died", runner, 4)
    expect.equal("the lane's form answers REFUSED; at the next tick the round's second stamp is started, the report READY "
                 "with no stamp and never SPLIT", _second_tick(ticks[1]),
                 ([rd.REFUSED, rd.REFUSED], ["stamping", "stamp-refused", "stamping"], "READY", [], False, []))
    expect.equal("a second such answer PARKS the round and tells its account once; the report stays READY and is never "
                 "turned back", _fourth_tick(ticks[3]),
                 (PARKED_JOURNAL, [f"Train lane: the READY stamp of {ticks[3]['branch']} PARKED"], "READY", []))


def _raised(report, runner) -> tuple:
    """The hand form's stamp of `report` -> (what it raised, its reds, its findings)."""
    try:
        rd.stamp(report, runner=runner, say=lambda s: None)
    except rd.Refused as exc:
        return type(exc).__name__, getattr(exc, "reds", None), getattr(exc, "findings", None)
    return "nothing", None, None


def case_o_a_red_beside_a_check_that_did_not_judge_names_both(expect):
    """DESIGN-landing-pipeline.md section 5.2: a red is never hidden by a loss beside it, whether a path of the branch
    explains it or its base control has to decide it."""
    repo, report = _world("red-beside-died")
    before = report.read_text(encoding="utf-8")
    reds = [RED_PREFLIGHT.strip(), "not judged: === GATE AUDITS: printed no verdict line (the run died)"]
    expect.equal("a RED preflight beside audits that died: Uncontrolled (no path explains a red preflight), its reds the "
                 "RED line, then the audits named as not judged; no audit finding is read from a run that judged nothing",
                 _raised(report, _runner(audits=AUDITS_DIED, preflight=RED_PREFLIGHT)), ("Uncontrolled", reds, []))
    expect("and nothing is written to the report", report.read_text(encoding="utf-8") == before)
    repo, report, fallback = _lane("lane-red-beside-died")
    h = _Host(repo, runner=_runner(audits=AUDITS_DIED, preflight=RED_PREFLIGHT))
    got = _lane_stamp(report, fallback, h)
    expect.equal("the lane's form: the red names no case (a preflight line with none), so no base control can run: "
                 "REFUSED with the same reds, the stamp run again, nothing observed at the base",
                 (got["verdict"], got["reds"], got["findings"], got["control"], "no base control can run" in got["why"],
                  any(e[0] == "control" for e in h.log)), (rd.REFUSED, reds, [], {}, True, False))
    own = ("--- audit RETIRED NAMES (1.0s) ---\n    a.txt:1: spells an old name\n=== RETIRED NAMES: RED (see above) ===\n"
           "=== GATE AUDITS: RED — RETIRED NAMES — planted ===\n")
    died = "Traceback (most recent call last):\n"
    expect.equal("an audit red naming the path the branch changes beside a preflight that died: Red, its reds the RED "
                 "line, then the preflight named as not judged",
                 _raised(_world("own-red-beside-died")[1], _runner(audits=own, preflight=died)),
                 ("Red", ["=== GATE AUDITS: RED — RETIRED NAMES — planted ===",
                          "not judged: === PREFLIGHT: printed no verdict line (the run died)"],
                  ["RETIRED NAMES: a.txt:1: spells an old name"]))


# ── a red no branch's path explains ────────────────────────────────────────────────────────────────────────────────
#: A red every tree shares: the WORK REGISTER audit (`spec/work.py check`) reads the coordination directory's train
#: journals, and refuses a closed note whose case a train saw unobserved since its fix landed whatever the tree
#: (`unobserved_since_fix`, its line in the shape that function prints), closed by the verdict line
#: `gate.py --audits-only` prints for a red run.
SHARED_RED = (
    "--- audit WORK REGISTER (31.8s) ---\n"
    "⛔ 1 problem(s) in the work register:\n"
    "      PB1.md: closed while the journal shows its case unobserved since its fix landed: train T1 "
    "(E:\\COBOL-coord\\lanes\\operator\\trains\\T1.jsonl) on base 0a0a0a0a0a0a, which carries the close 0b0b0b0b0b0b: "
    "Unit.Case: not judged in 1-T1 (host-exhausted); observed and passed in 2-T1; members b-1, b-2 — reopen it "
    "(status: open) with this evidence (DESIGN-landing-pipeline.md section 3.1)\n"
    "=== WORK REGISTER: RED (see above) ===\n"
    "=== GATE AUDITS: RED — WORK REGISTER — the gate's 43 audit(s) (full lane, base 0a0a0a0a0a0a) in 32.0s; fix it "
    "before READY: the train's gate would be RED on it ===\n")
SHARED_CHECK = "audit::WORK REGISTER"
#: The same red beside a checker's red whose finding names `src/Own.cs`.
OWN_RED = SHARED_RED.replace(
    "=== GATE AUDITS: RED — WORK REGISTER —",
    "--- audit RETIRED NAMES (2.0s) ---\n    src/Own.cs:4: spells an old name\n=== RETIRED NAMES: RED (see above) ===\n"
    "=== GATE AUDITS: RED — WORK REGISTER; RETIRED NAMES —")
#: A round whose red fails at the base too: one stamp, stamped by the base's stamp.
BASE_STAMPED = ["stamping", "stamped-by-lane"]


def case_p_one_red_every_branch_shares_is_stamped_on_one_control_kept_by_its_base(expect):
    """DESIGN-landing-pipeline.md section 5.2, THE CONTROLS' STORE: seven READY branches on one base and one red every
    tree shares (SHARED_RED), whose finding names no path any of them changes. The first stamp runs WORK REGISTER alone
    at the base, where it fails too, and keeps that answer by the base and the check; every other stamp reads it and
    starts no control. Each report is stamped by the base's stamp: nothing marked, turned back or parked, no notice.
    Then an eighth branch whose own path a finding names: RED by its path, its report turned back, no control run."""
    changes = {f"b-{i}": {f"src/B{i}.cs": f"b{i}\n"} for i in range(1, 8)}
    repo, root, rounds = _branches("shared-red", changes)
    main = repo.git("rev-parse", "origin/main")
    lane = _StampLane(repo, root, _runner(audits=SHARED_RED), control={SHARED_CHECK: "FAIL"})
    for report, tip in rounds:
        lane.add(report, tip)
    for _ in range(4):
        after = lane.tick()
    controls = [e for e in lane.host.log if e[0] == "control"]
    expect.equal("one shared red over seven READY branches on one base: (controls run, stamps started, stamped, marked, "
                 "turned back, parked, notices, the reports' statuses)",
                 (len(controls), len(lane.answers), sum(got["stamped"] for got in after.values()),
                  sum("marked" in got["journal"] for got in after.values()),
                  sum(bool(got["turn_backs"]) for got in after.values()),
                  sum("parked" in got["journal"] for got in after.values()), len(lane.notes),
                  sorted({got["status"] for got in after.values()})),
                 (1, 7, 7, 0, 0, 0, 0, ["READY"]))
    expect.equal("the one control: WORK REGISTER alone in the lane's stamp worktree; each round one stamp, stamped",
                 (controls, {b: got["journal"] for b, got in after.items()}),
                 ([("control", str(lane.fallback), (SHARED_CHECK,))], {b: BASE_STAMPED for b in changes}))
    stamps = {rd.reports.parse_report(report).branch: next(
        ln for ln in report.read_text(encoding="utf-8").splitlines() if ln.startswith("**ready-check:**"))
        for report, _ in rounds}
    expect.equal("each report's stamp is the base's: its head, the audits RED, the base and the check it fails too",
                 sorted(set(s.split("` · ", 1)[1] for s in stamps.values())),
                 [f"audits RED · preflight GREEN (812 classes) · red at its base `{main[:12]}` too: {SHARED_CHECK}"])
    expect.equal("every answer after the first names the kept control and ran none",
                 [a.get("control") for a in lane.answers], [{SHARED_CHECK: "FAIL"}] * 7)
    report, tip = _branch(repo, root, 8, "b-own", {"src/Own.cs": "o\n"})
    lane.add(report, tip)
    lane.host.runner = _runner(audits=OWN_RED)
    for _ in range(3):
        after = lane.tick()
    expect.equal("then a branch whose own path a finding names: RED by its path and marked, its report SPLIT under the "
                 "stamp's heading, and no control run",
                 (after["b-own"]["journal"], after["b-own"]["status"], after["b-own"]["turn_backs"],
                  len([e for e in lane.host.log if e[0] == "control"]), lane.answers[-1]["control"]),
                 (["stamping", "stamp-red", "marked"], "SPLIT", [f"## Ready stamp RED at {tip[:12]}"], 1, {}))
    expect.equal("... and the seven rounds as they were: no second stamp, no notice",
                 ({b: after[b]["journal"] for b in changes}, len(lane.notes), [a["verdict"] for a in lane.answers]),
                 ({b: BASE_STAMPED for b in changes}, 0, [rd.WRITTEN] * 7 + [rd.RED]))


# ── the clean tree ─────────────────────────────────────────────────────────────────────────────────────────────────
def _stamped(report, runner) -> tuple[str, str]:
    """The hand form's stamp of `report` -> ("written", the line) or (what it raised, its text)."""
    try:
        return "written", rd.stamp(report, runner=runner, say=lambda s: None)
    except rd.Refused as exc:
        return type(exc).__name__, str(exc)


def case_q_a_worktree_whose_only_change_is_the_harness_settings_file_is_stamped_in_place(expect):
    """DESIGN-landing-pipeline.md section 5.2: the clean tree the stamp proves a head in is clean of work
    (coord.NEVER_WORK_PATHSPECS, before the checks run and after): the harness's own settings file, which it changes in
    every worktree it runs in, is never work, so a worktree whose only change is that file is stamped in place, by hand
    and by the lane. CONTROL: a change to a file that can be work is refused as not clean."""
    settings = ".claude/settings.local.json"
    harness = '{"permissions": {"allow": ["Bash"]}}\n'
    repo, report = _world("harness-settings")
    (repo.path / settings).write_text(harness, encoding="utf-8", newline="\n")
    head = repo.git("rev-parse", "HEAD")
    expect.equal("by hand: the stamp is written at the head",
                 _stamped(report, _runner()),
                 ("written", f"**ready-check:** `{head[:12]}` · audits GREEN · preflight GREEN (812 classes)"))
    repo, report, fallback = _lane("lane-harness-settings")
    (repo.path / settings).write_text(harness, encoding="utf-8", newline="\n")
    got = _lane_stamp(report, fallback, _Host(repo))
    expect.equal("by the lane: WRITTEN in the report's own worktree, no worktree passed over",
                 (got["verdict"], got.get("worktree"), got["fell"]), (rd.WRITTEN, str(repo.path), []))
    repo, report = _world("work-change")
    (repo.path / "README.md").write_text("changed\n", encoding="utf-8", newline="\n")
    expect.equal("CONTROL: a changed file that can be work is refused as not clean",
                 _stamped(report, _runner())[0], "Unfit")


# ── the base control by the lane ───────────────────────────────────────────────────────────────────────────────────
def case_r_a_red_green_at_the_base_is_turned_back_and_a_control_that_did_not_judge_is_refused(expect):
    """DESIGN-landing-pipeline.md section 5.2, by the train lane: THE RECORDED RED passing at the base is the
    branch's: one stamp, RED, the report SPLIT under the stamp's heading, its section naming the red, its
    findings and the control. A control that did not judge (UNOBSERVED at the base, never kept) decides nothing: the
    stamp is REFUSED, the round's second stamp asks the control again, and then the round is PARKED and its account told
    once, the report READY throughout and never turned back."""
    check = "audit::POINTS RECORD 85"
    ticks = _lane_round("lane-red-at-base", _runner(audits=RECORDED_AUDITS_RED), 3, control={check: "PASS"})
    last = ticks[-1]
    expect.equal("RED by its control, marked: the report SPLIT under the stamp's heading",
                 (last["journal"], last["answers"], last["status"], len(last["turn_backs"]), last["notes"]),
                 (["stamping", "stamp-red", "marked"], [rd.RED], "SPLIT", 1, []))
    repo, report, _ = _lane("lane-red-at-base-section")
    lane = _StampLane(repo, report.parent, _runner(audits=RECORDED_AUDITS_RED), control={check: "PASS"})
    lane.add(report, repo.git("rev-parse", "HEAD"))
    for _ in range(3):
        lane.tick()
    text = report.read_text(encoding="utf-8")
    expect("the SPLIT section names the red, its finding, and the control: the check PASS at the merge base",
           "POINTS RECORD 85" in text and "generate.py refuses the tree" in text and "Its base control" in text
           and f"`{check}`: PASS at the base" in text, text)
    ticks = _lane_round("lane-control-unobserved", _runner(audits=RECORDED_AUDITS_RED), 4)
    expect.equal("UNOBSERVED at the base: REFUSED, then the round's second stamp, the report READY with no stamp",
                 _second_tick(ticks[1]),
                 ([rd.REFUSED, rd.REFUSED], ["stamping", "stamp-refused", "stamping"], "READY", [], False, []))
    expect.equal("a second such answer PARKS the round and tells its account once; never turned back, and the control "
                 "was asked by each stamp (nothing unobserved is kept)",
                 (*_fourth_tick(ticks[3]), len(ticks[3]["controls"])),
                 (PARKED_JOURNAL, [f"Train lane: the READY stamp of {ticks[3]['branch']} PARKED"], "READY", [], 2))


def case_s_a_round_main_parked_on_a_red_it_did_not_decide_is_decided_by_one_stamp(expect):
    """DESIGN-landing-pipeline.md section 5.2: a round the lane parked before the base control (its stamp answered
    `stamp-unattributed`, a RETIRED answer, then `parked` and its notice) folds REOPENED: no phase, its stamps counted,
    so the next acting tick starts its next stamp (numbered after the retired one, whose answer file it never reads),
    and that stamp's base control decides the red. Here the red fails at the base too: stamped, no second park and no
    second notice."""
    import train_lane as tl  # noqa: PLC0415
    import train_state as ts  # noqa: PLC0415
    repo, report, _ = _lane("lane-retired")
    head = repo.git("rev-parse", "HEAD")
    lane = _StampLane(repo, report.parent, _runner(audits=SHARED_RED), control={SHARED_CHECK: "FAIL"})
    lane.add(report, head)
    branch = rd.reports.parse_report(report).branch
    journal = ts.stamp_path(lane.lane, branch)
    old = lane.lane / ts.STAMPS / f"{ts.stamp_slug(branch)}-{head[:12]}-1.json"
    journal.parent.mkdir(parents=True, exist_ok=True)
    why = ("not stamped: " + SHARED_RED.splitlines()[-1] + ": the red is not shown to be the branch's: no red audit's "
           "finding line names a path it changes")
    old.write_text(json.dumps({"verdict": "UNATTRIBUTED", "head": head[:12], "why": why}), encoding="utf-8",
                   newline="\n")
    events = [("stamping", {"pid": 4242, "answer": str(old), "launched": 1.0, "report": str(report), "try": 1}),
              ("stamp-unattributed", {"verdict": "UNATTRIBUTED", "reds": [SHARED_RED.splitlines()[-1]], "why": why}),
              ("parked", {"why": why, "tries": 1}), ("notified", {"key": "parked"})]
    journal.write_text("".join(json.dumps({"seq": i, "at": "2026-12-14T00:00:00Z", "t": float(i), "event": e,
                                           "head": head, **f}) + "\n" for i, (e, f) in enumerate(events, start=1)),
                       encoding="utf-8", newline="\n")
    st = ts.fold_stamp(branch, ts.read(journal))
    expect.equal("main's parked round folds reopened: no phase, its one stamp counted, no park; START is its next act",
                 (st.phase, st.tries, st.parked, tl.stamp_next(st)), ("", 1, None, "START"))
    started = lane.tick()[branch]["journal"]
    after = lane.tick()[branch]
    expect.equal("one acting tick starts the round's second stamp; the next reads it back: its control decided it, "
                 "stamped by the base's stamp, no second park and no notice",
                 (after["journal"], after["stamped"], len(lane.answers), lane.answers[0]["verdict"], lane.notes,
                  [e[2] for e in lane.host.log if e[0] == "control"]),
                 (["stamping", "stamp-unattributed", "parked", "notified", "stamping", "stamped-by-lane"], True, 1,
                  rd.WRITTEN, [], [(SHARED_CHECK,)]))
    expect.equal("... the stamp started by the first of the two ticks", started[-1], "stamping")
    expect.equal("the second stamp's answer file is its own, numbered after the retired one",
                 ts.fold_stamp(branch, ts.read(journal)).stamp["answer"].endswith(f"-{head[:12]}-2.json"), True)
    refused = ""
    try:
        ts.append(journal, 9.0, "stamp-unattributed", head=head)
    except ValueError as exc:
        refused = str(exc)
    expect("the retired answer is never written again", "is not a journal event" in refused, refused)


def case_t_the_audits_a_red_stopped_are_judged_alone_at_the_head_before_any_control(expect):
    """DESIGN-landing-pipeline.md section 5.2: the gate stops the audits still running at its first red, so before a red
    no path explains goes to its base control the stopped audits run at the head by name, each alone (`gate.py
    --audits-only --audit <NAME>`): green, they leave the red as it was; red with a finding naming the branch's path,
    the red is the branch's; a run that judged none of them leaves them unjudged, which no control can stamp past."""
    stopped = SHARED_RED.replace(
        "=== GATE AUDITS: RED — WORK REGISTER —",
        "--- audit RETIRED NAMES: STOPPED after 3.0s — another audit was already RED (kb/Work PB1); the re-gate runs "
        "it ---\n=== GATE AUDITS: RED — WORK REGISTER —")

    def completing(alone: str):
        def run(wt, argv):
            if "--audit" in argv:
                return alone
            return stopped if "--audits-only" in argv else PREFLIGHT_GREEN
        return run
    green = "--- audit RETIRED NAMES (2.0s) ---\nnone\n=== GATE AUDITS: GREEN — 1 named audit(s), each alone ===\n"
    ran = []
    runner = completing(green)
    exc = _uncontrolled(_world("stopped-green")[1], lambda wt, argv: ran.append(tuple(argv)) or runner(wt, argv))
    expect.equal("the stopped audit, run alone at the head and green: the red is WORK REGISTER's alone, nothing unjudged",
                 (ran[-1], exc.named), (("scripts/gate.py", "--audits-only", "--audit", "RETIRED NAMES"),
                                        rd.Named((SHARED_CHECK,), (), ())))
    red_own = ("--- audit RETIRED NAMES (2.0s) ---\n    a.txt:1: spells an old name\n=== RETIRED NAMES: RED (see above) "
               "===\n=== GATE AUDITS: RED — RETIRED NAMES — 1 named audit(s), each alone ===\n")
    expect.equal("the stopped audit, red alone with a finding naming the branch's path: the red is the branch's (Red)",
                 _raised(_world("stopped-own")[1], completing(red_own))[0], "Red")
    exc = _uncontrolled(_world("stopped-unjudged")[1], completing("usage: gate.py: unrecognized arguments: --audit\n"))
    expect.equal("a stopped audit no run judged (a gate that has no named run) is unjudged",
                 exc.named, rd.Named((SHARED_CHECK,), (),
                                     ("audit RETIRED NAMES stopped by another's red, and not judged alone",)))
    expect.equal("... so its control, the check failing at the base, decides nothing: REFUSED",
                 rd.decide(exc.named, {SHARED_CHECK: "FAIL"}), rd.REFUSED)


def _uncontrolled(report, runner) -> "rd.Uncontrolled":
    """The hand form's stamp of `report`, which must raise Uncontrolled: the exception."""
    try:
        rd.stamp(report, runner=runner, say=lambda s: None)
    except rd.Uncontrolled as exc:
        return exc
    raise AssertionError("the stamp raised no Uncontrolled")


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
