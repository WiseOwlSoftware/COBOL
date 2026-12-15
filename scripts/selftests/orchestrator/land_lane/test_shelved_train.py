#!/usr/bin/env python3
"""Cases of land_lane.py: A TRAIN THAT IS OVER CLOSES ITS PULL REQUEST (DESIGN-landing-pipeline.md section 7.4). A train
whose report is shelved is over, and an open pull request owns the DEVLOG entry it adds, so the landing tick closes each
open pull request into main whose head branch is such a train's (`close_shelved_trains`, `train.shelved_branches`).
The recorded incident (INCIDENT: the train's landing attempts, its shelved report's fields, its pull request as GitHub
reads it) is replayed: one tick closes its pull request once, with the comment, and the tick after does nothing; the
wedge it makes (the real `enqueue.open_predecessors` and `predecessor_free` naming it for a branch that carries two
pending entries, one of its stamped entry's title) ends with that close. The controls: a live train (pending or
released, or shelved and live again) and a branch that is no train keep their pull requests; a stop, HALT, a tick in
which the landing driver observes, unobserved facts and the merge queue close nothing until they pass; a failed close
is said, tried again on the next tick and printed by lane_health.py with the stop mark; the real effect's gh call
answers and never raises.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_shelved_train.py"""
from __future__ import annotations

import dataclasses
import json
import pathlib
import sys
import time
from typing import Any

import selftest_cases
from standard_streams import ensure_utf8

import fixtures
import coord
import enqueue
import lane_health
import queue_facts
import ruleset
import train
from fixtures import Fake, fresh
from scratch_repo import ScratchRepo, scratch_dir

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py

#: THE RECORDED INCIDENT, from the lanes' own records: the train's lines of `<coord>/train-lane/<account>/history.jsonl`
#: (built with one member, released GREEN), its two landing attempts (`<coord>/land-lane/attempts/<id>.json`: the first
#: queues the pull request and the merge queue bounces it; the second ends exit 6, NO ENTRY, and its `train_refused`
#: names the report shelved and the member READY again), the shelved report (`<coord>/scratch/reports`, its kb/Work id
#: replaced by PB1) and the pull request as GitHub reads it (`gh pr view <n> --json state,headRefName,headRefOid,files`:
#: OPEN, DIRTY, auto-merge off, its files the stamped entry that the member's own pending entry is titled by).
INCIDENT: dict[str, Any] = {
    "train": "20261213T002418Z",
    "branch": "train-20261213T002418Z",
    "report": "w20262479t1-PB1-report.md.red",
    "member": "w20262477c-pins",
    "attempts": {
        "001660-20261213T020547Z-train-20261213T002418Z": {
            "head": "42fe691473afde99f98f9fdd992c5f9289ecbf2c", "end_head": "fcac5013446c6b936750e9f7c3918678e9b308dc",
            "rc": 0, "verdict": "ENQUEUED", "pr": 2746, "collected": True,
            "watch": {"state": "left", "pr": 2746, "why": "pull request #2746 is BOUNCED (failed_checks at "
                      "2026-12-13T02:47:25Z) — INFRA: the second red of a landing the lane already re-queued"}},
        "001666-20261213T081048Z-train-20261213T002418Z": {
            "head": "818d8d6cfeac58f2f1c7b5553a216e0e888ccef1", "end_head": "947a022ce4b582c6591975e1e06d066f7e2b84a8",
            "rc": 6, "verdict": "NO ENTRY — the branch adds no single stamped DEVLOG entry to title its pull request",
            "pr": None, "collected": False,
            "train_refused": {"shelved": "w20262479t1-PB1-report.md.red", "ready": ["w20262477c-pins"], "split": []}},
    },
    "pr": 2746,
    "pr_head": "818d8d6cfeac58f2f1c7b5553a216e0e888ccef1",
    "pr_files": ["DEVLOG/4725-the-worktree-lease-the-pin-settlers-and-the-drift-stage.md",
                 "DEVLOG/pending-pb1-hook-mode.md", ".githooks/pre-commit", "scripts/settle.py"],
    "entry_title": "The worktree lease, the pin settlers and the drift stage",
    "member_pending": "pending-worktree-lease-settlers-drift-stage.md",
}
#: The shelved report as the record holds it: the fields `train.TRAIN_FIELD` and `train.TRAIN_BRANCH` read, its member at
#: the tip the train merged, and the refusal that shelved it.
SHELVED_REPORT = (
    "DONE\n"
    "**Review:** CLEAN lane-review-train-20261213T002418Z-r4-839 818d8d6cfeac58f2f1c7b5553a216e0e888ccef1\n"
    "# PB1 — train 20261213T002418Z: 1 READY branches in one gate\n"
    "**Status:** DONE · **Train:** `20261213T002418Z` · **branch:** `train-20261213T002418Z` · **worktree:** "
    "`E:\\COBOL\\.claude\\worktrees\\train-20261213T002418Z` · **base:** `04286c739e31` · **HEAD:** `818d8d6cfeac` · "
    "**built:** `9eb77238a553` · **account:** `mythos`\n"
    "\n## Members\n- `w20262477c-pins` (PB1, report w20262477c-PB1-report.md, tip `03b76de1e265`)\n"
    "\n## Refused at enqueue\nREFUSED at enqueue (exit 6): NO ENTRY — the branch adds no single stamped DEVLOG entry to "
    "title its pull request (land-lane attempt 001666-20261213T081048Z-train-20261213T002418Z)\n")
