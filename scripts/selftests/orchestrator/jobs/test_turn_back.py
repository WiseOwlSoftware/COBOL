#!/usr/bin/env python3
"""Cases of the TURNED BACK state (DESIGN-landing-pipeline.md section 7.4) and the replays of the recorded turn-backs
(`fixtures.TURN_BACKS`): a member a train's build dropped for its merge conflict, one a red train's bisection named, and
one the train lane's READY stamp found red (its heading names the head: the fifth turn-back, `reports.is_turn_back`).
For each: the survey reads TURNED BACK where the code before read a DECISION nobody owned (its first check, which the
code before fails; the control arm reads the same report with no lane's heading, the DECISION every SPLIT was), the
review lane's tick registers one finisher job from the lane's own brief, a second tick registers none, neither the
OBSERVE cycle nor a tick under a stop or above the quota line registers one, and the job's close leaves the report READY
at the new tip, ungated and unstamped, a READY branch the train lane stamps before a train carries it. Then the rule's
own bounds: the third turn-back of one report parks the branch, a job registered and never started is started again, a
report that cannot be read, or that carries no turn-back when the tick reads it, is named and never ends the tick, and
a branch with no worktree is parked, said.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_turn_back.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import sys
from pathlib import Path, PureWindowsPath

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import land_lane  # noqa: E402
import landing_driver  # noqa: E402
import landing_states  # noqa: E402
import prune_worktrees as pw  # noqa: E402
import reports  # noqa: E402
from pipeline import owner  # noqa: E402
from pipeline import job_step  # noqa: E402  (a resume is a fresh agent)
import review_lane  # noqa: E402
import train  # noqa: E402

from fixtures import TURN_BACKS  # noqa: E402
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's readiness of the reports)

#: The survey of 2026-12-13T09:30:43Z, the reading both replays start from.
T0 = dt.datetime(2026, 12, 13, 9, 30, 43, tzinfo=dt.timezone.utc)
#: The head the finisher pushed: the tip the job's close finds.
FIXED = "f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1f1"
REPO = Path("repo")


def _relocated(name: str, root: Path) -> dict:
    """The incident with its worktree in this case's scratch `root`: the recorded path is a worktree of the host that
    recorded it, whose real lock the lane's start would take there (worktree_lease.SCRATCH_ONLY_ENV refuses it)."""
    inc = TURN_BACKS[name]
    wt = str(root / "worktrees" / PureWindowsPath(inc["worktree"]).name)
    return {**inc, "worktree": wt, "status_line": inc["status_line"].replace(inc["worktree"], wt)}


def _plant(name: str) -> tuple[Path, dict, Path]:
    """A coordination directory holding the incident's report as the lane left it -> (cdir, incident, report)."""
    c = scratch_dir(f"turn-back-{name.split('-')[0]}-") / "coord"
    inc = _relocated(name, c.parent)
    rdir = c / "scratch" / "reports"
    rdir.mkdir(parents=True)
    (c / "logs").mkdir()
    path = rdir / inc["report"]
    path.write_text(f"{inc['first_line']}\n\n{inc['status_line']}\n\n## Gate\nthe implementer's gate\n\n"
                    f"{inc['heading']}\n{inc['section']}\n", encoding="utf-8", newline="\n")
    return c, inc, path


def _row(c: Path, inc: dict, tip: str, worktree: str | None = "") -> pw.Row:
    """The survey's row of the incident's branch, its report indexed as the survey indexes it. Its `report_since` is
    what the survey computes for a report that is not finished (SPLIT, READY): none."""
    rep = reports.report_index(c / "scratch" / "reports", lambda lead: False)[-1]
    return pw.Row(inc["branch"], "UNLANDED", [], [], 3, inc["worktree"] if worktree == "" else worktree, None, 0,
                  inc["idle_h"] * 60, "x", report=rep, tip=tip)


