#!/usr/bin/env python3
"""Cases of ready.py stamp (DESIGN-landing-pipeline.md sections 5.1 and 5.2): two GREEN verdicts at the report's clean HEAD write one `ready-check` line
that Report.stamped reads, a later stamp replaces it; a red check, a run that printed no verdict, a dirty tree, a head
that is not the report's, or a report that is not READY writes nothing; a commit after the stamp leaves the report
unstamped. The train lane's form (`lane_stamp`) runs under the worktree's lease and a gate slot, in the report's own
worktree or else in the lane's stamp worktree, waits for a lease another holder keeps, answers RED with the red audits'
findings, and is read back by its answer file and its process (`answer`, `launch`). A check that did not judge the
head (the recorded preflight's NOT RUN [host-exhausted], a run that printed no verdict line) stamps nothing and turns
nothing back: the stamp is REFUSED, the train lane's round starts it again and then parks it, its account told once,
the report READY throughout; a RED beside it is RED and names it after the red line. The checks are planted runners and
the holds a planted Host, so no gate, preflight, lease or slot of the machine runs.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/ready/test_ready.py"""
from __future__ import annotations

import dataclasses
import json
import pathlib
import subprocess
import sys

import gate_slot
import selftest_cases
import worktree_lease
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

rd = selftest_cases.subject(__file__)   # scripts/orchestrator/ready.py

AUDITS_GREEN = "...\n=== GATE AUDITS: GREEN - 41 audit(s) ===\n"
PREFLIGHT_GREEN = "preflight: ...\n=== PREFLIGHT: GREEN - 812 class(es) of 6 target(s) passed (the declared ones) ===\n"


def _world(name: str, status: str = "READY", worktree=None):
    """A worktree whose head the report names, and the report (naming `worktree` in place of the repository's path)."""
    isolate()
    root = scratch_dir(f"ready-{name}-")
    repo = ScratchRepo.init(root / "worktrees" / "w9990a")
    repo.commit("work", {"a.txt": "a\n"})
    head = repo.git("rev-parse", "HEAD")
    report = root / "w9990a-PB9990-report.md"
    report.write_text(f"# {status}\n\n**Status:** {status}\n**branch:** `w9990a-x` · **worktree:** `{worktree or repo.path}`\n"
                      f"**base:** `{'0' * 12}` · **HEAD:** `{head[:12]}`\n\n## PB9990\n\nbody\n", encoding="utf-8", newline="\n")
    return repo, report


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
    expect("Report.stamped reads it, and the status is still READY", r.stamped and r.status == "READY", r)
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
    expect("the report's new HEAD is not the stamp's: unstamped", not r.stamped and r.ready_check is not None, r)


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


class _Host:
    """A planted Host. Each take of a worktree answers from `takes` ({path: [answer, ...]}, then "ok": "ok" a lease,
    "none" no linked worktree, any other word a live lock of that kind that refuses the take); every hold, run and wait
    is logged in order. `on_sleep` and `on_slot` act while the stamp waits (an implementer stamping, a report moving)."""

    def __init__(self, repo, runner=None, takes=None, on_sleep=None, on_slot=None):
        self.repo, self.runner = repo, runner or _runner()
        self.takes = {str(k): list(v) for k, v in (takes or {}).items()}
        self.kinds: dict[str, str] = {}
        self.log: list[tuple] = []
        self.on_sleep, self.on_slot = on_sleep, on_slot

    def host(self):
        return rd.Host(take=self.take, release=self.release, lock_kind=lambda wt: self.kinds.get(str(wt)),
                       create=self.create, checkout=self.checkout, slot=self.slot, run=self.run, sleep=self.sleep)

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
                raise gate_slot.QueueAbandoned(label)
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


def _lane(name: str):
    """A READY report, its own worktree, and where the lane's stamp worktree goes (absent)."""
    repo, report = _world(name)
    return repo, report, report.parent / "worktrees" / "lane-stamp-operator"


def _checks_in(wt) -> list[tuple]:
    """The log of a slot taken in `wt` with both checks run inside it."""
    return [("slot", wt), ("run", wt, "scripts/gate.py"), ("run", wt, "scripts/preflight.py"), ("slot-release", wt)]