RULES = {"red_rate_pct": 15, "wasted_pct": 20, "faults_24h": 0, "stalled_min": 30, "hand_24h": 2, "drift_stage_min": 6}


def _train_report(train_id: str, status: str = "DONE") -> str:
    """A train report's head as `train.train_report` writes it (account `operator`)."""
    return (f"{status}\n# PB2 — train {train_id}: 1 READY branches in one gate\n**Status:** {status} · **Train:** "
            f"`{train_id}` · **branch:** `train-{train_id}` · **worktree:** `wt` · **base:** `{'d' * 12}` · **HEAD:** "
            f"`{'e' * 12}` · **built:** `{'e' * 12}` · **account:** `operator`\n\n## Members\n- `w9a-fix` (PB2)\n")


def _pr(number: int, head: str, *, in_queue: bool = False) -> queue_facts.PullRequest:
    """An open pull request into main as queue_facts.read gives it: DIRTY and auto-merge off, unless the queue holds it."""
    return queue_facts.PullRequest(number, f"https://github.com/o/r/pull/{number}", head, in_queue,
                                   merge_state="QUEUED" if in_queue else "DIRTY", repo="o/r")


class _GitHub:
    """GitHub's open pull requests into main, planted: what the survey reads (`facts`), the lane's close effect (`close`:
    recorded, the pull request closed unless `refuse` holds GitHub's refusal) and `gh pr list` as
    `enqueue.open_pull_requests` asks it (`gh`), each pull request with the files `files` lists for it."""

    def __init__(self, prs: dict[str, queue_facts.PullRequest], files: dict[int, list[str]] | None = None) -> None:
        self.open = dict(prs)
        self.files = files or {}
        self.closes: list[tuple[str, int, str]] = []
        self.refuse = ""

    def facts(self) -> dict[str, queue_facts.PullRequest]:
        return dict(self.open)

    def close(self, repo: str, number: int, comment: str) -> tuple[bool, str]:
        self.closes.append((repo, number, comment))
        if self.refuse:
            return False, self.refuse
        self.open = {b: p for b, p in self.open.items() if p.number != number}
        return True, f"Closed pull request {repo}#{number}"

    def gh(self, args: list[str]) -> tuple[int, str, str]:
        if args[:2] != ["pr", "list"]:
            return 1, "", f"the planted GitHub answers `gh pr list` only, not {args[:2]}"
        return 0, json.dumps([{"number": p.number, "headRefName": b, "headRefOid": p.head,
                               "files": [{"path": f} for f in self.files.get(p.number, [])]}
                              for b, p in sorted(self.open.items())]), ""


def _world(name: str, reports: dict[str, str]) -> pathlib.Path:
    """A coordination directory `name` whose reports directory holds `reports` ({file name: text}) and whose train
    lane has one account (lane_health prints one line for it)."""
    fixtures.world()
    c = fresh(name)
    rdir = coord.reports_dir(str(c))
    rdir.mkdir(parents=True)
    for n, text in reports.items():
        (rdir / n).write_text(text, encoding="utf-8", newline="\n")
    (c / "train-lane" / "operator").mkdir(parents=True)
    return c


