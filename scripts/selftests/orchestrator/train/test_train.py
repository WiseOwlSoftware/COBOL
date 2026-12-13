#!/usr/bin/env python3
"""Cases of train.py and the measurements it feeds (kb/Work PB6357 items 1 and 3): the READY branches, the membership
by the merge (`select`: stale, waits, chosen; no file rule), the bisection of a red train, the solo-landing refusal, a real build over a
scratch repository (adopted when built, a conflict a TrainError, the train's report, its record), the train and group records of landing_measure.py, and
the shape of enqueue.py's refusal and of the survey's READY state.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/train/test_train.py"""
from __future__ import annotations

import dataclasses
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

tr = selftest_cases.subject(__file__)   # scripts/orchestrator/train.py
import landing_measure as lm  # noqa: E402
import measured_params as mp  # noqa: E402
import owner  # noqa: E402
import reports  # noqa: E402

SCRIPTS = Path(__file__).resolve().parents[3]
GREEN_AUDITS = tr.AuditRun(tr.AUDITS_VERDICT + "GREEN — planted ===", (), {})

#: Every planted report is account lane `operator`'s, and so is the reading account.
ACCOUNTS = owner.Accounts("operator", (), {}.get)


def _report(d: Path, wave: int, letter: str, lead: str, status: str, branch: str, head: str, extra: str = "",
            stamped: bool = True) -> reports.Report:
    """A fix-lane report; a READY one carries its READY stamp at its HEAD unless `stamped` is False."""
    p = d / f"w{wave}{letter}-{lead}-report.md"
    stamp = f"**ready-check:** `{head}` · audits GREEN · preflight GREEN (9 classes)\n" if status == "READY" and stamped else ""
    p.write_text(f"{status}\n# {lead}\n**Status:** {status} · **branch:** `{branch}` · **HEAD:** `{head}` · **account:** `operator`{extra}\n"
                 f"{stamp}\n## Rule\nx\n", encoding="utf-8", newline="\n")
    rep = reports.parse_report(p)
    assert rep is not None
    return rep


def _ready(branch: str, tip: str = "a" * 12, wave: int = 1) -> "tr.Ready":
    d = scratch_dir("train-ready-")
    rep = _report(d, wave, branch[-1], "PB1", "READY", branch, tip)
    return tr.Ready(branch, rep, tip, "operator")


def case_010_a_ready_report_is_ready_never_finished(expect):
    d = scratch_dir("train-status-")
    rep = _report(d, 1, "a", "PB1", "READY", "worktree-x", "abc1234")
    done = _report(d, 1, "b", "PB2", "DONE", "worktree-y", "abc1234")
    expect.equal("a READY report reads READY, is no finished report (no review, finisher or landing takes it), DONE is not READY",
                 (rep.status, rep.ready, rep.finished, done.ready, done.finished), ("READY", True, False, False, True))
    bare = _report(d, 1, "c", "PB3", "READY", "worktree-z", "abc1234", stamped=False)
    older = _report(d, 1, "d", "PB4", "READY", "worktree-w", "def5678")
    older.path.write_text(older.path.read_text(encoding="utf-8").replace("**HEAD:** `def5678`", "**HEAD:** `fed8765`"),
                          encoding="utf-8", newline="\n")
    older = reports.parse_report(older.path)
    expect.equal("READY FOR A TRAIN REQUIRES THE STAMP AT ITS HEAD: a READY report with no stamp, or with one at an older "
                 "head, is not ready but unstamped (the train lane stamps it); a stamped one is not unstamped; DONE is "
                 "neither",
                 (bare.ready, bare.unstamped, older.ready, older.unstamped, rep.unstamped, done.unstamped),
                 (False, True, False, True, False, False))
    indexed = {r.lead: r for r in reports.report_index(d, lambda lead: False)}
    expect.equal("the survey's index carries both, read from the one predicate",
                 {k: (v.ready, v.unstamped) for k, v in indexed.items()},
                 {"PB1": (True, False), "PB2": (False, False), "PB3": (False, True), "PB4": (False, True)})


def case_020_select_decides_membership_by_the_merge(expect):
    a, b, c, d, e = (_ready(x, tip=x) for x in ("b-a", "b-b", "b-c", "b-d", "b-e"))
    clean = lambda ours, theirs: (True, f"{ours}+{theirs}")  # noqa: E731
    sel = tr.select([a, b, c, d, e], 3, "base", clean)
    expect.equal("every merge clean: the train takes the first N READY branches in order; a shared file holds none "
                 "(kb/Work PB6517: only a merge that really conflicts does)",
                 ([x.branch for x in sel.chosen], dict(sel.stale), dict(sel.waits)), (["b-a", "b-b", "b-c"], {}, {}))
    expect.equal("one past N waits for room", dict(sel.over),
                 {"b-d": "past the train size 3: the next train", "b-e": "past the train size 3: the next train"})
    expect.equal("N is a ceiling, never a quota", [x.branch for x in tr.select([a, b, c, d, e], 20, "base", clean).chosen],
                 ["b-a", "b-b", "b-c", "b-d", "b-e"])

    def merge(ours: str, theirs: str) -> tuple[bool, str]:
        if theirs == "b-b" and ours == "base":
            return False, "its merge conflicts in src/B.cs"           # b-b: stale against main
        if theirs == "b-c" and "b-a" in ours:
            return False, "its merge conflicts in src/A.cs"           # b-c: clean on main, conflicts with b-a
        return True, f"{ours}+{theirs}"
    sel = tr.select([a, b, c, d], 20, "base", merge)
    expect.equal("a branch that conflicts with the base is stale (SPLIT, its finisher merges main); one that conflicts only "
                 "with a chosen member waits READY on that member; the rest are the train (DESIGN-landing-pipeline.md 7.2)",
                 ([x.branch for x in sel.chosen], dict(sel.stale), dict(sel.waits), sel.base),
                 (["b-a", "b-d"], {"b-b": "its merge conflicts in src/B.cs"}, {"b-c": "b-a"}, "base"))
    sel = tr.select([b], 20, "base", merge)
    expect.equal("when nobody merges clean, nobody is chosen: no train is planned, so none is built with no outcome",
                 (sel.chosen, list(sel.stale)), ((), ["b-b"]))
    expect.equal("a READY branch carries no file set for a selection rule to read (the file-disjoint rule is gone)",
                 [f.name for f in dataclasses.fields(tr.Ready)], ["branch", "report", "tip", "owner"])
    expect.equal("a train of none is none", tr.select([], 5, "base", clean).chosen, ())