def _set_status(report, status: str) -> None:
    text = report.read_text(encoding="utf-8").replace("# READY", f"# {status}", 1).replace(
        "**Status:** READY", f"**Status:** {status}", 1)
    report.write_text(text, encoding="utf-8", newline="\n")


def case_f_the_lane_form_stamps_the_own_worktree_under_its_lease_and_a_slot(expect):
    repo, report, fallback = _lane("lane-own")
    h = _Host(repo)
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    head, own = repo.git("rev-parse", "HEAD"), str(repo.path)
    expect.equal("WRITTEN in the report's own worktree, nothing passed over",
                 (got["verdict"], got["worktree"], got["fell"], got["line"]),
                 (rd.WRITTEN, own, [], f"**ready-check:** `{head[:12]}` · audits GREEN · preflight GREEN (812 classes)"))
    expect.equal("the lease first, then the slot, both checks inside the slot, the slot given back before the lease; "
                 "the lane's stamp worktree is never made", h.log,
                 [("take", own, "ok"), *_checks_in(own), ("release", own)])
    expect("the report is READY for a train: stamped at its HEAD", rd.reports.parse_report(report).ready)
    again = _Host(repo)
    got = rd.lane_stamp(report, fallback, again.host(), say=lambda s: None)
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
        got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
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
        expect(f"{name}: the report is stamped", rd.reports.parse_report(report).ready)


def case_h_a_lease_another_holder_keeps_is_waited_for_and_the_report_is_read_again(expect):
    repo, report, fallback = _lane("lane-wait")
    own = str(repo.path)
    h = _Host(repo, takes={repo.path: ["lease", "lease"]})
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    expect.equal("an implementer's live lease is waited for, then the stamp runs in its worktree",
                 (got["verdict"], got["worktree"], h.log),
                 (rd.WRITTEN, own, [("take", own, "lease"), ("sleep", rd.LEASE_POLL_S), ("take", own, "lease"),
                                    ("sleep", rd.LEASE_POLL_S), ("take", own, "ok"), *_checks_in(own), ("release", own)]))

    repo, report, fallback = _lane("lane-stamped-meanwhile")
    own, head = str(repo.path), repo.git("rev-parse", "HEAD")
    h = _Host(repo, takes={repo.path: ["lease"]},
              on_sleep=lambda: rd.write_stamp(report, rd.STAMP.format(head=head[:12], classes=9)))
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    expect.equal("the implementer stamps it while the lane's stamp waits: WRITTEN, nothing run",
                 (got["verdict"], got.get("already"), h.log),
                 (rd.WRITTEN, True, [("take", own, "lease"), ("sleep", rd.LEASE_POLL_S)]))

    repo, report, fallback = _lane("lane-split-meanwhile")
    h = _Host(repo, takes={repo.path: ["lease"]}, on_sleep=lambda: _set_status(report, "SPLIT"))
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    expect("the report stops being READY while it waits: REFUSED, nothing run",
           got["verdict"] == rd.REFUSED and "does not say READY" in got["why"] and h.log[-1][0] == "sleep", got)

    repo, report, fallback = _lane("lane-abandoned")
    own, head = str(repo.path), repo.git("rev-parse", "HEAD")
    h = _Host(repo, on_slot=lambda: rd.write_stamp(report, rd.STAMP.format(head=head[:12], classes=9)))
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    expect.equal("stamped while it waits for a slot: the wait is abandoned, the lease given back, nothing run",
                 (got["verdict"], got.get("already"), h.log),
                 (rd.WRITTEN, True, [("take", own, "ok"), ("slot", own), ("abandoned", own), ("release", own)]))


