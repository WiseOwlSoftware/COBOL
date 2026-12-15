#!/usr/bin/env python3
"""Cases of train.py and the measurements it feeds (kb/Work PB6357 items 1 and 3): the READY branches, the membership
by the merge (`select`: stale, waits, chosen; no file rule), the bisection of a red train, a parked released train, the solo-landing refusal, a real build over a
scratch repository (adopted when built, a conflict a TrainError, the train's report, its record), the train and group records of landing_measure.py, and
the shape of enqueue.py's refusal, and the survey's READY state read where the train lane takes the branch.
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
import landing_states  # noqa: E402
import measured_params as mp  # noqa: E402
import owner  # noqa: E402
import reports  # noqa: E402
from pipeline import subject  # noqa: E402
from pipeline import lane_import  # noqa: E402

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
                 (rep.status, lane_import.ready(rep), lane_import.finished(rep), lane_import.ready(done),
                  lane_import.finished(done)), ("READY", True, False, False, True))
    bare = _report(d, 1, "c", "PB3", "READY", "worktree-z", "abc1234", stamped=False)
    older = _report(d, 1, "d", "PB4", "READY", "worktree-w", "def5678")
    older.path.write_text(older.path.read_text(encoding="utf-8").replace("**HEAD:** `def5678`", "**HEAD:** `fed8765`"),
                          encoding="utf-8", newline="\n")
    older = reports.parse_report(older.path)
    expect.equal("READY FOR A TRAIN REQUIRES THE STAMP AT ITS HEAD: a READY report with no stamp, or with one at an older "
                 "head, is not ready but unstamped (the train lane stamps it); a stamped one is not unstamped; DONE is "
                 "neither",
                 (lane_import.ready(bare), lane_import.unstamped(bare), lane_import.ready(older), lane_import.unstamped(older),
                  lane_import.unstamped(rep), lane_import.unstamped(done)),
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
                     (kind, lane_import.ready(reports.parse_report(ms[2].report.path))), ("CONFLICT", True))
    finally:
        tr.REPO = saved


def case_026_a_train_s_worktree_is_born_leased_and_its_own_lease_is_given_back_before_git_removes_it(expect):
    """THE LEASE (DESIGN-landing-pipeline.md section 9.1): the lane's build passes its lease's reason (`lock`), so the
    worktree is created locked to the train with no moment unlocked; a half-built worktree locked to the train is
    removed (git removes no locked worktree: `adopt` gives the train's own lease back first, from under a killed gate's
    layer too), and one another holder holds is never removed."""
    from pipeline import worktree_lease as wl
    d = scratch_dir("train-born-leased-")
    repo, rdir, ms = _scratch_train(d, {"b-a": {"src/A.cs": "a1\n"}})
    base = repo.git("rev-parse", "origin/main")
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        born = wl.mint("train", "T1", "the train lane's build of T1")
        tr.build(ms, "T1", d / "wt", 1, 1, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base, lease=born)
        expect.equal("the built worktree is born leased: its lock is the lease the lane minted",
                     wl.Lease.parse(wl.read_reason(d / "wt")), born)
        half = wl.mint("train", "T2", "the train lane's build of T2")
        repo.git("worktree", "add", "-q", "--lock", "--reason", half.reason(), "-b", "train-T2", str(d / "wt2"), base)
        again = wl.mint("train", "T2", "the train lane's build of T2, again")
        tr.build(ms, "T2", d / "wt2", 1, 2, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base, lease=again)
        expect.equal("a half-built worktree locked to its own train is given back, removed and built again, born leased",
                     ((d / "wt2/src/A.cs").read_text(), tr.pending_report("T2", rdir).is_file(),
                      wl.Lease.parse(wl.read_reason(d / "wt2"))), ("a1\n", True, again))
        other = wl.mint("hand", "operator", "looking at the half-built train")
        repo.git("worktree", "add", "-q", "--lock", "--reason", other.reason(), "-b", "train-T3", str(d / "wt3"), base)
        try:
            tr.build(ms, "T3", d / "wt3", 1, 3, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base)
            kind = None
        except tr.TrainError as exc:
            kind = exc.kind
        expect.equal("a half-built worktree another holder holds is not removed: TrainError GIT, its lease untouched",
                     (kind, wl.Lease.parse(wl.read_reason(d / "wt3"))), ("GIT", other))
        wl.release(d / "wt3", other.id)
        under = wl.mint("train", "T4", "the train lane's build of T4")
        repo.git("worktree", "add", "-q", "--lock", "--reason", under.reason(), "-b", "train-T4", str(d / "wt4"), base)
        killed = wl.Lease("L-killed", "gate", "gate.py", wl.boot_time(), under.taken, "a gate killed mid-run",
                          {"pid": 2 ** 31 - 3, "started_at": under.taken}, under.reason())
        wl._replace(wl.lock_path(d / "wt4"), killed.reason())
        fourth = wl.mint("train", "T4", "the train lane's build of T4, again")
        tr.build(ms, "T4", d / "wt4", 1, 4, rdir, audits=lambda wt, b: GREEN_AUDITS, base=base, lease=fourth)
        expect.equal("a half-built worktree whose own lease lies under a killed gate's layer is given back from under it, "
                     "removed and built again, born leased",
                     ((d / "wt4/src/A.cs").read_text(), wl.Lease.parse(wl.read_reason(d / "wt4"))), ("a1\n", fourth))
    finally:
        tr.REPO = saved


def case_027_a_lone_ready_branch_waits_only_for_a_branch_that_could_join(expect):
    """`possible_partners`, one row per rule, over rows shaped as land_lane.row_dicts writes them, and `train_due` over
    its answer: no partner, the one READY branch is due at once (docs-only too); some, its bound; unknown, the bound."""
    def row(name: str, owner: str = "operator", state: str = "IN FLIGHT", carrier: str = "") -> dict:
        return {"name": name, "state": state, "owner": owner, "tip": f"tip-{name}", "carrier": carrier}
    rows = [row("lone"), row("other-account", owner="mythos"), row("owner-unknown", owner=""),
            row("decision", state="DECISION"), row("carried", carrier="train-x"), row("ready-left-out"),
            row("stacked"), row("independent")]
    asked: list[tuple[str, str]] = []

    def shares(a: str, b: str) -> bool:
        asked.append((a, b))
        return b == "tip-stacked"
    expect.equal("of the rows, only the branch of the account in flight by its own work, holding no READY report and "
                 "sharing no unlanded commit with the lone branch could join its train",
                 tr.possible_partners(rows, ["lone", "ready-left-out"], [], "tip-lone", "operator", shares), ["independent"])
    expect.equal("the ancestry is asked only of the rows the first three rules admit, each against the lone branch's tip",
                 asked, [("tip-lone", "tip-stacked"), ("tip-lone", "tip-independent")])
    a, b = _ready("b-a"), _ready("b-b")
    rules = {"lone_wait_min": 40, "docs_lone_wait_min": 120}
    code, docs, unread = (lambda r: False), (lambda r: True), (lambda r: 1 / 0)
    none = "the one READY branch has waited 0 min and no branch of its account could join its train"
    expect.equal("no possible partner: due at once, docs-only or not (its diff is not even read)",
                 (tr.train_due([a], 20, 0, rules, code, []), tr.train_due([a], 20, 0, rules, unread, [])), (none, none))
    expect.equal("a possible partner: the bound, train.lone_wait_min for code and train.docs_lone_wait_min for docs only",
                 (tr.train_due([a], 20, 39, rules, code, ["x"]), tr.train_due([a], 20, 41, rules, code, ["x"]),
                  tr.train_due([a], 20, 41, rules, docs, ["x"]), tr.train_due([a], 20, 121, rules, docs, ["x"])),
                 (None, "the one READY branch has waited 41 min (train.lone_wait_min 40)", None,
                  "the one READY branch has waited 121 min (docs-only, train.docs_lone_wait_min 120)"))
    expect.equal("the survey unread (None): the bound alone, as with a partner",
                 (tr.train_due([a], 20, 39, rules, code, None), tr.train_due([a], 20, 41, rules, code, None)),
                 (None, "the one READY branch has waited 41 min (train.lone_wait_min 40)"))
    expect.equal("two READY branches form a train and N fill one, whatever the partners",
                 (tr.train_due([a, b], 20, 0, rules, code, None), tr.train_due([a], 1, 0, rules, code, ["x"])),
                 ("2 READY branches form a train", "1 READY branch(es) fill N=1"))


def case_028_a_ready_branch_whose_stamp_the_lane_owes_could_join_a_lone_branch(expect):
    """Rule 2 of `possible_partners` names a READY branch whose stamp the lane still owes or is running (`stamping`,
    train_lane.stamps_owed) beside a branch in flight by its own work: its row reads READY, never IN FLIGHT, and its GREEN
    stamp makes it a READY branch. Rules 1, 3 and 4 hold such a row as they hold any."""
    def row(name: str, owner: str = "operator") -> dict:
        return {"name": name, "state": "READY", "owner": owner, "tip": f"tip-{name}", "carrier": ""}
    rows = [row("lone"), row("owed"), row("owed-other-account", owner="mythos"), row("owed-stacked"),
            row("owed-and-stamped"), row("not-owed")]
    stamping = ["owed", "owed-other-account", "owed-stacked", "owed-and-stamped"]
    asked: list[tuple[str, str]] = []

    def shares(a: str, b: str) -> bool:
        asked.append((a, b))
        return b == "tip-owed-stacked"
    expect.equal("of the READY rows, only the one being stamped, of the account, holding no READY report stamped at its "
                 "head and sharing no unlanded commit with the lone branch could join its train; a READY row the lane "
                 "owes no stamp (stamped, or its stamp RED or PARKED) is none",
                 tr.possible_partners(rows, ["lone", "owed-and-stamped"], stamping, "tip-lone", "operator", shares),
                 ["owed"])
    expect.equal("the ancestry is asked only of the rows the first three rules admit",
                 asked, [("tip-lone", "tip-owed"), ("tip-lone", "tip-owed-stacked")])
    expect.equal("CONTROL: with no stamping branch named, a READY row is never a partner (rule 2 read as IN FLIGHT alone)",
                 tr.possible_partners(rows, ["lone", "owed-and-stamped"], [], "tip-lone", "operator", shares), [])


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
    left = tr.bisect_next({"members": ["only"], "lo": 0, "hi": 1, "confirmed": False}, None)
    expect.equal("a range of one left by elimination (unconfirmed) is gated alone before its member is named",
                 left.get("ask"), ["only"])
    expect.equal("... and names it when that gate fails", tr.bisect_next(left, False).get("red"), "only")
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
    got = lane_import.readiness(reps, tips.get, lambda b: b == "b-landed", accounts=ACCOUNTS)
    ready, refused = got.ready, got.refused
    expect.equal("READY: the newest report is READY (stamped at its HEAD), the tip is its HEAD (a prefix match: reports "
                 "write 9 or 12 characters), the branch is not on main", [r.branch for r in ready], ["b-old"])
    expect.equal("a READY report whose branch moved on or is gone, or that has no stamp at its HEAD, is named with its "
                 "reason, never silently dropped; a landed one is no longer waiting",
                 sorted(refused), ["b-bare", "b-bare-moved", "b-gone", "b-resumed"])
    expect.equal("the reason names the heads; an unstamped one waits for the train lane's stamp",
                 ("9999999" in refused["b-resumed"] and "2222222" in refused["b-resumed"], refused["b-bare"]),
                 (True, lane_import.UNSTAMPED))
    expect.equal("the branches the train lane stamps: READY in all but the stamp (a moved one is no branch to stamp)",
                 [r.branch for r in got.unstamped],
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
                 (rep is not None and lane_import.finished(rep),
                  rep and rep.branch, rep and rep.head and rep.head.startswith(wt.git("rev-parse", "HEAD")[:12]),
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
    expect.equal("land asks train.solo_refusal after the land lease and before the queue guard, the review, the merge and the stamp",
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


def case_090_the_survey_reads_ready_exactly_where_the_train_lane_takes_the_branch(expect):
    """READY is a lifecycle state and a carried one, and the survey's lifecycle reads it for exactly the branches the
    train lane takes (lane_import.readiness): `ready` (the newest report says READY, its READY stamp and its HEAD are the
    tip), or `unstamped` to stamp it (READY with no stamp at its HEAD). Neither takes a tip past the HEAD. A stamped
    READY branch waits for a train; an unstamped one is READY too, the lane's to stamp, and the lane's stamp round
    decides its row. The survey's replay over a real repository (a train's member, the landing driver's paths) is
    prune_worktrees.py's own."""
    import prune_worktrees as pw  # noqa: PLC0415  (the survey's lifecycle, the other reader of a READY report)
    expect.equal("READY is a lifecycle state, and a carried one: a train branch that contains a READY branch carries it",
                 ("READY" in pw.STATES, "READY" in pw.CARRIED_STATES), (True, True))
    for stamped in (True, False):
        d = scratch_dir("train-survey-ready-")
        rep = _report(d, 1, "a", "PB1", "READY", "b-ready", "abc1234def56", stamped=stamped)
        indexed = reports.report_index(d, lambda n: False)
        takes = "ready" if stamped else "unstamped"
        for tip in ("abc1234def56" + "7" * 28, "0123456789ab" + "7" * 28):
            row = pw.Row("b-ready", "UNLANDED", [], [], 1, None, None, 0, 999.0, "", indexed[0], tip=tip)
            state = pw.lifecycle(row, in_flight_slugs=set(), min_age=180)[0]
            got = lane_import.readiness([rep], {"b-ready": tip}.get, lambda b: False, accounts=ACCOUNTS)
            taken = [r.branch for r in getattr(got, takes)]
            expect.equal(f"{'stamped' if stamped else 'unstamped'}, at the tip {tip[:12]} the survey reads READY exactly "
                         f"where the train lane takes the branch (lane_import.readiness' {takes})",
                         (state == "READY", taken == ["b-ready"]), (tip.startswith("abc1234def56"),) * 2)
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
    carried = lane_import.carried_by_trains(d, tips.get, lambda br: False)
    got = lane_import.readiness(reports.load_reports(d), tips.get, lambda br: False, carried, accounts=ACCOUNTS)
    ready, refused = got.ready, got.refused
    expect.equal("a RELEASED (DONE) train whose branch is not landed carries its members: plan offers only the rest",
                 ([r.branch for r in ready], sorted(refused)), (["b-c"], ["b-a", "b-b"]))
    expect.equal("once the train branch lands, it carries nothing (its members are on main)",
                 lane_import.carried_by_trains(d, tips.get, lambda br: br == "train-T7"), {})
    src = (SCRIPTS / "orchestrator" / "train.py").read_text(encoding="utf-8")
    body = src[src.index("\ndef main("):]
    expect("`train.py plan`, `build` and `waiting` read the live trains",
           "carried = lane_import.carried_by_trains(coord.reports_dir()" in body
           and "lane_import.readiness(reps, tip_of, landed, carried, accounts=accounts)" in body)


