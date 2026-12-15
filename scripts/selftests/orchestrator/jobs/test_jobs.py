#!/usr/bin/env python3
"""Cases of jobs.py (DESIGN-landing-pipeline.md section 8) and the replays of its recorded incidents
(`fixtures.INCIDENTS`): a group bound by its job's registration, never by its prompt;
a dead job resumed twice and then parked; the lane closing a tip past the report's head (the head read from the pushed
branch, the worktree a finished job names, a review-lane finisher's job holding the close until it ends); the
DECISION class (an enqueued answer, the lead field); a bounce while the driver observes; a RED gate at the lane's
close, whose finisher job the review lane starts and the lane bounds; the runner of a job whose exit is its result;
the processes of a start (a standing runner keeps its job alive, a runner ends its agent however its loop ends, an agent
that outlived its runner is ended before the one resume) and its claim (a job that ended meanwhile is not resumed, two
starters start one runner, one claimed start runs one runner).
Each replay fails on the code before the change (its control arm shows the old reading).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_jobs.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import json
import os
import subprocess
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import detached  # noqa: E402  (scripts/: the one liveness probe and the end of a process tree)
import gate_runs  # noqa: E402
import land_lane  # noqa: E402
import landing_driver  # noqa: E402
import lane_health  # noqa: E402
import next_unit  # noqa: E402
from pipeline import owner  # noqa: E402
from pipeline import job_step, quota  # noqa: E402  (the job step: who ended a start; the quota reading)
import progress  # noqa: E402
import queue_facts  # noqa: E402
import reports  # noqa: E402
import review_lane  # noqa: E402
import train_state  # noqa: E402  (the account lane's journal, where a job's events go)
from pipeline import worktree_lease as wl  # noqa: E402  (scripts/: a process's start time, process_heartbeat)

from fixtures import INCIDENTS  # noqa: E402
from pipeline import lane_import  # noqa: E402  (scripts/pipeline/: the fold's reading of a report)

NOW = 1_797_000_000.0
REPO = Path("repo")
#: A runner that is gone: no process has this pid (no Windows pid is odd, and it is over Linux's largest pid_max).
GONE = 2 ** 22 + 12345


def _sleeper(*marks: str) -> subprocess.Popen:
    """A Python that sleeps, its command line naming `marks` (a runner names its job: `jobs.py run <id>`), leading its own
    process group on POSIX as a runner's agent does (detached.kill_tree ends the group there)."""
    return subprocess.Popen([sys.executable, "-c", "import time; time.sleep(600)", *marks],
                            **({"start_new_session": True} if os.name != "nt" else {}))


def _end(procs: list[subprocess.Popen]) -> None:
    """The case's own processes ended, whatever the case did with them."""
    for p in procs:
        if p.poll() is None:
            detached.kill_tree(p.pid)
        p.wait()


def _incident(name: str) -> dict:
    return INCIDENTS[name]


def _no_job(names: list[str]) -> dict[str, str]:
    """next_unit.triage's reading of the job records where none is planted."""
    return {}


def _cdir(tag: str) -> Path:
    c = scratch_dir(f"jobs-{tag}-") / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    return c


# ── 8.1 and 8.2 ─────────────────────────────────────────────────────────────────────────────────────────────────────
def case_009_a_registration_is_one_step_under_the_record_s_lock(expect):
    """Section 8.1: `register` reads and creates under the record's lock, the lock `update` takes. A registration made
    while another writer holds that lock waits for it, then returns the record that writer wrote, as it stands. Read and
    created outside the lock, it returned at once with a record of its own, which the writer under the lock then
    replaced: two starters of one id each held a different record."""
    import threading  # noqa: PLC0415
    c = _cdir("register-locked")
    d = jobs.jobs_dir(c)
    d.mkdir(parents=True, exist_ok=True)
    got: list = []
    second = threading.Thread(target=lambda: got.append(
        jobs.register(c, subject="w9a", role="implementer", now=NOW + 60, job_id="w9a-implementer", why="second")))
    with coord.locked(d, "w9a-implementer.lock"):
        held = time.time()   # a lock's age is its file's time read on the clock this run is at (coord.LOCK_STALE_S)
        os.utime(d / "w9a-implementer.lock", (held, held))
        second.start()
        second.join(1.0)
        waited = second.is_alive() and not got
        first = jobs.save(c, jobs.Job("w9a-implementer", "w9a", "implementer", NOW, NOW, why="first"))
    second.join()
    expect.equal("a registration made while the record's lock is held waits for it, then returns the record written "
                 "under the lock; the record on disk is that one",
                 (waited, got[0].why, got[0].started, jobs.get(c, first.id).why), (True, "first", NOW, "first"))


def case_010_a_job_is_registered_once_and_alive_by_its_pid_and_its_last_act(expect):
    c = _cdir("record")
    j = jobs.register(c, subject="w9a", role="implementer", now=NOW, job_id="w9a-implementer")
    again = jobs.register(c, subject="w9a", role="implementer", now=NOW + 60, job_id="w9a-implementer")
    expect.equal("registering a job id twice is an ensure: the first record stands", again.started, NOW)
    expect("a fresh job with no pid is alive", jobs.alive(j, NOW + 60))
    expect("a job whose last act is past HEARTBEAT_MAX_S is dead", not jobs.alive(j, NOW + jobs.HEARTBEAT_MAX_S + 1))
    jobs.beat(c, j.id, NOW + jobs.HEARTBEAT_MAX_S, pid=4242)
    j = jobs.get(c, j.id)
    expect("a heartbeat keeps it alive while its runner's pid lives",
           jobs.alive(j, NOW + jobs.HEARTBEAT_MAX_S + 1, stands=lambda job: True))
    expect("a runner pid that is gone makes it dead at once", not jobs.alive(j, NOW + jobs.HEARTBEAT_MAX_S + 1,
                                                                               stands=lambda job: False))
    jobs.finish(c, j.id, "DONE", prose="merged main", worktree="E:/wt/other", branch="other")
    j = jobs.get(c, j.id)
    expect.equal("a result is an outcome, its prose and the worktree and branch it actually ran in",
                 (j.outcome, j.prose, j.worktree, j.branch, jobs.alive(j, NOW)), ("DONE", "merged main", "E:/wt/other", "other", False))
    expect("a role outside the vocabulary is refused", _raises(lambda: jobs.register(c, subject="x", role="poet")))


def _raises(fn) -> bool:
    try:
        fn()
    except ValueError:
        return True
    return False


@dataclasses.dataclass
class Recover:
    commits_since: list[str]
    started: list[str] = dataclasses.field(default_factory=list)
    parked: list[str] = dataclasses.field(default_factory=list)

    def commits(self, worktree, since):
        return self.commits_since

    def clean(self, worktree):
        return True

    def start(self, job, preamble):
        self.started.append(preamble)
        return 5000 + len(self.started)

    def park(self, job, why):
        self.parked.append(why)


def case_020_a_dead_job_is_resumed_at_the_commits_since_its_start_then_parked(expect):
    """Section 8.2's rule over a job that carries its agent's command: dead with no result, it is resumed within the
    step that sees it dead, at the commits since its start head (here a merge of main, the commit conflict finishers
    000781 and 000782 left when they died), then parked after RESUME_MAX. The planted job stands for any job the lane
    starts; the review lane's own conflict finisher is a run of that lane, which its own rule recovers (section 8.2)."""
    c = _cdir("recover")
    j = jobs.register(c, subject="w1a-branch", role="conflict", now=NOW, worktree="E:/wt/w1a", head="0ld",
                      job_id="000781-conflict", pid=777)
    j.argv = ["claude", "-p"]
    jobs.save(c, j)
    fx, said = Recover(["9f9f9f Merge origin/main into w1a-branch"]), []
    gone = NOW + jobs.HEARTBEAT_MAX_S + 1
    expect.equal("dead with no outcome: resumed", jobs.recover(c, jobs.get(c, j.id), fx, gone, said.append), "resumed")
    expect("the preamble names the dead agent's merge commit and says continue from here",
           "9f9f9f Merge origin/main" in fx.started[0] and "Continue from here" in fx.started[0])
    expect.equal("an alive resumed job is left alone", jobs.recover(c, jobs.get(c, j.id), fx, gone + 1, said.append,
                                                                  stands=lambda job: True), "alive")
    later = gone + 2 * jobs.HEARTBEAT_MAX_S
    expect.equal("dead again: the second resume", jobs.recover(c, jobs.get(c, j.id), fx, later, said.append), "resumed")
    expect.equal("dead after RESUME_MAX resumes: PARKED with its logs, the subject told",
                 (jobs.recover(c, jobs.get(c, j.id), fx, later + 2 * jobs.HEARTBEAT_MAX_S, said.append),
                  jobs.get(c, j.id).outcome, len(fx.parked)), ("parked", "PARKED", 1))