def case_i_a_red_stamp_answers_red_with_the_red_audits_findings(expect):
    repo, report, fallback = _lane("lane-red")
    own = str(repo.path)
    before = report.read_text(encoding="utf-8")
    h = _Host(repo, runner=_runner(audits=RECORDED_AUDITS_RED))
    got = rd.lane_stamp(report, fallback, h.host(), say=lambda s: None)
    verdict_line = RECORDED_AUDITS_RED.strip().splitlines()[-1]
    expect.equal("the member whose tree generate.py refuses (train 20261213T013219Z): RED with the verdict line and the "
                 "red audit's findings, read by train.parse_audits; no other worktree is tried",
                 (got["verdict"], got["reds"], got["findings"], got["worktree"], got["fell"]),
                 (rd.RED, [verdict_line],
                  ["POINTS RECORD 85: === CONFORMANCE SUITE: RED — 1 refusal(s) over 11992 test(s) ===",
                   "POINTS RECORD 85: === POINTS 85: STALE — generate.py refuses the tree; run `generate.py --check` "
                   "and fix it first ==="], own, []))
    expect.equal("nothing is written to the report, and the holds are given back",
                 (report.read_text(encoding="utf-8") == before, h.log[-1]), (True, ("release", own)))
    repo, report, fallback = _lane("lane-red-preflight")
    red_preflight = "=== PREFLIGHT: RED - 1 of 9 class(es) red: X ===\n"
    got = rd.lane_stamp(report, fallback, _Host(repo, runner=_runner(preflight=red_preflight)).host(), say=lambda s: None)
    expect.equal("a red preflight: RED with its line and no audit findings", (got["verdict"], got["reds"], got["findings"]),
                 (rd.RED, [red_preflight.strip()], []))


def case_j_the_lane_reads_a_stamp_back_by_its_answer_file_and_its_process(expect):
    isolate()
    root = scratch_dir("ready-answer-")
    ans = root / "stamps" / "w9990a-x-0123456789ab-1.json"
    ans.parent.mkdir(parents=True)
    report, fallback = root / "w9990a-PB9990-report.md", root / "lane-stamp-operator"
    proc = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(120)", str(ans)])
    try:
        expect.equal("its process runs (its command line names the answer file): RUNNING",
                     rd.answer({"pid": proc.pid, "answer": str(ans)})[0], "RUNNING")
        expect.equal("a process on the pid that names another answer file is a stranger: DIED",
                     rd.answer({"pid": proc.pid, "answer": str(ans.with_name("other.json"))})[0], "DIED")
        ans.with_suffix(".pid").write_text(str(proc.pid), encoding="utf-8", newline="\n")
        expect.equal("launching it again while it runs is that launch: its pid, nothing started",
                     (rd.launch(report, ans, fallback), ans.with_suffix(".log").exists()), (proc.pid, False))
        ans.write_text(json.dumps({"verdict": rd.RED, "head": "0123456789ab", "reds": ["x"]}), encoding="utf-8",
                       newline="\n")
        expect.equal("its answer file, once written, is the answer: DONE",
                     rd.answer({"pid": proc.pid, "answer": str(ans)}), ("DONE", {"verdict": rd.RED, "head": "0123456789ab",
                                                                                 "reds": ["x"]}))
    finally:
        proc.kill()
        proc.wait()
    expect.equal("an answered stamp launched again is that launch even with its process gone",
                 (rd.launch(report, ans, fallback), ans.with_suffix(".log").exists()), (proc.pid, False))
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
        code = rd.main(["stamp", str(report), "--answer", str(ans), "--fallback", str(fallback)])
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
            rd.main(["stamp", str(report), "--answer", str(crashed), "--fallback", str(fallback)])
            died = False
        except RuntimeError:
            died = True
        expect.equal("a stamp that dies writes no answer file: the lane reads it DIED", (died, crashed.exists()), (True, False))
    finally:
        rd.real_host = real
    try:
        rd.main(["stamp", str(report), "--answer", str(ans)])
        refused = False
    except SystemExit as exc:
        refused = exc.code == 2
    expect("the lane's form takes --fallback with --answer", refused)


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
        if not (wt / ".git").exists():
            return None
        return subprocess.run(["git", "rev-parse", "HEAD"], cwd=wt, capture_output=True, text=True,
                              encoding="utf-8").stdout.strip()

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
    """The verdict line scripts/preflight.py prints for the preflight host of gate run 000002-20261213T180817Z, read from
    its recorded trx and log (scripts/testdata/gate/000002-20261213T180817Z): the drift stage's four failed cases, each
    explained by the host's starved-child signature, so the run judged nothing. Printed by preflight.py itself, so the
    line is the shape it prints, never a copy."""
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


