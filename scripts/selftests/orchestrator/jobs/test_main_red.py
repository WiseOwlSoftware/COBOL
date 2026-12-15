#!/usr/bin/env python3
"""Cases of MAIN RED's finisher job (DESIGN-landing-pipeline.md section 4.1): the one rule of who has the red
(`jobs.main_red`), and its reading of a fix a train turned back, the turn-back rule's while its report stands so; the
review lane's tick that registers and starts ONE job for a record with checks, on the lane's own
branch made from origin/main at the base, from the lane's own brief (the checks as the probe spells them, the red
train's evidence, the return through `jobs.py finish`), and a second tick, the other account's lane and a dead job's
recovery that start none beside it; a record that names no check, which stays the account's; the lane's close of the
job's DONE, which writes the branch's first report READY at the pushed tip for the job's account (its lead the note the
finisher filed) and parks a DONE that filed none; a parked job, which no tick starts again; the ticks that start
nothing (OBSERVE, a stop, the quota line); and the fix's worktree, born leased to its job, so no second starter takes it
before the job starts, whose start and resume go on under that lease. The planner's half (the fix rides alone while
the record stands, and the record clears when it lands) is test_train_lane.py's; the health line's is
test_lane_health.py's.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_main_red.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import gate_runs  # noqa: E402
import land_lane  # noqa: E402
import landing_driver  # noqa: E402
import owner  # noqa: E402
import reports  # noqa: E402
import review_lane  # noqa: E402
import train  # noqa: E402
import train_lane  # noqa: E402
import train_state as ts  # noqa: E402
from pipeline import worktree_lease as wl  # noqa: E402  (scripts/: the lease the fix's worktree is born with)
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's readiness of the reports)

#: The clock of every tick: the survey is read at it, and the jobs are registered at it.
T0 = dt.datetime(2026, 12, 13, 9, 30, 43, tzinfo=dt.timezone.utc)
#: The checks the red train's probe failed at the base, as probe.py spells them.
CHECKS = ["Unit::T.Main", "Unit::T.Other"]
#: The red train whose search found the checks failing at the base alone.
TRAIN = "20261213T080000Z"
#: The agent's command the lane's tick is given.
ARGV = ["claude", "-p", "--agent", "cobol-finisher", "--session-id", "S1"]


@dataclasses.dataclass
class Planted:
    c: Path                 # the coordination directory
    repo: ScratchRepo       # the repository whose one commit is origin/main at the base
    base: str
    record: Path            # this account's main-red.json
    answer: Path            # the answer file of the probe of the base
    run: Path               # the run directory of the base's own gate

    @property
    def jid(self) -> str:
        return jobs.main_id(self.base)

    @property
    def branch(self) -> str:
        return jobs.main_branch(self.base)

    @property
    def worktree(self) -> Path:
        return self.repo.path / ".claude" / "worktrees" / self.branch

    def rec(self) -> dict:
        return coord.read_json(self.record, {})


def _survey(c: Path) -> None:
    """The landing lane's survey of this account at T0, with no row: the job's branch is the lane's own, no row's."""
    land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c), {"at": T0.isoformat(timespec="seconds"), "rows": [], "landing_order": []})


def _plant(checks: list[str] = CHECKS) -> Planted:
    """A coordination directory holding this account's MAIN RED record at the base of a scratch repository (its one
    commit), the journal of the red train the record names (the probe of the base that failed the checks, and the
    base's own gate, RED, as the control), and a fresh survey."""
    d = scratch_dir("main-red-")
    c = d / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    (c / "logs").mkdir()
    repo = ScratchRepo.init(d / "repo")
    repo.commit("the base", {"README.md": "main\n"})
    base = repo.git("rev-parse", "HEAD")
    lane = train_lane.lane_dir(c, owner.mine(c))
    jp = ts.journal_path(lane, TRAIN)
    t = T0.timestamp() - 3600
    answer = lane / train_lane.PROBES / f"{TRAIN}-base-1.json"
    ts.append(jp, t, "planned", train=TRAIN, members=[["b1", "1" * 40]], base=base)
    ts.append(jp, t + 1, "probe-launched", pid=1, launched=t + 1, answer=str(answer), subject=TRAIN,
              target=train.BASE, members=[], base=base, merge=[], checks=list(checks))
    ts.append(jp, t + 2, "probe", target=train.BASE, members=[], checks=list(checks),
              answers={k: train.FAIL for k in checks}, detail="planted", other={})
    ts.append(jp, t + 3, "gate-launched", subject=f"{TRAIN}-c", **{"try": 1}, pid=2, launched=t + 3,
              worktree=str(d / "control"), head=base, base=base, branch=None, members=[],
              log=str(c / "logs" / f"train-lane-{TRAIN}-c-gate1.log"))
    ts.append(jp, t + 4, "gate-read", subject=f"{TRAIN}-c", **{"class": "RED"}, detail="run 000123-planted: RED",
              minutes=20.0, members=[], failed=["Unit RED"], unjudged=[], checks=list(checks), findings=[],
              run="000123-planted", host=None, again=[])
    ts.append(jp, t + 5, "finished", outcome="red", bisect_gates=0, red=None)
    record = lane / train_lane.MAIN_RED
    coord.write_json(record, {"base": base, "checks": list(checks), "train": TRAIN, "journal": str(jp),
                              "at": ts.now_iso(t + 5)})
    _survey(c)
    return Planted(c, repo, base, record, answer, d / "control" / gate_runs.RUN_ROOT / "000123-planted")


def _tick(p: Planted, started: list, said: list, budget=lambda: "go") -> int:
    """One review lane tick of this account over the planted directory: its agents' command fixed, its spawn recorded,
    git's worktree made in the planted repository (train.REPO)."""
    saved, train.REPO = train.REPO, p.repo.path
    try:
        return review_lane.tick(p.c, p.repo.path, budget=budget,
                                start=lambda argv, log: started.append(argv) or 61000 + len(started),
                                tip=lambda wt: None, argv_for=lambda k: list(ARGV),
                                brief_for=lambda b: "", files_for=lambda row: [], now=T0, say=said.append)
    finally:
        train.REPO = saved


def _rule(p: Planted, now: float | None = None, mine: str | None = None, stands=lambda job: False) -> jobs.MainRed:
    return jobs.main_red(p.rec(), jobs.load(p.c), T0.timestamp() if now is None else now, mine or owner.mine(p.c),
                         stands=stands)


class CloseWorld:
    """close_tip's world for the job's branch: origin holds the pushed tip, the lane gates nothing, and the write is the
    lane's own (`jobs.RealClose.write`, which creates the branch's first report)."""

    def __init__(self, c: Path, origin: dict[str, str]):
        self.c, self.origin, self.gated, self.written, self.said = c, origin, [], [], []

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
        return [f"{tip} the fix of main"]

    def write(self, s, tip, line, commits, prose, status):
        self.written.append((s.branch, tip, status))
        jobs.RealClose(self.c, Path("repo"), self.said.append).write(s, tip, line, commits, prose, status)

    def finisher(self, s, tip, line):
        self.gated.append(("finisher", tip))

    def prose(self, s):
        return "reverted the change that broke the checks"

    def landed(self, wt, tip):
        return None


class RecoverWorld:
    """recover's world: the resumed start recorded."""

    def __init__(self):
        self.started: list[str] = []

    def commits(self, worktree, since):
        return []

    def clean(self, worktree):
        return True

    def start(self, job, preamble):
        self.started.append(job.id)
        return 62000 + len(self.started)

    def park(self, job, why):
        self.started.append(f"parked {job.id}")


# ── the one rule ────────────────────────────────────────────────────────────────────────────────────────────────────
def _job(jid: str, subject: str, role: str = jobs.MAIN, outcome: str | None = None, pid: int | None = 7,
         account: str = "mythos", closed: str | None = None, started_at: float | None = None) -> jobs.Job:
    t = T0.timestamp() if started_at is None else started_at
    return jobs.Job(jid, subject, role, t, t, worktree="wt", branch=subject, pid=pid, outcome=outcome,
                    argv=["claude"], account=account, closed=closed, deadline_min=240,
                    why="the agent said so" if outcome else "")


def _named(r: jobs.MainRed) -> tuple[str, str, str]:
    """The rule's answer as (its step, the job that has the red, its branch)."""
    return r.step, r.job_id, r.branch


def case_010_the_one_rule_of_who_has_main_red(expect):
    base, base2 = "a" * 40, "b" * 40
    rec = {"base": base, "checks": CHECKS}
    jid, branch, t = jobs.main_id(base), jobs.main_branch(base), T0.timestamp()
    up, gone = (lambda job: True), (lambda job: False)
    expect.equal("the job and its branch are functions of the base", (jid, branch),
                 ("main-aaaaaaaaaaaa", "fix-main-aaaaaaaaaaaa"))
    none = jobs.main_red({"base": base, "checks": []}, [], t, "mythos")
    expect.equal("a record naming no check a probe can ask: NONE, the account's (--fix-first)",
                 (none.step, "--fix-first" in none.why), ("NONE", True))
    expect.equal("no job: START, the job of the base on the branch of the base",
                 _named(jobs.main_red(rec, [], t, "mythos")), ("START", jid, branch))
    never = dataclasses.replace(_job(jid, branch), pid=None)
    expect.equal("its job registered and never started: START again, the same job",
                 _named(jobs.main_red(rec, [never], t, "mythos")), ("START", jid, branch))
    alive = jobs.main_red(rec, [_job(jid, branch)], t + 600, "mythos", stands=up)
    expect.equal("its job alive: WAIT, naming the job, its age and its deadline",
                 (alive.step, f"job {jid} (main) is alive, 10 min old, its deadline 240 min a start" in alive.why),
                 ("WAIT", True))
    dead = jobs.main_red(rec, [_job(jid, branch)], t + jobs.HEARTBEAT_MAX_S + 60, "mythos", stands=gone)
    expect.equal("its job dead with no result: WAIT, for the jobs step's resume, never a second start",
                 (dead.step, "the jobs step resumes it" in dead.why), ("WAIT", True))
    expect.equal("its job DONE: CLOSE; closed: RIDES; BLOCKED or PARKED: PARKED, the red the account's again",
                 [jobs.main_red(rec, [j], t, "mythos", stands=gone).step for j in (
                     _job(jid, branch, outcome="DONE"), _job(jid, branch, outcome="DONE", closed="c" * 40),
                     _job(jid, branch, outcome="BLOCKED"), _job(jid, branch, outcome="PARKED"))],
                 ["CLOSE", "RIDES", "PARKED", "PARKED"])
    theirs = jobs.main_red(rec, [_job(jid, branch, account="operator")], t, "mythos", stands=up)
    expect.equal("another account's job: THEIRS, whatever its state: this lane starts none",
                 (theirs.step, theirs.job_id, "account operator's job has it" in theirs.why), ("THEIRS", jid, True))
    moved = {"base": base2, "checks": CHECKS, "job": jid}
    expect.equal("the record names its job: main moved before the fix landed, and the same job has the red at the new "
                 "base", _named(jobs.main_red(moved, [_job(jid, branch, outcome="DONE", closed="c" * 40)], t, "mythos")),
                 ("RIDES", jid, branch))
    expect.equal("a record naming no job at a base with none: a started job of main with no result has it, never a "
                 "second job beside it",
                 _named(jobs.main_red({"base": base2, "checks": CHECKS}, [_job(jid, branch)], t, "mythos", stands=up)),
                 ("WAIT", jid, branch))
    later = _job(jobs.turn_back_id(branch, "c" * 40, 1), branch, role=jobs.TURN_BACK, started_at=t + 60)
    done = _job(jid, branch, outcome="DONE", closed="c" * 40)
    expect.equal("a train turned the fix back: the state is its branch's newest finisher job's (alive: WAIT; BLOCKED: "
                 "PARKED)",
                 [jobs.main_red(moved, [done, later], t + 120, "mythos", stands=up).step,
                  jobs.main_red(moved, [done, dataclasses.replace(later, outcome="BLOCKED")], t + 120, "mythos").step],
                 ["WAIT", "PARKED"])


def case_011_a_fix_a_train_turned_back_reads_the_turn_back_rule_while_its_report_stands_so(expect):
    base, tip = "a" * 40, "c" * 40
    jid, branch, t = jobs.main_id(base), jobs.main_branch(base), T0.timestamp()
    rec = {"base": base, "checks": CHECKS, "job": jid}
    done = _job(jid, branch, outcome="DONE", closed=tip)

    def row(n: int, name: str = branch) -> dict:
        """The survey's row of the fix a train turned back the `n`-th time at `tip` (land_lane.row_dicts)."""
        return {"name": name, "state": "TURNED BACK", "turned_back": reports.GATE_RED, "report_head": tip,
                "turn_backs": n}

    first = jobs.main_red(rec, [done], t, "mythos", rows=[row(1)])
    expect.equal("a train turned the closed fix back and the review lane has yet to start its finisher job: WAIT, saying "
                 "so, never RIDES and never a second START",
                 (first.step, first.job_id, f"{branch} was turned back under `{reports.GATE_RED}`" in first.why,
                  "the review lane starts one" in first.why), ("WAIT", jid, True, True))
    again = _job(jobs.turn_back_id(branch, tip, 1), branch, role=jobs.TURN_BACK, outcome="DONE", closed=tip,
                 started_at=t + 60)
    parked = jobs.main_red(rec, [done, again], t + 120, "mythos", rows=[row(2)])
    expect.equal("its turn-back finisher returned DONE at the same head and a train turned it back again: the turn-back "
                 "rule parks it, so the red is the account's again (PARKED, the step reading that job)",
                 (parked.step, parked.job.id if parked.job else None,
                  "returned DONE at this head and a train turned it back again" in parked.why,
                  parked.why.endswith("the red is the account's again")), ("PARKED", again.id, True, True))
    expect.equal(f"a report turned back {jobs.TURN_BACK_MAX} times with no landing between them: PARKED",
                 jobs.main_red(rec, [done], t, "mythos", rows=[row(jobs.TURN_BACK_MAX)]).step, "PARKED")
    expect.equal("the survey unread, or holding no row of the fix: the job records alone answer (RIDES)",
                 [jobs.main_red(rec, [done, again], t + 120, "mythos", rows=r).step
                  for r in (None, [], [row(2, name="b-other")])], ["RIDES"] * 3)


# ── the review lane's START ─────────────────────────────────────────────────────────────────────────────────────────
def case_020_a_record_with_checks_starts_one_job_on_the_lane_s_branch_from_the_lane_s_brief(expect):
    p = _plant()
    started, said = [], []
    _tick(p, started, said)
    got = jobs.load(p.c)
    deadline = coord.rules()["train"].get("main_fix_deadline_min")
    expect.equal("the review lane's tick registers ONE job for main: its id and branch functions of the base, the "
                 "finisher's command run in the repository, its deadline model_rules.json's, this account's, at the base",
                 [(j.id, j.role, j.subject, j.branch, j.worktree, j.head, j.argv, j.cwd, j.deadline_min, j.account)
                  for j in got],
                 [(p.jid, jobs.MAIN, p.branch, p.branch, str(p.worktree), p.base, ARGV, str(p.repo.path), deadline,
                   owner.mine(p.c))])
    expect.equal("it starts it once: the runner is `jobs.py run` on the job",
                 (len(started), started[0][2:6] if started else None), (1, ["--coord", str(p.c), "run", p.jid]))
    w = ScratchRepo(p.worktree)
    expect.equal("the branch is the lane's own, made from origin/main at the base in a worktree of its own",
                 (w.git("rev-parse", "HEAD"), w.git("branch", "--show-current")) if p.worktree.is_dir() else None,
                 (p.base, p.branch))
    brief = Path(got[0].brief).read_text(encoding="utf-8") if got else ""
    expect.equal("the brief is the lane's own text: each check as the probe spells it, the probe of the base with its "
                 "answer and log, the run directory of the base's own gate, the task (a kb/Work note, no other branch), "
                 "and the return through `jobs.py finish`",
                 ([f"- {k}" in brief for k in CHECKS], str(p.answer) in brief, str(p.answer.with_suffix(".log")) in brief,
                  str(p.run) in brief, "alloc.py pb 1" in brief, "touch no other branch and land nothing" in brief,
                  f"jobs.py finish {p.jid} --outcome DONE|BLOCKED" in brief, "finisher-brief.md" in brief),
                 ([True, True], True, True, True, True, True, True, True))
    expect.equal("the tick says it", any(f"job {p.jid} started on {p.branch}" in s for s in said), True)
    _tick(p, started, said)
    expect.equal("a second tick registers and starts none: its job has the red (WAIT)",
                 (len(jobs.load(p.c)), len(started), _rule(p).step), (1, 1, "WAIT"))
    real = owner.mine
    owner.mine = lambda cdir, env=None: "operator"   # the other account's lanes, over the same coordination directory
    try:
        other = train_lane.lane_dir(p.c, "operator") / train_lane.MAIN_RED
        other.parent.mkdir(parents=True, exist_ok=True)
        coord.write_json(other, {k: v for k, v in p.rec().items() if k != "job"})   # its own record of the same base
        _survey(p.c)
        _tick(p, started, said)
        theirs = jobs.main_red(coord.read_json(other, {}), jobs.load(p.c), T0.timestamp(), "operator")
    finally:
        owner.mine = real
    expect.equal("the other account's lane, holding a record of the same base, reads the job (THEIRS) and starts none",
                 (len(jobs.load(p.c)), len(started), theirs.step, theirs.job_id), (1, 1, "THEIRS", p.jid))
    later = T0.timestamp() + jobs.HEARTBEAT_MAX_S + 60
    job = jobs.get(p.c, p.jid)
    world = RecoverWorld()
    expect.equal("dead with no result, it is WAITed on, never started a second time ...",
                 _rule(p, now=later).step, "WAIT")
    resumed = jobs.recover(p.c, job, world, later, said.append, stands=lambda job: False) if job else None
    expect.equal("... and the jobs step resumes it in its place (8.2)",
                 (resumed, (jobs.get(p.c, p.jid) or job).resumes if job else None, world.started),
                 ("resumed", 1, [p.jid]))


def case_030_a_record_naming_no_check_starts_no_job_and_stays_the_account_s(expect):
    p = _plant(checks=[])
    started, said = [], []
    _tick(p, started, said)
    rule = _rule(p)
    expect.equal("a record that names no check a probe can ask starts no job and makes no branch: the red is the "
                 "account's (--fix-first)",
                 (jobs.load(p.c), started, (p.repo.path / ".claude").exists(), rule.step, "--fix-first" in rule.why),
                 ([], [], False, "NONE", True))
    q = _plant()
    _tick(q, [], [])
    expect.equal("CONTROL: the same record with its checks starts one", len(jobs.load(q.c)), 1)


# ── the lane's close of its DONE ────────────────────────────────────────────────────────────────────────────────────
def _fixed(p: Planted, files: dict[str, str]) -> str:
    """The finisher's commit on the job's branch -> its tip."""
    w = ScratchRepo(p.worktree)
    w.commit("the fix of main", files)
    return w.git("rev-parse", "HEAD")


def case_040_its_done_is_closed_ready_at_the_pushed_tip_in_the_report_the_lane_writes(expect):
    p = _plant()
    _tick(p, [], [])
    tip = _fixed(p, {"kb/Work/PB2.md": "---\nkind: defect\n---\n", "kb/Work/PB1/finding.md": "a finding\n",
                     "src/fix.txt": "fixed\n"})
    added = jobs.added_paths(str(p.worktree), p.base, tip)
    expect.equal("git reads the kb/Work paths the branch adds since the base, and the lead is the note the finisher "
                 "filed, before a finding beside another note", (sorted(added or []), jobs.main_lead(added or [])),
                 (["kb/Work/PB1/finding.md", "kb/Work/PB2.md"], "PB2"))
    jobs.finish(p.c, p.jid, "DONE", prose="reverted the change that broke the checks", now=T0.timestamp())
    expect.equal("its job returned DONE: CLOSE, and the job still has the branch (jobs.holding) until the lane closes it",
                 (_rule(p).step, getattr(jobs.holding(p.c, p.branch, T0.timestamp()), "id", None)), ("CLOSE", p.jid))
    said = []
    subjects = jobs.main_subjects(p.c, jobs.load(p.c), owner.mine(p.c), lambda wt: tip, jobs.added_paths, said.append)
    report = jobs.main_report(p.c, p.base, "PB2")
    expect.equal("the jobs step's subject is the lane's branch at the pushed tip, its report the lane's own, named by "
                 "the base and the note",
                 [(s.branch, s.tip, s.report, s.report_head, s.job, s.main_lead) for s in subjects],
                 [(p.branch, tip, str(report), p.base, p.jid, "PB2")])
    world = CloseWorld(p.c, {p.branch: tip})
    closed = jobs.close_tip(subjects[0], world) if subjects else None
    if closed is not None and closed.state == "CLOSED":
        jobs.close_job(p.c, p.jid, closed.tip)
    parsed = reports.parse_report(report)
    expect.equal("the close writes the branch's first report, READY at the tip and ungated: its branch, worktree and "
                 "base, the job's account and the note as its lead",
                 (closed.state if closed else None, world.written, world.gated,
                  (parsed.status, parsed.head, parsed.branch, parsed.base, parsed.account, parsed.lead) if parsed else None),
                 ("CLOSED", [(p.branch, tip, "READY")], [],
                  ("READY", tip, p.branch, p.base, owner.mine(p.c), "PB2")))
    reps = reports.load_reports(p.c / "scratch" / "reports")
    accounts = owner.Accounts.of(owner.mine(p.c), reps)
    got = lane_import.readiness(reps, {p.branch: tip}.get, lambda b: False, accounts=accounts)
    expect.equal("... and the train lane takes it at the tip to stamp it (lane_import.readiness' unstamped): READY with "
                 "no stamp there, so no train carries it until the lane's stamp is GREEN (its ready, the train's "
                 "input, refuses it UNSTAMPED)",
                 ([(r.branch, r.tip) for r in got.unstamped], [(r.branch, r.tip) for r in got.ready], got.refused),
                 ([(p.branch, tip)], [], {p.branch: lane_import.UNSTAMPED}))
    expect.equal("the job is closed once: the rule reads RIDES, and the step finds no subject in it again",
                 (_rule(p).step, jobs.main_subjects(p.c, jobs.load(p.c), owner.mine(p.c), lambda wt: tip,
                                                    jobs.added_paths, said.append)), ("RIDES", []))


def case_050_a_done_that_filed_no_note_and_a_blocked_job_are_parked_and_no_tick_starts_a_second(expect):
    p = _plant()
    _tick(p, [], [])
    tip = _fixed(p, {"src/fix.txt": "fixed\n"})
    jobs.finish(p.c, p.jid, "DONE", prose="fixed it", now=T0.timestamp())
    said = []
    subjects = jobs.main_subjects(p.c, jobs.load(p.c), owner.mine(p.c), lambda wt: tip, jobs.added_paths, said.append)
    job = jobs.get(p.c, p.jid)
    expect.equal("a DONE whose branch adds no kb/Work note names no report: the job is PARKED, said, and nothing is "
                 "closed", (subjects, job.outcome if job else None, any("adds no kb/Work note" in s for s in said),
                            jobs.ended_short(p.branch, jobs.load(p.c)) is not None), ([], "PARKED", True, True))
    started = []
    _tick(p, started, [])
    expect.equal("... the red is the account's again (PARKED), and no tick starts a second job",
                 (_rule(p).step, len(jobs.load(p.c)), started), ("PARKED", 1, []))
    q = _plant()
    _tick(q, [], [])
    jobs.finish(q.c, q.jid, "BLOCKED", prose="the check needs a decision", now=T0.timestamp())
    started = []
    _tick(q, started, [])
    expect.equal("a job that returned BLOCKED: PARKED, and no tick starts a second job",
                 (_rule(q).step, len(jobs.load(q.c)), started), ("PARKED", 1, []))


# ── the ticks that start nothing ────────────────────────────────────────────────────────────────────────────────────
def case_060_neither_observe_nor_a_stop_nor_the_quota_line_starts_it(expect):
    p = _plant()
    steps = landing_driver.cycle_steps(p.c, p.repo.path, [], observe="the quota is above the line")
    expect.equal("the OBSERVE cycle is the landing tick alone: the review lane, the job's starter, never runs",
                 [n for n, _ in steps], ["land"])
    jobs_ran: list = []
    land_lane.tick(p.c, p.repo.path, survey=lambda repo, cd: ([], [], None), start=lambda argv, log: 1,
                   alive=lambda a: False, trains=lambda *a: None, jobs_step=lambda *a: jobs_ran.append(a),
                   say=lambda s: None, observe="the quota is above the line")
    expect.equal("... and the observing landing tick registers no job and runs no jobs step",
                 (jobs.load(p.c), jobs_ran), ([], []))
    _survey(p.c)
    started, said = [], []
    _tick(p, started, said, budget=lambda: "hold-day")
    expect.equal("above the quota line the review lane starts none and makes no branch",
                 (jobs.load(p.c), started, (p.repo.path / ".claude").exists()), ([], [], False))
    coord.global_stop(str(p.c)).write_text("stop\n", encoding="utf-8", newline="\n")
    _tick(p, started, said)
    expect.equal("under a stop the review lane starts none", (jobs.load(p.c), started), ([], []))
    coord.global_stop(str(p.c)).unlink()
    _tick(p, started, said)
    expect.equal("CONTROL: the same tick acting starts it", (len(jobs.load(p.c)), len(started)), (1, 1))


class Resume(RecoverWorld):
    """recover's world whose start is the real one (`jobs.launch`: the runner's take of the lease)."""

    def __init__(self, c: Path):
        super().__init__()
        self.c = c

    def start(self, job, preamble):
        self.started.append(job.id)
        return jobs.launch(self.c, job, preamble + Path(job.brief).read_text(encoding="utf-8"),
                           lambda argv, log: 63000 + len(self.started))


def case_070_the_fix_worktree_is_born_leased_to_its_job_and_its_resume_adopts_that_lease(expect):
    """Sections 4.1 and 9.1: `start_main` makes the fix's worktree born leased to its job (jobs.born_leased: a `job`
    lease of its id, minted before git creates the worktree and given as the lock's reason), so a second starter's take
    at the moment the worktree exists and the job has not started is refused; the job's start goes on under that very
    lease (jobs.take_lease: worktree_lease.own), and so does its resume after its runner died. On the code before, the
    worktree was created unlocked: the second starter took it, and the job's start was refused."""
    p = _plant()
    started, said, born, second = [], [], [], []
    real_add = train.add_worktree

    def add_then_take(branch, worktree, base, lease=None):
        real_add(branch, worktree, base, lease)
        born.append(wl.Lease.parse(wl.read_reason(worktree)))
        try:   # a second starter, at the moment the worktree exists and its job has not started
            second.append(wl.take(worktree, "job", "a-second-starter", "another job's start",
                                  wl.heartbeat_file(worktree, "a-second-starter"), coord_dir=p.c).id)
        except wl.LeaseHeld as exc:
            second.append(f"refused: {exc}")
    train.add_worktree = add_then_take
    try:
        _tick(p, started, said)
    finally:
        train.add_worktree = real_add
    job = jobs.get(p.c, p.jid)
    lease = born[0] if born else None
    expect.equal("the worktree is born leased to the job: a `job` lease of its id is its lock from its creation, and a "
                 "second starter's take then is refused, naming the job",
                 (lease is not None and (lease.kind, lease.holder),
                  [s.startswith("refused:") and p.jid in s for s in second]),
                 (("job", p.jid), [True]))
    expect.equal("the job starts under that very lease: its id on the job and in the lock, its heartbeat a file beside "
                 "the job's record",
                 (job is not None and jobs.started(job),
                  job is not None and lease is not None and job.lease == lease.id,
                  (wl.Lease.parse(wl.read_reason(p.worktree)) or lease).id == (lease.id if lease else None),
                  lease is not None and Path(lease.heartbeat["files"][0]).parent == jobs.jobs_dir(p.c)),
                 (True, True, True, True))
    later = T0.timestamp() + jobs.HEARTBEAT_MAX_S + 60
    got = jobs.recover(p.c, job, Resume(p.c), later, said.append, stands=lambda job: False) if job else None
    after = jobs.get(p.c, p.jid)
    journal = p.c / "landing" / "leases.jsonl"
    expect.equal("its runner died: the jobs step resumes it under the same lease, wherever it stands, and nothing is "
                 "taken over or journaled",
                 (got, after.resumes if after else None,
                  after is not None and lease is not None and after.lease == lease.id,
                  journal.is_file() and "lease-stolen" in journal.read_text(encoding="utf-8")),
                 ("resumed", 1, True, False))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