# ── replay 1: a group bound by registration ─────────────────────────────────────────────────────────────────────────
def _plant_wave(c: Path, inc: dict, now: float, pdir: Path) -> None:
    at = now - inc["dispatched_min_ago"] * 60
    groups = [{"wave": inc["wave"], "letter": L.upper(), "slug": f"w{inc['wave']}{L}", "notes": notes, "files": [],
               "members": {}, "at": at + i / 1000, "lane": "operator"} for i, (L, notes) in enumerate(inc["groups"].items())]
    coord.write_json(c / coord.DISPATCH_LEDGER, {"groups": groups})
    for L in inc["groups"]:
        d = c / "scratch" / Path(inc["scratch"].format(letter=L))
        d.mkdir(parents=True, exist_ok=True)
        f = d / "STATUS.md"
        f.write_text("x", encoding="utf-8", newline="\n")
        acted = now - inc["acted_min_ago"] * 60
        os.utime(f, (acted, acted))
        os.utime(d, (acted, acted))
        t = pdir / "s1" / "subagents" / "workflows" / "run1" / f"agent-{L}.jsonl"
        t.parent.mkdir(parents=True, exist_ok=True)
        t.write_text(json.dumps({"prompt": inc["prompt_first_line"].replace("{LETTER}", L.upper())}) + "\n",
                     encoding="utf-8", newline="\n")
        os.utime(t, (acted, acted))


def case_030_replay_a_hand_dispatch_whose_prompts_name_no_spec_is_running_not_started(expect):
    inc = _incident("hand-dispatch-no-spec-20261212")
    now = time.time()
    work = scratch_dir("jobs-work-")
    for registered in (False, True):
        c = _cdir(f"reg-{registered}")
        pdir = c.parent / "projects"
        _plant_wave(c, inc, now, pdir)
        if registered:
            for L in inc["groups"]:
                jobs.register(c, subject=f"w{inc['wave']}{L}", role="implementer", now=now - inc["dispatched_min_ago"] * 60,
                              scratch=str(c / "scratch" / Path(inc["scratch"].format(letter=L))),
                              job_id=f"w{inc['wave']}{L}-implementer")
        p = progress.progress(c, now - 3 * 3600, now, work_dir=work, agent_dirs=[pdir])
        g = p["groups"]
        if not registered:
            expect.equal("CONTROL: with no job registered the old reading holds: every group NOT STARTED (the 12:34 mail)",
                         g["not_started"], inc["without_registration"]["not_started"])
            continue
        exp = inc["expect"]
        expect.equal("each group's job binds its acts by registration: all RUNNING, none NOT STARTED or ENDED",
                     (g["running"], g["not_started"], g["ended"]), (exp["running"], exp["not_started"], exp["ended"]))
        expect.equal("no 'release it' mail is posted", progress.post_unstarted(c, p, "ref", now), exp["posted"])


# ── replay 2: the lane closes the tip and writes the head ───────────────────────────────────────────────────────────
class World:
    """close_tip's planted world: origin's heads, worktree heads, gate records, and what the lane did."""

    def __init__(self, origin: dict, wt_head: dict, gates: dict, live: str | None = None, clean: bool = True):
        self.origin, self.wt_head, self.gates, self._live, self._clean = origin, wt_head, gates, live, clean
        self.ff, self.published, self.launched, self.finishers, self.written = [], [], [], [], []
        self.ancestry: set[tuple[str, str]] = set()

    def live(self, s):
        return self._live

    def clean(self, wt):
        return self._clean

    def pushed(self, branch):
        return self.origin.get(branch)

    def ancestor(self, older, newer):
        return (older, newer) in self.ancestry

    def fast_forward(self, wt, sha):
        self.ff.append((wt, sha))
        self.wt_head[wt] = sha
        return None

    def publish(self, wt, branch, tip):
        self.published.append((branch, tip))
        self.origin[branch] = tip
        return None

    def gate(self, wt, tip):
        return tuple(self.gates.get(tip, ("NONE", "no gate run")))

    def launch_gate(self, wt):
        self.launched.append(wt)
        return 9000

    def commits(self, wt, since, tip):
        return [f"{tip} the finisher's commit"]

    def write(self, s, tip, line, commits, prose, status):
        self.written.append((s.branch, tip))
        moved = s.report_branch and s.report_branch != s.branch
        reports.write_lane_head(Path(s.report), tip, s.report_head, line, commits, prose,
                                branch=s.branch if moved else None, worktree=s.worktree if moved else None, status=status)

    def finisher(self, s, tip, line):
        self.finishers.append((s.branch, tip))
        return f"finisher job red-{s.branch}-{tip} registered with them"

    def prose(self, s):
        return "merged main; no conflict"

    def landed(self, wt, tip):
        return None


def _world(**kw) -> World:
    return World(**kw)


def _report(c: Path, name: str, branch: str, head: str, worktree: str, status: str = "DONE") -> Path:
    p = c / "scratch" / "reports" / name
    p.write_text(f"{status}\n**Review:** CLEAN cobol-reviewer {head[:10]}\n# {name}\n**Status:** {status} · **branch:** "
                 f"`{branch}` · **worktree:** `{worktree}` · **HEAD:** `{head}` · **account:** `mythos`\n\n## Rule\nx\n",
                 encoding="utf-8", newline="\n")
    return p


def case_040_replay_a_finisher_that_pushed_from_its_own_worktree_is_closed_at_the_pushed_head(expect):
    inc = _incident("finisher-pushed-elsewhere-20261213")["pushed"]
    c = _cdir("pushed")
    wt = str(c.parent / "wt" / inc["branch"])
    rep = _report(c, inc["report"], inc["branch"], inc["old_head"], wt)
    w = _world(origin={inc["branch"]: inc["pushed_head"]}, wt_head={wt: inc["old_head"]},
               gates={inc["pushed_head"]: tuple(inc["gate"])})
    w.ancestry.add((inc["old_head"], inc["pushed_head"]))
    row = {"name": inc["branch"], "state": "WAITING TO LAND", "tip": inc["old_head"], "worktree": wt, "report": str(rep),
           "report_head": inc["old_head"], "finished": True, "foreign": False}
    subjects = jobs.subjects([row], [], lambda wtp: w.wt_head.get(wtp))
    expect.equal("CONTROL: the survey's own reading sees the worktree at the report's head: nothing past it",
                 subjects[0].tip, subjects[0].report_head)
    got = jobs.close_tip(subjects[0], w)
    exp = inc["expect"]
    expect.equal("the lane reads the pushed branch, fast-forwards its worktree and closes at the pushed head",
                 (got.state, got.tip, bool(w.ff), len(w.launched)), (exp["state"], exp["head"], exp["fast_forwarded"], exp["launched"]))
    parsed = reports.parse_report(rep)
    expect.equal("the report now reads DONE at the pushed head (the lane's line wins over the agent's HEAD field)",
                 (parsed.status, parsed.head), ("DONE", exp["head"]))
    text = rep.read_text(encoding="utf-8")
    expect("the commits since the old head and the finisher's prose are written by the lane",
           f"## Commits since {inc['old_head'][:12]}" in text and "## Finisher" in text and "merged main" in text)
    again = jobs.close_tip(jobs.Subject(inc["branch"], wt, str(rep), parsed.head, w.wt_head[wt]), w)
    expect.equal("an ensure: the next tick finds the head written and does nothing", (again.state, len(w.written)), ("NOTHING", 1))


