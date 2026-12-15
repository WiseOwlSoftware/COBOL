#!/usr/bin/env python3
"""Cases of land_lane.py: the tick: planted surveys, the attempts' lifecycle, the stops, the lock, the lane's view (ported from the self-test of scripts/orchestrator/land_lane.py, DESIGN-orchestrator-loop.md
section 16.2). The cases run in name order over ONE world (`fixtures.world()`, bound by case_000), as the
sequential self-test did: a case reads what an earlier one planted (the module globals below).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/land_lane/test_tick.py"""
from __future__ import annotations

import sys
import selftest_cases
from standard_streams import ensure_utf8

import fixtures
import gate_host
import gate_runs
from detached import spawn_detached
from enqueue import EXIT_GATE_BUSY
from enqueue import EXIT_LAND_BUSY
from enqueue import EXIT_PREDECESSOR_QUEUED
from enqueue import PR_LIST_FIELDS
from pipeline import worktree_lease
from pipeline.capacity import ExclusiveLock
from scratch_repo import ScratchRepo
import coord
import datetime as dt
import json
import os
import pathlib
from fixtures import Fake, LockClock, finish, fresh, row

ll = selftest_cases.subject(__file__)   # scripts/orchestrator/land_lane.py
ATTEMPTS = ll.ATTEMPTS
FREE = ll.FREE
MAIN = ll.MAIN
REARM = ll.REARM
SURVEY_MAX_AGE_MIN = ll.SURVEY_MAX_AGE_MIN
TICK_LOCK = ll.TICK_LOCK
agent_work = ll.agent_work
attempts = ll.attempts
classify = ll.classify
collect = ll.collect
lane_dir = ll.lane_dir
now_utc = ll.now_utc
row_dicts = ll.row_dicts
show_conflict_brief = ll.show_conflict_brief
status_lines = ll.status_lines
tick = ll.tick
wait_free = ll.wait_free

# the world's state: bound by the cases in order, read by the later ones
c = c3b = c6 = c8 = f = f3b = f6 = gate = github = lock_wt = planted = prune_worktrees = queue_facts = root = None


def case_000_planted_survey_the_waiting_to_land_rows_start_in(expect):
    global c, f, root
    root = fixtures.world()

    # 1. planted survey rows: exactly the WAITING TO LAND rows start, in survey order; a second tick starts none.
    c = fresh("survey")
    f = Fake([row("w1a", "WAITING TO LAND", "a1"), row("w1b", "WAITING FOR REVIEW", "b1"),
              row("w1c", "WAITING TO LAND", "c1"), row("w1d", "ENQUEUED", "d1"), row("w1e", "IN FLIGHT", "e1")])
    expect("planted survey: the WAITING TO LAND rows start, in survey order, and nothing else", f.tick(c) == ["w1a", "w1c"],
           str(f.started))


def case_001_the_tick_writes_the_survey_it_decided_from_surve(expect):
    s = coord.read_json(ll.survey_path(c), {})
    expect("the tick writes the survey it decided from (survey.json)",
           [r["name"] for r in s.get("rows", [])] == ["w1a", "w1b", "w1c", "w1d", "w1e"], str(s))
    expect("a second tick while both run starts nothing (being landed)", f.tick(c) == [], str(f.started))


def case_002_agent_work_the_row_waiting_for_review_is_the_rev(expect):
    w = agent_work(c)
    expect("agent work: the row WAITING FOR REVIEW is the review lane's, not the enqueue unit's (kb/Work PB3608), "
           "and the runs in flight are nobody's", w.reasons == [], str(w.reasons))


def case_003_the_survey_s_rows_map_to_the_tick_s_dicts_a_repo(expect):
    global planted, prune_worktrees

    # 1b. the real mapping from the survey's rows (the Fake above stands in for it): a row's report reaches the
    # review lane as its file's PATH, which it stats and reads (a field the
    # survey's report lacks would crash every tick on main)
    import prune_worktrees  # noqa: PLC0415  (scripts/: it imports this module back, lazily)
    from reports import IndexedReport  # noqa: PLC0415
    rep_path = root / "reports" / "w1a-PB1-report.md"
    planted = [prune_worktrees.Row("w1a", "CHECK", [], [], 1, str(root / "wt-w1a"), None, 0, 5.0, "",
                                   IndexedReport(rep_path, "DONE", "PB1", False, 5.0), "WAITING FOR REVIEW",
                                   tip="a1"),
               prune_worktrees.Row("w1b", "UNLANDED", [], [], 1, None, None, 0, 5.0, "", None, "DECISION")]
    mapped = row_dicts(planted, None, root)
    expect("the survey's rows map to the tick's dicts: a reported row carries its report's path and lead, an "
           "unreported one None for both",
           [(d["name"], d["report"], d["lead"], d["conflicts"]) for d in mapped]
           == [("w1a", str(rep_path), "PB1", False), ("w1b", None, None, False)], str(mapped))


def case_004_with_github_observed_a_pull_request_github_canno(expect):
    global queue_facts
    import queue_facts  # noqa: PLC0415
    dirty = {"w1a": queue_facts.PullRequest(1, "u1", "a1", False, merge_state="DIRTY"),
             "w1b": queue_facts.PullRequest(2, "u2", "b1", True, merge_state="DIRTY")}
    expect("... with GitHub observed, a pull request GitHub cannot merge (DIRTY, not queued) is a conflict, a queued "
           "one is not (PullRequest.conflicts read through the real mapping)",
           [d["conflicts"] for d in row_dicts(planted, dirty, root)] == [True, False], str(row_dicts(planted, dirty, root)))