def case_025_select_and_build_over_a_real_repository(expect):
    """`merge_in_memory` (git merge-tree) against a scratch repository: stale, waits, clean; then `build` merges what select
    proved, adopts a train it already built, removes a half-built one, and refuses a conflict as TrainError CONFLICT."""
    d = scratch_dir("train-select-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n", "src/B.cs": "b\n", "src/C.cs": "c\n"})
    repo.origin(d / "origin.git")

    def branch(name: str, rel: str, text: str) -> None:
        repo.git("checkout", "-q", "-b", name, "main")
        repo.commit(name, {rel: text, f"DEVLOG/pending-{name}.md": f"## {name}\n"})
        repo.git("checkout", "-q", "main")
    branch("b-a", "src/A.cs", "a1\n")
    branch("b-old", "src/C.cs", "c1\n")
    branch("b-clash", "src/A.cs", "a2\n")
    branch("b-b", "src/B.cs", "b1\n")
    repo.commit("main moves C", {"src/C.cs": "c-main\n"})           # b-old is now stale against main
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    rdir = d / "reports"
    rdir.mkdir()
    ms = [tr.Ready(b, _report(rdir, 1, b[-1], f"PB{i}", "READY", b, repo.git("rev-parse", b)), repo.git("rev-parse", b), "operator")
          for i, b in enumerate(["b-a", "b-old", "b-clash", "b-b"], 1)]
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        base = repo.git("rev-parse", "origin/main")
        sel = tr.select(ms, 20, base, tr.merge_in_memory)
        expect.equal("git merge-tree decides: b-old stale against main (C.cs), b-clash waits on b-a (A.cs), b-a and b-b ride",
                     ([m.branch for m in sel.chosen], {k: "src/C.cs" in v for k, v in sel.stale.items()}, dict(sel.waits)),
                     (["b-a", "b-b"], {"b-old": True}, {"b-clash": "b-a"}))
        expect.equal("select made no worktree and moved no ref",
                     (repo.git("rev-parse", "main") == base, repo.git("worktree", "list").count("\n")), (True, 0))
        first = tr.build(list(sel.chosen), "T1", d / "wt", 1, 1, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base)
        again = tr.build(list(sel.chosen), "T1", d / "wt", 1, 1, rdir, audits=lambda wt, b: 1 / 0, base=base)
        expect.equal("a train already built is adopted, not built again (no audit run, the same members)",
                     ([m.branch for m in again[1]], again[0], again[2]), ([m.branch for m in first[1]], "train-T1", {}))
        repo.git("worktree", "add", "-q", "-b", "train-T2", str(d / "wt2"), base)          # a build that died midway
        tr.build([ms[0]], "T2", d / "wt2", 1, 2, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base)
        expect.equal("a half-built train (its branch and worktree, no report) is removed and built again",
                     ((d / "wt2/src/A.cs").read_text(), tr.pending_report("T2", rdir).is_file()), ("a1\n", True))
        try:
            tr.build([ms[0], ms[2]], "T3", d / "wt3", 1, 3, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base)
            kind = None
        except tr.TrainError as exc:
            kind = exc.kind
        expect.equal("a merge that conflicts at the build is TrainError CONFLICT: nothing is dropped, and the member's report "
                     "stays READY (the lane plans again)",
                     (kind, reports.parse_report(ms[2].report.path).ready), ("CONFLICT", True))
    finally:
        tr.REPO = saved


def case_030_a_red_train_is_bisected_by_halves_to_one_branch(expect):
    members = [f"b{i}" for i in range(8)]
    for red in members:
        state = {"members": members, "lo": 0, "hi": len(members)}
        out, asked, green = tr.bisect_next(state, None), 0, None
        while "red" not in out:
            asked += 1
            subset = out["ask"]
            green = red not in subset      # the gate of the subset is red exactly when it holds the red branch
            out = tr.bisect_next(out, green)
        # an odd index is the second half of the last pair: left by elimination, so gated alone before it is named
        by_elimination = members.index(red) % 2
        expect.equal(f"bisecting 8 members with {red} red ends on it in log2(8) = 3 gates, plus its own gate when only "
                     "elimination named it", (out["red"], asked), (red, 3 + by_elimination))
    one = tr.bisect_next({"members": ["only"], "lo": 0, "hi": 1}, None)
    expect.equal("a train of one is its own red branch, with no gate", one["red"], "only")
    flake = tr.bisect_next(tr.bisect_next(tr.bisect_next({"members": ["a", "b"], "lo": 0, "hi": 2}, None), True), True)
    expect.equal("a red no gate reproduces (a GREEN, then the member elimination left GREEN alone) names nobody "
                 "(kb/Work PB6487 addendum 2026-11-29)", ("red" in flake, flake.get("unreproduced")), (False, True))
    sample = tr.bisect_next({"members": ["only"], "lo": 0, "hi": 1, "confirmed": False}, None)
    expect.equal("an unconfirmed start (a hang) gates even a train of one again before it names it", sample.get("ask"), ["only"])
    expect.equal("... and names it when that gate fails again", tr.bisect_next(sample, False).get("red"), "only")
    odd = tr.bisect_next({"members": list("abcde"), "lo": 0, "hi": 5}, None)
    expect.equal("an odd train gates the larger first half", odd["ask"], list("abc"))
    try:
        tr.bisect_next({"members": ["a"], "lo": 1, "hi": 1}, None)
        refused = False
    except ValueError:
        refused = True
    expect("an empty range is refused, never read as a result", refused)


def case_040_ready_branches_are_the_newest_report_covering_the_tip(expect):
    d = scratch_dir("train-ready-branches-")
    old = _report(d, 1, "a", "PB1", "READY", "b-old", "1111111")
    resumed = _report(d, 1, "b", "PB2", "READY", "b-resumed", "2222222")
    gone = _report(d, 1, "c", "PB3", "READY", "b-gone", "3333333")
    landed_ = _report(d, 1, "d", "PB4", "READY", "b-landed", "4444444")
    done = _report(d, 1, "e", "PB5", "DONE", "b-done", "5555555")
    redone = _report(d, 1, "f", "PB6", "READY", "b-redone", "6666666")
    redone_after = _report(d, 2, "f", "PB6", "DONE", "b-redone", "6666666")    # a later DONE report supersedes the READY one
    bare = _report(d, 1, "g", "PB7", "READY", "b-bare", "7777777", stamped=False)   # READY written before the stamp existed
    bare_moved = _report(d, 1, "h", "PB8", "READY", "b-bare-moved", "8888888", stamped=False)
    tips = {"b-old": "11111119", "b-resumed": "9999999", "b-landed": "44444449", "b-done": "55555559", "b-redone": "66666669",
            "b-bare": "77777779", "b-bare-moved": "9999998"}
    reps = [old, resumed, gone, landed_, done, redone, redone_after, bare, bare_moved]
    ready, refused = tr.ready_branches(reps, tips.get, lambda b: b == "b-landed", accounts=ACCOUNTS)
    expect.equal("READY: the newest report is READY (stamped at its HEAD), the tip is its HEAD (a prefix match: reports "
                 "write 9 or 12 characters), the branch is not on main", [r.branch for r in ready], ["b-old"])
    expect.equal("a READY report whose branch moved on or is gone, or that has no stamp at its HEAD, is named with its "
                 "reason, never silently dropped; a landed one is no longer waiting",
                 sorted(refused), ["b-bare", "b-bare-moved", "b-gone", "b-resumed"])
    expect.equal("the reason names the heads; an unstamped one waits for the train lane's stamp",
                 ("9999999" in refused["b-resumed"] and "2222222" in refused["b-resumed"], refused["b-bare"]),
                 (True, tr.UNSTAMPED))
    expect.equal("the branches the train lane stamps: READY in all but the stamp (a moved one is no branch to stamp)",
                 [r.branch for r in tr.unstamped_branches(reps, tips.get, lambda b: b == "b-landed", accounts=ACCOUNTS)],
                 ["b-bare"])