def case_050_replay_a_finisher_that_cut_a_new_branch_is_closed_in_the_worktree_its_job_names(expect):
    inc = _incident("finisher-pushed-elsewhere-20261213")["new_branch"]
    c = _cdir("newbranch")
    pred_wt = str(c.parent / "worktrees" / "pred")
    new_wt = str(c.parent / "worktrees" / inc["worktree"])
    rep = _report(c, inc["report"], inc["predecessor"], inc["old_head"], pred_wt)
    jobs.register(c, subject=inc["predecessor"], role="findings", now=NOW, worktree=pred_wt, head=inc["old_head"],
                  job_id="w20262482a-finisher")
    jobs.finish(c, "w20262482a-finisher", "DONE", prose="merged origin/main; accept: {from: 2023}", worktree=new_wt,
                branch=inc["branch"])
    w = _world(origin={inc["branch"]: inc["head"]}, wt_head={pred_wt: inc["old_head"], new_wt: inc["head"]},
               gates={inc["head"]: tuple(inc["gate"])})
    row = {"name": inc["predecessor"], "state": "WAITING TO LAND", "tip": inc["old_head"], "worktree": pred_wt,
           "report": str(rep), "report_head": inc["old_head"], "finished": True, "foreign": False}
    subs = jobs.subjects([row], jobs.load(c), lambda wtp: w.wt_head.get(wtp))
    expect.equal("the subject is read in the worktree and on the branch the finished job names",
                 [(s.branch, s.worktree, s.tip) for s in subs], [(inc["branch"], new_wt, inc["head"])])
    got = jobs.close_tip(subs[0], w)
    parsed = reports.parse_report(rep)
    exp = inc["expect"]
    expect.equal("closed: the report names the new branch, its worktree and its head",
                 (got.state, parsed.branch, parsed.head, inc["worktree"] in (parsed.worktree or "")),
                 (exp["state"], exp["branch"], exp["head"], True))


def case_060_close_tip_waits_for_a_live_job_gates_an_ungated_tip_and_sends_a_red_one_to_a_finisher(expect):
    s = jobs.Subject("b", "wt", "r.md", "0ld", "n3w", past_head=True)
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={}, live="job x (conflict) is alive")
    expect.equal("a live job holds the close (8.3 step 1)", jobs.close_tip(s, w).state, "WAIT")
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={}, clean=False)
    expect.equal("a dirty tree holds it (step 2)", jobs.close_tip(s, w).state, "WAIT")
    w = _world(origin={"b": "0ld"}, wt_head={"wt": "n3w"}, gates={})
    got = jobs.close_tip(s, w)
    expect.equal("an unpublished tip is published, and a tip no GREEN gate covers is gated by the lane (step 3)",
                 (got.state, w.published, w.launched), ("GATING", [("b", "n3w")], ["wt"]))
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={"n3w": ("RUNNING", "gate lock held")})
    expect.equal("a gate running is waited for, never launched twice", (jobs.close_tip(s, w).state, w.launched), ("GATING", []))
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={"n3w": ("RED", "run 7: RED")})
    red = jobs.close_tip(s, w)
    expect.equal("a RED gate asks the finisher effect, writes nothing, and its line says what the effect did with "
                 "the reds", (red.state, w.finishers, w.written, red.why),
                 ("FINISHER", [("b", "n3w")], [], "the gate of n3w is RED (run 7: RED): finisher job red-b-n3w registered "
                                                  "with them"))
    covered = jobs.Subject("b", "wt", "r.md", "0ld", "n3w", past_head=False)
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={"n3w": ("GREEN", "run 8: GREEN")})
    expect.equal("a tip past the head only by mechanical commits (a merge of main, a DEVLOG stamp) is covered: nothing",
                 (jobs.close_tip(covered, w).state, w.written), ("NOTHING", []))


def case_065_replay_a_review_lane_finisher_running_on_the_branch_holds_the_close_until_its_run_ends(expect):
    """Section 8.3: the close waits for a job with no result on the branch, the review lane's agents included (each
    is a job, section 8.1). The recorded bounce finisher (fixtures) had committed its fix, its tree clean, while its agent
    went on: the close must wait, naming the job, and go on once the job has ended. `live` is the real one
    (`RealClose.live` over the planted job record and a worktree with no gate or lock); the other effects are planted,
    so nothing is pushed or gated for real."""
    inc = _incident("finisher-running-at-the-close-20261213T161333Z")
    c = _cdir("running")
    run = inc["run"]
    wt = ScratchRepo.init(c.parent / "wt" / run["branch"]).path   # a worktree no gate or lock holds
    job = jobs.register(c, subject=run["branch"], role=review_lane.JOB_ROLE[run["kind"]], job_id=run["id"],
                        now=dt.datetime.fromisoformat(run["started"]).timestamp(), worktree=str(wt),
                        branch=run["branch"], head=inc["report_head"], pid=run["pid"],
                        argv=["claude", "-p", "--agent", review_lane.ROLE[run["kind"]]], ends_at_exit=True)
    s = jobs.Subject(run["branch"], str(wt), "r.md", inc["report_head"], inc["tip"], past_head=True)

    class Real(World):
        def live(self, subject):
            return jobs.RealClose(c, Path("repo"), lambda line: None, NOW).live(subject)
    w = Real(origin={s.branch: inc["report_head"]}, wt_head={str(wt): inc["tip"]}, gates={})
    got = jobs.close_tip(s, w)
    exp = inc["expect"]
    expect.equal("the finisher's job has no result: the close WAITS, naming the job and its role, and publishes and "
                 "gates nothing", (got.state, run["id"] in got.why and "(bounce)" in got.why, w.published,
                                   w.launched), (exp["running"], True, [], []))
    elsewhere = jobs.Subject("b1-merged", str(wt), "r.md", inc["report_head"], inc["tip"], past_head=True)
    expect.equal("a job in the subject's worktree holds it under another branch name too",
                 jobs.close_tip(elsewhere, Real(origin={}, wt_head={}, gates={})).state, "WAIT")
    ended = inc["ended"]
    jobs.end_start(c, job.id, rc=ended["rc"], end_head=ended["end_head"],
                   now=dt.datetime.fromisoformat(ended["ended"]).timestamp())
    w = Real(origin={s.branch: inc["report_head"]}, wt_head={str(wt): inc["tip"]}, gates={})
    got = jobs.close_tip(s, w)
    expect.equal("the job ended (its runner recorded the end of its start): the close goes on (the tip published and "
                 "gated by the lane)", (jobs.get(c, job.id).outcome, got.state, w.published, w.launched),
                 (jobs.ENDED, exp["ended"], [(s.branch, inc["tip"])], [str(wt)]))


# ── replay 3: the DECISION class ────────────────────────────────────────────────────────────────────────────────────
#: The carriers of a part (DESIGN-landing-pipeline.md section 7.4), whoever they are, each with the why the survey's row
#: of the part reads (prune_worktrees.contained): a hand integration, and a branch a report names.
CARRIERS = (("integration-all", "contained in integration-all (a hand integration, DECISION), which lands it; idle 3.0 h"),
            ("w1b-succ", "contained in w1b-succ (WAITING FOR REVIEW), which lands it; idle 3.0 h"))
#: The part: its report's head, and its tip past it.
PART = {"branch": "w1a-part", "head": "0c0c0c0c0c0c", "tip": "1d1d1d1d1d1d"}


def _part_row(c: Path, wt: str, carrier: str = "", why: str = "", state: str = "") -> dict:
    """The part's survey row, the fields the close reads (land_lane.row_dicts), its DONE report written under `c`:
    carried by `carrier` (IN FLIGHT, the carrier's `why`), or with no carrier as the survey reads it on its own: LANDED
    (`state`: its content on main, no commit past its head), else DECISION (its tip past its report's head, which the
    landing lane closes)."""
    rep = _report(c, "w1a-PB1-report.md", PART["branch"], PART["head"], wt)
    own = "LANDED" if state == "LANDED" else "DECISION"
    return {"name": PART["branch"], "state": "IN FLIGHT" if carrier else own, "carrier": carrier,
            "why": why or ("MERGED: its content is on main" if own == "LANDED" else
                           "w1a-PB1-report.md: DONE, but 1 commit since the report's HEAD: the landing lane gates the tip"),
            "tip": PART["tip"], "worktree": wt, "report": str(rep), "report_head": PART["head"], "finished": True,
            "past_head": own != "LANDED", "foreign": False, "abandoned": None}


def _done_part(tag: str) -> tuple[Path, str, str, World]:
    """A part whose finisher job returned DONE in its own worktree, a GREEN gate record at its tip -> (its coordination
    directory, its worktree, the job's id, the close's world)."""
    c = _cdir(tag)
    wt = str(c.parent / "wt" / PART["branch"])
    jid = f"{PART['branch']}-main"
    jobs.register(c, subject=PART["branch"], role="main", now=NOW, worktree=wt, head=PART["head"], job_id=jid)
    jobs.finish(c, jid, "DONE", prose="merged main; the red case answered")
    return c, wt, jid, _world(origin={PART["branch"]: PART["tip"]}, wt_head={wt: PART["tip"]},
                              gates={PART["tip"]: ("GREEN", "run 9: GREEN")})