def _state(row: pw.Row, lane_jobs: list) -> tuple[str, str]:
    """The lifecycle of one row; the job records are passed when there are any (a row no job has reads none)."""
    kw = {"lane_jobs": lane_jobs} if lane_jobs else {}
    return pw.lifecycle(row, in_flight_slugs=set(), min_age=30, live=lambda lock, written=None: pw.Holder(None, None), now=T0, **kw)


def _own_split(name: str) -> pw.Row:
    """The incident's row with the implementer's own SPLIT: the same report with no lane's turn-back heading."""
    c = scratch_dir(f"own-split-{name.split('-')[0]}-") / "coord"
    inc = _relocated(name, c.parent)
    rdir = c / "scratch" / "reports"
    rdir.mkdir(parents=True)
    (rdir / inc["report"]).write_text(f"{inc['first_line']}\n\n{inc['status_line']}\n\n## Gate\nthe implementer's gate\n",
                                      encoding="utf-8", newline="\n")
    return _row(c, inc, inc["head"])


def _survey(c: Path, row: pw.Row, lane_jobs: list) -> list[dict]:
    """The landing lane's survey of one row (lifecycle, then row_dicts), written where the review lane reads it."""
    row.state, row.why = _state(row, lane_jobs)
    dicts = land_lane.row_dicts([row], None, c)
    land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": T0.isoformat(timespec="seconds"), "rows": dicts,
                                                "landing_order": []})
    return dicts


def _tick(c: Path, inc: dict, dicts: list[dict], started: list, said: list, budget=lambda: "go") -> int:
    """One review lane tick over the planted survey: its agents' command fixed, its spawn recorded."""
    return review_lane.tick(c, REPO, budget=budget, start=lambda argv, log: started.append(argv) or 61000 + len(started),
                            tip={d["worktree"]: d["tip"] for d in dicts}.get,
                            argv_for=lambda k: ["claude", "-p", "--agent", review_lane.ROLE[k], "--session-id", "S1"],
                            brief_for=lambda b: f"THE CONFLICT BRIEF of {b}",
                            files_for=lambda row: list(inc.get("conflicted") or []), now=T0, say=said.append)


class CloseWorld:
    """close_tip's world for a turned-back subject: origin holds the finisher's pushed head; the lane gates nothing."""

    def __init__(self, origin: dict[str, str]):
        self.origin, self.gated, self.finishers, self.written = origin, [], [], []
        self.nothing: dict[str, str] = {}   # tip -> why it has nothing to land (subject.nothing_to_land)

    def live(self, s):
        return None

    def clean(self, wt):
        return True

    def pushed(self, branch):
        return self.origin.get(branch)

    def ancestor(self, older, newer):
        return False

    def fast_forward(self, wt, sha):
        return "no fast-forward is planted"

    def publish(self, wt, branch, tip):
        return "no publish is planted"

    def gate(self, wt, tip):
        self.gated.append(tip)
        return ("NONE", "no gate run")

    def launch_gate(self, wt):
        self.gated.append(wt)
        return 9000

    def commits(self, wt, since, tip):
        return [f"{tip} Merge origin/main into the branch"]

    def write(self, s, tip, line, commits, prose, status):
        self.written.append((s.branch, tip, status))
        reports.write_lane_head(Path(s.report), tip, s.report_head, line, commits, prose, status=status)

    def finisher(self, s, tip, line):
        self.finishers.append(tip)
        return f"a finisher job of {tip} registered"

    def prose(self, s):
        return "merged origin/main and resolved the conflict"

    def landed(self, wt, tip):
        return self.nothing.get(tip)