def case_050_a_solo_landing_is_refused_while_ready_branches_wait(expect):
    w = ["b1", "b2"]
    expect.equal("a plain branch lands solo only when nothing waits",
                 (tr.solo_refusal("fix", [], False, None, False) is None, tr.solo_refusal("fix", w, False, None, False) is None),
                 (True, False))
    why = tr.solo_refusal("fix", w, False, None, False)
    expect.equal("the refusal names the waiting branches and the way out", why is not None and "b1, b2" in why and "--solo" in why, True)
    expect.equal("a train, a --lane or --fix-first landing, and one the owner exempts (his words) pass",
                 (tr.solo_refusal("train-1", w, True, None, False), tr.solo_refusal("fix", w, False, None, True),
                  tr.solo_refusal("fix", w, False, "owner 2026-11-28: land it alone", False)), (None, None, None))
    # An inert change lands alone; a refusal says who retries it, and when nothing will, gives the command
    orphan = tr.solo_refusal("notes-x", w, False, None, False, retried=False)
    expect.equal("an INERT change passes; a refusal of a branch no report names says NOTHING retries it and gives the "
                 "command; one a report names is retried by the landing lane",
                 (tr.solo_refusal("notes-x", w, False, None, False, inert=True),
                  orphan is not None and "NOTHING retries this landing" in orphan
                  and "python scripts/orchestrator/enqueue.py land notes-x" in orphan,
                  "retried by the landing lane once none waits" in why),
                 (None, True, True))
    repo = ScratchRepo.init(scratch_dir("train-inert-") / "r")
    (repo.path / "src").mkdir()
    (repo.path / "src" / "A.cs").write_text("class A {}\n", encoding="utf-8", newline="\n")
    repo.git("add", "-A")
    repo.git("commit", "--quiet", "-m", "base")
    base = repo.git("rev-parse", "HEAD")
    (repo.path / "kb" / "Work").mkdir(parents=True)
    (repo.path / "kb" / "Work" / "PB9.md").write_text("---\nid: PB9\n---\n", encoding="utf-8", newline="\n")
    repo.git("add", "-A")
    repo.git("commit", "--quiet", "-m", "a note")
    notes_tip = repo.git("rev-parse", "HEAD")
    (repo.path / "src" / "A.cs").write_text("class A { int x; }\n", encoding="utf-8", newline="\n")
    repo.git("commit", "--quiet", "-am", "code")
    expect.equal("inert_change: a notes-only change is inert, one that edits code is not, an unreadable base is not",
                 (tr.inert_change(repo.path, base, notes_tip), tr.inert_change(repo.path, base, repo.git("rev-parse", "HEAD")),
                  tr.inert_change(repo.path, "0" * 40, notes_tip)), (True, False, False))
    rd = scratch_dir("train-retries-")
    _report(rd, 1, "a", "PB1", "READY", "b-a", "1111111")
    expect.equal("lane_retries: the landing lane retries a branch a fix-lane report names, and no other",
                 (tr.lane_retries("b-a", rd), tr.lane_retries("notes-x", rd)), (True, False))
    d = scratch_dir("train-waiting-")
    rep = _report(d, 1, "a", "PB1", "READY", "b-a", "1111111")
    inner = _report(d, 1, "b", "PB2", "READY", "b-b", "2222222")
    bare = _report(d, 1, "c", "PB3", "READY", "b-c", "3333333", stamped=False)
    waiting = tr.waiting_ready([rep, inner, bare], {"b-a": "11111119", "b-b": "22222229", "b-c": "33333339"}.get,
                               lambda b: False, inside=lambda b: b == "b-b", excluding=["b-z"], accounts=ACCOUNTS)
    expect.equal("a READY branch the landing branch contains is not waiting; one the train lane stamps first waits for a "
                 "train too", waiting, ["b-a", "b-c"])
    train_rep = _report(d, 3, "t1", "PB1", "DONE", "worktree-q", "9999999", extra=" · **Train:** `20261128T000000Z`")
    expect.equal("a train is a train-<id> branch or one whose newest report carries a Train: header",
                 (tr.is_train("train-1", []), tr.is_train("worktree-q", [train_rep]), tr.is_train("worktree-r", [rep])),
                 (True, True, False))