def case_066_a_part_a_carrier_carries_is_no_subject_of_the_close_whoever_the_carrier_is(expect):
    """DESIGN-landing-pipeline.md sections 7.4 and 8.3: a row the survey reads carried (IN FLIGHT, its `carrier` named: a
    hand integration, or a branch a report names) is its carrier's, so the jobs step's close (`close_step`) makes no
    subject of it: its tip past its report's head is not published, no gate starts and no head line is written, and the
    tick says so once, with the row's own why. CONTROL: the same part as the survey reads it with no carrier is closed
    as before, the lane gating its tip."""
    for carrier, why in CARRIERS:
        c = _cdir("carried")
        wt = str(c.parent / "wt" / PART["branch"])
        w = _world(origin={PART["branch"]: PART["tip"]}, wt_head={wt: PART["tip"]}, gates={})
        said: list[str] = []
        jobs.close_step(c, [_part_row(c, wt, carrier, why)], w, w.wt_head.get, NOW, said.append)
        expect.equal(f"carried by {carrier}: nothing published, no gate started, no head line, and one line, the row's "
                     "own why", (w.published, w.launched, w.written, said),
                     ([], [], [], [f"jobs: {PART['branch']}: no close while its carrier carries it: {why}"]))
    c = _cdir("carried-control")
    wt = str(c.parent / "wt" / PART["branch"])
    w = _world(origin={PART["branch"]: PART["tip"]}, wt_head={wt: PART["tip"]}, gates={})
    said = []
    jobs.close_step(c, [_part_row(c, wt)], w, w.wt_head.get, NOW, said.append)
    expect.equal("CONTROL, carried by nothing: the lane gates the tip past the report's head",
                 (w.launched, [s.split(": ")[2] for s in said]), ([wt], ["close_tip GATING"]))


def case_067_a_done_job_of_a_carried_part_waits_for_its_carrier_then_closes_landed_or_as_before(expect):
    """DESIGN-landing-pipeline.md sections 7.4 and 8.3: the DONE of a carried part's job stays as it is while the carrier
    carries it: not closed, nothing published, gated or written. Once the carrier's content is on main the survey reads
    the part LANDED, and the close marks the DONE closed as landed at the part's tip, once, with nothing published,
    gated or written. Once the carrier is abandoned the survey reads the part on its own, and the close goes on as
    before: the tip, gated GREEN, is written DONE and the job closed at it."""
    for carrier, why in CARRIERS:
        for end in ("landed", "abandoned"):
            c, wt, jid, w = _done_part(f"carried-done-{end}")
            said: list[str] = []
            jobs.close_step(c, [_part_row(c, wt, carrier, why)], w, w.wt_head.get, NOW, said.append)
            expect.equal(f"carried by {carrier}: the DONE is not closed, and nothing is published, gated or written",
                         (jobs.get(c, jid).closed, w.published, w.launched, w.written, len(said)), (None, [], [], [], 1))
            own = _part_row(c, wt, state="LANDED" if end == "landed" else "")
            jobs.close_step(c, [own], w, w.wt_head.get, NOW, said.append)
            if end == "landed":
                jobs.close_step(c, [own], w, w.wt_head.get, NOW, said.append)
                expect.equal(f"{carrier} landed: the part reads LANDED and its DONE is closed as landed at its tip, once, "
                             "with nothing published, gated or written",
                             (jobs.get(c, jid).closed, w.published, w.launched, w.written,
                              [s.split(": ")[2] for s in said[1:]]),
                             (PART["tip"], [], [], [], ["close_tip CLOSED"]))
                expect("its line says the branch is LANDED and nothing was gated or written",
                       "the branch is LANDED" in said[-1] and "nothing published, gated or written" in said[-1], said)
            else:
                parsed = reports.parse_report(Path(own["report"]))
                expect.equal(f"{carrier} abandoned: the close goes on as before: the tip gated GREEN is written DONE at "
                             "its head and the job closed at it", (jobs.get(c, jid).closed, w.written, parsed.status,
                                                                    parsed.head, w.launched),
                             (PART["tip"], [(PART["branch"], PART["tip"])], "DONE", PART["tip"], []))


def case_070_replay_a_decide_unit_s_enqueued_notes_pull_request_is_its_answer(expect):
    inc = _incident("decision-class-20261212")
    unit, pr, row = inc["decide_unit"], inc["notes_pr"], inc["row"]
    rows = [{"name": row["name"], "state": "DECISION", "tip": row["tip"], "finisher": False, "parked": True}]
    history = [unit]
    open_rec = [{"branch": pr["branch"], "pr": pr["pr"], "enqueued": pr["enqueued"], "merged": None}]
    answered = next_unit.answered_keys(history)
    old = next_unit.triage(rows, answered, lambda names: {}, jobs_have=_no_job)
    expect.equal("CONTROL: with no reading of the enqueued answer the row is held for the operator (the false question)",
                 old.answered, [f"{row['name']}@{row['tip']}"])
    t = next_unit.triage(rows, answered, lambda names: {}, next_unit.pending_keys(history, open_rec),
                         jobs_have=_no_job)
    expect.equal("the enqueued, unmerged notes pull request is the unit's answer: PENDING, neither held nor asked again",
                 (t.pending, t.answered, t.decide), ([f"{row['name']}@{row['tip']}"], [], []))
    merged = [{**open_rec[0], "merged": pr["merged_at"]}]
    expect.equal("once it merged, a row still DECISION is a failed answer again (held)",
                 next_unit.triage(rows, answered, lambda names: {}, next_unit.pending_keys(history, merged),
                                     jobs_have=_no_job).answered,
                 [f"{row['name']}@{row['tip']}"])


def case_080_replay_the_lead_field_wins_over_the_report_s_file_name(expect):
    inc = _incident("decision-class-20261212")["superseded"]
    c = _cdir("lead")
    d = c / "scratch" / "reports"
    (d / inc["report"]).write_text(f"DONE\n# follow-up\n**Status:** DONE · **branch:** `pb6321-resite-anchors` · "
                                   f"**Lead:** {inc['lead_field']} · **HEAD:** `3f36de96ff6c`\n\n## x\n", encoding="utf-8",
                                   newline="\n")
    idx = reports.report_index(d, lambda n: n == inc["landed"])
    expect.equal("the header's lead note is the report's lead, so a landed note in the file name supersedes nothing",
                 (idx[0].lead, idx[0].lead_terminal), (inc["lead_field"], False))
    (d / inc["report"]).write_text("DONE\n# follow-up\n**Status:** DONE · **branch:** `pb6321-resite-anchors` · "
                                   "**HEAD:** `3f36de96ff6c`\n\n## x\n", encoding="utf-8", newline="\n")
    expect.equal("CONTROL: with no lead field the file name's landed note reads superseded",
                 reports.report_index(d, lambda n: n == inc["landed"])[0].lead_terminal, True)


# ── replay 4: a bounce while the driver observes ────────────────────────────────────────────────────────────────────
def _pr(inc: dict, read: dict) -> queue_facts.PullRequest:
    return queue_facts.PullRequest(inc["pr"], f"https://example/pull/{inc['pr']}", inc["head"], read["in_queue"],
                                   removed=read["removed"], repo="o/r")