def case_105_a_member_at_a_new_tip_rides_the_next_train_and_a_parked_train_carries_nothing(expect):
    # A released train carries its members at the tips it merged; a member whose agent went on (a newer READY report at a
    # new head) is not carried. A released train PARKED (its stop's recovery exhausted, `park_released`) carries nothing:
    # each member is READY for the next train, its own report untouched (the train has no commit of its own: its
    # repository holds no train branch), and the train's gate stays in its report.
    d = scratch_dir("train-parked-")
    saved, tr.REPO = tr.REPO, ScratchRepo.init(d / "repo").path   # the park's git reads this world, never the checkout
    try:
        a = _report(d, 1, "a", "PB1", "READY", "b-a", "1111111")
        b = _report(d, 1, "b", "PB2", "READY", "b-b", "2222222")
        ms = [tr.Ready("b-a", a, "11111119", "operator"), tr.Ready("b-b", b, "22222229", "operator")]
        name, text = tr.train_report("T8", "train-T8", str(d / "wt"), "f" * 40, "e" * 40, 1, "PB1", 1, ms, {})
        released = d / name[:-len(tr.PENDING)]
        released.write_text(text.replace(tr.GATE_PLACEHOLDER, "GREEN: run 3"), encoding="utf-8", newline="\n")
        pending_name, pending_text = tr.train_report("T9", "train-T9", str(d / "wt9"), "f" * 40, "9" * 40, 1, "PB2", 2,
                                                     [ms[1]], {})
        pending = d / pending_name
        pending.write_text(pending_text, encoding="utf-8", newline="\n")
        tips = {"b-a": "11111119", "b-b": "22222229", "train-T8": "e" * 40}
        expect.equal("a released, unlanded train carries its members at the tips it merged",
                     lane_import.carried_by_trains(d, tips.get, lambda br: False), {"b-a": "T8", "b-b": "T8"})
        _report(d, 2, "a", "PB1", "READY", "b-a", "aaaa1111")   # A's agent went on: a newer READY report at a new head
        tips["b-a"] = "aaaa1111f"
        got = lane_import.readiness(reports.load_reports(d), tips.get, lambda br: False,
                                    lane_import.carried_by_trains(d, tips.get, lambda br: False), accounts=ACCOUNTS)
        ready, refused = got.ready, got.refused
        expect.equal("a member whose tip is no longer the one the train merged is not carried: its newer READY "
                     "rides the next train, and the member still at its merged tip stays carried",
                     ([r.branch for r in ready], sorted(refused)), (["b-a"], ["b-b"]))
        members = {q: q.read_text(encoding="utf-8") for q in sorted(d.glob("w[12][ab]-PB*-report.md"))}
        shelved = tr.park_released("train-T8", "2 refusal finishers ended at eeeeeeeeeeee with the head unchanged", d)
        parked = shelved.read_text(encoding="utf-8") if shelved else ""
        expect.equal("a released train PARKED is shelved under `## Parked` with the reason; its gate stays in its "
                     "report",
                     (shelved and shelved.name, released.exists(), parked.endswith(
                         f"{tr.PARKED_SECTION}\n2 refusal finishers ended at eeeeeeeeeeee with the head unchanged\n"),
                      "GREEN: run 3" in parked),
                     (released.name + tr.SHELVED, False, True, True))
        got = lane_import.readiness(reports.load_reports(d), tips.get, lambda br: False,
                                    lane_import.carried_by_trains(d, tips.get, lambda br: False), accounts=ACCOUNTS)
        ready, refused = got.ready, got.refused
        expect.equal("... so it carries nothing: the planner offers every member to the next train (b-a at its newer "
                     "READY, b-b at the tip the train merged), and no member's own report is touched",
                     (lane_import.carried_by_trains(d, tips.get, lambda br: False), sorted(r.branch for r in ready), sorted(refused),
                      all(q.read_text(encoding="utf-8") == s for q, s in members.items()), len(members)),
                     ({}, ["b-a", "b-b"], [], True, 3))
        expect.equal("parking is an ensure: a train already parked, a branch with no train report and a train still "
                     "being gated (a pending report) park nothing",
                     (tr.park_released("train-T8", "again", d), tr.park_released("b-a", "x", d),
                      tr.park_released("train-T9", "x", d), pending.is_file()),
                     (None, None, None, True))
    finally:
        tr.REPO = saved