def case_005_and_a_queued_head_the_queue_s_simulation_finds_c(expect):
    foreseen_row = prune_worktrees.Row("w1c", "CHECK", [], [], 1, None, None, 0, 5.0, "", None, "BOUNCED", tip="c1",
                                       foreseen=(("w1a", "a1"),))
    expect("... and a queued head the queue's simulation finds conflicting with an entry ahead of it (kb/Work PB3723) "
           "is a conflict too, naming that entry's branch and head for the brief",
           [(d["conflicts"], d["foreseen"]) for d in row_dicts([foreseen_row], {}, root)]
           == [(True, [{"branch": "w1a", "head": "a1"}])], str(row_dicts([foreseen_row], {}, root)))


def case_005b_pb6578_findings_file_names_the_branch_the_lane_answers(expect):
    # The survey row carries `findings_file` only for a DECISION whose review FINDINGS stamp covers its tip, with a
    # worktree and a report, and a verdict a review finisher can still answer (not the capped round): the one rule the planner
    # (plan_wave `lane_findings`) and the review lane both read
    import json  # noqa: PLC0415
    import review_findings  # noqa: PLC0415
    from reports import IndexedReport, Review  # noqa: PLC0415
    fdir = root / "pb6578"
    fdir.mkdir(exist_ok=True)

    def findings(name: str, rounds: int) -> pathlib.Path:
        fp = fdir / f"review-{name}.jsonl"
        for k in range(1, rounds + 1):
            review_findings.start(fp, k, name, f"{k}1{k}1{k}1{k}", "r")
            review_findings.finding(fp, k, json.dumps({"file": "x.py", "line": 1, "category": "c", "severity": "high",
                                                       "summary": "s", "failure_scenario": "f"}))
            review_findings.verdict(fp, k, review_findings.BLOCKING_DEFAULT if k <= 2 else review_findings.BLOCKING_AT_CAP)
        return fp

    def row_for(name: str, fp: pathlib.Path, rounds: int, **over: object):
        tip = f"{rounds}1{rounds}1{rounds}1{rounds}"
        rep = IndexedReport(fdir / f"{name}-report.md", "DONE", "PB1", False, 5.0, review=Review("FINDINGS", 1, "r", tip, str(fp)),
                            head=tip, finished=True)
        return prune_worktrees.Row(name, "UNLANDED", [], [], 1, over.pop("worktree", str(root / f"wt-{name}")), None, 0, 5.0, "",
                                   rep, "DECISION", tip=f"{rounds}1{rounds}1{rounds}1{rounds}", **over)

    fp1, fp3 = findings("f1", 1), findings("f3", 3)
    got = {d["name"]: d["findings_file"] for d in row_dicts([row_for("f1", fp1, 1), row_for("f3", fp3, 3),
                                                             row_for("f2", fp1, 1, worktree=None)], None, fdir)}
    expect("the survey row names the findings file of a DECISION whose FINDINGS stamp covers its tip; the capped round (the "
           "next wave's finisher's) and a row with no worktree name none",
           got == {"f1": str(fp1), "f3": None, "f2": None}, str(got))
    # A FINDINGS hold of the review lane at the tip (its finishers ended twice with the head unchanged)
    # hands the branch back to the planner: the row names no findings file, so the lane starts none and plan_wave plans it;
    # a hold at an older head, or a review/conflict hold, does not
    holds = fdir / coord.REVIEW_LANE_DIR / coord.REVIEW_LANE_HOLDS
    holds.mkdir(parents=True, exist_ok=True)
    coord.write_json(holds / "f1.json", {"branch": "f1", "head": "1111111", "kind": coord.REVIEW_LANE_FINDINGS, "why": "w"})
    coord.write_json(holds / "f4.json", {"branch": "f4", "head": "0000000", "kind": coord.REVIEW_LANE_FINDINGS, "why": "w"})
    coord.write_json(holds / "f5.json", {"branch": "f5", "head": "1111111", "kind": "review", "why": "w"})
    got = {d["name"]: d["findings_file"] for d in row_dicts([row_for("f1", fp1, 1), row_for("f4", fp1, 1),
                                                             row_for("f5", fp1, 1)], None, fdir)}
    expect("a FINDINGS hold at the tip hands the branch back (no findings file); one at another head, or a review hold, "
           "does not", got == {"f1": None, "f4": str(fp1), "f5": str(fp1)}, str(got))


def case_005c_pb6580_a_wave_s_findings_file_is_the_lane_s_to_answer(expect):
    # No rolling wave reviews or answers findings of its own any more (wf_rolling_wave.js hands each READY or DONE
    # branch to the landing driver), so a FINDINGS stamp whose file is a wave's `review-w<wave>-<letter>.jsonl` (an older
    # wave's) is the review lane's like any other: the row names its findings file, and no agent of the wave is asked.
    import review_findings  # noqa: PLC0415
    from reports import IndexedReport, Review  # noqa: PLC0415
    wdir = root / "pb6580-wave-file"
    wdir.mkdir(exist_ok=True)
    fp = wdir / "review-w9-b.jsonl"
    review_findings.start(fp, 1, "wb", "1111111", "w9b-review-r1")
    review_findings.finding(fp, 1, json.dumps({"file": "x.py", "line": 1, "category": "c", "severity": "high",
                                               "summary": "s", "failure_scenario": "f"}))
    review_findings.verdict(fp, 1, review_findings.BLOCKING_DEFAULT)
    rep = IndexedReport(wdir / "w9b-PB1-report.md", "DONE", "PB1", False, 5.0,
                        review=Review("FINDINGS", 1, "w9b-review-r1", "1111111", str(fp)), head="1111111", finished=True)
    wrow = prune_worktrees.Row("wb", "UNLANDED", [], [], 1, str(root / "wt-wb"), None, 0, 5.0, "", rep, "DECISION",
                               tip="1111111")
    got = (prune_worktrees.lane_findings_file(wrow, wdir), row_dicts([wrow], None, wdir)[0]["findings_file"])
    expect("a wave's findings file at the tip is the lane's to answer, in the survey row and the planner's rule alike",
           got == (str(fp), str(fp)), str(got))
    expect("the survey no longer reads who holds a wave's group (the WAVE arm is gone)",
           not hasattr(prune_worktrees, "wave_answers") and not hasattr(prune_worktrees, "findings_answerer"))


