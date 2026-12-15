#!/usr/bin/env python3
"""Cases of scripts/pipeline/lane_import.py (DESIGN-pipeline.md 5.4): the old lanes' train reports read into the fold. A
pending train carries its members, a released one too (VALIDATED); a landed train lands its members at the heads it
merged and carries none at the branch tip; a train whose branch is gone carries nothing; a member whose agent went on is a
new submission at its new tip, which no train carries (H1); and a member two live train reports carry is refused the
second time and named, where the old reader answered with the later train alone and said nothing. A fix-lane report
is its branch's submission folded (READY, finished, findings, unfinished are readings of its state), and the train lane's
input folds each READY branch with its tip, its train and the rule of nothing to land. The survey's and the planner's
carriage by ancestry is folded as CARRIED (two names for one commit carry nothing, where the planner read each as the
other's carrier), and a survey row's measured facts (on main, queued, bounced) are its subject folded.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/lane_import/test_import.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

li = selftest_cases.subject(__file__)   # scripts/pipeline/lane_import.py
import reports  # noqa: E402  (scripts/orchestrator/, on the path lane_import set)
from pipeline import owner  # noqa: E402
import train  # noqa: E402
from pipeline import subject as sj  # noqa: E402

A, B = "1" * 12, "2" * 12


def _report(d: Path, letter: str, lead: str, branch: str, head: str) -> reports.Report:
    p = d / f"w1{letter}-{lead}-report.md"
    p.write_text(f"READY\n# {lead}\n**Status:** READY · **branch:** `{branch}` · **HEAD:** `{head}` · **account:** "
                 f"`operator`\n**ready-check:** `{head}` · audits GREEN · preflight GREEN (9 classes)\n\n## Rule\nx\n",
                 encoding="utf-8", newline="\n")
    rep = reports.parse_report(p)
    assert rep is not None
    return rep


def _train(d: Path, tid: str, k: int, members: list[tuple[str, str]], *, released: bool = False) -> Path:
    ready = [train.Ready(b, _report(d, chr(ord("a") + i), f"PB{i + 1}", b, h), h, "operator")
             for i, (b, h) in enumerate(members)]
    name, text = train.train_report(tid, f"train-{tid}", str(d / "wt"), "f" * 40, "e" * 40, 1, "PB1", k, ready, {})
    path = d / (name[:-len(train.PENDING)] if released else name)
    path.write_text(text, encoding="utf-8", newline="\n")
    return path


def case_a_live_trains_carry_their_members(expect):
    d = scratch_dir("lane-import-live-")
    _train(d, "T1", 1, [("b-a", A), ("b-b", B)])
    tips = {"train-T1": "e" * 40, "b-a": A, "b-b": B}
    got = li.trains(d, tips.get, lambda b: False)
    expect.equal("a pending train is SUBMITTED, its members IN TRAIN at the heads it merged",
                 (got.subjects["T1"].state, sorted((s.branch, s.state, s.head) for s in got.subjects.values()
                                                   if s.kind == sj.Kind.SUBMISSION), got.refusals),
                 (sj.State.SUBMITTED, [("b-a", sj.State.IN_TRAIN, A), ("b-b", sj.State.IN_TRAIN, B)], ()))
    expect.equal("carried_by_trains names each member's train", li.carried_by_trains(d, tips.get, lambda b: False),
                 {"b-a": "T1", "b-b": "T1"})
    released = scratch_dir("lane-import-released-")
    _train(released, "T2", 1, [("b-a", A)], released=True)
    expect.equal("a released train is VALIDATED and still carries",
                 (li.trains(released, {"train-T2": "e" * 40, "b-a": A}.get, lambda b: False).subjects["T2"].state,
                  li.carried_by_trains(released, {"train-T2": "e" * 40, "b-a": A}.get, lambda b: False)),
                 (sj.State.VALIDATED, {"b-a": "T2"}))


def case_b_a_landed_train_lands_its_members_and_a_gone_one_carries_nothing(expect):
    d = scratch_dir("lane-import-landed-")
    _train(d, "T1", 1, [("b-a", A)])
    tips = {"train-T1": "e" * 40, "b-a": A}
    got = li.trains(d, tips.get, lambda b: b == "train-T1")
    member = got.subjects[sj.submission_id("b-a", A)]
    expect.equal("the member of a landed train is LANDED at the head the train merged",
                 (member.state, member.landed_head), (sj.State.LANDED, A))
    expect.equal("a landed train carries nothing", li.carried_by_trains(d, tips.get, lambda b: b == "train-T1"), {})
    expect.equal("a train whose branch is gone carries nothing",
                 li.carried_by_trains(d, {"b-a": A}.get, lambda b: False), {})


def case_c_a_member_past_the_merged_head_is_a_new_submission(expect):
    """H1 (DESIGN-pipeline.md 5.1): the member's agent went on to a new head after the train merged it."""
    d = scratch_dir("lane-import-past-")
    _train(d, "T1", 1, [("b-a", A), ("b-b", B)])
    tips = {"train-T1": "e" * 40, "b-a": "9" * 12, "b-b": B}
    got = li.trains(d, tips.get, lambda b: False)
    expect.equal("the submission at the merged head stays IN TRAIN",
                 got.subjects[sj.submission_id("b-a", A)].state, sj.State.IN_TRAIN)
    expect.equal("the branch's new tip is no train's: only b-b is carried at its tip",
                 li.carried_by_trains(d, tips.get, lambda b: False), {"b-b": "T1"})
    expect.equal("a member whose branch is gone stays carried at the head the train merged",
                 li.carried_by_trains(d, {"train-T1": "e" * 40, "b-b": B}.get, lambda b: False),
                 {"b-a": "T1", "b-b": "T1"})


