#!/usr/bin/env python3
"""Cases of the `decide` unit's subjects and its FINISH (DESIGN-landing-pipeline.md sections 7.4, 7.5 and 8.3): only a
PARKED branch is the unit's, and an agent it starts is a job of the lane. Two replays of the recorded incidents: the
conflict finishers 000781 and 000782 died after committing a merge of main and their branches read DECISION for 8 h
(test_jobs.py case_020's figures), which the chooser gave a `decide` unit, where the landing lane closes them; and the
`decide` unit of `decision-class-20261212` (`fixtures.INCIDENTS`), whose answered row the post-decide check put to the
operator while the answer was on its way, here a FINISH job registered during the unit. Then the job's own ends: the
survey reads its branch IN FLIGHT while it has it, the lane closes its DONE at the tip once (gated DONE, or READY for a
branch a lane turned back), and a job that ended BLOCKED after pushing past the report's head leaves the branch the
unit's again: no lane closes it, and a close never writes an older job's prose. Each replay's first checks read the
code before through the entry points it has (the lifecycle, the lanes' rows, the chooser over the lane's survey, the
jobs step's subjects), so the code before fails them on what it reads, and each control runs the rule on the input
the fix's fact is absent from, which reads what the code before read.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_decide.py"""
from __future__ import annotations

import datetime as dt
import os
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import land_lane  # noqa: E402
import landing_states  # noqa: E402
import next_unit  # noqa: E402
import prune_worktrees as pw  # noqa: E402
import reports  # noqa: E402

from fixtures import INCIDENTS  # noqa: E402

REPO = Path("repo")
#: The branch of the dead conflict finisher of the design's recorded case (8.2, test_jobs.py case_020, job
#: 000781-conflict): the report head it started from (a commit id, as a report's HEAD field carries one) and the merge
#: commit it left, idle 8 h.
DEAD = {"branch": "w1a-branch", "head": "0a1d0a1d0a1d", "merge": "9f9f9f9f9f9f", "idle_min": 8 * 60.0}
UNIT = INCIDENTS["decision-class-20261212"]["decide_unit"]
ROW = INCIDENTS["decision-class-20261212"]["row"]


def _at(iso: str) -> float:
    return dt.datetime.fromisoformat(iso).timestamp()


def _cdir(tag: str) -> Path:
    c = scratch_dir(f"decide-{tag}-") / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    (c / "logs").mkdir()
    return c


def _report(c: Path, name: str, branch: str, head: str, age_h: float = 0.0, status: str = "DONE") -> reports.IndexedReport:
    """A fix-lane report as the survey indexes it, its age read from its file's time by the Python clock."""
    p = c / "scratch" / "reports" / name
    p.write_text(f"Status: {status}\nBranch: {branch}\nHEAD: {head}\n", encoding="utf-8", newline="\n")
    at = time.time() - age_h * 3600
    os.utime(p, (at, at))
    return next(r for r in reports.report_index(c / "scratch" / "reports", lambda n: False) if r.path == p)


def _lifecycle(*rows: pw.Row) -> list[pw.Row]:
    for r in rows:
        r.state, r.why = pw.lifecycle(r, in_flight_slugs=set(), min_age=30, live=lambda lock, written=None: pw.Holder(None, None))
    return list(rows)


def _chooser(c: Path, dicts: list[dict], history: list[dict] = (), at: float | None = None):
    """The chooser's triage of the landing lane's survey (`next_unit.survey_triage`, the supervisor's reading): `dicts`
    written as this account's survey at `at`, the register an empty directory."""
    when = dt.datetime.fromtimestamp(time.time() if at is None else at, dt.timezone.utc)
    land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": when.isoformat(timespec="seconds"), "rows": dicts,
                                                "landing_order": []})
    work = c / "work"
    work.mkdir(exist_ok=True)
    return next_unit.survey_triage(c, list(history), work, when + dt.timedelta(minutes=1))[0]