def case_060_build_merges_the_train_and_writes_its_report(expect):
    d = scratch_dir("train-build-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n", "src/B.cs": "b\n", "src/C.cs": "c\n"})
    repo.origin(d / "origin.git")
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")

    def branch(name: str, rel: str, text: str) -> None:
        repo.git("checkout", "-q", "-b", name, "main")
        repo.commit(name, {rel: text, f"DEVLOG/pending-{name}.md": f"## {name}\n"})
        repo.git("checkout", "-q", "main")
    branch("b-a", "src/A.cs", "a1\n")
    branch("b-b", "src/B.cs", "b1\n")
    rdir = d / "reports"
    rdir.mkdir()
    ms = [tr.Ready(b, _report(rdir, 1, b[-1], f"PB{i}", "READY", b, repo.git("rev-parse", b)), repo.git("rev-parse", b), "operator")
          for i, b in enumerate(["b-a", "b-b"], 1)]
    saved = tr.REPO
    tr.REPO = repo.path
    settled: list[tuple[Path, str]] = []   # (worktree, its head) each time the build settles (DESIGN-landing-pipeline.md section 5.3)
    try:
        branch_, merged, dropped = tr.build(ms, "T1", d / "wt", 1, 1, rdir, audits=lambda wt, b: GREEN_AUDITS,
                                            settle=lambda wt: settled.append((wt, repo.git("rev-parse", "HEAD", cwd=wt))))
    finally:
        tr.REPO = saved
    expect.equal("the build settles once, in the train's worktree, after the clean merges and before the audits",
                 [(w, h) for w, h in settled], [(d / "wt", repo.git("rev-parse", "train-T1"))])
    expect.equal("the train branch is train-<id>, holding the members that merged", (branch_, [m.branch for m in merged]),
                 ("train-T1", ["b-a", "b-b"]))
    wt = ScratchRepo(d / "wt")
    expect.equal("the worktree is left clean, with every merged member's work and both pending "
                 "DEVLOG entries (the stamp folds them into the train's one entry)",
                 (wt.git("status", "--porcelain"), (d / "wt/src/A.cs").read_text(), (d / "wt/src/B.cs").read_text(),
                  sorted(p.name for p in (d / "wt/DEVLOG").glob("pending-*.md"))),
                 ("", "a1\n", "b1\n", ["pending-b-a.md", "pending-b-b.md"]))
    pend = rdir / "w1t1-PB1-report.md.pending"
    expect.equal("the build writes the train's report as .pending: no report reader sees a DONE report before the gate measured "
                 "the train (review R1-2), and a second train of the wave numbers past it",
                 (pend.is_file(), [p_.name for p_ in rdir.glob("w1t*-report.md")], tr.pending_report("T1", rdir) == pend),
                 (True, [], True))
    for ok, line in ((False, "no gate run covers the tip"), (True, "run 000002 covers it")):
        seen = []
        try:
            out = tr.release(pend, lambda w, h, b_, ok=ok, line=line: (seen.append((w, h, b_)) or (ok, line)))
        except tr.TrainError as exc:
            out = None
            msg = str(exc)
        if not ok:
            expect.equal("a train whose gate is not GREEN at its tip is NOT released: no report, the pending file stays",
                         (out, msg.startswith("NOT_GREEN: NOT RELEASED"), pend.is_file(), (rdir / "w1t1-PB1-report.md").exists()),
                         (None, True, True, False))
    rep = reports.parse_report(rdir / "w1t1-PB1-report.md")
    expect.equal("a GREEN gate at the train worktree's tip releases it: the report is DONE, names the train branch and head (so the "
                 "review lane reviews the ONE branch), every member, and carries the gate evidence",
                 (rep is not None and rep.finished, rep and rep.branch, rep and rep.head and rep.head.startswith(wt.git("rev-parse", "HEAD")[:12]),
                  all(b in (rdir / "w1t1-PB1-report.md").read_text(encoding="utf-8") for b in ("b-a", "b-b", "run 000002 covers it")),
                  pend.exists(), str(seen[0][0]) == str(d / "wt")),
                 (True, "train-T1", True, True, False, True))


def case_070_the_train_and_group_records_feed_the_measured_parameters(expect):
    d = scratch_dir("train-measure-")
    r = lm.record_train(d, "T1", n_cap=20, size=12, fixes=15, members=["a"], dropped=["z"])
    expect.equal("a train is recorded when it is built: no outcome yet, so no gates counted",
                 (r["train"], r["size"], r["fixes"], r.get("outcome"), r.get("gates")), ("T1", 12, 15, None, None))
    r = lm.record_train(d, "T1", outcome="red", bisect_gates=4)
    expect.equal("the gate's outcome patches it: gates = 1 + bisect gates, and the build's fields stay",
                 (r["outcome"], r["gates"], r["size"], r["dropped"]), ("red", 5, 12, ["z"]))
    expect.equal("one record per train, upserted", len(mp.read(d / mp.TRAIN_FILE)), 1)
    for bad in (dict(outcome="amber", size=1), dict(size=-1)):
        try:
            lm.record_train(d, "T2", n_cap=20, fixes=1, **bad)
            refused = False
        except ValueError:
            refused = True
        expect(f"a train record with {bad} is refused", refused)
    try:
        lm.record_train(d, "T9", outcome="green")
        refused = False
    except ValueError:
        refused = True
    expect("the first record of a train names n_cap, size and fixes", refused)
    lm.record_group(d, "w1a", notes=3, files=5, tokens=300_000, cap=8)
    g = lm.record_group(d, "w1a", notes=3, files=5, tokens=330_000, cap=8)
    expect.equal("a group is recorded once, upserted; tokens per fix by size is what the cap is judged by",
                 (len(mp.read(d / mp.GROUP_FILE)), g["tokens"], mp.tokens_per_fix_by_size(mp.read(d / mp.GROUP_FILE))),
                 (1, 330_000, {3: [110_000.0]}))
    rules = {"train": {"n_start": 20, "n_min": 4, "n_max": 30, "window": 5, "min_samples": 3, "shrink_red_rate": 0.5},
             "wave": {"pack_notes_cap": 8, "pack_min_samples": 3}}
    text = "\n".join(lm.train_summary(d, rules, 11))
    expect.equal("the summary prints the trains by size, the N in force and its reason, tokens per fix by group size and the "
                 "cap in force",
                 all(s in text for s in ("size 12: 1 train(s), 1 red, 0.33 gates per fix",
                                         "train size N in force: 20", "3 note(s): 1 group(s), median 110000 tokens per fix",
                                         "group pack cap in force: 8")), True)


def case_080_enqueue_refuses_a_solo_landing_before_it_merges_or_queues(expect):
    src = (SCRIPTS / "orchestrator" / "enqueue.py").read_text(encoding="utf-8")
    land = src[src.index("\ndef land("):src.index("\ndef _stamp(")]
    expect.equal("land asks train.solo_refusal after the land lock and before the queue guard, the review, the merge and the stamp",
                 [land.index(k) for k in ("train.solo_refusal", "st, detail = state()", "review(branch, wt, base)", "merge(wt, branch, base)")]
                 == sorted(land.index(k) for k in ("train.solo_refusal", "st, detail = state()", "review(branch, wt, base)", "merge(wt, branch, base)")),
                 True)
    expect.equal("the refusal is exit 18 (a wait, nothing ran, no report line), which the landing lane retries once none waits (review R1-1)",
                 ('return end(EXIT_TRAIN_WAITING, f"REFUSED — {why}")' in land and 'blocked(branch, wt, f"BLOCKED: enqueue — {why}")' not in land), True)
    import land_lane as ll
    from enqueue import EXIT_TRAIN_WAITING
    expect.equal("the lane files exit 18 with the retry-when-free waits, not the retry-once exits",
                 (EXIT_TRAIN_WAITING in ll.WAITS, ll.classify({"rc": EXIT_TRAIN_WAITING}) == ll.FREE,
                  ll.classify({"rc": 2}) == ll.ONCE), (True, True, True))
    expect.equal("an unreadable worktree is not free for exit 18",
                 ll.wait_free(EXIT_TRAIN_WAITING, str(scratch_dir("train-nowt-")))[0], False)
    expect.equal("`land --solo` and the exemption of a --lane or --fix-first landing are wired",
                 ('lnd.add_argument("--solo"' in src and "solo=a.solo" in src and "bool(lane or first)" in land), True)