def case_d_a_member_two_live_trains_carry_is_refused_the_second_time(expect):
    """The recorded train (two members) and its bisected subset (the first member alone) both stood live, and both
    landed (the names below are the record's). The old reader of carriage
    (`train.live_trains`, deleted) mapped -66e-1 to whichever report it read last, and nothing said two trains held it."""
    d = scratch_dir("lane-import-twice-")
    one, two = "worktree-wf_6973dfb2-66e-1", "worktree-wf_6973dfb2-66e-2"
    _train(d, "20261212T074209Z", 1, [(one, A), (two, B)])
    _train(d, "20261212T074209Z-b1", 2, [(one, A)])
    tips = {"train-20261212T074209Z": "e" * 40, "train-20261212T074209Z-b1": "e" * 40, one: A, two: B}
    got = li.trains(d, tips.get, lambda b: False)
    expect.equal("the first train keeps the member; the second carrier is refused and named",
                 (got.subjects[sj.submission_id(one, A)].carrier, len(got.refusals),
                  "carried by 20261212T074209Z-b1 while 20261212T074209Z carries it" in got.refusals[0]),
                 ("20261212T074209Z", 1, True))


def _fix_report(d: Path, letter: str, status: str, *, head: str = A, base: str = B, stamp: str | None = None,
                review: str = "", extra: str = "") -> reports.Report:
    p = d / f"w2{letter}-PB{ord(letter)}-report.md"
    p.write_text(f"{status}\n# PB{ord(letter)}\n**Status:** {status} · **branch:** `b-{letter}` · **HEAD:** `{head}` · "
                 f"**base:** `{base}` · **account:** `operator`\n"
                 + (f"**ready-check:** `{stamp}` · audits GREEN · preflight GREEN (9 classes)\n" if stamp else "")
                 + (f"**Review:** {review}\n" if review else "") + f"\n## Rule\nx\n{extra}", encoding="utf-8", newline="\n")
    rep = reports.parse_report(p)
    assert rep is not None
    return rep