def _replay(name: str):
    """One recorded turn-back replayed from the survey to the close: its checks, (what, got, want) each, in order, as
    they are read (a check the code cannot reach is never built); the case makes each expectation."""
    c, inc, path = _plant(name)
    branch, head = inc["branch"], inc["head"]
    row = _row(c, inc, head)
    dicts = _survey(c, row, [])
    yield (f"{name}: the survey reads TURNED BACK, naming the lane's heading",
           (dicts[0]["state"], inc["heading"] in dicts[0]["why"]), ("TURNED BACK", True))
    yield (f"{name}: CONTROL: the same row with the implementer's own SPLIT (no lane's heading) is the DECISION every "
           "SPLIT read, which nobody owned", _state(_own_split(name), [])[0], inc["control"])
    yield (f"{name}: the row carries the lane's heading and its count",
           (dicts[0].get("turned_back"), dicts[0].get("turn_backs")), (inc["heading"], 1))
    started, said = [], []
    _tick(c, inc, dicts, started, said)
    registered = jobs.load(c)
    jid = jobs.turn_back_id(branch, head, 1)
    yield (f"{name}: the review lane's tick registers ONE finisher job of the turn-back, started once, its command the "
           "agent's, its deadline the state's row's, this account's",
           ([j.id for j in registered], [j.role for j in registered], len(started),
            registered[0].argv if registered else None, registered[0].deadline_min if registered else None,
            registered[0].account if registered else None),
           ([jid], [jobs.TURN_BACK], 1, ["claude", "-p", "--agent", "cobol-finisher", "--session-id", "S1"],
            landing_states.STATES[landing_states.TURNED_BACK].deadline_min, "mythos"))
    yield (f"{name}: the runner it starts is `jobs.py run` on the job",
           started[0][2:6] if started else None, ["--coord", str(c), "run", jid])
    brief = Path(registered[0].brief).read_text(encoding="utf-8") if registered else ""
    merge = inc["heading"] == reports.MERGE_CONFLICT
    yield (f"{name}: the brief is the lane's own record: its turn-back section verbatim, "
           + ("the conflict brief against origin/main" if merge else
              "the stamp's reds and its red audits' findings" if inc.get("reds") else "the gate run that named it")
           + ", and the result through `jobs.py finish`, never the report's status or HEAD",
           (f"{inc['heading']}\n{inc['section']}" in brief, f"THE CONFLICT BRIEF of {branch}" in brief,
            all(e in brief for e in (inc.get("gate_log", ""), *inc.get("reds", ()))), f"jobs.py finish {jid}" in brief,
            "Never write the report's status or HEAD" in brief),
           (True, merge, True, True, True))
    dicts = _survey(c, _row(c, inc, head), jobs.load(c))
    _tick(c, inc, dicts, started, said)
    yield (f"{name}: a second tick registers none (its job holds the subject)",
           (len(jobs.load(c)), len(started), dicts[0]["state"]), (1, 1, landing_states.TURNED_BACK))

    jobs.finish(c, jid, "DONE", prose="merged origin/main and resolved the conflict", now=T0.timestamp())
    row = _row(c, inc, FIXED)
    dicts = _survey(c, row, jobs.load(c))
    subjects = jobs.subjects(dicts, jobs.load(c), lambda wt: FIXED, T0.timestamp())
    yield (f"{name}: its job returned DONE: the jobs step's subject is the turned-back branch at the pushed head",
           [(s.branch, s.tip, s.turned_back, s.job) for s in subjects], [(branch, FIXED, True, jid)])
    world = CloseWorld({branch: FIXED})
    closed = jobs.close_tip(subjects[0], world) if subjects else None
    parsed = reports.parse_report(path)
    header = reports.header_lines(path.read_text(encoding="utf-8").splitlines())
    yield (f"{name}: the job's close writes READY at the new tip, in every header status line the turn-back wrote "
           "SPLIT, and gates nothing (the next train gates it)",
           (closed.state if closed else None, world.written, world.gated, world.finishers,
            parsed.status, parsed.head, parsed.turned_back,
            [ln for ln in header if reports.STATUS_WORD.match(ln.strip()) and "SPLIT" in ln]),
           ("CLOSED", [(branch, FIXED, "READY")], [], [], "READY", FIXED, None, []))
    reps = reports.load_reports(c / "scratch" / "reports")
    accounts = owner.Accounts.of("mythos", reps)
    got = lane_import.readiness(reps, {branch: FIXED}.get, lambda b: False, accounts=accounts)
    yield (f"{name}: ... and the train lane takes it at the new tip to stamp it (lane_import.readiness' unstamped): "
           "READY with no stamp at that head, so no train carries it until the lane's stamp is GREEN (its ready, "
           "the train's input, refuses it UNSTAMPED)",
           ([(r.branch, r.tip) for r in got.unstamped], [(r.branch, r.tip) for r in got.ready], got.refused),
           ([(branch, FIXED)], [], {branch: lane_import.UNSTAMPED}))