def _parked(c: Path) -> pw.Row:
    """The incident's row, parked: a DONE report a day and a half old that never landed (the survey's stale arm)."""
    rep = _report(c, "w1a-PB1-report.md", ROW["name"], ROW["tip"], age_h=36)
    return _lifecycle(pw.Row(ROW["name"], "UNLANDED", [], [], 2, f"E:/wt/{ROW['name']}", None, 0, 36 * 60.0, "x",
                             report=rep, tip=ROW["tip"], report_since=[]))[0]


def _spawned(argv: list[str], log: Path) -> int:
    return 4242


class World:
    """close_tip's planted world: the branch pushed at its tip, the gate records, and what the lane did."""

    def __init__(self, tip: str, gates: dict[str, tuple[str, str]]):
        self.tip, self.gates, self.written, self.launched = tip, gates, [], []

    def live(self, s):
        return None

    def clean(self, wt):
        return True

    def pushed(self, branch):
        return self.tip

    def ancestor(self, older, newer):
        return False

    def fast_forward(self, wt, sha):
        return None

    def publish(self, wt, branch, tip):
        return None

    def gate(self, wt, tip):
        return self.gates.get(tip, ("NONE", "no gate run"))

    def launch_gate(self, wt):
        self.launched.append(wt)
        return 77

    def commits(self, wt, since, tip):
        return []

    def write(self, s, tip, gate_line, commits, prose, status):
        self.written.append((tip, status, gate_line))

    def finisher(self, s, tip, gate_line):
        raise AssertionError("no finisher job: the gate is GREEN")

    def prose(self, s):
        return "the finisher's prose"

    def landed(self, wt, tip):
        return None


# ── replay 1: a tip past a finished report's head is the lane's, never the `decide` unit's ───────────────────────────
def _dead_row(c: Path, worktree: str | None = "E:/wt/w1a") -> pw.Row:
    """The dead finisher's branch as the survey reads it: its DONE report at the head the finisher started from, its
    tip the merge commit past it, idle 8 h."""
    rep = _report(c, "w1a-PB2-report.md", DEAD["branch"], DEAD["head"])
    return _lifecycle(pw.Row(DEAD["branch"], "UNLANDED", [], [], 3, worktree, None, 0, DEAD["idle_min"], "x",
                             report=rep, tip=DEAD["merge"], report_since=[DEAD["merge"]]))[0]


def case_010_replay_a_dead_finisher_s_branch_is_the_landing_lane_s_to_close_never_a_decide_unit_s(expect):
    c = _cdir("closes")
    row = _dead_row(c)
    expect("the survey reads it DECISION, one commit past the report's HEAD that no report describes, and says who closes it",
           row.state == "DECISION" and "1 commit since the report's HEAD" in row.why
           and "the landing lane gates the tip and writes the report" in row.why, row.why)
    dicts = land_lane.row_dicts([row], None, c)
    t = _chooser(c, dicts)
    expect.equal("the chooser gives it to no `decide` unit: the tip is the landing lane's to close",
                 (t.decide, next_unit.decide_choice(t)), ([], None))
    c2 = _cdir("closes-control")
    control = _chooser(c2, land_lane.row_dicts([_dead_row(c2, worktree=None)], None, c2))
    expect.equal("CONTROL: the same branch with no worktree to gate it in is a DECISION no lane closes, and the chooser "
                 "gives it to a `decide` unit (what it did with every DECISION no finisher answered)",
                 control.decide, [f"{DEAD['branch']}@{DEAD['merge']}"])
    expect.equal("the landing lane closes its tip (8.3), so it is not parked", (pw.lane_closes(row), dicts[0]["parked"]),
                 (True, False))
    expect.equal("the chooser names it the lane's close", t.lane_closes, [DEAD["branch"]])
    got = jobs.subjects(dicts, [], lambda wt: None)
    expect.equal("and the jobs step closes it: a subject past its report's head",
                 [(s.branch, s.past_head, s.decided) for s in got], [(DEAD["branch"], True, "")])