def case_006_exit_5_is_never_relaunched_at_the_same_head(expect):

    # 2. exit 5 (MERGE NOT COMPLETED, BRANCH-CARRIED) is never relaunched at the same head; a new head (a finisher's commit) is eligible.
    f.rows[0] = row("w1a", "DECISION", "a2")                  # enqueue merged main in: the survey does not list it
    finish(c, "w1a", 5, "MERGE NOT COMPLETED, BRANCH-CARRIED (before the queue) on a2", end_head="a2")
    f.live.discard(40001)
    f.rows[0] = row("w1a", "WAITING TO LAND", "a2")           # even listed again at that head
    expect("exit 5 is never relaunched at the same head", f.tick(c) == [] and f.tick(c) == [], str(f.started))


def case_007_a_stopped_attempt_is_the_enqueue_unit_s_agent_wo(expect):
    w = agent_work(c)
    expect("a stopped attempt is the enqueue unit's agent work until collected",
           any(r.startswith("stopped landings: w1a (exit 5)") for r in w.reasons), str(w.reasons))
    expect("status names the stopped attempt and its finisher", any(
        ln.startswith("STOPPED") and "w1a" in ln and "step 4 finisher" in ln for ln in status_lines(c)),
        "\n".join(status_lines(c)))


def case_008_collect_clears_it_from_the_agent_work_and_it_sta(expect):
    collect(c, ["w1a"], say=lambda s: None)
    expect("collect clears it from the agent work, and it stays unlaunched at that head",
           not any("w1a" in r for r in agent_work(c).reasons) and f.tick(c) == [], str(agent_work(c).reasons))


def case_009_a_row_the_survey_reads_stopped_is_not_launched_a(expect):
    f.rows[0] = row("w1a", "STOPPED", "a2")                   # the survey's own reading of that stop
    expect("a row the survey reads STOPPED is not launched, and once collected is no agent work again",
           f.tick(c) == [] and not any("w1a" in r for r in agent_work(c).reasons), str(agent_work(c).reasons))


def case_010_a_new_head_is_eligible_again(expect):
    f.rows[0] = row("w1a", "WAITING TO LAND", "a3")           # the finisher's fix, reviewed CLEAN
    expect("a new head is eligible again", f.tick(c) == ["w1a"], str(f.started))


def case_011_exit_3_is_a_stop_never_retried_at_the_same_head(expect):

    # 3. exit 3 (the landing check's STOP: a never-carried path or a duplicate public-API symbol; an edit meeting
    #    another branch's does not stop, and the first ready one lands): only a new commit clears it, so it is a
    #    STOP, the enqueue unit's (a finisher), never retried at the same head.
    c3 = fresh("check-stop")
    f3 = Fake([row("w2a", "WAITING TO LAND", "h1")])
    f3.tick(c3)
    finish(c3, "w2a", 3, "NOT QUEUED (exit 3, above)", end_head="h2")
    f3.live.clear()
    f3.rows[0] = row("w2a", "IN FLIGHT", "h2")
    f3.free = True
    expect("exit 3 is a STOP: never retried at the same head, and it is the enqueue unit's",
           f3.tick(c3) == [] and f3.asked == [] and any("w2a" in r for r in agent_work(c3).reasons),
           f"{f3.started} {f3.asked} {agent_work(c3).reasons}")


def case_012_exit_12_while_the_gate_lock_is_held_not_relaunch(expect):
    global c3b, f3b

    # 3b. exit 12 (GATE BUSY: another gate held the worktree's gate lock): never the enqueue unit's
    #     and never a red; retried at the same head once the lock is free.
    c3b = fresh("busy")
    f3b = Fake([row("w2b", "WAITING TO LAND", "g1")])
    f3b.tick(c3b)
    finish(c3b, "w2b", EXIT_GATE_BUSY, "GATE BUSY (Windows) on g2 — another gate holds the worktree's gate lock",
           end_head="g2")
    f3b.live.clear()
    f3b.rows[0] = row("w2b", "IN FLIGHT", "g2")
    expect("exit 12 while the gate lock is held: not relaunched, not the enqueue unit's work, and status says the "
           "lane retries it once the lock is free",
           f3b.tick(c3b) == [] and agent_work(c3b).reasons == []
           and any("w2b" in ln and "gate lock is free" in ln for ln in status_lines(c3b)), str(status_lines(c3b)))


def case_013_exit_12_once_the_gate_lock_is_free_retried_at_th(expect):
    f3b.free = True
    expect("exit 12 once the gate lock is free: retried at the same head", f3b.tick(c3b) == ["w2b"], str(f3b.started))