# ── the replays ─────────────────────────────────────────────────────────────────────────────────────────────────────
def case_010_replay_a_member_train_20261213T005509Z_dropped_for_its_merge_conflict(expect):
    for what, got, want in _replay("dropped-at-build-20261213T005509Z"):
        expect.equal(what, got, want)


def case_020_replay_the_member_red_train_20261213T013219Z_s_bisection_named(expect):
    for what, got, want in _replay("named-red-20261213T013219Z"):
        expect.equal(what, got, want)


def case_025_replay_the_member_the_train_lane_s_ready_stamp_found_red(expect):
    """The fifth turn-back (`reports.is_turn_back`): a report the READY stamp turned SPLIT under
    `## Ready stamp RED at <tip12>` is TURNED BACK, the lane's, never a DECISION nobody owns and never the planner's."""
    for what, got, want in _replay("stamp-red-20261213T013219Z"):
        expect.equal(what, got, want)


def case_027_replay_a_turn_back_whose_branch_landed_through_its_successor_closes_as_landed(expect):
    """The turn-back finisher of a branch whose work main already carries merged main and returned DONE: the close reads
    the tip it finds (subject.nothing_to_land) and closes the job's DONE as landed, never writing READY for a
    train to gate a branch that adds nothing to main."""
    name = "landed-through-successor-20261213"
    for planted, want in ((True, ("CLOSED", [], [], "SPLIT")), (False, ("CLOSED", "READY", [], "READY"))):
        c, inc, path = _plant(name)
        branch, head, merged = inc["branch"], inc["head"], inc["merged"]
        started, said = [], []
        _tick(c, inc, _survey(c, _row(c, inc, head), []), started, said)
        jid = jobs.turn_back_id(branch, head, 1)
        jobs.finish(c, jid, "DONE", prose="main already carries every commit of this branch: merged main",
                    now=T0.timestamp())
        dicts = _survey(c, _row(c, inc, merged), jobs.load(c))
        subjects = jobs.subjects(dicts, jobs.load(c), lambda wt: merged, T0.timestamp())
        world = CloseWorld({branch: merged})
        if planted:
            world.nothing[merged] = ""   # the merged tree is origin/main's
        closed = jobs.close_tip(subjects[0], world) if subjects else None
        parsed = reports.parse_report(path)
        if planted:
            expect.equal("the merged tip has nothing to land: the DONE is closed as landed, nothing written, published "
                         "or gated, the report left as the turn-back wrote it",
                         (closed.state if closed else None, world.written, world.gated, parsed.status), want)
            expect("... and the close says why", closed is not None and "nothing to land" in closed.why,
                   closed.why if closed else "no close")
        else:
            expect.equal("CONTROL: the same close with the tip's landing unread writes READY at it (the code before: "
                         "a train then gated a branch that added nothing)",
                         (closed.state if closed else None, world.written[0][2] if world.written else None,
                          world.gated, parsed.status), want)