def case_e_a_fix_lane_report_is_its_submission_folded(expect):
    """Each status of a fix-lane report as the facts it states and the state the fold reads (lane_import.report_events);
    READY, finished, findings and unfinished are each a reading of that state, never of the status line."""
    d = scratch_dir("lane-import-reports-")
    rep = {
        "ready": _fix_report(d, "a", "READY", stamp=A),
        "unstamped": _fix_report(d, "b", "READY"),
        "stamped-older": _fix_report(d, "c", "READY", stamp=B),
        "done": _fix_report(d, "d", "DONE"),
        "clean": _fix_report(d, "e", "DONE", review=f"CLEAN rv {A}"),
        "findings": _fix_report(d, "f", "DONE", review=f"FINDINGS 2 rv {B} review-w2f.jsonl"),
        "discharged": _fix_report(d, "g", "DISCHARGED"),
        "discharged-empty": _fix_report(d, "h", "DISCHARGED", base=A),
        "split": _fix_report(d, "i", "SPLIT"),
        "turned-back": _fix_report(d, "j", "SPLIT", extra=f"\n{reports.TURN_BACKS[0]}\nwhy\n"),
        "blocked": _fix_report(d, "k", "BLOCKED"),
        "gate-running": _fix_report(d, "l", "GATE-PENDING"),
        "gate-ended": _fix_report(d, "m", "GATE-PENDING"),
        "gate-green": _fix_report(d, "n", "GATE-PENDING"),
    }
    for k, g in (("gate-running", "RUNNING"), ("gate-ended", "ENDED"), ("gate-green", "GREEN")):
        rep[k].__dict__["gate_state"] = g          # the handed gate's reading (Report.gate_state, a cached property)
    S = sj.State
    got = {k: (s.lane, s.progress) if (s := li.submission(r)) else None for k, r in rep.items()}
    expect.equal("the fold's state of each report's submission",
                 got,
                 {"ready": (li.READY_LANE, S.VALIDATED), "unstamped": (li.READY_LANE, S.SUBMITTED),
                  "stamped-older": (li.READY_LANE, S.SUBMITTED), "done": (li.OWN_LANE, S.VALIDATED),
                  "clean": (li.OWN_LANE, S.REVIEWED), "findings": (li.OWN_LANE, S.TURNED_BACK),
                  "discharged": (li.OWN_LANE, S.VALIDATED), "discharged-empty": None,
                  "split": (li.STOPPED_LANE, S.SUBMITTED), "turned-back": (li.STOPPED_LANE, S.TURNED_BACK),
                  "blocked": None, "gate-running": (li.OWN_LANE, S.VALIDATING), "gate-ended": (li.OWN_LANE, S.RED),
                  "gate-green": (li.OWN_LANE, S.VALIDATED)})
    reading = {k: "".join(n[0] for n, f in (("ready", li.ready), ("unstamped", li.unstamped), ("finished", li.finished),
                                            ("Findings", li.findings), ("Xunfinished", li.unfinished)) if f(r))
               for k, r in rep.items()}
    expect.equal("the readings: r ready, u unstamped, f finished, F findings, X unfinished",
                 reading,
                 {"ready": "r", "unstamped": "u", "stamped-older": "u", "done": "f", "clean": "f", "findings": "fF",
                  "discharged": "f", "discharged-empty": "", "split": "X", "turned-back": "", "blocked": "",
                  "gate-running": "X", "gate-ended": "X", "gate-green": "f"})


def case_f_readiness_folds_the_branch_with_its_report(expect):
    """The train lane's input: each branch's newest READY report folded with its tip, its train and the rule of nothing to
    land. Every READY report that is not READY says why."""
    d = scratch_dir("lane-import-readiness-")
    for letter in "abcdef":
        _fix_report(d, letter, "READY", stamp=None if letter == "b" else A)
    tips = {"b-a": A, "b-b": A, "b-c": A, "b-e": B, "b-f": A}
    accounts = owner.Accounts("operator", (), {}.get)
    got = li.readiness(reports.load_reports(d), tips.get, lambda b: b == "b-f", {"b-c": "T9"}, accounts=accounts)
    expect.equal("a: VALIDATED at the tip is READY; b: SUBMITTED is UNSTAMPED; c: IN TRAIN; d: its branch gone; e: the "
                 "tip past the HEAD; f: nothing to land, not waiting",
                 ([r.branch for r in got.ready], [r.branch for r in got.unstamped], sorted(got.refused),
                  got.refused["b-b"], "carried by train T9" in got.refused["b-c"], got.refused["b-d"],
                  "is not the branch tip" in got.refused["b-e"]),
                 (["b-a"], ["b-b"], ["b-b", "b-c", "b-d", "b-e"], li.UNSTAMPED, True, "the branch does not exist", True))