def case_014_wait_free_for_exit_12_reads_the_gate_driver_s_ow(expect):
    global gate, lock_wt
    lock_wt = ScratchRepo.init(root / "wt-lock").path

    held = ExclusiveLock.try_take(gate_host.Host(lock_wt).lock_path(), "gate (pid 356316)")
    try:
        while_held = wait_free(EXIT_GATE_BUSY, str(lock_wt))
    finally:
        held.release()
    after = wait_free(EXIT_GATE_BUSY, str(lock_wt))
    expect("wait_free for exit 12 reads the gate driver's own lock of the worktree: held names its holder, then free",
           while_held[0] is False and "pid 356316" in while_held[1] and after == (True, ""), f"{while_held} {after}")


def case_015_exit_12_for_a_gate_that_is_still_running_the_lan(expect):
    # exit 12 for the branch's OWN gate not having written its verdict yet: the lane launched the
    # landing beside the implementer's running gate (a resume merged main in, the gate started, the survey read the
    # new tip WAITING TO LAND). The same head must relaunch once the run writes its verdict, with no `rearm`.
    c3c = fresh("owed")
    f3c = Fake([row("w2c", "WAITING TO LAND", "o1")])
    f3c.wait = wait_free
    gate_wt = ScratchRepo.init(root / "wt-w2c").path
    owed_run = gate_wt / gate_runs.RUN_ROOT / "000005-20261024T225004Z"
    owed_run.mkdir(parents=True)
    # The implementer's gate holds the worktree's gate lock until it has written its verdict. Its gate.pid names THIS
    # process, which stays alive afterwards: a process id says nothing about the gate (Windows reuses a
    # dead gate's), so the lane relaunches the moment the lock is free, whatever that pid file still names.
    gate_runs.write_pid(owed_run, os.getpid())
    gate_held = ExclusiveLock.try_take(gate_host.Host(gate_wt).lock_path(),
                                       f"gate {gate_wt} (pid 356318, since T{gate_runs.RUN_LABEL}{owed_run})")
    try:
        f3c.tick(c3c)
        finish(c3c, "w2c", EXIT_GATE_BUSY, "GATE BUSY — the gate run 000005-20261024T225004Z of this worktree is "
               "still running", end_head="o1")
        f3c.live.clear()
        waiting = f3c.tick(c3c)
        waiting_said = " | ".join(f3c.said)
        owed_now = wait_free(EXIT_GATE_BUSY, str(gate_wt))
    finally:
        gate_held.release()                                    # the gate ended (or died): no verdict file, pid alive
    relaunched = f3c.tick(c3c)
    expect("exit 12 for a gate that is still running: the lane waits at that head while the worktree's gate lock is "
           "held (wait_free names the run it writes), and relaunches the SAME head once the lock is free, with no "
           "rearm and no enqueue-unit work, however alive its gate.pid process still reads (kb/Work PB3662, "
           "review R1-1)",
           waiting == [] and "000005-20261024T225004Z" in owed_now[1] and owed_now[0] is False
           and "still waits on" in waiting_said and relaunched == ["w2c"] and agent_work(c3c).reasons == []
           and not (lane_dir(c3c) / REARM).exists(), f"{waiting} {waiting_said} {owed_now} {relaunched}")


def case_016_wait_free_for_exit_13_reads_the_worktree_s_land_lease(expect):
    # exit 13: another `land` of the branch runs; the lane waits until no `land` lease holds the worktree (the lease
    # enqueue.py's run holds, scripts/pipeline/worktree_lease.py), read through the stale layers: a landing whose
    # process is gone holds nothing.
    repo = ScratchRepo.init(root / "repo-land")
    repo.commit("base", {"a.txt": "a"})
    land_wt = root / "wt-land"
    repo.worktree(land_wt, branch="x")
    landing = worktree_lease.take(land_wt, "land", "enqueue.py land x (pid 356317)", "a landing",
                                  worktree_lease.process_heartbeat(), coord_dir=root / "lease-coord")
    try:
        land_while_held = wait_free(EXIT_LAND_BUSY, str(land_wt))
    finally:
        worktree_lease.release(land_wt, landing.id)
    land_after = wait_free(EXIT_LAND_BUSY, str(land_wt))
    gone = worktree_lease.take(land_wt, "land", "enqueue.py land x (pid 356319)", "a landing that died",
                               {"pid": 2 ** 31 - 3, "started_at": landing.taken}, coord_dir=root / "lease-coord")
    land_dead = wait_free(EXIT_LAND_BUSY, str(land_wt))
    worktree_lease.release(land_wt, gone.id)
    expect("wait_free for exit 13 reads the worktree's land lease: held names its holder, then free; a dead landing's "
           "lease holds nothing; the exit is a retry-when-free class, never the enqueue unit's",
           land_while_held[0] is False and "pid 356317" in land_while_held[1] and land_after == (True, "")
           and land_dead == (True, "") and classify({"rc": EXIT_LAND_BUSY}) == FREE,
           f"{land_while_held} {land_after} {land_dead}")