def _tick(c: pathlib.Path, github: _GitHub, observed: bool = True, observe: str | None = None) -> list[str]:
    """One landing tick of the world `c` on `github`'s facts (unobserved: None), with no train step and no branch to
    land, in the landing driver's OBSERVE mode when `observe` names why: the lines it said."""
    f = Fake([])
    f.prs = github.facts() if observed else None
    said: list[str] = []
    ll.tick(c, fixtures.root, survey=f.survey, start=f.start, alive=f.alive, wait_free=f.wait,
            effects=dataclasses.replace(f.watch_effects(), close=github.close), say=said.append,
            trains=lambda cdir, repo, say: None, observe=observe)
    return said


def _about(said: list[str], branch: str) -> list[str]:
    return [s for s in said if s.startswith(f"land lane: {branch}:")]


def case_000_the_recorded_incident_one_tick_closes_its_pull_request_once_with_the_comment(expect):
    c = _world("incident", {INCIDENT["report"]: SHELVED_REPORT})
    adir = ll.lane_dir(c) / ll.ATTEMPTS
    adir.mkdir(parents=True)
    for aid, rec in INCIDENT["attempts"].items():
        coord.write_json(adir / f"{aid}.json", {"id": aid, "branch": INCIDENT["branch"], "worktree": str(c / "wt"),
                                                "log": str(c / "logs" / f"land-lane-{aid}.log"), "pid": None, **rec})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    expect.equal("the planted report reads as the record's: a shelved train report naming the train's branch, which no "
                 "live train report names",
                 train.shelved_branches(coord.reports_dir(str(c)), c), {branch: INCIDENT["report"]})
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"]), "w9b-other": _pr(2750, "b" * 40)},
                     {number: INCIDENT["pr_files"]})
    said = _tick(c, github)
    expect.equal("one tick closes the shelved train's pull request, once, through the lane's close effect, and no other",
                 [(repo, n) for repo, n, _ in github.closes], [("o/r", number)])
    comment = github.closes[0][2] if github.closes else ""
    expect("... with a comment that names the shelved report and says the train is over and its members ride later "
           "trains", INCIDENT["report"] in comment and "train is over" in comment and "later trains" in comment
           and branch in comment, comment)
    expect("... and says so, naming the pull request and the report",
           any(f"pull request #{number} closed: its train is over ({INCIDENT['report']})" in s
               for s in _about(said, branch)), str(said))
    expect("... and records nothing for the health line: no close failed",
           not (ll.lane_dir(c) / coord.LAND_UNCLOSED).exists())
    said2 = _tick(c, github)
    expect.equal("the next tick, the pull request closed (not among the open ones GitHub lists), closes nothing and "
                 "says nothing of it", (len(github.closes), _about(said2, branch)), (1, []))


def case_010_the_wedge_ends_with_the_close(expect):
    fixtures.world()
    repo = ScratchRepo.init(scratch_dir("shelved-train-wedge-") / "repo")
    repo.commit("main", {"DEVLOG/4724-an-earlier-landing.md": "## Entry 4724 — 2026-12-12 23:50 PST — An earlier "
                                                              "landing\n\nbody\n"})
    base = repo.git("rev-parse", "HEAD")
    repo.git("update-ref", "refs/remotes/origin/main", base)
    nxt = "train-20261213T150000Z"
    repo.git("checkout", "-q", "-b", nxt)
    repo.commit("the member's next train: its pending entry and a second member's",
                {f"DEVLOG/{INCIDENT['member_pending']}": f"## {INCIDENT['entry_title']}\n\nthe member's work\n",
                 "DEVLOG/pending-a-second-member.md": "## A second member rides the same train\n\nits work\n"})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"])}, {number: INCIDENT["pr_files"]})
    found, problem = enqueue.open_predecessors(repo.path, base, nxt, gh=github.gh)
    expect.equal("with the shelved train's pull request open, enqueue.open_predecessors names it for a branch that "
                 "carries two pending entries, one of its stamped entry's title (the wedge: exit 15)",
                 (found, problem), ({number: [INCIDENT["member_pending"]]}, ""))
    expect.equal("... and the landing lane's wait reads it held", ll.predecessor_free(str(repo.path), github.gh),
                 (False, f"open: #{number}"))
    c = _world("wedge", {INCIDENT["report"]: SHELVED_REPORT})
    _tick(c, github)
    expect.equal("one landing tick closes it, and with it unlisted open_predecessors names none",
                 enqueue.open_predecessors(repo.path, base, nxt, gh=github.gh), ({}, ""))
    expect.equal("... and the landing lane's wait is over", ll.predecessor_free(str(repo.path), github.gh), (True, ""))