# ── replay 2: the `decide` unit's FINISH is a job that has its branch ───────────────────────────────────────────────
def case_020_replay_the_decide_unit_s_finish_is_a_job_the_chooser_reads(expect):
    c = _cdir("finish")
    row = _parked(c)
    dicts = land_lane.row_dicts([row], None, c)
    started = _at(UNIT["started_at"]) + 600
    # the FINISH registered two minutes before the unit ended: its agent alive when the chooser reads the survey
    jobs.register(c, subject=ROW["name"], role="decide", now=_at(UNIT["ended_at"]) - 120, worktree=f"E:/wt/{ROW['name']}",
                  branch=ROW["name"], head=ROW["tip"], job_id=f"decide-{ROW['name']}-{ROW['tip'][:12]}",
                  why="the unit's FINISH")
    t = _chooser(c, dicts, [UNIT], _at(UNIT["ended_at"]))
    expect.equal("the unit's FINISH registered during the unit is a job the chooser reads: the row is neither held for "
                 "the operator nor asked again", (t.answered, t.decide), ([], []))
    expect.equal("... it is the job's", t.job_holds, [ROW["name"]])
    c = _cdir("finish-start")
    row = _parked(c)
    dicts = land_lane.row_dicts([row], None, c)
    expect.equal("the incident's row is parked: the `decide` unit's", (row.state, dicts[0]["parked"]), ("DECISION", True))
    said: list[str] = []
    rc = jobs.start_decided(c, REPO, ROW["name"], "Stale since its review never came: bring main in and gate it.",
                            said.append, rows=dicts, now=started, spawn=_spawned)
    job = jobs.get(c, jobs.decide_id(ROW["name"], ROW["tip"]))
    expect.equal("`jobs.py decide` registers ONE `decide` job at the branch's tip, with the finisher's command, and starts it",
                 (rc, job and job.role, job and job.head, job and job.pid, job and "cobol-finisher" in (job.argv or [])),
                 (0, jobs.DECIDE, ROW["tip"], 4242, True))
    brief = Path(job.brief).read_text(encoding="utf-8")
    expect("its brief is the lane's: the job it returns through, never the report's head, then the unit's own words",
           f"jobs.py finish {job.id}" in brief and "Never write the report's status or HEAD" in brief
           and "finisher-brief.md" in brief and brief.rstrip().endswith("bring main in and gate it."), brief[-400:])
    again = jobs.start_decided(c, REPO, ROW["name"], "again", said.append, rows=dicts, now=started + 60, spawn=_spawned)
    expect.equal("a unit that runs again registers nothing twice", (again, len(jobs.load(c))), (0, 1))

    history, ended = [UNIT], _at(UNIT["ended_at"])
    lane_jobs = jobs.load(c)
    c2 = _cdir("finish-control")
    old = _chooser(c2, land_lane.row_dicts([_parked(c2)], None, c2), history, ended)
    expect.equal("CONTROL: the same answered row with no job is held for the operator (the false question of the "
                 "incident)", old.answered, [f"{ROW['name']}@{ROW['tip']}"])
    t = _chooser(c, dicts, history, ended)
    expect.equal("the survey predates the job, and the chooser reads the job itself: the job's, neither held nor asked",
                 (t.job_holds, t.answered, t.decide), ([ROW["name"]], [], []))
    rows = [_parked(c)]
    pw.job_rows(rows, lane_jobs, c, ended, stands=lambda job: False)
    expect("the next survey reads it IN FLIGHT, the job's (dead with no result: the jobs step resumes it)",
           rows[0].state == "IN FLIGHT" and f"job {job.id} (decide) has it: dead with no result" in rows[0].why,
           rows[0].why)
    expect.equal("an agent has it: no hold weighs it, and it is no longer parked",
                 ("IN FLIGHT" in landing_states.UNHELD, pw.parked(rows[0])), (True, False))