# ── a parked train's own commits (DESIGN-landing-pipeline.md section 7.4, SHELVED) ──────────────────────────────────
#: THE RECORDED PARK (landing attempt 001666-20261213T081048Z-train-20261213T002418Z): a train of one member whose review
#: finisher (two commits) and bounce finisher (three) committed on the train after its build. The train was dissolved
#: and the member offered at the tip the train merged: the five commits were on no member's branch and not on main, so
#: deleting the train's branch deleted them.
PARKED_ONE = {"train": "20261213T002418Z", "member": "w20262477c-pins", "files": {"scripts/pins.py": "pins = 1\n"},
              "after": [("R1-1: the pin reader names the pinned file", {"scripts/pins.py": "pins = 2\n"}),
                        ("R1-1: the pin reader's test", {"scripts/test_pins.py": "t = 1\n"}),
                        ("the hooks keep their file modes", {".githooks/pre-commit": "#!/bin/sh\n"}),
                        ("the hooks' mode check", {"scripts/test_hooks.py": "h = 1\n"}),
                        ("a Sites line", {"docs/SITES.md": "s\n"})]}
PARK_WHY = "2 refusal finishers ended at the head unchanged"


def _parked_world(tag: str, train_id: str, members: dict[str, dict[str, str]],
                  after: list[tuple[str, dict[str, str | None]]]) -> tuple[ScratchRepo, Path, str, list[str]]:
    """A scratch repository with an origin: each member branch one commit of its files and its pending DEVLOG entry,
    reported READY at its tip; the train's branch, which merged them from origin/main (its build), then the commits
    `after` made on it; and the train's released report -> (repo, reports directory, train branch, the shas of
    `after`)."""
    d = scratch_dir(f"train-{tag}-")
    repo = ScratchRepo.init(d / "repo")
    repo.commit("base", {"README.md": "r\n"})
    repo.origin(d / "origin.git")
    rdir = d / "reports"
    rdir.mkdir()
    readies = []
    for i, (b, files) in enumerate(members.items()):
        repo.git("checkout", "-q", "-b", b, "main")
        repo.commit(b, {**files, f"DEVLOG/pending-{b}.md": f"## {b}\n"})
        tip = repo.git("rev-parse", b)
        readies.append(tr.Ready(b, _report(rdir, 1, "abcdefgh"[i], f"PB{i + 1}", "READY", b, tip[:12]), tip, "operator"))
    repo.git("checkout", "-q", "main")
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    base = repo.git("rev-parse", "origin/main")
    branch = f"{tr.TRAIN_PREFIX}{train_id}"
    repo.git("checkout", "-q", "-b", branch, base)
    for m in readies:
        repo.git("merge", "-q", "--no-ff", "-m", f"Merge {m.branch} into {branch}", m.branch)
    built = repo.git("rev-parse", "HEAD")
    shas = []
    for subject, files in after:
        repo.commit(subject, files)
        shas.append(repo.git("rev-parse", "HEAD"))
    repo.git("checkout", "-q", "main")
    name, text = tr.train_report(train_id, branch, str(d / "wt"), base, built, 1, "PB1", 9, readies, {})
    (rdir / name[:-len(tr.PENDING)]).write_text(text.replace(tr.GATE_PLACEHOLDER, "GREEN: run 3"), encoding="utf-8",
                                                newline="\n")
    return repo, rdir, branch, shas