def case_090_replay_a_bounce_while_the_loop_is_stopped_is_journaled_and_printed(expect):
    inc = _incident("bounce-while-stopped-20261213")
    c = _cdir("bounce")
    (c / "STOP").write_text("x", encoding="utf-8", newline="\n")
    plan = landing_driver.plan_lane(c, Path("repo"), "mythos", lambda lane: (None, "planted"), None,
                                    lambda *a: "go", lambda *a: "")
    mode = (plan.mode, plan.why)
    steps = landing_driver.cycle_steps(c, Path("repo"), [], plan.review, plan.why)
    expect.equal("under the loop's STOP (no supervisor has recorded its lane: it addresses every lane) the lane OBSERVES: "
                 "its steps are the landing tick with --observe alone (no review step, which only starts agents)",
                 (mode[0], [n for n, _ in steps], "--observe" in steps[0][1]), (landing_driver.OBSERVE, ["land"], True))
    started, trains, jobs_ran = [], [], []
    for read in inc["reads"]:
        now = dt.datetime.fromisoformat(read["at"])
        land_lane.tick(c, Path("repo"), survey=lambda repo, cd, r=read: ([], [], {inc["branch"]: _pr(inc, r)}),
                       start=lambda argv, log: started.append(argv) or 1, alive=lambda a: False,
                       trains=lambda *a: trains.append(a), jobs_step=lambda *a: jobs_ran.append(a), now=now,
                       say=lambda s: None, observe=mode[1])
    evs = land_lane.landing_events(land_lane.landing_journal(c, inc["branch"]))
    exp = inc["expect"]
    expect.equal("each removal GitHub reports is journaled once as `bounced`, and `cleared` when it is queued again",
                 [e["event"] for e in evs], exp["events"])
    expect.equal("the two removals are recorded with GitHub's own words", [e.get("removed") for e in evs if e["event"] == "bounced"],
                 [inc["reads"][0]["removed"], inc["reads"][2]["removed"]])
    expect.equal("OBSERVE starts nothing: no landing, no train step, no jobs step", (started, trains, jobs_ran), ([], [], []))
    end = dt.datetime.fromisoformat(inc["reads"][-1]["at"]).timestamp()
    bounces = lane_health.open_bounces(c, end + 600)
    expect.equal("lane_health names the open bounce with its age", [(b, n, round(m)) for b, n, m in bounces],
                 [(inc["branch"], inc["pr"], 15)])
    (c / "train-lane" / "mythos" / "trains").mkdir(parents=True)
    line = lane_health.lines(c, end + 600, coord.rules()["lane_health"])[0]
    expect("the health line carries it with ⛔", line.startswith("⛔") and f"bounce open: {inc['branch']} #{inc['pr']} 15 min" in line,
           line)


def case_100_observe_reaches_no_effect_that_starts_a_process(expect):
    """Sections 9.2 and 9.4's self-test: a lane in OBSERVE runs only the observing tick, and that tick starts no
    process (no landing runner, no train step, no jobs step), with a candidate WAITING TO LAND and no stop file."""
    c = _cdir("observe")
    acct = lambda lane: (landing_driver.account.by_name("account1"), "")  # noqa: E731  (the planted lane's account)
    over = landing_driver.plan_lane(c, Path("repo"), "mythos", acct, None,
                                    lambda *a: quota.QuotaRead("hold-day"), lambda *a: "")
    unchecked = landing_driver.plan_lane(c, Path("repo"), "mythos", acct, None, lambda *a: quota.QuotaRead("go"),
                                         lambda *a: "gh is not signed in")
    expect.equal("a lane above its quota line, and one the driver cannot act as, both observe, each saying why",
                 [(p.mode, p.cause) for p in (over, unchecked)],
                 [(landing_driver.OBSERVE, landing_driver.QUOTA), (landing_driver.OBSERVE, landing_driver.ACCOUNT)])
    started, trains, jobs_ran = [], [], []
    rows = [{"name": "b", "state": "WAITING TO LAND", "tip": "t", "worktree": str(c), "why": "", "lead": None}]
    land_lane.tick(c, Path("repo"), survey=lambda repo, cd: (rows, ["b"], None),
                   start=lambda argv, log: started.append(argv) or 1, alive=lambda a: False,
                   trains=lambda *a: trains.append(a), jobs_step=lambda *a: jobs_ran.append(a), say=lambda s: None,
                   observe=over.why)
    expect.equal("the observing tick starts no landing, no train step and no jobs step", (started, trains, jobs_ran), ([], [], []))
    land_lane.tick(c, Path("repo"), survey=lambda repo, cd: (rows, ["b"], None),
                   start=lambda argv, log: started.append(argv) or 1, alive=lambda a: False,
                   trains=lambda *a: trains.append(a), jobs_step=lambda *a: jobs_ran.append(a), say=lambda s: None,
                   wait_free=lambda rc, wt: (True, ""))
    expect.equal("CONTROL: the same tick acting starts the landing, the train step and the jobs step",
                 (len(started), len(trains), len(jobs_ran)), (1, 1, 1))


# ── 8.3: a RED gate at the lane's close ─────────────────────────────────────────────────────────────────────────────
#: The branch whose tip the lane gated to close it, and the tips its finishers pushed.
RED = {"branch": "w7r-branch", "head": "0d0d0d0d0d0d", "tips": ("a7a7a7a7a7a7a7a7", "b7b7b7b7b7b7b7b7", "c7c7c7c7c7c7c7c7")}


def _red_world(tag: str) -> tuple[Path, Path, Path]:
    """A coordination directory, and a worktree whose run store holds one gate run that ended RED: its log and a trx
    with the failed case N.T.Fail -> (cdir, worktree, run)."""
    c = _cdir(tag)
    wt = scratch_dir(f"jobs-{tag}-wt-")
    run = wt / gate_runs.RUN_ROOT / "000007-20261213T093000Z"
    run.mkdir(parents=True)
    (run / gate_runs.LOG_FILE).write_text("=== GATE: RED\n", encoding="utf-8", newline="\n")
    ns = "http://microsoft.com/schemas/VisualStudio/TeamTest/2010"
    (run / "Unit.trx").write_text(f'<TestRun xmlns="{ns}"><TestDefinitions><UnitTest id="1" name="N.T.Pass"/><UnitTest '
                                  f'id="2" name="N.T.Fail"/></TestDefinitions><Results><UnitTestResult testId="1" '
                                  f'outcome="Passed"/><UnitTestResult testId="2" outcome="Failed"/></Results></TestRun>',
                                  encoding="utf-8", newline="\n")
    return c, wt, run


def _red_subject(c: Path, wt: Path, tip: str) -> jobs.Subject:
    return jobs.Subject(RED["branch"], str(wt), str(c / "scratch" / "reports" / "w7r-PB2-report.md"), RED["head"], tip,
                        past_head=True)


def case_110_a_red_gate_at_the_close_is_a_finisher_job_the_review_lane_starts_and_the_lane_bounds(expect):
    c, wt, run = _red_world("red-gate")
    tip = RED["tips"][0]
    said: list[str] = []
    jobs.RealClose(c, REPO, said.append).finisher(_red_subject(c, wt, tip), tip, f"run {run.name}: RED")
    mine = [j for j in jobs.load(c) if j.subject == RED["branch"]]
    brief = Path(mine[0].brief).read_text(encoding="utf-8") if mine and mine[0].brief else ""
    expect.equal("a RED gate at the lane's close registers ONE finisher job carrying the agent's command and, as its "
                 "brief, the lane's record of the red gate: its run's log and its red cases",
                 [(j.role, bool(j.argv), "- N.T.Fail" in brief, str(run / gate_runs.LOG_FILE) in brief) for j in mine],
                 [("red-gate", True, True, True)])
    rows = [{"name": RED["branch"], "foreign": False, "state": "DECISION"}]
    c2, wt2, _ = _red_world("red-gate-control")
    old = jobs.register(c2, subject=RED["branch"], role="findings", worktree=str(wt2), branch=RED["branch"], head=tip,
                        job_id=f"red-{RED['branch']}-{tip[:12]}", why="the lane's gate is RED")
    later = old.started + jobs.HEARTBEAT_MAX_S + 1
    expect.equal("CONTROL, the registration the code before made (a findings job with no command and no brief): no "
                 "lane starts it and no recovery resumes it, so the branch waits for an agent nobody runs",
                 (review_lane.due_starts(rows, jobs.load(c2), owner.mine(c2), dt.datetime.fromtimestamp(later, dt.timezone.utc)),
                  jobs.recover(c2, old, Recover([]), later, said.append)), ([], "unstarted"))
    job = mine[0]
    at = lambda s: dt.datetime.fromtimestamp(job.started + s, dt.timezone.utc)  # noqa: E731
    expect.equal("the review lane's START takes it once DUE_GRACE_S passes, never before: its registrar had the grace "
                 "to start it", ([j.id for _, j in review_lane.due_starts(rows, mine, owner.mine(c), at(jobs.DUE_GRACE_S - 5))],
                                 [j.id for _, j in review_lane.due_starts(rows, mine, owner.mine(c), at(jobs.DUE_GRACE_S + 5))]),
                 ([], [job.id]))
    expect.equal("... and the start runs the agent on the brief, once: an ENSURE",
                 (jobs.start_registered(c, job.id, said.append, spawn=lambda argv, log: 4242),
                  jobs.start_registered(c, job.id, said.append, spawn=lambda argv, log: 4243), jobs.get(c, job.id).pid),
                 (0, 0, 4242))
    jobs.finish(c, job.id, "DONE", prose="the finisher's fix")
    line = jobs.RealClose(c, REPO, said.append).finisher(_red_subject(c, wt, tip), tip, f"run {run.name}: RED")
    expect.equal("its DONE at a tip whose gate is still RED parks the branch (ended short: the `decide` unit's), "
                 "registers no second job at that tip, and the close's words say so",
                 (jobs.get(c, job.id).outcome, getattr(jobs.ended_short(RED["branch"], jobs.load(c)), "id", None),
                  len(jobs.load(c)), f"{job.id} PARKED" in str(line), "the branch is parked" in str(line)),
                 ("PARKED", job.id, 1, True, True))
    c3, wt3, run3 = _red_world("red-gate-bound")
    fx = jobs.RealClose(c3, REPO, said.append)
    for t in RED["tips"]:   # each finisher pushes a new tip, and the gate of each is RED
        fx.finisher(_red_subject(c3, wt3, t), t, f"run {run3.name}: RED")
        for j in jobs.load(c3):
            if j.outcome is None:
                jobs.finish(c3, j.id, "DONE", prose=f"fixed at {t}")
    ended = [(j.head, j.outcome) for j in jobs.load(c3)]
    expect.equal("a new tip's RED gate gets a new job until RED_GATE_MAX are open; the next RED parks the newest",
                 ended, [(RED["tips"][0], "DONE"), (RED["tips"][1], "PARKED")])