def case_090_the_survey_names_a_ready_branch_and_carries_it_through_a_train(expect):
    src = (SCRIPTS / "prune_worktrees.py").read_text(encoding="utf-8")
    expect.equal("READY is a lifecycle state, a carried one (a train branch that contains a READY branch carries it), and is "
                 "decided from a READY report that covers the tip",
                 ("'READY'" in src.split("STATES = (", 2)[1].split(")", 1)[0]
                  and "CARRIED_STATES = ('DECISION', 'READY', 'WAITING FOR REVIEW')" in src
                  and "(rep.ready or rep.unstamped) and rep.head and row.report_since == []" in src), True)
    import prune_worktrees as pw  # noqa: PLC0415
    d = scratch_dir("train-survey-")
    _report(d, 1, "a", "PB1", "READY", "b-a", "1111111")
    _report(d, 1, "b", "PB2", "READY", "b-b", "2222222", stamped=False)
    got = {}
    for rep in reports.report_index(d, lambda lead: False):
        row = pw.Row(rep.path.name, "UNLANDED", [], [], 1, None, None, 0, 999.0, "", rep, tip=rep.head or "",
                     report_since=[])
        got[rep.lead] = pw.lifecycle(row, in_flight_slugs=set(), min_age=60)
    expect.equal("a stamped READY branch waits for a train; one with no stamp at its HEAD is READY too, the train lane's to "
                 "stamp: never stalled, never a decision",
                 {k: (s, "waits for a train" in w, "the train lane stamps it" in w) for k, (s, w) in got.items()},
                 {"PB1": ("READY", True, False), "PB2": ("READY", False, True)})
    import train_state as ts  # noqa: PLC0415
    rep = next(r for r in reports.report_index(d, lambda lead: False) if r.lead == "PB2")
    row = pw.Row("b-b", "UNLANDED", [], [], 1, None, None, 0, 999.0, "", rep, tip=rep.head or "", report_since=[])
    why = "2 stamps started at 2222222 and none left it stamped; the last STAMP_DIED: the stamp ended with no answer"
    rounds = {"stamping": ts.Stamp("b-b", "2222222", phase=ts.STAMPING, tries=1),
              "parked": ts.Stamp("b-b", "2222222", phase=ts.PARKED, tries=2, parked={"why": why}),
              "parked at another head": ts.Stamp("b-b", "9999999", phase=ts.PARKED, tries=2, parked={"why": "x"})}
    got = {k: pw.lifecycle(row, in_flight_slugs=set(), min_age=60, stamps={"b-b": st}) for k, st in rounds.items()}
    expect.equal("the train lane's stamp round decides the row: one stamping reads READY, being stamped; one the "
                 "lane PARKED at the report's HEAD is a DECISION naming the park's reason; a round of another HEAD is "
                 "not this report's",
                 {k: (s, "being stamped by the train lane" in w, why in w, "the train lane stamps it" in w)
                  for k, (s, w) in got.items()},
                 {"stamping": ("READY", True, False, False), "parked": ("DECISION", False, True, False),
                  "parked at another head": ("READY", False, False, True)})


def case_100_a_released_unlanded_train_carries_its_members_so_plan_never_picks_them_again(expect):
    # A train released as a report and not yet landed carries its members: `train.py plan` never proposes them again.
    d = scratch_dir("train-released-")
    a = _report(d, 1, "a", "PB1", "READY", "b-a", "1111111")
    b = _report(d, 1, "b", "PB2", "READY", "b-b", "2222222")
    _report(d, 1, "c", "PB3", "READY", "b-c", "3333333")
    ms = [tr.Ready("b-a", a, "11111119", "operator"), tr.Ready("b-b", b, "22222229", "operator")]
    name, text = tr.train_report("T7", "train-T7", str(d / "wt"), "f" * 40, "e" * 40, 1, "PB1", 1, ms, {})
    (d / name[:-len(tr.PENDING)]).write_text(text.replace(tr.GATE_PLACEHOLDER, "GREEN: run 3"), encoding="utf-8", newline="\n")
    tips = {"b-a": "11111119", "b-b": "22222229", "b-c": "33333339", "train-T7": "e" * 40}
    carried = tr.live_trains(d, tips.get, lambda br: False)
    ready, refused = tr.ready_branches(reports.load_reports(d), tips.get, lambda br: False, carried, accounts=ACCOUNTS)
    expect.equal("a RELEASED (DONE) train whose branch is not landed carries its members: plan offers only the rest",
                 ([r.branch for r in ready], sorted(refused)), (["b-c"], ["b-a", "b-b"]))
    expect.equal("once the train branch lands, it carries nothing (its members are on main)",
                 tr.live_trains(d, tips.get, lambda br: br == "train-T7"), {})
    src = (SCRIPTS / "orchestrator" / "train.py").read_text(encoding="utf-8")
    body = src[src.index("\ndef main("):]
    expect("`train.py plan`, `build` and `waiting` read the live trains",
           "carried = live_trains(coord.reports_dir()" in body and "ready_branches(reps, tip_of, landed, carried, accounts=accounts)" in body)