def _newest(rdir: Path, branch: str) -> reports.Report:
    return tr.newest_by_branch(reports.load_reports(rdir))[branch]


def _shelved_rows(repo: ScratchRepo, rdir: Path, branch: str, members: list[str]) -> list:
    """The survey's rows of the train's branch and its members (their newest reports indexed as the survey indexes
    them), through the shelved step and the lifecycle."""
    import prune_worktrees as pw  # noqa: PLC0415  (scripts/)
    index = reports.report_index(rdir, lambda lead: False)
    rows = [pw.Row(b, "UNLANDED", [], [], 1, None, None, 0, 600.0, "x", tip=repo.git("rev-parse", b),
                   report=reports.newest_report(index, b, None)) for b in [branch, *members]]
    pw.shelved_rows(rows, tr.shelved_branches(rdir, rdir))
    for r in rows:
        r.state, r.why = pw.lifecycle(r, in_flight_slugs=set(), min_age=30, live=lambda lock, written=None: pw.Holder(None, None))
    return rows


def _contains(repo: ScratchRepo, sha: str) -> list[str]:
    return sorted(line.strip().lstrip("* ") for line in repo.git("branch", "--all", "--contains", sha).splitlines())


def case_106_replay_a_parked_train_s_own_commits_go_to_its_member_before_its_branch_is_deleted(expect):
    import prune_worktrees as pw  # noqa: PLC0415  (scripts/)
    import review_lane  # noqa: PLC0415
    one = PARKED_ONE
    repo, rdir, branch, shas = _parked_world("parked-one", one["train"], {one["member"]: one["files"]}, one["after"])
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        shelved = tr.park_released(branch, PARK_WHY, rdir)
        member = _newest(rdir, one["member"])
        text = member.path.read_text(encoding="utf-8")
        expect.equal("the park turns the member back under `## Train PARKED`, naming the train's five commits, and "
                     "shelves the train's report after it",
                     (member.status, member.turned_back, [f"- `{s[:12]}` " in text for s in shas],
                      bool(shelved) and shelved.is_file()),
                     ("SPLIT", "## Train PARKED", [True] * 5, True))
        section = review_lane.turn_back_section(text, reports.TRAIN_PARKED)
        brief = review_lane.turn_back_prompt({"branch": one["member"], "worktree": "wt", "report": str(member.path),
                                              "head": member.head, "job": "tb-1", "scratch": "s",
                                              "turned_back": member.turned_back, "section": section}, rdir, tr.REPO, "")
        expect.equal("its record names the train's branch, its head and how the one member takes them (a merge of the "
                     "train's branch), and the finisher's brief carries it verbatim",
                     (member.parked_by, f"**head:** `{repo.git('rev-parse', branch)[:12]}`" in section,
                      f"**take:** `{tr.TAKE_MERGE}`" in section, section in brief,
                      "Bring the parked train's own commits into the branch" in brief),
                     (branch, True, True, True, True))
        rows = _shelved_rows(repo, rdir, branch, [one["member"]])
        said: list[str] = []
        pw.apply(rows[:1], repo=repo.path, cdir=None, min_age=30, say=said.append)
        expect.equal("the train's branch reads SHELVED, and `apply` keeps it while the member takes its commits, "
                     "saying who", (rows[0].state, rows[0].takers, bool(repo.git("branch", "--list", branch)),
                                    any(f"kept: {branch}: {one['member']} still take" in s for s in said)),
                     (landing_states.SHELVED, (one["member"],), True, True))
        import land_lane  # noqa: PLC0415  (the lanes' rows: the chooser's housekeeping reads `takers` there)
        expect.equal("the lanes' row names the members that take its commits", land_lane.row_dicts(rows[:1], None,
                                                                                                    rdir)[0]["takers"],
                     [one["member"]])
        repo.git("checkout", "-q", one["member"])
        repo.git("merge", "-q", "--no-ff", "-m", f"Merge {branch} into {one['member']}", branch)   # the finisher's take
        taken = repo.git("rev-parse", "HEAD")
        repo.git("checkout", "-q", "main")
        reports.write_lane_head(member.path, taken, member.head, "none of its own: the next train gates it", [], "",
                                status="READY")
        rows = _shelved_rows(repo, rdir, branch, [one["member"]])
        pw.apply(rows[:1], repo=repo.path, cdir=None, min_age=30, say=said.append)
        expect.equal("once the member's report is READY at a tip that contains them, `apply` deletes the train's branch, "
                     "and each commit is on the member's branch",
                     (rows[0].takers, repo.git("branch", "--list", branch), [_contains(repo, s) for s in shas]),
                     ((), "", [[one["member"]]] * 5))
        expect.equal("parking is an ensure: the train parked once parks nothing again",
                     tr.park_released(branch, "again", rdir), None)
    finally:
        tr.REPO = saved
    repo, rdir, branch, shas = _parked_world("parked-control", one["train"], {one["member"]: one["files"]}, one["after"])
    tr.shelve(tr.released_report(branch, rdir), PARK_WHY)   # the park the code before made: the report shelved alone
    rows = _shelved_rows(repo, rdir, branch, [one["member"]])
    pw.apply(rows[:1], repo=repo.path, cdir=None, min_age=30, say=lambda s: None)
    expect.equal("CONTROL, the park before (the report shelved, the member left READY at the tip the train merged): "
                 "the deletion of the train's branch leaves the five commits on no branch",
                 (_newest(rdir, one["member"]).status, [_contains(repo, s) for s in shas]), ("READY", [[]] * 5))