class _Resume(jobs.RealRecover):
    """The jobs step's recovery effects with the worktree's git answers planted: its start is the real one (`launch`)."""

    def commits(self, worktree, since):
        return []

    def clean(self, worktree):
        return True


def case_112_replay_the_review_lane_starts_a_red_gate_s_finisher_then_the_close_waits_then_the_lane_resumes_it(expect):
    """Replays review train-20261213T182238Z: the START itself, beyond the registration. The review lane's tick
    starts the registered job: the runner (`jobs.py run`) on a prompt that is the job's brief (the reds and the gate's
    log), the job carrying the finisher's command and the checkout it runs in. While the runner stands (a Python whose
    command line names the job, as `jobs.py run <id>` does) the next tick starts nothing and the close waits; dead with
    no result, the jobs step's recovery starts it again, on the lane's preamble above the same brief."""
    import prune_worktrees as pw  # noqa: PLC0415  (scripts/: the survey's row, as the landing lane writes it)
    c, wt, run = _red_world("red-start")
    ScratchRepo.init(wt)   # a worktree, so the close's real `live` reads its gate lock: no gate holds it
    tip, said, started, runners = RED["tips"][0], [], [], []
    s = _red_subject(c, wt, tip)
    fx = jobs.RealClose(c, REPO, said.append)
    fx.finisher(s, tip, f"run {run.name}: RED")
    jid = jobs.red_gate_id(RED["branch"], tip)
    at = lambda sec: dt.datetime.fromtimestamp(jobs.get(c, jid).started + sec, dt.timezone.utc)  # noqa: E731
    row = pw.Row(RED["branch"], "UNLANDED", [], [], 1, str(wt), None, 0, 1.0, "x", state="IN FLIGHT",
                 why=f"job {jid} has it", tip=tip)

    def runner(argv: list[str], log: Path) -> int:
        """The tick's start of `jobs.py run <id>`: recorded, and a Python whose command line names the job stands for it."""
        started.append((argv, log))
        runners.append(_sleeper(jid))
        return runners[-1].pid

    def tick(now: dt.datetime) -> int:
        land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
        coord.write_json(land_lane.survey_path(c), {"at": now.isoformat(timespec="seconds"),
                                                    "rows": land_lane.row_dicts([row], None, c), "landing_order": []})
        return review_lane.tick(c, REPO, budget=lambda: "go", tip=lambda w: tip, now=now, start=runner, say=said.append)
    try:
        rc = tick(at(jobs.DUE_GRACE_S + 5))
        job, prompt = jobs.get(c, jid), jobs.jobs_dir(c) / f"{jid}-0.md"
        expect.equal("the tick starts the registered job once: this checkout's jobs.py runs it on its prompt, into its "
                     "first log", (rc, [(Path(a[1]), a[2:], log) for a, log in started]),
                     (0, [(Path(jobs.__file__).resolve(), ["--coord", str(c), "run", jid, "--prompt", str(prompt)],
                           c / "logs" / f"job-{jid}-0.log")]))
        brief = Path(job.brief).read_text(encoding="utf-8")
        expect.equal("the prompt the runner runs is the brief: the reds and the gate's log",
                     (prompt.read_text(encoding="utf-8") == brief, "- N.T.Fail" in brief,
                      str(run / gate_runs.LOG_FILE) in brief), (True, True, True))
        expect.equal("the job runs the finisher's command in the checkout, its runner's pid recorded",
                     (job.argv[:4], job.cwd, job.pid),
                     (["claude", "-p", "--agent", "cobol-finisher"], str(REPO), runners[0].pid if runners else None))
        tick(at(jobs.DUE_GRACE_S + 65))
        expect.equal("while its runner stands the next tick starts nothing, the jobs step leaves it alone and the close "
                     "waits", (len(started), jobs.recover(c, jobs.get(c, jid), Recover([]), time.time(), said.append),
                               fx.live(s)), (1, "alive", f"job {jid} ({jobs.RED_GATE}) is alive"))
        spawned, real = [], detached.spawn_detached
        detached.spawn_detached = lambda argv, log: spawned.append(argv) or 4343
        try:
            got = jobs.recover(c, jobs.get(c, jid), _Resume(c, said.append), time.time(), said.append,
                               stands=lambda job: False)
        finally:
            detached.spawn_detached = real
        again = jobs.jobs_dir(c) / f"{jid}-1.md"
        text = again.read_text(encoding="utf-8") if again.is_file() else ""
        expect.equal("its runner dead with no result, the jobs step's recovery starts it again: the runner on a new "
                     "prompt, the lane's preamble above the same brief",
                     (got, [a[2:] for a in spawned], text.startswith("RESUMED BY THE LANE"), text.endswith(brief),
                      jobs.get(c, jid).pid, jobs.get(c, jid).resumes),
                     ("resumed", [["--coord", str(c), "run", jid, "--prompt", str(again)]], True, True, 4343, 1))
    finally:
        _end(runners)


