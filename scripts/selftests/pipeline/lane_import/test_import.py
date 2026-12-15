#!/usr/bin/env python3
"""Cases of scripts/pipeline/lane_import.py (DESIGN-pipeline.md 5.4): the old lanes' train reports read into the fold. A
pending train carries its members, a released one too (VALIDATED); a landed train lands its members at the heads it
merged and carries none at the branch tip; a train whose branch is gone carries nothing; a member whose agent went on is a
new submission at its new tip, which no train carries (H1); and a member two live train reports carry is refused the
second time and named (kb/Work PB7181), where the old reader answered with the later train alone and said nothing.
Run: python scripts/pipeline/cli.py run --cases selftest:scripts/selftests/pipeline/lane_import/test_import.py"""
from __future__ import annotations

import sys
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

li = selftest_cases.subject(__file__)   # scripts/pipeline/lane_import.py
import reports  # noqa: E402  (scripts/orchestrator/, on the path lane_import set)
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
    """kb/Work PB7181: train 20261212T074209Z (worktree-wf_6973dfb2-66e-1 and -66e-2) and its subset
    20261212T074209Z-b1 (-66e-1 alone) both stood live; both landed (PRs #2731 and #2732). The old reader of carriage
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


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