def case_107_a_parked_train_of_several_members_gives_each_the_commits_that_change_its_paths(expect):
    a, b = "w1a-branch", "w1b-branch"
    after = [("A's fix", {"src/A.cs": "a2\n"}), ("B's fix", {"src/B.cs": "b2\n"}),
             ("a fix of both", {"src/A.cs": "a3\n", "src/B.cs": "b3\n"}), ("a line of nobody's", {"docs/X.md": "x\n"}),
             ("DEVLOG 9001: stamp the entry", {"DEVLOG/9001-train.md": "## Entry 9001\n", f"DEVLOG/pending-{a}.md": None,
                                               f"DEVLOG/pending-{b}.md": None})]
    repo, rdir, branch, shas = _parked_world("parked-two", "T2", {a: {"src/A.cs": "a1\n"}, b: {"src/B.cs": "b1\n"}},
                                             after)
    saved = tr.REPO
    tr.REPO = repo.path
    try:
        repo.git("checkout", "-q", b)
        repo.commit("B goes on", {"src/B2.cs": "b\n"})   # B's agent went on: a newer READY report at a new head
        _report(rdir, 2, "b", "PB2", "READY", b, repo.git("rev-parse", "HEAD")[:12])
        repo.git("checkout", "-q", "main")
        tr.park_released(branch, PARK_WHY, rdir)
        took = {m: [i for i, s in enumerate(shas) if f"- `{s[:12]}` " in _newest(rdir, m).path.read_text(encoding="utf-8")]
                for m in (a, b)}   # the record's commit lines (its head line names the train's newest commit)
        expect.equal("each member takes the commits that change a path it changed (one of both is in both), a commit of "
                     "nobody's paths goes to the first member, and the DEVLOG stamp to nobody (each keeps its own "
                     "pending entry)", took, {a: [0, 2, 3], b: [1, 2]})
        expect.equal("... by cherry-pick, and a member whose agent went on past the tip the train merged is turned back "
                     "at its newest report",
                     [(r.status, r.wave, f"**take:** `{tr.TAKE_PICK}`" in r.path.read_text(encoding="utf-8"))
                      for r in (_newest(rdir, a), _newest(rdir, b))], [("SPLIT", 1, True), ("SPLIT", 2, True)])
        repo, rdir, branch, _ = _parked_world("parked-none", "T3", {a: {"src/A.cs": "a1\n"}}, [])
        tr.REPO = repo.path
        shelved = tr.park_released(branch, PARK_WHY, rdir)
        expect.equal("a train with no commit of its own parks as before: its report shelved, its member READY at the tip "
                     "the train merged", (bool(shelved), _newest(rdir, a).status, _newest(rdir, a).turned_back),
                     (True, "READY", None))
    finally:
        tr.REPO = saved