def case_017_exit_15_a_merged_predecessor_s_pull_request_is_s(expect):
    global github
    # exit 15: the branch merged a predecessor whose pull request (#701) is still open, so it adds the
    # predecessor's stamped entry beside its own. The lane waits on enqueue.py's own reader (open_predecessors) and
    # relaunches the SAME head once no open pull request owns an entry the branch carries, with no rearm.
    pw = ScratchRepo.init(root / "wt-w2d")
    (pw.path / "DEVLOG").mkdir()
    (pw.path / "DEVLOG" / "0001-pb1-base.md").write_text(
        "## Entry 1 — 2026-10-01 09:00 PDT — PB1: base\n\nWhy.\n", encoding="utf-8", newline="\n")
    pw.git("add", "DEVLOG")
    pw.git("commit", "--quiet", "-m", "base")
    pw.origin(root / "origin-w2d.git")
    pw.git("push", "--quiet", "origin", "main")
    pw.git("switch", "--quiet", "-c", "w2d")
    (pw.path / "DEVLOG" / "0050-pb9-the-predecessor.md").write_text(
        "## Entry 50 — 2026-10-24 10:00 PDT — PB9: the predecessor\n\nWhy.\n", encoding="utf-8", newline="\n")
    pw.git("add", "DEVLOG")
    pw.git("commit", "--quiet", "-m", "the merged predecessor's stamped entry")
    predecessor_oid = pw.git("rev-parse", "HEAD")
    (pw.path / "own.txt").write_text("the branch's own work", encoding="utf-8", newline="\n")
    pw.git("add", "own.txt")
    pw.git("commit", "--quiet", "-m", "the branch's own work")
    pred_listing = {"number": 701, "headRefName": "pred", "headRefOid": predecessor_oid,
                    "files": [{"path": "DEVLOG/0050-pb9-the-predecessor.md"}]}
    github = {"open": [pred_listing], "fail": False}

    def planted_gh(args: list[str]) -> tuple[int, str, str]:
        """GitHub as enqueue.py reads it: the listing of the open pull requests and queue_facts.read's two calls, each
        open pull request with auto-merge on."""
        import queue_facts  # noqa: PLC0415
        if args[:2] in (["repo", "view"], ["api", "graphql"]):
            return (1, "", "rate limited") if github["fail"] else queue_facts.fake([
                queue_facts.node(pr["number"], pr["headRefName"], pr["headRefOid"],
                                 auto="t")
                for pr in github["open"]])(args)
        assert args[:2] == ["pr", "list"] and PR_LIST_FIELDS in args, args
        return (1, "", "rate limited") if github["fail"] else (0, json.dumps(github["open"]), "")
    c3d = fresh("predecessor")
    f3d = Fake([row("w2d", "WAITING TO LAND", "p1")])
    f3d.wait = lambda rc, wt_: wait_free(rc, wt_, gh=planted_gh)
    f3d.rows[0]["worktree"] = str(pw.path)
    f3d.tick(c3d)
    finish(c3d, "w2d", EXIT_PREDECESSOR_QUEUED, "PREDECESSOR QUEUED — the branch carries the stamped DEVLOG entries of "
           "the open pull request(s) #701 beside its own", end_head="p1")
    f3d.live.clear()
    pred_waiting = f3d.tick(c3d)
    pred_said = " | ".join(f3d.said)
    pred_open = wait_free(EXIT_PREDECESSOR_QUEUED, str(pw.path), gh=planted_gh)
    github["fail"] = True
    pred_unread = wait_free(EXIT_PREDECESSOR_QUEUED, str(pw.path), gh=planted_gh)
    github["fail"] = False
    github["open"] = [{"number": 702, "headRefName": "w2d", "headRefOid": predecessor_oid}]   # the branch's own pull request
    pred_own_only = wait_free(EXIT_PREDECESSOR_QUEUED, str(pw.path), gh=planted_gh)
    github["open"] = []                                       # #701 merged into main (or closed): nothing is open
    pred_relaunched = f3d.tick(c3d)
    expect("exit 15 (a merged predecessor's pull request is still open): a retry-when-free class, never the enqueue "
           "unit's; the lane waits at that head while enqueue.py's reader finds the pull request open (naming it), "
           "an unreadable GitHub is not free, the branch's own pull request is none; it relaunches the SAME head "
           "once none is open, with no rearm (kb/Work PB3145)",
           classify({"rc": EXIT_PREDECESSOR_QUEUED}) == FREE and pred_waiting == []
           and "still waits on" in pred_said and pred_open == (False, "open: #701")
           and pred_unread[0] is False and "rate limited" in pred_unread[1] and pred_own_only == (True, "")
           and pred_relaunched == ["w2d"] and agent_work(c3d).reasons == []
           and not (lane_dir(c3d) / REARM).exists(), f"{pred_waiting} {pred_said} {pred_open} {pred_unread} "
                                                       f"{pred_own_only} {pred_relaunched}")


def case_018_exit_9_is_retried_once_and_a_second_exit_2_at_th(expect):

    # 4. exit 2 / 9 retried ONCE at the same head; the second is STOPPED (the handoff's).
    c4 = fresh("once")
    f4 = Fake([row("w3a", "WAITING TO LAND", "k1")])
    f4.tick(c4)
    finish(c4, "w3a", 9, "NOT QUEUED (exit 9, above)")
    f4.live.clear()
    retried = f4.tick(c4)
    finish(c4, "w3a", 2, "NOT QUEUED — main moved under every one of 3 catch-up merges; re-run")
    f4.live.clear()
    expect("exit 9 is retried once, and a second exit 2 at that head is not", retried == ["w3a"] and f4.tick(c4) == [],
           str(f4.started))
    expect("the repeated exit is STOPPED: the enqueue unit's", any(
        r.startswith("stopped landings: w3a") for r in agent_work(c4).reasons), str(agent_work(c4).reasons))