def case_020_a_live_train_and_a_branch_that_is_no_train_keep_their_pull_requests(expect):
    over, again = "20261213T130000Z", "20261213T120000Z"
    c = _world("controls", {
        "w7t1-PB2-report.md.red": _train_report(over),                         # over: its pull request is closed
        "w5t1-PB2-report.md.pending": _train_report("20261213T100000Z"),       # pending: being gated
        "w6t1-PB2-report.md": _train_report("20261213T110000Z"),               # released: being reviewed and landed
        "w8t1-PB2-report.md.red": _train_report(again),                        # shelved, and live again below
        "w8t2-PB2-report.md.pending": _train_report(again),
        "w9t1-PB2-report.md.red": "SPLIT\n# PB2\n**Status:** SPLIT · **branch:** `w1a-fix` · **HEAD:** `abc`\n",
    })
    github = _GitHub({f"train-{over}": _pr(11, "1" * 40), "train-20261213T100000Z": _pr(12, "2" * 40),
                      "train-20261213T110000Z": _pr(13, "3" * 40), f"train-{again}": _pr(14, "4" * 40),
                      "w1a-fix": _pr(15, "5" * 40), "w2b-fix": _pr(16, "6" * 40)})
    _tick(c, github)
    expect.equal("only the pull request of the train that is over is closed: a pending train's, a released train's, a "
                 "train shelved and live again's, a shelved file that is no train report's and a plain branch's stay "
                 "open", ([n for _, n, _ in github.closes], sorted(p.number for p in github.open.values())),
                 ([11], [12, 13, 14, 15, 16]))


def case_030_under_a_stop_or_halt_nothing_is_closed_and_the_line_says_so(expect):
    c = _world("stop", {INCIDENT["report"]: SHELVED_REPORT})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"])})
    (c / "STOP").write_text("stop\n", encoding="utf-8", newline="\n")
    said = _tick(c, github)
    expect("under the loop's STOP nothing is closed, and the line says what it would close and why not",
           not github.closes and any(f"pull request #{number} of a train that is over ({INCIDENT['report']}) — NOT "
                                     "closed: the loop's STOP" in s for s in _about(said, branch)), str(said))
    (c / "STOP").unlink()
    (ll.lane_dir(c) / coord.LAND_HALT).write_text("halted\n", encoding="utf-8", newline="\n")
    said = _tick(c, github)
    expect("under HALT nothing is closed either, and the line says so",
           not github.closes and any("NOT closed: HALT" in s for s in _about(said, branch)), str(said))
    (ll.lane_dir(c) / coord.LAND_HALT).unlink()
    _tick(c, github)
    expect.equal("the stop lifted, the next tick closes it", [n for _, n, _ in github.closes], [number])


def case_035_an_observing_tick_closes_nothing_writes_no_record_and_the_line_says_so(expect):
    c = _world("observe", {INCIDENT["report"]: SHELVED_REPORT})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"])})
    github.refuse = "HTTP 502: planted"   # a close tried here fails, and its failure is recorded for the health line
    # landing_driver.plan_lane's quota OBSERVE, with no owner's grant in force
    why = "account1's quota is above the line (hold-day; no owner's grant in force)"
    said = _tick(c, github, observe=why)
    expect("in a tick in which the landing driver observes, a close is a write: nothing is closed, no record of a "
           "close is written, and the line says what it would close and why not",
           not github.closes and not (ll.lane_dir(c) / coord.LAND_UNCLOSED).exists()
           and any(f"pull request #{number} of a train that is over ({INCIDENT['report']}) — NOT closed: the landing "
                   f"driver observes ({why})" in s for s in _about(said, branch)), str(said))
    github.refuse = ""
    _tick(c, github)
    expect.equal("the driver acting again, the next tick closes it", [n for _, n, _ in github.closes], [number])


def case_040_unobserved_facts_close_nothing(expect):
    c = _world("unobserved", {INCIDENT["report"]: SHELVED_REPORT})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"])})
    said = _tick(c, github, observed=False)
    expect.equal("GitHub's facts not observed (None): nothing is closed and nothing said of the train",
                 (github.closes, _about(said, branch)), ([], []))
    _tick(c, github)
    expect.equal("the next tick that observes them closes it", [n for _, n, _ in github.closes], [number])


