#!/usr/bin/env python3
"""Cases of jobs.py (DESIGN-landing-pipeline.md section 8) and the replays of its recorded incidents
(`fixtures.INCIDENTS`): a group bound by its job's registration, never by its prompt;
a dead job resumed twice and then parked; the lane closing a tip past the report's head (the head read from the pushed
branch, the worktree a finished job names); the DECISION class (an enqueued answer, the lead field); a bounce while the
driver observes. Each replay fails on the code before the change (its control arm shows the old reading).
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_jobs.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import json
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
import landing_driver  # noqa: E402
import lane_health  # noqa: E402
import next_unit  # noqa: E402
import progress  # noqa: E402
import queue_facts  # noqa: E402
import reports  # noqa: E402

from fixtures import INCIDENTS  # noqa: E402

NOW = 1_797_000_000.0


def _incident(name: str) -> dict:
    return INCIDENTS[name]


def _cdir(tag: str) -> Path:
    c = scratch_dir(f"jobs-{tag}-") / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    return c


# ── 8.1 and 8.2 ─────────────────────────────────────────────────────────────────────────────────────────────────────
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
           jobs.alive(j, NOW + jobs.HEARTBEAT_MAX_S + 1, pid_alive=lambda p: True))
    expect("a runner pid that is gone makes it dead at once", not jobs.alive(j, NOW + jobs.HEARTBEAT_MAX_S + 1,
                                                                               pid_alive=lambda p: False))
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


def case_020_a_conflict_finisher_dead_after_its_merge_commit_is_resumed_at_it_then_parked(expect):
    """The design's recorded case (section 8.2): conflict finishers 000781 and 000782 died after committing a merge of
    main and nothing resumed them for 8 h. The lane resumes the job within the tick that sees it dead, at that commit."""
    c = _cdir("recover")
    j = jobs.register(c, subject="w1a-branch", role="conflict", now=NOW, worktree="E:/wt/w1a", head="0ld",
                      job_id="000781-conflict", pid=777, argv=["claude", "-p"], cwd="E:/COBOL")
    expect.equal("the registration carries the agent's command and directory (a job the lane starts and resumes)",
                 (jobs.get(c, j.id).argv, jobs.get(c, j.id).cwd), (["claude", "-p"], "E:/COBOL"))
    fx, said = Recover(["9f9f9f Merge origin/main into w1a-branch"]), []
    gone = NOW + jobs.HEARTBEAT_MAX_S + 1
    expect.equal("dead with no outcome: resumed", jobs.recover(c, jobs.get(c, j.id), fx, gone, said.append), "resumed")
    expect("the preamble names the dead agent's merge commit and says continue from here",
           "9f9f9f Merge origin/main" in fx.started[0] and "Continue from here" in fx.started[0])
    expect.equal("an alive resumed job is left alone", jobs.recover(c, jobs.get(c, j.id), fx, gone + 1, said.append,
                                                                  pid_alive=lambda p: True), "alive")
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
        self.held: str | None = None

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

    def write(self, s, tip, line, commits, prose):
        self.written.append((s.branch, tip))
        moved = s.report_branch and s.report_branch != s.branch
        reports.write_lane_head(Path(s.report), tip, s.report_head, line, commits, prose,
                                branch=s.branch if moved else None, worktree=s.worktree if moved else None)

    def finisher(self, s, tip, line):
        self.finishers.append((s.branch, tip))
        return self.held

    def prose(self, s):
        return "merged main; no conflict"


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
    expect.equal("a RED gate starts a finisher job with the reds and writes nothing",
                 (jobs.close_tip(s, w).state, w.finishers, w.written), ("FINISHER", [("b", "n3w")], []))
    w.held = "its gate finisher job ended DONE with the tip still RED"
    expect.equal("a finisher job that ended with the tip still RED holds the subject: HELD, said, nothing written",
                 (jobs.close_tip(s, w).state, w.written), ("HELD", []))
    covered = jobs.Subject("b", "wt", "r.md", "0ld", "n3w", past_head=False)
    w = _world(origin={"b": "n3w"}, wt_head={"wt": "n3w"}, gates={"n3w": ("GREEN", "run 8: GREEN")})
    expect.equal("a tip past the head only by mechanical commits (a merge of main, a DEVLOG stamp) is covered: nothing",
                 (jobs.close_tip(covered, w).state, w.written), ("NOTHING", []))


# ── replay 3: the DECISION class ────────────────────────────────────────────────────────────────────────────────────
def case_070_replay_a_decide_unit_s_enqueued_notes_pull_request_is_its_answer(expect):
    inc = _incident("decision-class-20261212")
    unit, pr, row = inc["decide_unit"], inc["notes_pr"], inc["row"]
    rows = [{"name": row["name"], "state": "DECISION", "tip": row["tip"], "finisher": False}]
    history = [unit]
    open_rec = [{"branch": pr["branch"], "pr": pr["pr"], "enqueued": pr["enqueued"], "merged": None}]
    answered = next_unit.answered_keys(history)
    old = next_unit.triage(rows, answered, lambda names: {})
    expect.equal("CONTROL: with no reading of the enqueued answer the row is held for the operator (the false question)",
                 old.answered, [f"{row['name']}@{row['tip']}"])
    t = next_unit.triage(rows, answered, lambda names: {}, next_unit.pending_keys(history, open_rec))
    expect.equal("the enqueued, unmerged notes pull request is the unit's answer: PENDING, neither held nor asked again",
                 (t.pending, t.answered, t.decide), ([f"{row['name']}@{row['tip']}"], [], []))
    merged = [{**open_rec[0], "merged": pr["merged_at"]}]
    expect.equal("once it merged, a row still DECISION is a failed answer again (held)",
                 next_unit.triage(rows, answered, lambda names: {}, next_unit.pending_keys(history, merged)).answered,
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
    mode = landing_driver.mode(c, None, lambda: "go")
    steps = landing_driver.cycle_steps(c, Path("repo"), [], True, mode[1])
    expect.equal("under the loop's STOP and with no supervisor the driver OBSERVES: its cycle is the landing tick with "
                 "--observe alone (no review step, which only starts agents)",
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
    """Section 9.2's self-test: the driver in OBSERVE runs only the observing tick, and that tick starts no process
    (no landing runner, no train step, no jobs step), with a candidate WAITING TO LAND and no stop file."""
    c = _cdir("observe")
    sup_none = landing_driver.mode(c, None, lambda: "go")
    over = landing_driver.mode(c, {"pid": os.getpid(), "started_at": "x"}, lambda: "hold-day")
    expect.equal("no supervisor, and a supervisor-bound driver whose lock is gone, both observe",
                 (sup_none[0], over[0]), (landing_driver.OBSERVE, landing_driver.OBSERVE))
    started, trains, jobs_ran = [], [], []
    rows = [{"name": "b", "state": "WAITING TO LAND", "tip": "t", "worktree": str(c), "why": "", "lead": None}]
    land_lane.tick(c, Path("repo"), survey=lambda repo, cd: (rows, ["b"], None),
                   start=lambda argv, log: started.append(argv) or 1, alive=lambda a: False,
                   trains=lambda *a: trains.append(a), jobs_step=lambda *a: jobs_ran.append(a), say=lambda s: None,
                   observe="no supervisor runs the loop")
    expect.equal("the observing tick starts no landing, no train step and no jobs step", (started, trains, jobs_ran), ([], [], []))
    land_lane.tick(c, Path("repo"), survey=lambda repo, cd: (rows, ["b"], None),
                   start=lambda argv, log: started.append(argv) or 1, alive=lambda a: False,
                   trains=lambda *a: trains.append(a), jobs_step=lambda *a: jobs_ran.append(a), say=lambda s: None,
                   wait_free=lambda rc, wt: (True, ""))
    expect.equal("CONTROL: the same tick acting starts the landing, the train step and the jobs step",
                 (len(started), len(trains), len(jobs_ran)), (1, 1, 1))


# ── review round 1 (train-20261213T182238Z): the evidence base, and a RED arm that starts its agent ─────────────────
def _gated_branch(tag: str):
    """A scratch repository whose origin/main is the base, a worktree on `topic` with a code commit h1 gated GREEN (a
    planted verdict record of the committed head's own tree), then an UNGATED code commit h2."""
    import gate_runs  # noqa: PLC0415  (scripts/: the run store's record schema)
    from scratch_repo import ScratchRepo  # noqa: PLC0415
    root = scratch_dir(f"jobs-{tag}-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"src/A.cs": "class A {}\n"})
    repo.origin(root / "origin.git")
    repo.git("push", "-q", "origin", "main")
    wt = repo.worktree(root / "wt", branch="topic").path
    repo.commit("h1: code", {"src/B.cs": "class B {}\n"}, cwd=wt)
    h1 = repo.git("rev-parse", "HEAD", cwd=wt)
    run = Path(wt) / gate_runs.RUN_ROOT / "000001-20261213T000000Z"
    run.mkdir(parents=True)
    (run / "verdict.json").write_text(json.dumps({
        "schema": gate_runs.RECORD_SCHEMA, "verdict": "GREEN", "line": "=== planted ===", "exit_code": 0, "head": h1,
        "tree": "T", "head_tree": "T", "lane": "full"}), encoding="utf-8", newline="\n")
    repo.commit("h2: more code, never gated", {"src/C.cs": "class C {}\n"}, cwd=wt)
    return root, repo, Path(wt), h1, repo.git("rev-parse", "HEAD", cwd=wt)


def case_110_review_r1_1_a_green_gate_at_an_ancestor_is_not_a_green_gate_at_the_tip(expect):
    """R1-1: the rule of evidence (7.5) and close_tip (8.3) read a GREEN gate AT THE TIP against main, never against the
    tip itself (which excludes every commit, so any ancestor's GREEN read as the tip's)."""
    import enqueue  # noqa: PLC0415
    import prune_worktrees  # noqa: PLC0415
    root, repo, wt, h1, h2 = _gated_branch("evidence")

    def row(tip: str) -> "prune_worktrees.Row":
        return prune_worktrees.Row("topic", "UNLANDED", [], [], 2, str(wt), None, 0, 0.0, "", tip=tip)
    expect("CONTROL: with the tip as the base, the ancestor's GREEN covers the ungated tip (the reading the fix removes)",
           enqueue.tested_locally(wt, h2, h2).ok)
    expect.equal("green_at_tip: GREEN at the gated head, not at a tip with an ungated code commit after it",
                 (prune_worktrees.green_at_tip(row(h1)), prune_worktrees.green_at_tip(row(h2))), (True, False))
    fx = jobs.RealClose(_cdir("evidence-close"), root / "repo", lambda s: None, NOW, start=lambda job, pre: 1)
    expect.equal("close_tip's gate reads the same evidence: GREEN at h1, no GREEN at h2 (the lane gates it)",
                 (fx.gate(str(wt), h1)[0], fx.gate(str(wt), h2)[0]), ("GREEN", "NONE"))


def case_120_review_r1_2_a_red_gate_starts_a_resumable_finisher_job_and_holds_once_it_ends(expect):
    """R1-2: the RED arm registers ONE gate finisher job per tip WITH its agent's command, starts it (`jobs.py run`), is
    alive while it runs, resumes it through `recover` when it dies, and HOLDS the subject once it ended at that tip."""
    c = _cdir("redarm")
    started, said = [], []
    fx = jobs.RealClose(c, Path("E:/COBOL"), said.append, NOW, start=lambda job, pre: started.append(job.id) or 4242)
    s = jobs.Subject("train-x", "E:/wt/train-x", str(c / "scratch" / "reports" / "x.md"), "0ld", "n3wt1p", past_head=True)
    expect.equal("the first RED reading starts the finisher: nothing held", fx.finisher(s, "n3wt1p", "run 3: RED"), None)
    j = jobs.get(c, "red-train-x-n3wt1p")
    brief = Path(j.brief).read_text(encoding="utf-8")
    expect.equal("the job is the lane's: a cobol-finisher command, the repository as its directory, its pid, its session",
                 (j.role, j.argv[:4], j.cwd, j.pid, j.session == j.argv[j.argv.index("--session-id") + 1], started),
                 ("gate", ["claude", "-p", "--agent", "cobol-finisher"], str(Path("E:/COBOL")), 4242, True, [j.id]))
    expect("its brief carries the RED line, the finisher brief's UNTESTED stop, its own scratch and the result verb",
           "run 3: RED" in brief and "UNTESTED stop" in brief and str(c / "scratch" / "gate-train-x") in brief
           and f"jobs.py finish {j.id} --outcome" in brief and Path(j.scratch).is_dir())
    expect.equal("a second RED reading while it runs starts nothing more", (fx.finisher(s, "n3wt1p", "run 3: RED"), started),
                 (None, [j.id]))
    rec = Recover([])
    gone = NOW + jobs.HEARTBEAT_MAX_S + 1
    expect.equal("dead with no result: `recover` resumes it (the job carries its command)",
                 jobs.recover(c, jobs.get(c, j.id), rec, gone, said.append, pid_alive=lambda p: False), "resumed")
    resumed = jobs.get(c, j.id)
    expect.equal("the resume continues the agent's own session, not a fresh one",
                 (jobs.job_argv(j)[-2:] != ["--resume", j.session], "--session-id" in jobs.job_argv(resumed),
                  jobs.job_argv(resumed)[-2:]), (True, False, ["--resume", j.session]))
    jobs.finish(c, j.id, "DONE", prose="nothing to fix")
    held = fx.finisher(s, "n3wt1p", "run 3: RED")
    expect("a finisher that ended with the tip unchanged and still RED HOLDS the subject; no second one starts",
           held is not None and "held for the operator" in held and started == [j.id])


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