def case_105_a_train_refused_at_enqueue_releases_its_members_and_a_newer_ready_wins(expect):
    # A train refused at enqueue (exit 6 by code_read_landing.py) releases its members: a member that re-reports READY
    # at a new head can be taken by a train, and is never "carried by train ..." for a refused one.
    d = scratch_dir("train-refused-")
    a = _report(d, 1, "a", "PB1", "READY", "b-a", "1111111")
    b = _report(d, 1, "b", "PB2", "READY", "b-b", "2222222")
    ms = [tr.Ready("b-a", a, "11111119", "operator"), tr.Ready("b-b", b, "22222229", "operator")]

    def released(tid: str, k: int, members) -> None:
        name, text = tr.train_report(tid, f"train-{tid}", str(d / "wt"), "f" * 40, "e" * 40, 1, "PB1", k, members, {})
        (d / name[:-len(tr.PENDING)]).write_text(text.replace(tr.GATE_PLACEHOLDER, "GREEN: run 3"), encoding="utf-8",
                                                 newline="\n")

    released("T8", 1, ms)
    tips = {"b-a": "11111119", "b-b": "22222229", "train-T8": "e" * 40, "train-T9": "e" * 40}
    expect.equal("a released, unlanded train carries its members at the tips it merged",
                 tr.live_trains(d, tips.get, lambda br: False), {"b-a": "T8", "b-b": "T8"})
    a2 = _report(d, 2, "a", "PB1", "READY", "b-a", "aaaa1111")   # A's agent went on: a newer READY report at a new head
    tips["b-a"] = "aaaa1111f"
    ready, refused = tr.ready_branches(reports.load_reports(d), tips.get, lambda br: False,
                                       tr.live_trains(d, tips.get, lambda br: False), accounts=ACCOUNTS)
    expect.equal("a member whose tip is no longer the one the train merged is not carried: its newer READY rides the next "
                 "train, and the member still at its merged tip stays carried",
                 ([r.branch for r in ready], sorted(refused)), (["b-a"], ["b-b"]))
    changes = {"11111119": ["src/A.cs"], "aaaa1111f": ["src/A.cs"], "22222229": ["src/B.cs", "kb/Work/PB2.md"]}
    asked: list[tuple[str, str]] = []

    def changed_since(base: str, tip: str) -> list[str]:
        asked.append((base, tip))
        return changes[tip]
    first = tr.refuse("train-T8", "code_read_landing.py: 25 stored code reads name code the move took away", d, tips.get,
                      changed_since=changed_since)
    expect.equal("a released train refused at enqueue is shelved with the refusal, carries nothing, and returns every "
                 "member to the next train (a refusal that names no member's path blames no member)",
                 (first and first.shelved.name, first and first.ready, first and first.split,
                  tr.live_trains(d, tips.get, lambda br: False),
                  first and tr.REFUSED in first.shelved.read_text(encoding="utf-8")),
                 ("w1t1-PB1-report.md.red", ["b-a", "b-b"], [], {}, True))
    ready, _ = tr.ready_branches(reports.load_reports(d), tips.get, lambda br: False,
                                 tr.live_trains(d, tips.get, lambda br: False), accounts=ACCOUNTS)
    expect.equal("... so both are READY branches again", sorted(r.branch for r in ready), ["b-a", "b-b"])
    expect.equal("the members' paths are measured from the train's base at the tips it merged, only for a member still there",
                 sorted(asked), [("ffffffffffff", "22222229")])
    released("T9", 2, [tr.Ready("b-a", a2, "aaaa1111f", "operator"), ms[1]])
    second = tr.refuse("train-T9", "code_read_landing.py: the same 25 code reads", d, tips.get, changed_since=changed_since)
    newest = tr.newest_by_branch(reports.load_reports(d))
    expect.equal("a SECOND refusal at the same tips that names no member's path still blames nobody (branch review R1-1 of "
                 "PB6501: an innocent member sent to a finisher with nothing to fix); the next train's pre-check and gate "
                 "run the same checks and attribute a repeat",
                 (second and second.ready, second and second.split, newest["b-b"].status, newest["b-a"].status),
                 (["b-a", "b-b"], [], "READY", "READY"))
    released("T10", 3, [tr.Ready("b-a", a2, "aaaa1111f", "operator"), ms[1]])
    # The log as `enqueue.py land` writes it (the refused train log of a land-lane
    # attempt): a PASSING landing_check.py prints an in-flight overlap warning naming src/A.cs, then the refusing
    # code_read_landing.py names src\B.cs. Only the refusing check's lines are evidence (`enqueue.refusing_output`).
    import enqueue  # noqa: PLC0415  (the writer of the landing's log and of its one reader)
    printed = {"orchestrator/landing_check.py": "⚠ landing check: edits src/A.cs#A.Run with worktree wf-x: this landing "
                                                "proceeds\n=== LANDING CHECK: PASS (0 stop(s), 1 warning(s)) ===",
               "spec/code_read_landing.py": "⛔ code_read_landing: this change moves code ...\n"
                                            "    VII.4.3-SR2: src\\B.cs#Binder.Run no longer resolves"}
    said: list[str] = []

    def run(check, args) -> int:
        said.extend(printed.get(check.command[0], "").splitlines())
        return 1 if check.command[0] == "spec/code_read_landing.py" else 0
    rc = enqueue.run_checks("S", "B", run, say=said.append)
    log = "\n".join(said)
    evidence = "\n".join(enqueue.refusing_output(log))
    expect.equal("the refusing check's own lines are its evidence: never a passing check's warning, nor enqueue's verdict; "
                 "a log written before the check marks yields none",
                 (rc, "src/A.cs" in evidence, "src\\B.cs" in evidence, "⛔ enqueue" in evidence,
                  enqueue.refusing_output("⚠ landing check: edits src/A.cs\n⛔ code_read_landing: src/B.cs")),
                 (6, False, True, False, []))
    expect.equal("the whole log would name both members (what the refusal must not read)",
                 sorted(tr.path_offenders(log.splitlines(), {"b-a": ["src/A.cs"], "b-b": ["src/B.cs"]})), ["b-a", "b-b"])
    third = tr.refuse("train-T10", "CODE READS refused (above)", d, tips.get, evidence=evidence,
                      changed_since=changed_since)
    newest = tr.newest_by_branch(reports.load_reports(d))
    text_b = newest["b-b"].path.read_text(encoding="utf-8")
    expect.equal("a refusal whose refusing check names a path a member changes (either slash) turns THAT member SPLIT at "
                 "once, the line quoted (a landing check is deterministic: it would refuse the same tip again); the others, "
                 "a member a passing check's warning names among them, are READY again",
                 (third and third.ready, third and third.split, newest["b-b"].status, newest["b-a"].status,
                  tr.REFUSED in text_b, "naming src/B.cs" in text_b),
                 (["b-a"], ["b-b"], "SPLIT", "READY", True, True))
    expect.equal("a branch with no released train report is refused nothing", tr.refuse("train-none", "x", d, tips.get), None)


def case_110_a_train_s_gates_are_counted_from_its_gate_records(expect):
    import json
    import time
    d = scratch_dir("train-gates-")
    wt = d / "wt"
    root = wt / "TestResults" / "build-local"
    for i, v in enumerate(["RED — RETIRED NAMES audit", "RED — 1 failed [Unit]", "GREEN — 72000 passed",
                           "GREEN — REUSED: tree abc at head def was gated", "NOT RUN [interpreter] — no python"], 1):
        r = root / f"{i:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(1_800_000_000 + i))}"
        r.mkdir(parents=True)
        (r / "verdict.json").write_text(json.dumps({"verdict": v, "line": v, "head": "e" * 40}), encoding="utf-8", newline="\n")
    expect.equal("the gates a train ran: every GREEN or RED record, never a REUSED answer or a NOT RUN",
                 (tr.counted_gates(wt), tr.counted_gates(d / "none")), (3, 1))
    rdir = d / "reports"
    rdir.mkdir()
    ms = [tr.Ready("b-a", _report(rdir, 1, "a", "PB1", "READY", "b-a", "1111111"), "1111111", "operator")]
    name, text = tr.train_report("T8", "train-T8", str(wt), "f" * 40, "e" * 40, 1, "PB1", 1, ms, {})
    (rdir / name[:-len(tr.PENDING)]).write_text(text, encoding="utf-8", newline="\n")
    cdir = d / "coord"
    cdir.mkdir()
    lm.record_train(cdir, "T8", n_cap=20, size=1, fixes=3, members=["b-a"])
    rec = tr.record_outcome(cdir, "T8", "green", 0, rdir)
    expect.equal("`record --outcome green` counts the train worktree's gates (3: two RED fixed on the train branch, then GREEN), "
                 "never 1", (rec["gates"], rec["own_gates"]), (3, 3))
    rec = tr.record_outcome(cdir, "T8", "red", 2, rdir)
    expect.equal("a bisection's subset gates add to them", rec["gates"], 5)