def case_050_a_pull_request_in_the_merge_queue_is_left_and_said(expect):
    c = _world("queued", {INCIDENT["report"]: SHELVED_REPORT})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"], in_queue=True)})
    said = _tick(c, github)
    expect("a pull request the merge queue holds is left (its outcome is read on a later tick), and the line says so",
           not github.closes and any("is in the merge queue: left" in s for s in _about(said, branch)), str(said))
    github.open[branch] = _pr(number, INCIDENT["pr_head"])   # the queue removes it again
    _tick(c, github)
    expect.equal("out of the queue, the next tick closes it", [n for _, n, _ in github.closes], [number])


def case_060_a_failed_close_is_said_tried_again_and_on_the_health_line(expect):
    c = _world("refused", {INCIDENT["report"]: SHELVED_REPORT})
    branch, number = INCIDENT["branch"], INCIDENT["pr"]
    github = _GitHub({branch: _pr(number, INCIDENT["pr_head"])})
    github.refuse = "HTTP 502: planted"
    said = _tick(c, github)
    expect("a close GitHub refuses is said with GitHub's answer",
           len(github.closes) == 1 and any(f"pull request #{number} of a train that is over ({INCIDENT['report']}) is "
                                           "NOT closed: HTTP 502: planted" in s for s in _about(said, branch)), str(said))
    line = lane_health.lines(c, time.time(), RULES)[0]
    expect("... and lane_health.py's line carries it with the stop mark, read from the lane's record",
           line.startswith("⛔ ") and f"pull request of a train that is over NOT closed: #{number} {branch} "
           f"({INCIDENT['report']}): HTTP 502: planted" in line, line)
    said = _tick(c, github)
    expect("the next tick tries again and says it again",
           len(github.closes) == 2 and any("is NOT closed: HTTP 502" in s for s in _about(said, branch)), str(said))
    github.refuse = ""
    _tick(c, github)
    line = lane_health.lines(c, time.time(), RULES)[0]
    expect("once GitHub closes it, the record is gone and the health line is plain",
           len(github.closes) == 3 and not github.open and not (ll.lane_dir(c) / coord.LAND_UNCLOSED).exists()
           and not line.startswith("⛔"), line)


def case_070_the_real_effect_closes_through_gh_and_answers_never_raises(expect):
    asked: list[list[str]] = []

    def gh(args: list[str]) -> tuple[int, str, str]:
        asked.append(args)
        return 0, "", "✓ Closed pull request o/r#2746"
    expect.equal("close_pull_request runs `gh pr close <n> --comment <text> -R <repo>` and answers GitHub's words",
                 (ll.close_pull_request("o/r", 2746, "the train is over", gh=gh), asked),
                 ((True, "✓ Closed pull request o/r#2746"),
                  [["pr", "close", "2746", "--comment", "the train is over", "-R", "o/r"]]))
    expect.equal("a refusal (a non-zero exit) is a failed close with GitHub's words",
                 ll.close_pull_request("o/r", 2746, "x", gh=lambda args: (1, "", "GraphQL: Could not close")),
                 (False, "GraphQL: Could not close"))

    def silent(args: list[str]) -> tuple[int, str, str]:
        raise ruleset.Unobserved("`gh pr close` gave no answer in 120 s")

    def missing(args: list[str]) -> tuple[int, str, str]:
        raise FileNotFoundError("gh")
    answers = [ll.close_pull_request("o/r", 2746, "x", gh=silent), ll.close_pull_request("o/r", 2746, "x", gh=missing)]
    expect("GitHub that gives no answer, or a gh that cannot start, is a failed close, never an exception",
           [ok for ok, _ in answers] == [False, False] and "gave no answer" in answers[0][1], str(answers))
    real_gh = ruleset.real_gh
    ruleset.real_gh = gh
    try:
        c = _world("real-effect", {})
        answer = ll.real_effects(c, lambda s: None).close("o/r", 2747, "over")
    finally:
        ruleset.real_gh = real_gh
    expect.equal("the lane's real effect closes through the gh runner the lane already uses (ruleset.real_gh)",
                 (answer[0], asked[-1]), (True, ["pr", "close", "2747", "--comment", "over", "-R", "o/r"]))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