def case_114_a_red_gate_that_asks_no_finisher_again_parks_the_done_it_answers_and_says_so(expect):
    """Section 8.3, every way the close's RED arm ends, each said in the close's line: a tip whose finisher job has no
    result keeps it; a `decide` job's DONE at a tip whose red-gate job ended BLOCKED is the DONE the close answers, so it
    is PARKED and the branch is the `decide` unit's again (the code before parked nothing, and the `decide` job held the
    branch IN FLIGHT with no agent); RED_GATE_MAX counts the red-gate jobs since the lane last closed the branch, so a
    new tip's RED after a close gets its finisher (the code before counted the jobs before the close, parked one of
    them again and left the branch with no finisher and not parked)."""
    c, wt, run = _red_world("red-park")
    tip, line = RED["tips"][0], f"run {run.name}: RED"
    fx = jobs.RealClose(c, REPO, lambda said: None)
    s = _red_subject(c, wt, tip)
    jid = jobs.red_gate_id(RED["branch"], tip)
    first, again = fx.finisher(s, tip, line), fx.finisher(s, tip, line)
    expect.equal("a RED tip with no finisher job: one registered; asked again before it ends, nothing registered",
                 len(jobs.load(c)), 1)
    expect.equal("... and the words say which: the job registered, then the job that has the reds",
                 (str(first).startswith(f"finisher job {jid} registered"), again),
                 (True, f"its finisher job {jid} has no result yet: the review lane starts it"))
    jobs.finish(c, jid, "BLOCKED", prose="the reds are not this branch's")
    decided = jobs.register(c, subject=RED["branch"], role=jobs.DECIDE, now=fx.now + 60, worktree=str(wt),
                            branch=RED["branch"], head=tip, job_id="decide-w7r-1", why="the decide unit's FINISH")
    jobs.finish(c, decided.id, "DONE", prose="decided: the gate is the tip's", worktree=str(wt), branch=RED["branch"])
    expect.equal("CONTROL: the `decide` job's DONE, while unclosed, holds the branch (IN FLIGHT): the reading the code "
                 "before kept for good, as its close parked nothing",
                 getattr(jobs.holding(c, RED["branch"], fx.now + 120), "id", None), decided.id)
    words = str(fx.finisher(dataclasses.replace(s, job=decided.id), tip, line))
    expect.equal("the RED at that tip asks no finisher again: the `decide` job's DONE it answers is PARKED, and the "
                 "branch is the `decide` unit's again (no job holds it)",
                 (jobs.get(c, decided.id).outcome, getattr(jobs.ended_short(RED["branch"], jobs.load(c)), "id", None),
                  jobs.holding(c, RED["branch"], fx.now + 120), len(jobs.load(c))), ("PARKED", decided.id, None, 2))
    expect.equal("... and the words say so", (f"decide job {decided.id} PARKED" in words, "the branch is parked" in words),
                 (True, True))
    c2, wt2, run2 = _red_world("red-since-close")
    fx2, line2 = jobs.RealClose(c2, REPO, lambda said: None), f"run {run2.name}: RED"
    for t in RED["tips"][:2]:   # two finishers' DONEs, the gate of each new tip RED
        fx2.finisher(_red_subject(c2, wt2, t), t, line2)
        jobs.finish(c2, jobs.red_gate_id(RED["branch"], t), "DONE", prose=f"fixed at {t}")
    bound = str(fx2.finisher(_red_subject(c2, wt2, RED["tips"][2]), RED["tips"][2], line2))
    expect.equal("RED_GATE_MAX of them since the last close: the newest DONE is PARKED, the branch parked, said",
                 (jobs.get(c2, jobs.red_gate_id(RED["branch"], RED["tips"][1])).outcome, "PARKED" in bound,
                  "the branch is parked" in bound), ("PARKED", True, True))
    d = jobs.register(c2, subject=RED["branch"], role=jobs.DECIDE, now=fx2.now + 60, worktree=str(wt2),
                      branch=RED["branch"], head=RED["tips"][2], job_id="decide-w7r-2", why="the decide unit's FINISH")
    jobs.finish(c2, d.id, "DONE", prose="fixed the reds", worktree=str(wt2), branch=RED["branch"])
    jobs.close_job(c2, d.id, "d7d7d7d7d7d7d7d7")   # its tip's gate GREEN: the lane closed the branch
    later, new_tip = jobs.RealClose(c2, REPO, lambda said: None, fx2.now + 120), "e7e7e7e7e7e7e7e7"
    words = str(later.finisher(_red_subject(c2, wt2, new_tip), new_tip, line2))
    nid = jobs.red_gate_id(RED["branch"], new_tip)
    expect.equal("after the lane's close, a later tip's RED gets its own finisher job, and the words say so",
                 (jobs.get(c2, nid) is not None, words.startswith(f"finisher job {nid} registered")), (True, True))
    expect.equal("... the count of RED_GATE_MAX starts again at the close",
                 [j.id for j in jobs.red_since_close(RED["branch"], jobs.load(c2))], [nid])


def case_120_the_runner_opens_the_log_it_shares_with_its_agent_through_the_one_opener(expect):
    """Section 8.1: the runner's own output (the handle its launch opened) and its agent's share the job's log, so the
    agent's handle is opened by the one opener of a log a process shares (detached.open_shared_log), every handle of
    which appends; the agent's output is in the log. The start is recorded with this process as its runner, so the
    runner's first act (`take_start`) finds the start its own."""
    import detached  # noqa: PLC0415  (scripts/)
    c = _cdir("runner")
    log = c / "logs" / "job-r1.log"
    j = jobs.register(c, subject="r1", role="implementer", now=NOW, job_id="r1")
    jobs.save(c, dataclasses.replace(j, argv=[sys.executable, "-c", "print('the agent says')"], logs=[str(log)],
                                     pid=os.getpid()))
    prompt = c / "r1.prompt"
    prompt.write_text("the prompt\n", encoding="utf-8", newline="\n")
    real, poll, opened = detached.open_shared_log, jobs.POLL_S, []
    detached.open_shared_log = lambda path: opened.append(Path(path)) or real(path)
    jobs.POLL_S = 0.05
    try:
        rc = jobs.run_job(c, "r1", prompt)
    finally:
        detached.open_shared_log, jobs.POLL_S = real, poll
    expect.equal("the agent ran with its output in the job's log, opened by the one opener of a shared log",
                 (rc, opened, log.read_text(encoding="utf-8").strip()), (0, [log], "the agent says"))


#: An agent for the runner's cases: it reads its prompt, records the loop-session mark it was given, then exits 0
#: (`ok`), exits 3 (`fail`), or sleeps far past any case (`hang`, whose own exit after the sleep is 3).
STUB = ("import os, pathlib, sys, time\nmode = sys.argv[1]\nsys.stdin.read()\n"
        f"pathlib.Path(sys.argv[0] + '.' + mode + '.unit').write_text(os.environ.get({coord.LOOP_UNIT_ENV!r}, ''), "
        "encoding='utf-8')\nif mode == 'hang':\n    time.sleep(600)\nsys.exit(0 if mode == 'ok' else 3)\n")


def case_125_the_runner_ends_a_job_whose_exit_is_its_result_and_stops_its_agent_past_its_deadline_or_on_a_stop(expect):
    """Section 8.1, THE RUNNER (`run_job`): a job whose exit is its result (`ends_at_exit`: the review lane's reviewer
    and finishers) is ENDED by its runner with its exit code, its worktree's head and a reviewer's verdict for its
    round; its agent runs as a loop session (LANE_UNIT: it answers no inbox and holds no watcher past its result). An
    agent past the job's deadline is killed and the job ENDED STALLED; a loop stop kills it and the job is ENDED
    STOPPED. Any other job's agent past its deadline is killed and the job left with no result for its recovery, saying
    why; a loop stop ends no such agent (it reads the stops itself). A killed agent's exit code is the kill's: the hang
    agent's own exit after its sleep is 3, so an exit 3 would be an agent the kill never reached."""
    import mailbox  # noqa: PLC0415  (scripts/orchestrator: the inbox rule the lane's sessions must fall outside)
    import review_findings  # noqa: PLC0415  (scripts/orchestrator: the reviewer's findings file)
    c = _cdir("runner-lane")
    stub = c.parent / "stub.py"
    stub.write_text(STUB, encoding="utf-8", newline="\n")
    wt = ScratchRepo.init(c.parent / "wt-U1")
    wt.commit("the reviewed head", allow_empty=True)
    head = wt.git("rev-parse", "HEAD")

    def planted(cdir: Path, name: str, mode: str, *, role: str = "reviewer", ends: bool = True,
                deadline: float | None = None, findings: Path | None = None, worktree: str | None = None) -> Path:
        jobs.register(cdir, subject=name, role=role, job_id=name, head=head, worktree=worktree,
                      argv=[sys.executable, str(stub), mode], deadline_min=deadline, ends_at_exit=ends, round=1,
                      findings=str(findings) if findings else None, pid=os.getpid())   # its start, this runner's
        prompt = cdir / f"{name}.prompt"
        prompt.write_text("the brief\n", encoding="utf-8", newline="\n")
        return prompt

    fp = c / "scratch" / "review-U1.jsonl"
    review_findings.start(fp, 1, "U1", head, "lane-review-U1-r1-1")
    review_findings.verdict(fp, 1)
    poll = jobs.POLL_S
    jobs.POLL_S = 0.05
    try:
        rc1 = jobs.run_job(c, "U1", planted(c, "U1", "ok", findings=fp, worktree=str(wt.path)))
        u1 = jobs.get(c, "U1")
        expect.equal("a reviewer that exits 0 is ENDED with its exit code, its worktree's head and the verdict its "
                     "findings file holds for its round", (rc1, u1.outcome, u1.rc, u1.end_head, u1.verdict, u1.end),
                     (0, jobs.ENDED, 0, head, "CLEAN", None))
        unit = (c.parent / "stub.py.ok.unit").read_text(encoding="utf-8")
        expect("the runner marks its agent a loop session, so it answers no inbox and holds no watcher past its result",
               unit == jobs.LANE_UNIT and mailbox.lane(c, {coord.LOOP_UNIT_ENV: unit}) is None, repr(unit))
        rc2 = jobs.run_job(c, "U2", planted(c, "U2", "fail", findings=c / "scratch" / "review-U2.jsonl"))
        u2 = jobs.get(c, "U2")
        expect.equal("a failed agent: ENDED with its exit code and no verdict", (rc2, u2.outcome, u2.rc, u2.verdict),
                     (3, jobs.ENDED, 3, None))
        jobs.run_job(c, "U3", planted(c, "U3", "hang", deadline=0.0001))
        u3 = jobs.get(c, "U3")
        expect("an agent past its deadline is KILLED (its exit code is the kill's) and its job ENDED STALLED",
               (u3.outcome, u3.end) == (jobs.ENDED, job_step.STALLED) and u3.rc not in (3, None), str(u3))
        jobs.run_job(c, "U4", planted(c, "U4", "hang", role="conflict", ends=False, deadline=0.0001))
        u4 = jobs.get(c, "U4")
        expect("a job that returns through `finish`, its agent past its deadline: KILLED, the job left with no result "
               "for its recovery, its `why` saying so",
               (u4.outcome, u4.end) == (None, job_step.STALLED) and u4.rc not in (3, None)
               and "past its deadline" in u4.why, str(u4))
        cs = _cdir("runner-stop")
        (cs / "STOP").write_text("", encoding="utf-8", newline="\n")
        jobs.run_job(cs, "V1", planted(cs, "V1", "hang"))
        v1 = jobs.get(cs, "V1")
        expect("a loop stop KILLS the agent of a job whose exit is its result (its exit code is the kill's), and the job "
               "is ENDED STOPPED", (v1.outcome, v1.end) == (jobs.ENDED, jobs.STOPPED) and v1.rc not in (3, None),
               str(v1))
        rc_v2 = jobs.run_job(cs, "V2", planted(cs, "V2", "ok", role="conflict", ends=False))
        v2 = jobs.get(cs, "V2")
        expect.equal("a loop stop ends no agent of a job that returns through `finish`: it ran to its own exit",
                     (rc_v2, v2.outcome, v2.end), (0, None, None))
    finally:
        jobs.POLL_S = poll