def case_030_the_job_refuses_a_branch_that_is_not_parked(expect):
    c = _cdir("refuse")
    row = land_lane.row_dicts([_parked(c)], None, c)[0]
    said: list[str] = []
    cases = {"WAITING TO LAND": {**row, "state": "WAITING TO LAND", "parked": False},
             "another account's": {**row, "foreign": "OTHER ACCOUNT"},
             "abandoned": {**row, "abandoned": "land-lane/abandoned/x.md"},
             "no report": {**row, "report": None, "report_head": None}}
    got = {k: jobs.start_decided(c, REPO, ROW["name"], "x", said.append, rows=[r], spawn=_spawned) for k, r in cases.items()}
    expect.equal("a branch some state's owner moves, another account's, an abandoned one, or one with no report naming "
                 "its head starts no job", (got, jobs.load(c)), ({k: 1 for k in cases}, []))
    expect("each refusal says why", any("not parked" in s for s in said) and any("no report naming a head" in s for s in said),
           said)
    expect.equal("a branch the survey does not list starts nothing",
                 jobs.start_decided(c, REPO, "nobody", "x", said.append, rows=[row], spawn=_spawned), 1)
    try:
        jobs.main(["--coord", str(c), "register", "--subject", ROW["name"], "--role", jobs.DECIDE])
        registered = "registered"
    except SystemExit as e:
        registered = f"refused {e.code}"
    expect.equal("the generic `register` takes no `decide` role: `decide` is the one start of that job", registered,
                 "refused 2")
    brief = c / "scratch" / "unit-brief.md"
    brief.write_text("why", encoding="utf-8", newline="\n")
    expect.equal("`jobs.py decide` with no fresh survey refuses (the branches as they are, `land_lane.fresh_rows`)",
                 jobs.main(["--coord", str(c), "decide", ROW["name"], "--brief", str(brief)]), 1)


# ── the job's ends ──────────────────────────────────────────────────────────────────────────────────────────────────
def case_040_the_lane_closes_the_job_s_done_at_the_tip_once(expect):
    c = _cdir("close")
    row = _parked(c)
    dicts = land_lane.row_dicts([row], None, c)
    jobs.start_decided(c, REPO, ROW["name"], "bring main in", lambda s: None, rows=dicts, spawn=_spawned)
    jid = jobs.decide_id(ROW["name"], ROW["tip"])
    jobs.finish(c, jid, "DONE", prose="main merged cleanly; nothing else to fix")
    now = time.time()
    rows = [_parked(c)]
    pw.job_rows(rows, jobs.load(c), c, now)
    expect("its DONE has the branch until the lane closes it: IN FLIGHT, so no unit is asked meanwhile",
           rows[0].state == "IN FLIGHT" and "it returned DONE, and the lane closes it" in rows[0].why, rows[0].why)
    dicts = land_lane.row_dicts(rows, None, c)
    got = jobs.subjects(dicts, jobs.load(c), lambda wt: None, now)
    expect.equal("the jobs step closes it though the tip did not move", [(s.branch, s.decided, s.turned_back) for s in got],
                 [(ROW["name"], jid, False)])
    w = World(ROW["tip"], {ROW["tip"]: ("GREEN", "run 9: GREEN")})
    c1 = jobs.close_tip(got[0], w)
    expect.equal("CONTROL: the same subject with no `decide` job is covered by its report: nothing",
                 jobs.close_tip(jobs.Subject(ROW["name"], "wt", "r.md", ROW["tip"], ROW["tip"]), World(ROW["tip"], {})).state,
                 "NOTHING")
    expect.equal("closed at its tip, gated, written DONE: the review lane takes the stale branch again",
                 (c1.state, w.written), ("CLOSED", [(ROW["tip"], "DONE", "run 9: GREEN")]))
    ungated = World(ROW["tip"], {})
    expect.equal("a tip no GREEN gate covers is gated by the lane first",
                 (jobs.close_tip(got[0], ungated).state, ungated.launched, ungated.written),
                 ("GATING", [got[0].worktree], []))
    jobs.close_job(c, jid, c1.tip)
    again = jobs.subjects(dicts, jobs.load(c), lambda wt: None, now)
    expect.equal("closed once: the job's DONE is closed for nobody again (the report covers the tip: nothing), and holds "
                 "the branch no more",
                 ([(s.decided, jobs.close_tip(s, World(ROW["tip"], {})).state) for s in again],
                  jobs.holding(c, ROW["name"], now)), ([("", "NOTHING")], None))