def case_030_neither_observe_nor_a_stop_nor_the_quota_line_registers_a_job(expect):
    name = "dropped-at-build-20261213T005509Z"
    c, inc, _ = _plant(name)
    dicts = _survey(c, _row(c, inc, inc["head"]), [])
    steps = landing_driver.cycle_steps(c, REPO, [], observe="the quota is above the line")
    expect.equal("the OBSERVE cycle is the landing tick alone: the review lane, the turn-back's starter, never runs",
                 [n for n, _ in steps], ["land"])
    jobs_ran: list = []
    land_lane.tick(c, REPO, survey=lambda repo, cd: (dicts, [], None), start=lambda argv, log: 1,
                   alive=lambda a: False, trains=lambda *a: None, jobs_step=lambda *a: jobs_ran.append(a),
                   say=lambda s: None, observe="the quota is above the line")
    expect.equal("... and the observing landing tick registers no job and runs no jobs step", (jobs.load(c), jobs_ran),
                 ([], []))
    started, said = [], []
    _tick(c, inc, dicts, started, said, budget=lambda: "hold-day")
    expect.equal("above the quota line the review lane starts none", (jobs.load(c), started), ([], []))
    coord.global_stop(str(c)).write_text("stop\n", encoding="utf-8", newline="\n")
    _tick(c, inc, dicts, started, said)
    expect.equal("under a stop the review lane starts none", (jobs.load(c), started), ([], []))
    coord.global_stop(str(c)).unlink()
    foreign = [{**dicts[0], "state": "OTHER ACCOUNT", "foreign": "OTHER ACCOUNT", "own_state": landing_states.TURNED_BACK}]
    expect.equal("another account's turned-back branch reads OTHER ACCOUNT and is never this lane's to start",
                 (landing_states.TURNED_BACK in pw.FOREIGN_OVER, review_lane.turn_back_starts(foreign, [], T0)),
                 (True, []))
    expect.equal("CONTROL: the same row of this account, acting, is started", len(review_lane.turn_back_starts(dicts, [], T0)),
                 1)


# ── the one rule ────────────────────────────────────────────────────────────────────────────────────────────────────
def _job(jid: str, branch: str, outcome: str | None = None, pid: int | None = 7) -> jobs.Job:
    return jobs.Job(jid, branch, jobs.TURN_BACK, T0.timestamp(), T0.timestamp(), pid=pid, outcome=outcome,
                    argv=["claude"], why="ended" if outcome else "")


def case_040_the_one_rule_of_a_turned_back_branch(expect):
    b, h, h2 = "wt-b", "a" * 40, "b" * 40
    t = T0.timestamp()
    first = jobs.turn_back_id(b, h, 1)
    gone = lambda job: False  # noqa: E731
    expect.equal("no job: START", jobs.turn_back(b, h, 1, [], t).step, "START")
    expect.equal("its job alive: WAIT", jobs.turn_back(b, h, 1, [_job(first, b)], t, stands=lambda job: True).step,
                 "WAIT")
    expect.equal("its job dead with no result: WAIT, for the jobs step's recovery (8.2), never a second start",
                 jobs.turn_back(b, h, 1, [_job(first, b)], t + jobs.HEARTBEAT_MAX_S + 1, stands=gone).step, "WAIT")
    expect.equal("its job DONE: CLOSE", jobs.turn_back(b, h, 1, [_job(first, b, "DONE")], t, stands=gone).step,
                 "CLOSE")
    expect.equal("its job BLOCKED or PARKED (recovery gave up past its deadline): PARKED",
                 [jobs.turn_back(b, h, 1, [_job(first, b, o)], t, stands=gone).step for o in ("BLOCKED", "PARKED")],
                 ["PARKED", "PARKED"])
    expect.equal("the lane wrote READY at a new head and a train turned it back again: a new job is STARTed",
                 jobs.turn_back(b, h2, 2, [_job(first, b, "DONE")], t, stands=gone),
                 jobs.TurnBack("START", jobs.turn_back_id(b, h2, 2),
                               "no finisher job yet: the review lane starts one from the lane's brief"))
    expect.equal("turned back again at the head its DONE job left: PARKED, never a second finisher on an unchanged head",
                 jobs.turn_back(b, h, 2, [_job(first, b, "DONE")], t, stands=gone).step, "PARKED")