def case_019_a_launch_and_its_retry_in_one_stopped_clock_tick(expect):

    # 4b. a branch's attempts are ordered by their NUMBERS, never the clock: with the clock STOPPED,
    #     a launch and its retry in one clock tick are two records, in launch order. A stamp-named id gave both ONE
    #     file name, and the retry's record overwrote the first.
    c4b = fresh("one-tick")
    stopped_at = dt.datetime(2026, 10, 23, 2, 21, 9, 187360, dt.timezone.utc)
    real_now = ll.now_utc
    ll.now_utc = lambda: stopped_at
    try:
        f4b = Fake([row("w3b", "WAITING TO LAND", "m1")])
        first4b = f4b.tick(c4b)
        finish(c4b, "w3b", 9, "NOT QUEUED (exit 9, above)")
        f4b.live.clear()
        again4b = f4b.tick(c4b)
    finally:
        ll.now_utc = real_now
    (lane_dir(c4b) / ATTEMPTS / "20261022T225440187360Z-w3b.json").write_text(
        json.dumps({"id": "20261022T225440187360Z-w3b", "branch": "w3b", "head": "m0", "rc": 2}),
        encoding="utf-8", newline="\n")   # an attempt named before the numbers
    atts4b = [(a["id"], a.get("rc")) for a in attempts(c4b)]
    expect("a launch and its retry in one stopped clock tick are two attempts, ordered by their numbers; one named "
           "before the numbers is the oldest",
           first4b == ["w3b"] and again4b == ["w3b"] and [i for i, _ in atts4b] == [
               "20261022T225440187360Z-w3b", "000001-20261023T022109Z-w3b", "000002-20261023T022109Z-w3b"]
           and [rc for _, rc in atts4b] == [2, 9, None], str(atts4b))


def case_020_a_runner_gone_with_no_exit_code_is_reaped_died_a(expect):

    # 5. a runner that died with no rc is DIED, then retried once.
    c5 = fresh("died")
    f5 = Fake([row("w4a", "WAITING TO LAND", "m1")])
    f5.tick(c5)
    f5.live.clear()
    expect("a runner gone with no exit code is reaped DIED and retried once at its head",
           f5.tick(c5) == ["w4a"] and any(a.get("outcome") == "DIED" for a in attempts(c5)),
           f"{f5.started} {[a.get('outcome') for a in attempts(c5)]}")


def case_021_exit_8_stops_all_attempts_none_starts_the_other(expect):
    global c6, f6

    # 6. exit 8 halts every attempt and names the operator; clear-halt re-arms the lane.
    c6 = fresh("halt")
    f6 = Fake([row("w5a", "WAITING TO LAND", "q1")])
    f6.tick(c6)
    finish(c6, "w5a", 8, "QUEUE NOT ACTIVE (ruleset: DRIFT — x)")
    f6.live.clear()
    pathlib.Path(attempts(c6)[0]["log"]).parent.mkdir(parents=True, exist_ok=True)
    pathlib.Path(attempts(c6)[0]["log"]).write_text("", encoding="utf-8", newline="\n")
    f6.rows.append(row("w5b", "WAITING TO LAND", "r1"))
    expect("exit 8 stops all attempts: none starts, the other ready branch included", f6.tick(c6) == [] and
           (lane_dir(c6) / coord.LAND_HALT).exists(), f"{f6.started} {f6.said}")


def case_022_exit_8_is_named_to_the_running_account_one_mailbox_mess(expect):
    import mailbox  # noqa: PLC0415  (this directory's: the sessions' mailbox)
    own = mailbox.account_lane(c6)
    other = next(p for p in mailbox.PARTIES if p != own)
    inbox_files = list(mailbox.inbox(c6, own).glob("*.json"))
    expect("exit 8 is named to the lane of the account running the loop, one mailbox message (kb/Work PB6094)",
           len(inbox_files) == 1 and not list(mailbox.inbox(c6, other).glob("*.json")), f"{inbox_files} {f6.said}")
    expect("a later tick while halted still starts nothing", f6.tick(c6) == [], str(f6.started))


def case_023_after_clear_halt_both_branches_start_the_halted(expect):
    (lane_dir(c6) / coord.LAND_HALT).unlink()
    expect("after clear-halt both branches start, the halted one again at its head",
           sorted(f6.tick(c6)) == ["w5a", "w5b"], str(f6.started))


def case_024_stop_unit_alone_the_soft_cap_the_waiting_to_land(expect):

    # 7. The loop's STOP, the hard cap's pair (STOP-UNIT with the loop's fleet stop, as a live supervisor writes it for
    #    its own wind-down: coord.loop_fleet_stop) and the global stop: nothing starts, yet the tick still reaps and surveys.
    born = coord.process_start_time(os.getpid()) or dt.datetime.now(dt.timezone.utc)
    live = json.dumps({"writer": coord.FLEET_STOP_WRITER, "pid": os.getpid(), "why": "context-hard",
                       "started_at": (born + dt.timedelta(seconds=1)).isoformat()})
    for name, paths in (("STOP", [(lambda c: c / "STOP", "")]),
                        ("the hard cap's STOP-UNIT and fleet stop",
                         [(lambda c: coord.stop_unit(str(c)), ""), (lambda c: coord.fleet_stop(c / "scratch", "loop"), live)]),
                        ("global STOP", [(lambda c: coord.global_stop(str(c)), "")])):
        cs = fresh(f"stop-{name.split()[0]}-{len(paths)}")
        fs = Fake([row("w6a", "WAITING TO LAND", "s1")])
        for path, text in paths:
            path(cs).parent.mkdir(parents=True, exist_ok=True)
            path(cs).write_text(text, encoding="utf-8", newline="\n")
        expect(f"{name}: no attempt starts, and the survey is still written",
               fs.tick(cs) == [] and (ll.survey_path(cs)).exists(), str(fs.said))
    # 7b. STOP-UNIT alone is the SOFT context cap's signal to the running unit: the lane lands on.
    cu = fresh("stop-unit-soft")
    fu = Fake([row("w6b", "WAITING TO LAND", "s2")])
    coord.stop_unit(str(cu)).write_text("", encoding="utf-8", newline="\n")
    expect("STOP-UNIT alone (the soft cap): the WAITING TO LAND branch starts", fu.tick(cu) == ["w6b"], str(fu.said))