def case_050_a_turned_back_branch_is_closed_ready(expect):
    c = _cdir("ends")
    jobs.register(c, subject="tb1", role=jobs.DECIDE, now=time.time(), worktree="E:/wt/tb1", branch="tb1", head="h1",
                  job_id="decide-tb1-h1", argv=["claude"])
    jobs.finish(c, "decide-tb1-h1", "DONE", prose="conflict resolved")
    row = {"name": "tb1", "state": "IN FLIGHT", "report": "r.md", "report_head": "h1", "tip": "h1", "worktree": "E:/wt/tb1",
           "turned_back": reports.TURN_BACKS[0], "finished": False, "parked": False}
    got = jobs.subjects([row], jobs.load(c), lambda wt: None, time.time())
    expect.equal("a branch a lane turned back, finished by a `decide` job, is a turned-back subject",
                 [(s.decided, s.turned_back) for s in got], [("decide-tb1-h1", True)])
    w = World("h1", {})
    expect.equal("closed READY at its tip, ungated: the next train gates it",
                 (jobs.close_tip(got[0], w).state, w.written, w.launched), ("CLOSED", [("h1", "READY", jobs.TRAIN_GATES)], []))


#: The blocked FINISH of the replay below: the merge commit the `decide` job pushed past the report's head before it
#: stopped, and the prose of the conflict finisher that wrote the report at that head.
BLOCKED = {"pushed": "7c7c7c7c7c7c", "older_prose": "the conflict finisher's prose: merged main, gated GREEN"}


def _blocked_world(c: Path, outcome: str) -> list[dict]:
    """The dead finisher's branch whose conflict finisher returned DONE at the report's head (its prose recorded), then
    whose `decide` job pushed a merge past that head and returned `outcome`: the lanes' rows of it."""
    t = time.time()
    jobs.register(c, subject=DEAD["branch"], role="conflict", now=t - 7200, worktree="E:/wt/w1a", branch=DEAD["branch"],
                  head=DEAD["head"], job_id="000781-conflict")
    jobs.finish(c, "000781-conflict", "DONE", prose=BLOCKED["older_prose"], worktree="E:/wt/w1a", branch=DEAD["branch"],
                now=t - 3600)
    jid = f"decide-{DEAD['branch']}-{DEAD['head']}"
    jobs.register(c, subject=DEAD["branch"], role="decide", now=t - 1800, worktree="E:/wt/w1a", branch=DEAD["branch"],
                  head=DEAD["head"], job_id=jid)
    jobs.finish(c, jid, outcome, prose=f"{outcome}: pushed the merge, then stopped: the owner decides the conflict",
                worktree="E:/wt/w1a", branch=DEAD["branch"], now=t - 60)
    rep = _report(c, "w1a-PB2-report.md", DEAD["branch"], DEAD["head"])
    row = pw.Row(DEAD["branch"], "UNLANDED", [], [], 3, "E:/wt/w1a", None, 0, 60.0, "x", report=rep,
                 tip=BLOCKED["pushed"], report_since=[BLOCKED["pushed"]])
    return land_lane.row_dicts(_lifecycle(row), None, c)