def case_050_a_parked_turn_back_is_the_decide_unit_s_decision(expect):
    c, inc, _ = _plant("named-red-20261213T013219Z")
    blocked = _job(jobs.turn_back_id(inc["branch"], inc["head"], 1), inc["branch"], "BLOCKED")
    state, why = _state(_row(c, inc, inc["head"]), [blocked])
    expect.equal("a turn-back whose job ended BLOCKED reads DECISION, saying the lane parked it",
                 (state, "the lane parked it" in why), ("DECISION", True))
    state, why = _state(_row(c, inc, inc["head"], worktree=None), [])
    expect.equal("a turned-back branch with no worktree (removed while its report stands) has nowhere to start its "
                 "finisher in: parked, said, never skipped", (state, "no worktree holds the branch" in why),
                 ("DECISION", True))
    expect.equal("CONTROL: the same branch with its worktree is TURNED BACK, the lane's",
                 _state(_row(c, inc, inc["head"]), [])[0], landing_states.TURNED_BACK)
    dicts = _survey(c, _row(c, inc, inc["head"], worktree=None), [])
    expect.equal("... and the review lane starts no job for it", review_lane.turn_back_starts(dicts, [], T0), [])


def case_060_a_resumed_job_is_a_fresh_agent(expect):
    j = _job("tb-x-1", "x")
    j.argv = ["claude", "-p", "--agent", "cobol-finisher", "--session-id", "S1", "--verbose"]
    first = job_step.resume_argv(j.argv, j.resumes)
    j.resumes = 1
    again = job_step.resume_argv(j.argv, j.resumes)
    expect.equal("the first start opens the session the lane named; a resume opens a new one in its place and resumes "
                 "none (a session ended at its context cap has no room)",
                 (first, again[:5], again[6:], again[5] != "S1", "--resume" in again),
                 (["claude", "-p", "--agent", "cobol-finisher", "--session-id", "S1", "--verbose"],
                  ["claude", "-p", "--agent", "cobol-finisher", "--session-id"], ["--verbose"], True, False))


def case_070_a_lane_s_turn_back_is_an_ensure_and_a_report_written_ready_again_turns_back_again(expect):
    c, inc, path = _plant("dropped-at-build-20261213T005509Z")
    rep = reports.parse_report(path)
    train.turn_split(rep, reports.MERGE_CONFLICT, "again")
    expect.equal("turning back a SPLIT whose newest turn-back is the same heading changes nothing",
                 reports.turn_backs(path.read_text(encoding="utf-8")), [reports.MERGE_CONFLICT])
    reports.write_lane_head(path, FIXED, inc["head"], jobs.TRAIN_GATES, [], "merged main", status="READY")
    train.turn_split(reports.parse_report(path), reports.MERGE_CONFLICT, "its merge conflicts in a.cs")
    again = reports.parse_report(path)
    expect.equal("a report the lane wrote READY that a train turns back again is SPLIT under a second turn-back, at the "
                 "lane's head: a new job of its own",
                 (again.status, again.turned_back, again.turn_backs, again.head),
                 ("SPLIT", reports.MERGE_CONFLICT, 2, FIXED))
    expect("a heading outside the lanes' vocabulary is refused",
           _raises(lambda: train.turn_split(again, "## Something else", "x")))


def _raises(fn) -> bool:
    try:
        fn()
    except ValueError:
        return True
    return False