def case_108_replay_a_shelved_train_s_branch_is_shelved_never_a_decision(expect):
    # The survey of 2026-12-13T09:30:43Z read three train branches DECISION, each with its report shelved (`.red`,
    # "Refused at enqueue"): train-20261212T190414Z among them. A train whose report is shelved is over: the survey reads
    # its branch SHELVED and the housekeeping deletes it; a train with a live report beside a shelved one (a bisection's
    # subset shelved, the remainder released) is not over.
    import prune_worktrees as pw  # noqa: PLC0415  (scripts/)
    d = scratch_dir("train-shelved-")
    over, live = "train-20261212T190414Z", "train-T5"
    for name, tid, branch in (("w20262475t1-PB1-report.md.red", "20261212T190414Z", over),
                              ("w5t1-PB2-report.md.red", "T5", live), ("w5t2-PB2-report.md", "T5", live)):
        (d / name).write_text(f"DONE\n# PB1 — train {tid}\n**Status:** DONE · **Train:** `{tid}` · **branch:** `{branch}`\n",
                              encoding="utf-8", newline="\n")
    shelved = tr.shelved_branches(d, d)
    expect.equal("the shelved train is read over; the one with a live report is not", shelved,
                 {over: "w20262475t1-PB1-report.md.red"})

    def state(table: dict[str, str] | None) -> str:
        row = pw.Row(over, "UNLANDED", [], [], 3, "E:/wt/train", None, 0, 600.0, "x", tip="a" * 40)
        pw.shelved_rows([row], table)
        return pw.lifecycle(row, in_flight_slugs=set(), min_age=30, live=lambda lock, written=None: pw.Holder(None, None))[0]
    expect.equal("its branch reads SHELVED, the lane's to delete, never a DECISION", state(shelved), landing_states.SHELVED)
    expect.equal("CONTROL: the same branch with its train report unread (the survey before) is a DECISION nobody owns",
                 state(None), "DECISION")