def case_060_replay_a_finish_that_ended_blocked_after_pushing_is_closed_for_nobody(expect):
    c = _cdir("blocked")
    dicts = _blocked_world(c, "BLOCKED")
    got = jobs.subjects(dicts, jobs.load(c), lambda wt: None)
    expect.equal("the jobs step closes nothing for a branch whose newest job ended BLOCKED: its agent stopped short of "
                 "DONE, so the tip it pushed is no DONE of anyone's", [s.branch for s in got], [])
    c2 = _cdir("blocked-control")
    done = _blocked_world(c2, "DONE")
    closing = jobs.subjects(done, jobs.load(c2), lambda wt: None)
    proses = [jobs.RealClose(c2, REPO, lambda s: None).prose(s) for s in closing]
    expect.equal("CONTROL: the same FINISH returned DONE is closed at the pushed tip, with that job's prose, never the "
                 "older finisher's", [p.startswith("DONE: pushed the merge") for p in proses], [True])
    rows = [pw.Row(DEAD["branch"], "UNLANDED", [], [], 3, "E:/wt/w1a", None, 0, 60.0, "x",
                   report=_report(c, "w1a-PB2-report.md", DEAD["branch"], DEAD["head"]), tip=BLOCKED["pushed"],
                   report_since=[BLOCKED["pushed"]])]
    pw.jobs_ended(rows, jobs.load(c))
    _lifecycle(*rows)
    expect.equal("the survey reads it parked, saying which job ended short: the `decide` unit's again",
                 (rows[0].state, pw.lane_closes(rows[0]), pw.parked(rows[0]),
                  f"decide-{DEAD['branch']}-{DEAD['head']} ended BLOCKED short of DONE" in rows[0].why),
                 ("DECISION", False, True, True))
    t = _chooser(c, land_lane.row_dicts(rows, None, c))
    expect.equal("the chooser asks a `decide` unit about it", t.decide, [f"{DEAD['branch']}@{BLOCKED['pushed']}"])
    expect.equal("a FINISH at an unchanged tip whose job already ended is refused: its prose is the answer",
                 jobs.start_decided(c, REPO, DEAD["branch"], "x", lambda s: None,
                                    rows=[{**land_lane.row_dicts(rows, None, c)[0], "tip": DEAD["head"]}],
                                    spawn=_spawned), 1)


def case_070_a_done_that_names_no_worktree_holds_nothing_and_is_said(expect):
    c = _cdir("no-worktree")
    row = _parked(c)
    jobs.register(c, subject=ROW["name"], role=jobs.DECIDE, now=time.time(), branch=ROW["name"], head=ROW["tip"],
                  job_id="decide-nowt", argv=["claude"])
    jobs.finish(c, "decide-nowt", "DONE", prose="finished")
    rows = [_parked(c)]
    pw.job_rows(rows, jobs.load(c), c, time.time())
    expect.equal("a `decide` job's DONE that names no worktree holds nothing: the lane cannot read the branch it would "
                 "close, so the branch stays parked", (jobs.holding(c, ROW["name"], time.time()), rows[0].state,
                                                       pw.parked(rows[0])), (None, "DECISION", True))
    said: list[str] = []
    dicts = [{**land_lane.row_dicts(rows, None, c)[0], "worktree": None}]
    got = jobs.subjects(dicts, jobs.load(c), lambda wt: None, time.time(), said.append)
    expect.equal("the jobs step closes nothing for it: a parked row no job's DONE answers is no subject, and nothing is "
                 "said of it", (got, any("cannot close it" in s for s in said)), ([], False))
    past = [{**dicts[0], "past_head": True, "finished": True}]
    got = jobs.subjects(past, jobs.load(c), lambda wt: None, time.time(), said.append)
    expect.equal("a subject past its report's head with no worktree is said, never skipped in silence",
                 (got, any(s.startswith(f"jobs: {ROW['name']}: the lane cannot close it: no worktree") for s in said)),
                 ([], True))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