def case_080_the_third_turn_back_of_one_report_parks_the_branch_with_its_records(expect):
    b, t = "wt-b", T0.timestamp()
    heads = ["a" * 40, "b" * 40, "c" * 40]
    done = [_job(jobs.turn_back_id(b, heads[0], 1), b, "DONE"), _job(jobs.turn_back_id(b, heads[1], 2), b, "DONE")]
    gone = lambda job: False  # noqa: E731
    expect.equal("CONTROL: the second turn-back at a new head starts a finisher (the lane wrote READY and a train turned "
                 "it back again)", jobs.turn_back(b, heads[1], 2, done[:1], t, stands=gone).step, "START")
    third = jobs.turn_back(b, heads[2], jobs.TURN_BACK_MAX, done, t, stands=gone)
    expect.equal("the TURN_BACK_MAX-th turn-back with no landing between them starts none: PARKED, the report's sections "
                 "its records", (third.step, f"carries {jobs.TURN_BACK_MAX} turn-backs" in third.why), ("PARKED", True))
    c, inc, path = _plant("dropped-at-build-20261213T005509Z")
    for n in range(2, jobs.TURN_BACK_MAX + 1):   # each close writes READY at a new head, and a train turns it back
        reports.write_lane_head(path, heads[n - 1], inc["head"], jobs.TRAIN_GATES, [], "merged main", status="READY")
        train.turn_split(reports.parse_report(path), reports.MERGE_CONFLICT, f"conflict {n}")
    lane_jobs = [_job(jobs.turn_back_id(inc["branch"], inc["head"], 1), inc["branch"], "DONE"),
                 _job(jobs.turn_back_id(inc["branch"], heads[1], 2), inc["branch"], "DONE")]
    state, why = _state(_row(c, inc, heads[2]), lane_jobs)
    expect.equal("the survey reads it DECISION, the lane parked it", (state, "the lane parked it" in why),
                 ("DECISION", True))


def case_090_a_job_registered_and_never_started_is_started_again_never_resumed(expect):
    b, h, t = "wt-b", "a" * 40, T0.timestamp()
    jid = jobs.turn_back_id(b, h, 1)
    never = jobs.Job(jid, b, jobs.TURN_BACK, t, t, argv=["claude"], brief="brief.md")
    expect.equal("a turn-back job whose start failed (registered, no runner, no log) is STARTed again, never waited on",
                 jobs.turn_back(b, h, 1, [never], t + 60).step, "START")
    expect.equal("it is not alive, and the jobs step's recovery leaves it to the review lane's START",
                 (jobs.alive(never, t + 60), jobs.recover(Path("unused"), never, None, t + 60, lambda s: None)),
                 (False, "unstarted"))
    begun = dataclasses.replace(never, pid=7)
    expect.equal("CONTROL: the same job once started is alive while its runner lives, and WAITed on",
                 (jobs.alive(begun, t + 60, lambda job: True), jobs.turn_back(b, h, 1, [begun], t + 60,
                                                                            stands=lambda job: True).step),
                 (True, "WAIT"))


def case_100_a_report_that_cannot_be_read_is_named_never_the_tick_s_end(expect):
    name = "named-red-20261213T013219Z"
    c, inc, path = _plant(name)
    dicts = _survey(c, _row(c, inc, inc["head"]), [])
    path.write_bytes(path.read_bytes() + b"\nthe log said \xff\xfe here\n")
    started, said = [], []
    _tick(c, inc, dicts, started, said)
    brief = Path(jobs.load(c)[0].brief).read_text(encoding="utf-8") if jobs.load(c) else ""
    expect.equal("a report with bytes that are not UTF-8 is read through the one reader (reports.read_text): its job "
                 "starts, its brief the lane's record", (len(started), f"{inc['heading']}\n{inc['section']}" in brief),
                 (1, True))
    c2, inc2, path2 = _plant(name)
    dicts2 = _survey(c2, _row(c2, inc2, inc2["head"]), [])
    path2.write_text(f"{inc2['first_line']}\n\n{inc2['status_line']}\n", encoding="utf-8", newline="\n")
    started2, said2 = [], []
    rc = _tick(c2, inc2, dicts2, started2, said2)
    expect.equal("a report rewritten since the survey, no longer carrying its turn-back, starts nothing and is named: "
                 "the tick goes on", (started2, rc != 0, any("no longer carries" in s for s in said2)), ([], True, True))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