def _exited_finisher(c: Path, inc: dict, wt: str, end_head: str, job_id: str | None = None) -> str:
    """The incident's findings job as its runner and the review lane's judge left it: registered at the reviewed head,
    its exit its result, ENDED at `end_head` with the record's exit code, verdict and end, published and judged."""
    rec = inc["job"]
    jid = job_id or rec["id"]
    jobs.register(c, subject=rec["subject"], role=rec["role"], now=NOW, worktree=wt, branch=rec["subject"],
                  head=rec["head"], job_id=jid, ends_at_exit=True, round=rec["round"], account=rec["account"],
                  findings=str(c / "scratch" / "review-suite85-points-key.jsonl"))
    jobs.end_start(c, jid, rc=rec["rc"], end_head=end_head, verdict=rec["verdict"], end=rec["end"], now=NOW + 1080)

    def judged(j: jobs.Job) -> None:
        j.published, j.judged = rec["published"], rec["judged"]
    jobs.update(c, jid, judged)
    return jid


def case_130_replay_a_findings_finisher_that_ended_after_another_session_moved_the_head_is_closed_done_at_that_head(
        expect):
    """Section 8.3, a review-lane finisher's exit (`jobs.exit_answer`): findings job 000869 ENDED rc 0 at fdae71edc9,
    a head another session committed and pushed past the reviewed ca6521a2ec while it oriented; the report read WORKING
    and already named fdae71edc9. The close took no subject (the report was not finished, and its head was the tip),
    so the branch read DECISION with no lane on it for 12 h. Fixed: the job holds the branch until the lane closes it
    at its end head, gated and written DONE, once, so the survey reads it WAITING FOR REVIEW and round 2 reviews it.
    Controls: a findings finisher that pushed its own commit past a DONE report's head closes as before, and one that
    ended at the head it was given is no subject (the review lane starts it once more, then holds)."""
    inc = _incident("findings-head-moved-by-another-20261214")
    rec, end_head = inc["job"], inc["job"]["end_head"]
    c = _cdir("exit-moved")
    wt = str(c.parent / "wt" / rec["subject"])
    rep = c / "scratch" / "reports" / inc["report"]
    rep.write_text("\n".join(inc["report_header"]).replace("{worktree}", wt)
                   + "\n\n# PB7148: the points freshness key\n\n## Review findings\n- R1-1 FIXED in fdae71edc9\n",
                   encoding="utf-8", newline="\n")
    jid = _exited_finisher(c, inc, wt, end_head)
    row = {**inc["row"], "report": str(rep), "worktree": wt}
    expect.equal("the report reads as the survey read it: no finished status, its head the tip",
                 (lane_import.finished(reports.parse_report(rep)),
                  reports.same_commit(reports.parse_report(rep).head, end_head)),
                 (False, True))
    got = jobs.subjects([row], jobs.load(c), lambda w: end_head, NOW + 1200, lambda s: None)
    expect.equal("the jobs step takes the branch as the subject its ENDED finisher answers, though its report is "
                 "unfinished and names the tip", [(s.branch, s.job, s.tip) for s in got], [(rec["subject"], jid, end_head)])
    expect.equal("until the lane closes it the job has the branch, so the survey reads it IN FLIGHT, not parked",
                 getattr(jobs.holding(c, rec["subject"], NOW + 1200), "id", None), jid)
    w = _world(origin={rec["subject"]: end_head}, wt_head={wt: end_head}, gates={end_head: tuple(inc["gate"])})
    said: list[str] = []
    jobs.close_step(c, [row], w, lambda p: w.wt_head.get(p), NOW + 1200, said.append)
    parsed = reports.parse_report(rep)
    expect.equal("the lane writes the report DONE at the end head with the gate's line, launching no gate (a GREEN "
                 "record covers the tip)", (w.written, parsed.status, reports.same_commit(parsed.head, end_head),
                                            w.launched), ([(rec["subject"], end_head)], "DONE", True, []))
    expect.equal("the job is closed at that head, so no second close answers it and it holds the branch no more",
                 (jobs.get(c, jid).closed, jobs.subjects([row], jobs.load(c), lambda p: end_head, NOW + 1300,
                                                         said.append), jobs.holding(c, rec["subject"], NOW + 1300)),
                 (end_head, [], None))
    review = parsed.review
    expect.equal("the round-1 FINDINGS stamp stands at the reviewed head, so the DONE tip is unreviewed: WAITING FOR "
                 "REVIEW, round 2", (review.verdict, reports.same_commit(review.sha, end_head)), ("FINDINGS", False))

    # CONTROL 1: the finisher's own commit past a DONE report's head is closed as before, and its job closed once.
    c1 = _cdir("exit-own-commit")
    own = inc["control_commit"]
    rep1 = _report(c1, inc["report"], rec["subject"], rec["head"], wt)
    jid1 = _exited_finisher(c1, inc, wt, own)
    row1 = {**inc["row"], "state": "DECISION", "report": str(rep1), "worktree": wt, "tip": own,
            "report_head": rec["head"], "finished": True, "past_head": True, "parked": False}
    w1 = _world(origin={rec["subject"]: own}, wt_head={wt: own}, gates={own: tuple(inc["gate"])})
    jobs.close_step(c1, [row1], w1, lambda p: own, NOW + 1200, said.append)
    expect.equal("CONTROL: a finisher that pushed its own commit past a DONE report's head is closed DONE there",
                 (w1.written, reports.parse_report(rep1).status), ([(rec["subject"], own)], "DONE"))
    expect.equal("and the close now answers its job, so it is closed once at that head", jobs.get(c1, jid1).closed, own)

    # CONTROL 2: ENDED at the head it was given: no subject and no holder; the review lane retries, then holds.
    c2 = _cdir("exit-unmoved")
    rep2 = _report(c2, inc["report"], rec["subject"], rec["head"], wt)
    _exited_finisher(c2, inc, wt, rec["head"])
    row2 = {**inc["row"], "report": str(rep2), "worktree": wt, "tip": rec["head"], "report_head": rec["head"],
            "finished": True}
    w2 = _world(origin={rec["subject"]: rec["head"]}, wt_head={wt: rec["head"]}, gates={})
    expect.equal("CONTROL: a finisher that ended at the head it was given is answered by no close (the report covers "
                 "the tip: NOTHING) and holds nothing",
                 ([(s.job, jobs.close_tip(s, w2).state) for s in
                   jobs.subjects([row2], jobs.load(c2), lambda p: rec["head"], NOW + 1200, said.append)],
                  jobs.holding(c2, rec["subject"], NOW + 1200), w2.written), ([("", "NOTHING")], None, []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