def _scratch_train(d: Path, branches: dict[str, dict[str, str]]):
    """A scratch repository with an origin and one READY branch per entry ({branch: its files}), and their READY reports."""
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"src/A.cs": "a\n", "src/B.cs": "b\n"})
    repo.origin(d / "origin.git")
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    for name, files in branches.items():
        repo.git("checkout", "-q", "-b", name, "main")
        repo.commit(name, files)
        repo.git("checkout", "-q", "main")
    rdir = d / "reports"
    rdir.mkdir()
    ms = [tr.Ready(b, _report(rdir, 1, chr(ord("a") + i), f"PB{i + 1}", "READY", b, repo.git("rev-parse", b)),
                   repo.git("rev-parse", b), "operator")
          for i, b in enumerate(branches)]
    return repo, rdir, ms


def case_130_the_audits_only_output_is_read_as_the_gate_prints_it(expect):
    from gate_host import Host  # noqa: PLC0415  (the real printer of the audit blocks)

    class Planted(Host):
        def audit_commands(self, tooling):
            return (("RETIRED NAMES", ["-c", "print('    kb/Work/PB9.md:64: spells an old name'); raise SystemExit(1)"]),
                    ("SELF-TESTS", ["-c", "print('self-test scripts/x.py: GREEN in 1s')"]))

        def audit_prerequisites(self):
            return ()
    d = scratch_dir("train-audit-parse-")
    lines: list[str] = []
    reds = Planted(d).audits(lambda **kw: kw, lines.append, True, None)
    run = tr.parse_audits("\n".join(lines + [f"{tr.AUDITS_VERDICT}RED — {'; '.join(reds)} — planted ==="]))
    expect.equal("the gate's own audit blocks (Host.audits, the real printer) parse to the red audit and its finding lines; "
                 "a passed self-test's line is no finding",
                 (run.green, run.reds, run.findings.get("RETIRED NAMES")),
                 (False, ("RETIRED NAMES",), ("    kb/Work/PB9.md:64: spells an old name",)))
    off = tr.audit_offenders(run, {"b-doc": ["kb/Work/PB9.md", "DEVLOG/pending-x.md"], "b-near": ["Work/PB9.md", "kb/Work/PB9.m"],
                                   "b-other": ["src/A.cs"]})
    expect.equal("the member that changes the path a red audit names is the offender, named with the audit and the line; a "
                 "path that only shares a suffix or a prefix with it is not",
                 (sorted(off), "RETIRED NAMES names kb/Work/PB9.md" in off.get("b-doc", "")), (["b-doc"], True))
    expect.equal("a GREEN run blames nobody, and a red no member's path explains blames nobody (the gate decides)",
                 (tr.audit_offenders(GREEN_AUDITS, {"b": ["src/A.cs"]}), tr.audit_offenders(run, {"b-other": ["src/A.cs"]})),
                 ({}, {}))


def case_132_a_path_is_named_in_a_ci_log_s_absolute_spelling_and_a_tool_s_relative_one(expect):
    # The FAIL lines of a merge group's failed log on Linux: the repository spelled from the runner's
    # checkout, so `.githooks/pre-commit` stands after `/home/runner/work/COBOL/COBOL/`.
    ci = ["audits (selftests)\tScript self-tests\t2026-12-13T02:37:10.5571365Z     FAIL     git's pre-commit hook refuses "
          "the mid-gate commit: hint: The '/home/runner/work/COBOL/COBOL/.githooks/pre-commit' hook was ignored because "
          "it's not set as executable.",
          "audits (selftests)\tScript self-tests\t2026-12-13T02:37:10.5582300Z     === "
          "scripts/selftests/hooks/lease_commit_guard/test_guard.py: FAIL (2 cases, 11 expectations, 1 failed) ==="]
    members = {"b-hook": [".githooks/pre-commit"], "b-test": ["scripts/selftests/hooks/lease_commit_guard/test_guard.py"],
               "b-other": ["githooks/pre-commit", "COBOL/.githooks/pre-commi"]}
    expect.equal("a CI log's absolute spelling names the member that changes the repository path; the test's own path "
                 "names its member; a path the absolute one only ends with at no boundary, or a prefix of it, does not",
                 {m: p for m, (p, _) in tr.path_offenders(ci, members).items()},
                 {"b-hook": ".githooks/pre-commit", "b-test": "scripts/selftests/hooks/lease_commit_guard/test_guard.py"})
    expect.equal("a Windows absolute path names it too (the drive's colon ends a word)",
                 sorted(tr.path_offenders(["E:\\COBOL\\.claude\\worktrees\\x\\src\\A.cs(12,3): error"],
                                          {"b": ["src/A.cs"], "c": ["A.cs"]})), ["b"])
    refused = ["REFUSED cases/7.3.15-FLAG-14/pb6679-flag14-national-no-picture.cob:4: accept lists every edition from "
               "2023 on: write {from: 2023}"]
    expect.equal("a generator's path relative to conformance-suite/ names the member that added the case; the same "
                 "relative words under another top-level directory, or deeper, do not",
                 sorted(tr.path_offenders(refused, {
                     "b-case": ["conformance-suite/cases/7.3.15-FLAG-14/pb6679-flag14-national-no-picture.cob"],
                     "b-deep": ["x/conformance-suite/cases/7.3.15-FLAG-14/pb6679-flag14-national-no-picture.cob"],
                     "b-file": ["pb6679-flag14-national-no-picture.cob"]})), ["b-case"])