def case_109_replay_a_bisected_red_train_a_finisher_reported_whole_stays_over(expect):
    """A train of two members gated RED and was bisected; its subset -b1, the first member alone, gated GREEN and was
    released. An account's finisher then took the RED train's branch whole, fixed the second member's red on it and wrote
    a live train report naming that branch, which revived it: both landed, the first member twice. A train whose own gate
    read RED is over whatever report names it later: its branch reads SHELVED and its pull request is closed."""
    import prune_worktrees as pw  # noqa: PLC0415  (scripts/)
    import train_state as ts  # noqa: PLC0415
    root = scratch_dir("train-red-revived-")
    d, cdir = root / "reports", root / "coord"
    d.mkdir()
    tid, m1, m2 = "20261212T074209Z", "worktree-wf_6973dfb2-66e-1", "worktree-wf_6973dfb2-66e-2"
    parent, subset = tr.TRAIN_PREFIX + tid, f"{tr.TRAIN_PREFIX}{tid}-b1"
    for name, train_id, branch, extra in (
            ("w20262471t1-PB6874-report.md.red", tid, parent, ""),
            ("w20262471t2-PB6874-report.md", f"{tid}-b1", subset, ""),
            ("w20262471t1-PB6176-report.md", tid, parent, "\n## Finisher\nfixed PB6176's red on the train's branch\n")):
        (d / name).write_text(f"DONE\n# PB6874 — train {train_id}\n**Status:** DONE · **Train:** `{train_id}` · "
                              f"**branch:** `{branch}`\n{extra}", encoding="utf-8", newline="\n")
    expect.equal("CONTROL: with no journal read, the finisher's live report revives the red train (the code before: "
                 "neither train is over, and both land)", tr.shelved_branches(d, cdir), {})
    journal = ts.journal_path(cdir / ts.LANES / "mythos", tid)
    for t, event, fields in (
            (1.0, "planned", {"train": tid, "members": [[m1, "a" * 40], [m2, "b" * 40]], "base": "c" * 40}),
            (2.0, "built", {"subject": tid}),
            (3.0, "gate-read", {"subject": tid, "class": "RED", "failed": ["x"]}),
            (4.0, "bisect", {"subset": f"{tid}-b1", "ask": [m1], "state": {"members": [m1, m2]}}),
            (5.0, "gate-read", {"subject": f"{tid}-b1", "class": "GREEN"}),
            (6.0, "released", {"subject": f"{tid}-b1", "report": "w20262471t2-PB6874-report.md"})):
        ts.append(journal, t, event, **fields)
    shelved = tr.shelved_branches(d, cdir)
    expect.equal("the red train is over though a live report names it; its released subset is not",
                 shelved, {parent: "w20262471t1-PB6874-report.md.red"})
    row = pw.Row(parent, "UNLANDED", [], [], 3, "E:/wt/train", None, 0, 600.0, "x", tip="d" * 40)
    pw.shelved_rows([row], shelved)
    expect.equal("its branch reads SHELVED: no finisher, gate, review or landing takes it again",
                 pw.lifecycle(row, in_flight_slugs=set(), min_age=30, live=lambda lock, written=None: pw.Holder(None, None))[0],
                 landing_states.SHELVED)