def _lane_round(name: str, runner, ticks: int) -> list[dict]:
    """THE TRAIN LANE'S ROUND over one READY report whose stamps run the checks through `runner`: each tick runs the
    lane's two stamp steps in their order (train_lane.STAMP_STEPS) over the effects of their rows; each stamp the lane
    starts runs whole in this process as the detached one does (`ready.main`, its holds a planted Host), and is read back
    by `ready.answer`; the mark is the real one (`train.mark_red`). Returns, after each tick: the round's journal, the
    stamps' answers, the report's status and turn-back headings, its stamp, and the account's notices."""
    import train  # noqa: PLC0415
    import train_lane as tl  # noqa: PLC0415
    import train_state as ts  # noqa: PLC0415
    repo, report, fallback = _lane(name)
    tip = repo.git("rev-parse", "HEAD")
    lane = tl.lane_dir(report.parent / "coord", "operator")
    lane.mkdir(parents=True)
    host = _Host(repo, runner=runner)
    answers, notes = [], []
    clock = [1_797_000_000.0]

    def unstamped():
        rep = rd.reports.parse_report(report)
        return [train.Ready(rep.branch, rep, tip, "operator")] if rep.unstamped else []

    def stamp(req, answer):
        answer.parent.mkdir(parents=True, exist_ok=True)
        real = rd.real_host
        rd.real_host = lambda say, lock: host.host()
        try:
            rd.main(["stamp", req["report"], "--answer", str(answer), "--fallback", str(fallback)])
        finally:
            rd.real_host = real
        answers.append(json.loads(answer.read_text(encoding="utf-8")))
        return 9000 + len(answers)

    def now():
        clock[0] += 1
        return clock[0]

    used = {"unstamped": unstamped, "stamp": stamp, "stamp_answer": rd.answer, "now": now,
            "mark": lambda branch, heading, why: train.mark_red(rd.reports.parse_report(report), why, heading),
            "notify": lambda subject, body: notes.append(subject)}

    def unused(field):
        def call(*args):
            raise AssertionError(f"the stamp steps call no `{field}`")
        return call
    fx = tl.Effects(**{f.name: used.get(f.name, unused(f.name)) for f in dataclasses.fields(tl.Effects)
                       if f.name not in ("probe_worktree", "account")}, probe_worktree="", account="operator")
    after = []
    for _ in range(ticks):
        for step in tl.STAMP_STEPS.values():
            step(lane, fx, lambda line: None)
        rep = rd.reports.parse_report(report)
        after.append({"journal": [e["event"] for e in ts.read(ts.stamp_path(lane, rep.branch))],
                      "answers": [a["verdict"] for a in answers], "status": rep.status,
                      "turn_backs": rd.reports.turn_backs(report.read_text(encoding="utf-8")), "stamped": rep.stamped,
                      "notes": list(notes), "branch": rep.branch})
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


def case_o_a_red_beside_a_check_that_did_not_judge_is_red_and_names_both(expect):
    """DESIGN-landing-pipeline.md section 5.2: a red is never hidden by a loss beside it."""
    repo, report = _world("red-beside-died")
    before = report.read_text(encoding="utf-8")
    try:
        rd.stamp(report, runner=_runner(audits=AUDITS_DIED, preflight=RED_PREFLIGHT), say=lambda s: None)
        raised = None
    except rd.Refused as exc:
        raised = exc
    reds = [RED_PREFLIGHT.strip(), "not judged: === GATE AUDITS: printed no verdict line (the run died)"]
    expect.equal("a RED preflight beside audits that died: Red, its reds the RED line, then the audits named as not "
                 "judged; no audit finding is read from a run that judged nothing",
                 (type(raised).__name__, getattr(raised, "reds", None), getattr(raised, "findings", None)),
                 ("Red", reds, []))
    expect("and nothing is written to the report", report.read_text(encoding="utf-8") == before)
    repo, report, fallback = _lane("lane-red-beside-died")
    got = rd.lane_stamp(report, fallback, _Host(repo, runner=_runner(audits=AUDITS_DIED, preflight=RED_PREFLIGHT)).host(),
                        say=lambda s: None)
    expect.equal("the lane's form answers RED with the same reds", (got["verdict"], got["reds"], got["findings"]),
                 (rd.RED, reds, []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