def case_025_enqueued_at_this_head_never_relaunched(expect):
    global c8

    # 8. ENQUEUED: nothing more at that head; its leads and record are the enqueue unit's until collected.
    c8 = fresh("enqueued")
    f8 = Fake([row("w7a", "WAITING TO LAND", "t1")])
    f8.tick(c8)
    finish(c8, "w7a", 0, "ENQUEUED", end_head="t2")
    f8.live.clear()
    f8.rows[0] = row("w7a", "WAITING TO LAND", "t2")
    expect("ENQUEUED at this head: never relaunched", f8.tick(c8) == [], str(f8.started))
    expect("an ENQUEUED attempt is agent work (leads, the landing record) until collected",
           agent_work(c8).reasons == ["landed by the lane, leads and records to complete: w7a"],
           str(agent_work(c8).reasons))


def case_026_collected_no_agent_work_is_left(expect):
    collect(c8, ["w7a"], say=lambda s: None)
    expect("collected: no agent work is left", agent_work(c8).reasons == [], str(agent_work(c8).reasons))


def case_027_a_survey_older_than_survey_max_age_min_is_report(expect):
    old = coord.read_json(ll.survey_path(c8), {})
    old["at"] = (now_utc() - dt.timedelta(minutes=SURVEY_MAX_AGE_MIN + 5)).isoformat()
    coord.write_json(ll.survey_path(c8), old)
    expect("a survey older than SURVEY_MAX_AGE_MIN is reported stale (the lane is not ticking)",
           agent_work(c8).survey_age_min > SURVEY_MAX_AGE_MIN and "STALE" in status_lines(c8)[0], status_lines(c8)[0])


def case_028_an_attempt_file_that_is_not_a_record_is_said_by(expect):

    # 9. one tick at a time: a tick lock held past the wait's bound makes a second tick a no-op.
    c9 = fresh("lock")
    f9 = Fake([row("w8a", "WAITING TO LAND", "u1")])
    held = ExclusiveLock.try_take(lane_dir(c9) / TICK_LOCK, "another tick")
    f9.lock_clock = LockClock(held, None)
    try:
        expect("a second tick while one holds the lock past the wait's bound does nothing", f9.tick(c9) == [] and
               "already running" in " ".join(f9.said), str(f9.said))
    finally:
        held.release()
        f9.lock_clock = None
    (lane_dir(c9) / ATTEMPTS).mkdir(parents=True, exist_ok=True)
    (lane_dir(c9) / ATTEMPTS / "torn.json").write_text("{not json", encoding="utf-8", newline="\n")
    f9.tick(c9)
    expect("an attempt file that is not a record is said by the tick and by status, never dropped in silence",
           any("torn.json" in s and "not an attempt record" in s for s in f9.said)
           and any(ln.startswith("UNREADABLE") and "torn.json" in ln for ln in status_lines(c9)),
           f"{f9.said} {status_lines(c9)}")


#: Recorded holders of a lane's tick lock that a tick of the other account met and did nothing for (that account's
#: lanes-loop.log names each by its label; the landing driver's steps.jsonl gives its step's length): the land step of
#: 20261212T082714Z, 85 s, met by the tick at 0827Z; the land step of 20261210T100041Z, 402 s; the review step of
#: 20261210T090025Z, 11 s.
UNDER = ("land_lane.py tick (pid 484948, 2026-12-12 08:27:14Z)", 85.0)
PAST = ("land_lane.py tick (pid 175508, 2026-12-10 10:00:41Z)", 402.0)
REVIEW = ("review_lane.py tick (pid 221064, 2026-12-10 09:00:25Z)", 11.0)