def case_109b_a_ready_branch_whose_work_main_carries_rides_no_train(expect):
    """A READY branch whose work reached main through another branch (main received the same change; its finisher merged
    main) has nothing to land (subject.nothing_to_land): `subject.landed` reads it so, and the train lane neither stamps
    it nor offers it to a train, which would gate an empty diff."""
    d = scratch_dir("train-nothing-")
    repo, _, _ = _scratch_train(d, {"b-same": {"src/C.cs": "c\n"}, "b-work": {"src/D.cs": "d\n"}})
    repo.commit("the successor lands the same change", {"src/C.cs": "c\n"})
    repo.git("push", "-q", "origin", "main")
    repo.git("fetch", "-q", "origin")
    expect.equal("the branch main carries reads landed; the branch with work of its own does not",
                 (subject.landed("b-same", repo.path), subject.landed("b-work", repo.path)), (True, False))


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
                 (bad.status, lane_import.ready(bad), "## Train audits RED\nAUDIT RED" in bad.path.read_text(encoding="utf-8"),
                  lane_import.ready(good), [r.branch for r in lane_import.readiness(
                      [bad, good], lambda b: repo.git("rev-parse", b), lambda b: False, accounts=ACCOUNTS).ready]),
                 ("SPLIT", False, True, True, ["b-a"]))
    import inspect  # noqa: PLC0415
    lane_src = (SCRIPTS / "orchestrator" / "train_lane.py").read_text(encoding="utf-8")
    params = inspect.signature(tr.build).parameters
    expect("ONE build path: the train lane's real build is `train.build` with its defaults, so the loop's trains run the real "
           "pre-check (`gate_audits`) and the real drop (`mark_red`), never a planted or skipped one",
           params["audits"].default is tr.gate_audits and params["mark"].default is None
           and "train.build(members, sid, wt, wave, k, rdir, base=base, lease=held)" in lane_src
           and "audits=" not in lane_src)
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