def case_g_the_carriage_by_ancestry_is_folded(expect):
    """carried_by_ancestry: the survey's and the planner's carriage over one ancestry graph, each question's first
    carrier in order that carries its tip folded as CARRIED (IN TRAIN by a train). THE DISAGREEMENT IT SETTLES (kb/Work
    PB7203's fold addendum, 6): the planner's carrier (inflight.branch_carrier) asked `Ancestry.is_ancestor`, which reads
    a commit as its own ancestor, so two finished branches at one commit each carried the other and neither landed through
    anyone; the survey (prune_worktrees.contained) read two names for one commit as carrying nothing. One rule now: the
    two twins carry nothing, and the planner's replay arm (replay_view) still reads the later report's branch as holding
    the other's commits."""
    import git_batch  # noqa: PLC0415  (scripts/: the batched ancestry graph)
    K = sj.Kind
    # p1 <- p2 (a successor's commit), q1 (a branch cut beside), and twin-a / twin-b both at p1
    graph = git_batch.Ancestry.of({"p1": (), "p2": ("p1",), "q1": ()},
                                  names={"pred": "p1", "succ": "p2", "beside": "q1", "twin-a": "p1", "twin-b": "p1"})
    got = li.carried_by_ancestry([
        ("pred", "p1", K.SUBMISSION, [("beside", "q1", K.SUBMISSION), ("succ", "p2", K.SUBMISSION)]),
        ("member", "p1", K.SUBMISSION, [("train-T1", "p2", K.TRAIN)]),
        ("beside", "q1", K.SUBMISSION, [("succ", "p2", K.SUBMISSION)]),
        ("twin-a", "p1", K.SUBMISSION, [("twin-b", "p1", K.SUBMISSION)]),
        ("twin-b", "p1", K.SUBMISSION, [("twin-a", "p1", K.SUBMISSION)]),
        ("cut", "p1", K.SUBMISSION, [("integration-x", "p1", K.INTEGRATION)])], graph)
    expect.equal("the first carrier that holds the tip carries it (a train: its kind kept); a branch cut beside is "
                 "carried by nothing; two names for one commit carry nothing; an integration cut at the commit carries it",
                 got, {"pred": ("succ", K.SUBMISSION), "member": ("train-T1", K.TRAIN),
                       "cut": ("integration-x", K.INTEGRATION)})
    expect.equal("the replayed disagreement: the planner's old ancestry read each twin as the other's carrier",
                 (graph.is_ancestor("twin-a", "twin-b"), graph.is_ancestor("twin-b", "twin-a")), (True, True))


def case_h_a_survey_row_is_its_subject_folded(expect):
    """survey_subject: the facts the survey measured for a branch (its content on main, its pull request queued or
    bounced at a head) folded, as prune_worktrees.lifecycle reads them: on main outlasts any pull request state, and a
    bounce measured at the queued head outranks the queue."""
    def state(**facts):
        s = li.survey_subject("b", A, **facts)
        return s.progress, s.on_main

    expect.equal("no pull request: SUBMITTED; queued: QUEUED; bounced in the queue: BOUNCED; on main whatever the "
                 "pull request: NOTHING TO LAND",
                 [state(), state(pr_head=A, queued=True), state(pr_head=A, queued=True, bounced="foreseen"),
                  state(pr_head=A, bounced="red"), state(on_main="MERGED", pr_head=A, queued=True),
                  state(on_main="LANDED", pr_head=B, bounced="dirty")],
                 [(sj.State.SUBMITTED, False), (sj.State.QUEUED, False), (sj.State.BOUNCED, False),
                  (sj.State.BOUNCED, False), (sj.State.NOTHING_TO_LAND, True), (sj.State.NOTHING_TO_LAND, True)])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