def case_028b_a_tick_waits_for_the_tick_lock_up_to_its_bound(expect):
    """Section 9.3: a tick that finds the tick lock held waits for it up to TICK_LOCK_WAIT_S and then runs; only a wait
    that runs out ends `nothing done`, saying how long it waited and who held the lock. The recorded holders above,
    replayed on a clock the case moves (LockClock): no real sleep."""
    bound = f"{ll.TICK_LOCK_WAIT_S:.0f}"
    label, hold = UNDER
    c = fresh("lock-under")
    f = Fake([row("w8b", "WAITING TO LAND", "u2")])
    f.lock_clock = LockClock(ExclusiveLock.try_take(lane_dir(c) / TICK_LOCK, label), hold)
    started = f.tick(c)
    expect("a holder that lets go 85 s into the wait, under the bound: the tick waits for it and runs (its branch starts)",
           hold < ll.TICK_LOCK_WAIT_S and started == ["w8b"] and f"land lane: waited 85 s for the tick lock ({label})"
           in f.said, str(f.said))
    label, hold = PAST
    c = fresh("lock-past")
    f = Fake([row("w8c", "WAITING TO LAND", "u3")])
    holder = ExclusiveLock.try_take(lane_dir(c) / TICK_LOCK, label)
    f.lock_clock = LockClock(holder, hold)
    try:
        started = f.tick(c)
    finally:
        holder.release()
    expect("a holder past the bound: the tick waits the whole bound, then does nothing and says how long and who",
           started == [] and not ll.survey_path(c).exists() and f"land lane: a tick is already running ({label}); waited "
           f"{bound} s, past the {bound} s bound: nothing done" in f.said and f.lock_clock.t == ll.TICK_LOCK_WAIT_S,
           str(f.said))
    import review_lane  # noqa: PLC0415  (the other taker of a tick lock)
    for (label, hold), wants in ((REVIEW, f"review lane: waited 11 s for the tick lock ({REVIEW[0]})"),
                                 (("review_lane.py tick (planted)", None), "review lane: a tick is already running "
                                  f"(review_lane.py tick (planted)); waited {bound} s, past the {bound} s bound: nothing done")):
        c = fresh(f"review-lock-{hold}")
        holder = ExclusiveLock.try_take(review_lane.lane_dir(c) / review_lane.TICK_LOCK, label)
        clock, said = LockClock(holder, hold), []
        try:
            review_lane.tick(c, root, say=said.append, clock=clock, sleep=clock.sleep)
        finally:
            holder.release()
        ran = any("no survey yet" in s for s in said)
        expect(f"the review lane's tick takes its lock the same way ({'under' if hold else 'past'} the bound)",
               wants in said and ran == (hold is not None), said)


def case_029_conflict_brief_a_queued_branch_whose_head_confli(expect):
    # ... and a QUEUED pull request whose head conflicts with an entry queued ahead of it (the survey's `foreseen`):
    #     origin/main merges clean, the entry ahead does not, so the brief is against that entry's
    #     head, saying it is queued ahead and how its head is brought in
    qbr = ScratchRepo.init(root / "wt-queue")
    qbr.commit("base", {"scripts/q.py": "q = 0\n"})
    qbr.git("update-ref", MAIN, "HEAD")
    qbr.commit("the entry queued ahead", {"scripts/q.py": "q = 1\n"})
    ahead_head = qbr.git("rev-parse", "HEAD")
    qbr.git("reset", "-q", "--hard", MAIN)
    qbr.commit("the queued branch", {"scripts/q.py": "q = 2\n"})
    c17c = fresh("foreseen")
    f17c = Fake([{"name": "wq", "state": "BOUNCED", "tip": qbr.git("rev-parse", "HEAD"), "worktree": str(qbr.path),
                  "why": "", "lead": None, "conflicts": True, "foreseen": [{"branch": "wahead", "head": ahead_head}]}])
    f17c.tick(c17c)
    foreseen_out: list[str] = []
    expect("conflict brief: a queued branch whose head conflicts with an entry ahead of it is briefed against THAT "
           "head, not origin/main (which merges clean): the file, the entry's name, and the merge command for its head",
           show_conflict_brief(c17c, "wq", lambda *a, cwd=None: qbr.run(*a, cwd=cwd), foreseen_out.append) == 0
           and "Bringing wahead" in "".join(foreseen_out) and "leaves 1 file(s) in conflict: scripts/q.py" in "".join(foreseen_out)
           and f"`git merge {ahead_head}`" in "".join(foreseen_out) and "--keep" not in "".join(foreseen_out)
           and "QUEUED ahead of this one" in "".join(foreseen_out) and "the entry queued ahead" in "".join(foreseen_out),
           "".join(foreseen_out))

    # 13. the runner's launch (no window, outliving the tick) is scripts/detached.py's, with its own self-test
    #     arms: the tick starts every runner through it.
    expect("the tick starts every runner through the one detached launch (scripts/detached.py)",
           tick.__kwdefaults__["start"] is spawn_detached)


def case_030_a_survey_is_read_only_by_the_account_that_wrote_it(expect):
    """The coordination directory is shared by both accounts and each row's state is judged FOR the
    account that surveyed, so a survey written under one lane is invisible under the other (its review lane never acts
    on the other account's view of its own branches as OTHER ACCOUNT)."""
    c = fresh("survey-per-lane")
    lane_dir(c).mkdir(parents=True, exist_ok=True)
    rows = [{"name": "w1a", "state": "WAITING FOR REVIEW", "tip": "a1", "worktree": "wt"}]
    coord.write_json(ll.survey_path(c, "operator"),
                     {"at": now_utc().isoformat(timespec="seconds"), "rows": rows, "landing_order": []})
    seen = {}
    real = ll.owner.mine
    try:
        for lane in ("mythos", "operator"):
            ll.owner.mine = lambda cdir, env=None, _l=lane: _l
            seen[lane] = ll.view(c)
    finally:
        ll.owner.mine = real
    expect("the two accounts' survey files differ", ll.survey_path(c, "mythos") != ll.survey_path(c, "operator"),
           str(ll.survey_path(c, "mythos")))
    expect("the account that wrote the survey reads its rows", [r["name"] for r in seen["operator"].rows] == ["w1a"],
           str(seen["operator"].rows))
    expect("the other account reads none of them (no survey yet)",
           seen["mythos"].rows == [] and seen["mythos"].survey_at is None, str(seen["mythos"].rows))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