def case_135_a_red_self_test_names_no_culprit_so_it_blames_nobody(expect):
    # A red self-test's line lists the inputs changed since its newest PASS and its
    # output a traceback through the code; A changed one input harmlessly, B broke the test. Neither line says who.
    from gate_host import Host  # noqa: PLC0415  (the real printer of the audit blocks)
    red_line = ("self-test scripts/selftests/orchestrator/train/test_train.py: RED (exit 1) in 30.0s — re-run: 2 input(s) "
                "changed since the newest PASS — scripts/orchestrator/reports.py, scripts/orchestrator/train.py")
    trace = '      File "E:/COBOL/scripts/orchestrator/train.py", line 390, in audit_offenders'

    class Planted(Host):
        def audit_commands(self, tooling):
            return (("SELF-TESTS", ["-c", f"print({red_line!r}); print({trace!r}); raise SystemExit(1)"]),)

        def audit_prerequisites(self):
            return ()
    lines: list[str] = []
    reds = Planted(scratch_dir("train-audit-selftest-")).audits(lambda **kw: kw, lines.append, True, None)
    run = tr.parse_audits("\n".join(lines + [f"{tr.AUDITS_VERDICT}RED — {'; '.join(reds)} — planted ==="]))
    members = {"b-a": ["scripts/orchestrator/reports.py"], "b-b": ["scripts/orchestrator/train.py"],
               "b-t": ["scripts/selftests/orchestrator/train/test_train.py"]}
    expect.equal("a red SELF-TESTS audit (gate_audits.TEST_RUNS) blames no member, whatever path its lines name: the test, "
                 "its changed inputs and its traceback never say which change broke it, so the gate's bisection decides",
                 (run.reds, tr.audit_offenders(run, members)), (("SELF-TESTS",), {}))
    both = tr.AuditRun(run.verdict, ("SELF-TESTS", "RETIRED NAMES"),
                       {**run.findings, "RETIRED NAMES": ("    scripts/orchestrator/reports.py:3: spells an old name",)})
    expect.equal("... while a checker's red in the same run still names its member", sorted(tr.audit_offenders(both, members)),
                 ["b-a"])


def case_140_build_drops_the_member_an_audit_red_names_before_the_gate(expect):
    d = scratch_dir("train-audit-build-")
    repo, rdir, ms = _scratch_train(d, {"b-a": {"src/A.cs": "a1\n"}, "b-bad": {"src/B.cs": "b1\n", "kb/Work/PB9.md": "x\n"}})
    calls: list[str] = []

    def audits(wt: Path, base: str) -> "tr.AuditRun":
        bad = (wt / "kb/Work/PB9.md").is_file()
        calls.append("with-bad" if bad else "without-bad")
        if bad:
            return tr.AuditRun(tr.AUDITS_VERDICT + "RED — RETIRED NAMES RED ===", ("RETIRED NAMES",),
                               {"RETIRED NAMES": ("    kb/Work/PB9.md:1: spells an old name",)})
        return GREEN_AUDITS
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        branch_, merged, dropped = tr.build(ms, "T2", d / "wt", 1, 1, rdir, audits=audits)
    finally:
        tr.REPO = saved
    wt = ScratchRepo(d / "wt")
    expect.equal("an audit red that names a member's path drops THAT member before any gate: the train is rebuilt from its base "
                 "without it, the audits run again GREEN, and the train holds the rest (kb/Work PB6401)",
                 ([m.branch for m in merged], sorted(dropped), calls, (d / "wt/src/A.cs").read_text(),
                  (d / "wt/kb/Work/PB9.md").exists(), wt.git("status", "--porcelain")),
                 (["b-a"], ["b-bad"], ["with-bad", "without-bad"], "a1\n", False, ""))
    expect("the drop names the audit, the path and the fix, and the train's report carries the pre-check's verdict",
           "RETIRED NAMES names kb/Work/PB9.md" in dropped.get("b-bad", "") and "--audits-only" in dropped.get("b-bad", "")
           and "GREEN — planted" in tr.pending_report("T2", rdir).read_text(encoding="utf-8"), dropped.get("b-bad", ""))
    bad, good = reports.parse_report(ms[1].report.path), reports.parse_report(ms[0].report.path)
    expect.equal("the dropped member goes through mark_red, the drop a red bisection makes (kb/Work PB6398): its report turns "
                 "SPLIT with a `## Train audits RED` section, so no later plan retakes it; the member that rode keeps READY",
                 (bad.status, bad.ready, "## Train audits RED\nAUDIT RED" in bad.path.read_text(encoding="utf-8"),
                  good.ready, [r.branch for r in tr.ready_branches([bad, good], lambda b: repo.git("rev-parse", b),
                                                                    lambda b: False, accounts=ACCOUNTS)[0]]),
                 ("SPLIT", False, True, True, ["b-a"]))
    import inspect  # noqa: PLC0415
    lane_src = (SCRIPTS / "orchestrator" / "train_lane.py").read_text(encoding="utf-8")
    params = inspect.signature(tr.build).parameters
    expect("ONE build path: the train lane's real build is `train.build` with its defaults, so the loop's trains run the real "
           "pre-check (`gate_audits`) and the real drop (`mark_red`), never a planted or skipped one",
           params["audits"].default is tr.gate_audits and params["mark"].default is None
           and "train.build(members, sid, wt, wave, k, rdir, base=base)" in lane_src and "audits=" not in lane_src)
    (d / "two").mkdir()
    repo2, rdir2, ms2 = _scratch_train(d / "two", {"b-x": {"src/A.cs": "a1\n"}})
    unexplained = tr.AuditRun(tr.AUDITS_VERDICT + "RED — WORK REGISTER RED ===", ("WORK REGISTER",),
                              {"WORK REGISTER": ("    main's own red",)})
    tr.REPO = repo2.path
    try:
        _, merged2, dropped2 = tr.build(ms2, "T3", d / "two/wt", 1, 1, rdir2, audits=lambda wt, b: unexplained)
    finally:
        tr.REPO = saved
    expect("a red no member's path explains drops nobody: the train is built as merged and its report says the gate decides",
           [m.branch for m in merged2] == ["b-x"] and not dropped2
           and "the gate (and its bisection) decides" in tr.pending_report("T3", rdir2).read_text(encoding="utf-8"))


def case_150_release_writes_the_gated_tip_and_the_commits_after_the_build(expect):
    d = scratch_dir("train-release-tip-")
    repo, rdir, ms = _scratch_train(d, {"b-a": {"src/A.cs": "a1\n"}})
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        tr.build(ms, "T4", d / "wt", 1, 1, rdir, audits=lambda wt, b: GREEN_AUDITS)
        wt = ScratchRepo(d / "wt")
        built = wt.git("rev-parse", "HEAD")
        wt.commit("Train T4: the audit fix", {"src/A.cs": "a2\n"})
        tip = wt.git("rev-parse", "HEAD")
        seen: list[str] = []
        out = tr.release(tr.pending_report("T4", rdir), lambda w, h, b: (seen.append(h) or (True, "run 000002 covers it")))
    finally:
        tr.REPO = saved
    text = out.read_text(encoding="utf-8")
    rep = reports.parse_report(out)
    expect.equal("release asks the GREEN record for the TIP and writes the tip as the report's HEAD (a report whose HEAD is the "
                 "build's describes no commit of the tip: the survey held such a train IN FLIGHT and the review lane never "
                 "saw it), keeps the build's head as `built`, and lists the commits made on the train after its build",
                 (seen == [tip], bool(rep and rep.head and tip.startswith(rep.head)), f"**built:** `{built[:12]}`" in text,
                  "## Commits on the train after its build" in text and "the audit fix" in text),
                 (True, True, True, True))

if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
