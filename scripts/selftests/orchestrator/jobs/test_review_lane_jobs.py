#!/usr/bin/env python3
"""Replays of the review lane's agents as jobs (DESIGN-landing-pipeline.md sections 8.1 to 8.3), from its recorded runs
(`fixtures.REVIEW_LANE`): (A) a conflict finisher dead after committing its merge of main is resumed at that commit
within one tick of the jobs step, under the lane's preamble, and no second finisher starts at its head; (B) a reviewer
dead with no verdict is resumed in its own session, never started again from nothing, and once its recovery is
exhausted the lane holds its branch and starts no third agent; (C) a review that ended with no verdict twice at one
head is held, read from the jobs alone; (D) the run records of the live directory are adopted once: the ones with no
end stay alive under their own runners and no second agent starts for them, a runner's end written after the adoption
is recorded on its job, a runner gone with no end has its agent resumed, and no record is left; (E) the driver's paths,
`agent_work`, the stall detector and `status` give over the adopted directory the answers the run-record readers gave
(pinned from that code over the same directory); (F) a part a carrier carries gets no agent: the review lane starts no
registered job of it and the jobs step resumes no dead one. Each of (A) to (E) fails on the code before the change,
which kept a run record per agent and no job of it; (F) fails on steps that keep only the HELD rows off.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py"""
from __future__ import annotations

import datetime as dt
import json
import sys
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import detached  # noqa: E402  (scripts/: the one detached launch, planted for the jobs step's resumes)
import land_lane  # noqa: E402
import landing_driver  # noqa: E402
from pipeline import owner  # noqa: E402
from pipeline import job_step  # noqa: E402  (a resume is a fresh agent)
import review_findings  # noqa: E402
import review_lane  # noqa: E402
import verdict_line  # noqa: E402  (scripts/: the one writer of a landing's verdict line)

from fixtures import REVIEW_LANE  # noqa: E402

REPO = Path("repo")
#: A runner that is gone: no process has this pid (no Windows pid is odd, and it is over Linux's largest pid_max).
DEAD_PID = 2 ** 22 + 12345
#: The runners of the adopted runs with no end: pids no process has, which the planted `coord.runs_python` reads as
#: `review_lane.py run <record>` while a case says they run.
RUNNER_PIDS = {"000852-20261213T190409Z-findings-c1": DEAD_PID + 2, "000853-20261213T192500Z-review-g1": DEAD_PID + 6}


def _h(text: str) -> str:
    """A planted head: `text` repeated to 40 characters (a recorded head, 40 already, is kept)."""
    return text if len(text) == 40 else (text * 40)[:40]


def _cdir(tag: str) -> Path:
    c = scratch_dir(f"review-lane-jobs-{tag}-") / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    (c / "logs").mkdir()
    return c


def _survey(c: Path, rows: list[dict], at: dt.datetime, order: list[str] | None = None) -> list[dict]:
    """The landing lane's survey of this account's own rows, read at `at`, where the review lane reads it."""
    lane = owner.mine(c)
    for r in rows:
        r.setdefault("foreign", "")
        r.setdefault("owner", lane)
    land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
    coord.write_json(land_lane.survey_path(c, lane), {"at": at.isoformat(timespec="seconds"), "rows": rows,
                                                      "landing_order": order or []})
    return rows


def _tick(c: Path, rows: list[dict], started: list, said: list, now: dt.datetime, **kw) -> int:
    """One review lane tick over the planted survey: each runner it starts recorded, a pid no process has (it is gone
    at once, as the host restart left the recorded ones); the worktrees' tips the survey's; origin holds every tip."""
    tips = {r["worktree"]: r["tip"] for r in rows if r.get("worktree")}
    return review_lane.tick(c, REPO, budget=lambda: "go", start=lambda argv, log: started.append(list(argv)) or DEAD_PID,
                            tip=tips.get, brief_for=kw.pop("brief_for", lambda b: f"THE CONFLICT BRIEF of {b}"),
                            files_for=lambda row: None,
                            publication_of=lambda wt, b, t: review_lane.Publication(review_lane.PUSHED, t),
                            push=lambda wt, b, t: None, now=now, say=said.append, **kw)


class Spawns:
    """`detached.spawn_detached` planted for the jobs step: each resume's runner recorded (its argv names the job and its
    new prompt), a pid no process has."""

    def __init__(self) -> None:
        self.argvs: list[list[str]] = []

    def __enter__(self) -> "Spawns":
        self.real, detached.spawn_detached = detached.spawn_detached, self.spawn
        return self

    def __exit__(self, *exc: object) -> None:
        detached.spawn_detached = self.real

    def spawn(self, argv: list[str], log: Path) -> int:
        self.argvs.append([str(a) for a in argv])
        return DEAD_PID

    def of(self, job_id: str) -> list[list[str]]:
        return [a for a in self.argvs if job_id in a]


def _jobs_step(c: Path, rows: list[dict], said: list, at: dt.datetime | None = None) -> Spawns:
    """One tick of the landing lane's jobs step (jobs.real_step): adoption, recovery, the close, the housekeeping; at
    the recorded time `at` when the case reads what the step leaves against answers pinned at that time."""
    with Spawns() as s:
        jobs.real_step(c, REPO, rows, said.append, at.timestamp() if at else None)
    return s


def _prompt(argv: list[str]) -> str:
    return Path(argv[argv.index("--prompt") + 1]).read_text(encoding="utf-8")


class Runners:
    """The old runners planted: a pid in `running` is a live process (`detached.pid_alive`) running
    `review_lane.py run <runs>/<id>.json` for its own run (RUNNER_PIDS), so its command line names that record and that
    id (`coord.runs_python`: the adoption asks for the record, jobs.runner_stands for the job's id)."""

    def __init__(self, running: set[int]) -> None:
        self.running = running

    def __enter__(self) -> "Runners":
        self.real = coord.runs_python, detached.pid_alive
        coord.runs_python, detached.pid_alive = self.runs, self.alive
        return self

    def __exit__(self, *exc: object) -> None:
        coord.runs_python, detached.pid_alive = self.real

    def runs(self, pid: int, mark: str) -> bool:
        return pid in self.running and any(p == pid and rid in mark for rid, p in RUNNER_PIDS.items())

    def alive(self, pid: int) -> bool:
        return pid in self.running or self.real[1](pid)


def _fresh_session(job) -> bool:
    """The resumed agent is a fresh agent (job_step.resume_argv): its command opens a new session, never the session its
    first start opened, and resumes none."""
    argv, again = list(job.argv or []), job_step.resume_argv(job.argv or [], job.resumes)
    sid = argv[argv.index("--session-id") + 1] if "--session-id" in argv else None
    return (sid is not None and "--resume" not in again and "--session-id" in again
            and again[again.index("--session-id") + 1] != sid)


def case_010_replay_a_conflict_finisher_dead_after_its_merge_of_main_is_resumed_at_it_within_one_tick(expect):
    inc = REVIEW_LANE["conflict-finisher-dead-after-its-merge-20261212"]
    run = inc["run"]
    c = _cdir("a")
    t0 = dt.datetime.fromisoformat(run["started"])
    wt = ScratchRepo.init(c.parent / "wt" / run["branch"], branch=run["branch"])
    wt.commit("the branch's own work", allow_empty=True)
    head = wt.git("rev-parse", "HEAD")
    rows = _survey(c, [{"name": run["branch"], "state": "STOPPED", "tip": head, "worktree": str(wt.path),
                        "report": str(c / "scratch" / "reports" / "w1a-PB1-report.md")}], t0)
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir(parents=True)
    coord.write_json(atts / "000001-a1.json", {
        "id": "000001-a1", "branch": run["branch"], "head": head, "worktree": str(wt.path), "rc": land_lane.EXIT_CONFLICT,
        "end_head": head, "verdict": verdict_line.render("CONFLICT", run["branch"]), "collected": False})
    started, said = [], []
    _tick(c, rows, started, said, t0, brief_for=lambda b: inc["brief"])
    found = [j for j in jobs.load(c) if j.role == "conflict" and j.subject == run["branch"]]
    expect.equal("the review lane's tick registers ONE conflict finisher job at the stop's head and starts it once",
                 ([j.head for j in found], len(started)), ([head], 1))
    if not found:
        return
    job = found[0]
    expect.equal("the job is the lane's: its exit is its result, its deadline the STOPPED row's, the run's",
                 (job.ends_at_exit, job.deadline_min, job.round), (True, run["ceiling_min"], run["round"]))
    wt.commit(inc["merge_subject"], allow_empty=True)   # the finisher's merge of main; then its runner died with the host
    merged = wt.git("rev-parse", "HEAD")
    spawned = _jobs_step(c, rows, said)
    job = jobs.get(c, job.id)
    mine = spawned.of(job.id)
    expect.equal("within one tick of the jobs step the dead finisher is resumed (1 of RESUME_MAX), a new runner of the "
                 "same job on a new prompt, never a second finisher",
                 (job.resumes, job.outcome, len(mine), mine[0][4:6] if mine else None),
                 (1, None, 1, ["run", job.id]))
    prompt = _prompt(mine[0]) if mine else ""
    expect("its prompt is the lane's preamble at its merge commit (continue from here, end as the brief says), then "
           "its own brief",
           prompt.startswith(f"RESUMED BY THE LANE (resume 1 of {jobs.RESUME_MAX})") and f"- {merged} "
           f"{inc['merge_subject']}" in prompt and "The tree is clean. Continue from here" in prompt
           and "End as the brief below says" in prompt and inc["brief"] in prompt, prompt[:900])
    expect("its agent is a fresh agent at the job's last commit", _fresh_session(job),
           str(job_step.resume_argv(job.argv or [], job.resumes)))
    again: list = []
    _tick(c, rows, again, said, t0)
    expect.equal("the lane starts no conflict finisher beside it: the job has the head",
                 (again, [j.id for j in jobs.load(c) if j.role == "conflict" and j.subject == run["branch"]]),
                 ([], [job.id]))


def case_020_replay_a_reviewer_dead_with_no_verdict_is_resumed_never_restarted_then_its_branch_held(expect):
    inc = REVIEW_LANE["reviewer-dead-with-no-verdict"]
    run = inc["run"]
    c = _cdir("b")
    t0 = dt.datetime(2026, 12, 13, 19, 0, tzinfo=dt.timezone.utc)
    wt = ScratchRepo.init(c.parent / "wt" / "b1", branch=run["branch"])
    wt.commit("the train's tip", allow_empty=True)
    head = wt.git("rev-parse", "HEAD")
    rows = _survey(c, [{"name": run["branch"], "state": "WAITING FOR REVIEW", "tip": head, "worktree": str(wt.path),
                        "report": str(c / "scratch" / "reports" / "w1t-PB1-report.md")}], t0)
    started, said = [], []
    _tick(c, rows, started, said, t0)
    found = [j for j in jobs.load(c) if j.role == "reviewer" and j.subject == run["branch"]]
    expect.equal("the tick registers ONE reviewer job, round 1, and starts it once",
                 ([(j.head, j.round) for j in found], len(started)), ([(head, run["round"])], 1))
    if not found:
        return
    jid = found[0].id
    expect.equal("its deadline is the WAITING FOR REVIEW row's, the run's ceiling", found[0].deadline_min,
                 run["ceiling_min"])
    for k in range(1, jobs.RESUME_MAX + 1):
        spawned = _jobs_step(c, rows, said)   # its runner died with no verdict: the jobs step resumes it
        job = jobs.get(c, jid)
        mine = spawned.of(jid)
        expect.equal(f"dead with no verdict: resumed ({k} of RESUME_MAX), a fresh agent", (job.resumes, job.outcome,
                     len(mine), _fresh_session(job)), (k, None, 1, True))
        expect(f"resume {k}'s prompt is the lane's preamble above the reviewer's own brief",
               bool(mine) and _prompt(mine[0]).startswith(f"RESUMED BY THE LANE (resume {k} of {jobs.RESUME_MAX})")
               and "End as the brief below says" in _prompt(mine[0]) and "BRANCH REVIEWER" in _prompt(mine[0]))
        n = len(started)
        _tick(c, rows, started, said, t0)
        expect(f"after resume {k} the review lane starts no reviewer beside it, from nothing or otherwise",
               len(started) == n and any(f"{run['branch']}: its reviewer is running" in s for s in said), str(said[-3:]))
    spawned = _jobs_step(c, rows, said)
    job = jobs.get(c, jid)
    expect.equal("dead after RESUME_MAX resumes: PARKED, nothing started", (job.outcome, spawned.of(jid)), ("PARKED", []))
    n = len(started)
    _tick(c, rows, started, said, t0)
    holds = [x for x in coord.review_lane_holds(c) if x["branch"] == run["branch"]]
    expect("the lane HOLDS the branch, naming the parked job, and starts no third agent",
           len(started) == n and len([j for j in jobs.load(c) if j.subject == run["branch"]]) == 1
           and len(holds) == 1 and jid in holds[0]["why"] and "recovery is exhausted" in holds[0]["why"]
           and holds[0].get("kind") == review_lane.REVIEW, f"{holds} {said[-3:]}")
    expect("the hold is the enqueue unit's work", any(w.startswith(f"review lane holds: {run['branch']}")
                                                      for w in review_lane.agent_work(c, t0)),
           str(review_lane.agent_work(c, t0)))


def case_030_replay_a_review_ended_with_no_verdict_twice_at_one_head_is_held_from_the_jobs_alone(expect):
    inc = REVIEW_LANE["review-ended-with-no-verdict-twice"]
    c = _cdir("c")
    branch, head = inc["branch"], _h(inc["head"])
    ended = dt.datetime.fromisoformat(inc["ended"])
    rows = _survey(c, [{"name": branch, "state": "WAITING FOR REVIEW", "tip": head, "worktree": str(c.parent / "wt"),
                        "report": str(c / "scratch" / "reports" / "w1c-PB1-report.md")}], ended)
    jobs.jobs_dir(c).mkdir(parents=True)
    for r in inc["runs"]:   # each reviewer job as the jobs directory holds it once its runner recorded its end
        began = dt.datetime.fromisoformat(r["started"]).timestamp()
        coord.write_json(jobs.jobs_dir(c) / f"{r['id']}.json", {
            "id": r["id"], "subject": branch, "role": "reviewer", "started": began, "heartbeat": ended.timestamp(),
            "worktree": str(c.parent / "wt"), "branch": branch, "head": head, "pid": DEAD_PID,
            "logs": [str(c / "logs" / f"job-{r['id']}-0.log")], "why": "round 1",
            "argv": ["claude", "-p", "--agent", "cobol-reviewer", "--session-id", f"s-{r['id'][:6]}"],
            "deadline_min": 90, "account": owner.mine(c), "ends_at_exit": True, "round": 1,
            "findings": str(c / "scratch" / f"review-{branch}.jsonl"), "outcome": "ENDED", "rc": inc["rc"],
            "ended": ended.timestamp(), "end_head": head, "verdict": None, "end": None})
    started, said = [], []
    _tick(c, rows, started, said, ended)
    holds = [x for x in coord.review_lane_holds(c) if x["branch"] == branch]
    expect("two reviewers ended with no verdict at one head: the lane HOLDS the branch and starts no third",
           started == [] and len(holds) == 1 and f"2 reviewers ended with no verdict at {head[:12]} "
           f"(exit {inc['rc']})" in holds[0]["why"], f"{holds} {said}")
    expect("read from the jobs alone: the lane keeps no run record", not (review_lane.lane_dir(c) / "runs").exists())


def _plant_runs(c: Path, inc: dict) -> tuple[list[dict], dict[str, dict]]:
    """The live directory as the review lane left it (`inc`): the survey a minute before `at`, the collected landing
    attempts of the two stops, the held branch's hold, the lane's last tick, the reviewed branch's findings file, and the
    run records with their prompts. -> (the survey's rows, each record by its id)."""
    at = dt.datetime.fromisoformat(inc["at"])
    fp = c / "scratch" / "review-c1.jsonl"
    review_findings.start(fp, 1, "c1", _h("c1"), "lane-review-c1-r1-851")
    review_findings.finding(fp, 1, json.dumps({"file": "x.py", "line": 3, "category": "c", "severity": "high",
                                               "summary": "s", "failure_scenario": "f"}))
    review_findings.verdict(fp, 1)

    def wt(b: str) -> str:
        return str(c.parent / "wt" / b)
    rows = [{"name": b, "state": s, "tip": _h(t), "worktree": wt(b), "report": f"r-{b}.md",
             **({"findings_file": str(fp)} if b == "c1" else {})} for b, s, t in inc["rows"]]
    _survey(c, rows, at - dt.timedelta(minutes=1), order=["h1"])
    atts = land_lane.lane_dir(c) / land_lane.ATTEMPTS
    atts.mkdir()
    for n, b, rc, word in ((1, "e1", 4, "CONFLICT"), (2, "f1", 6, "REFUSED")):
        coord.write_json(atts / f"00000{n}-{b}.json", {"id": f"00000{n}-{b}", "branch": b, "head": _h(b),
                                                       "worktree": wt(b), "rc": rc, "end_head": _h(b),
                                                       "verdict": verdict_line.render(word, b), "collected": True})
    lane = c / coord.REVIEW_LANE_DIR
    (lane / coord.REVIEW_LANE_HOLDS).mkdir(parents=True)
    coord.write_json(lane / coord.REVIEW_LANE_HOLDS / "d1.json",
                     {"branch": "d1", "head": _h("d1"), "kind": "review", "why": "2 reviewers ended with no verdict",
                      "collected": False, "findings": str(c / "scratch" / "review-d1.jsonl"), "at": at.isoformat()})
    coord.write_json(lane / "last-tick.json", {"at": (at - dt.timedelta(minutes=2)).isoformat()})
    runs, prompts = lane / "runs", lane / "prompts"
    runs.mkdir()
    prompts.mkdir()
    records: dict[str, dict] = {}
    for rid, kind, branch, head, end, more in inc["runs"]:
        rec = {"id": rid, "kind": kind, "branch": branch, "head": _h(head), "worktree": wt(branch),
               "report": f"r-{branch}.md", "prev_head": None, "restart": False,
               "findings": str(fp if kind == "findings" else c / "scratch" / f"review-{branch}.jsonl"),
               "scratch": str(c / "scratch" / f"{kind}-{branch}"), "label": f"lane-{kind}-{branch}-r1-{int(rid[:6])}",
               "why": f"a {kind}", "argv": ["claude", "-p", "--agent", "cobol-reviewer" if kind == "review" else
                                            "cobol-finisher", "--session-id", f"s-{rid[:6]}"],
               "cwd": "E:/COBOL", "log": str(c / "logs" / f"review-lane-{rid}.log"), "prompt": str(prompts / f"{rid}.md"),
               "ceiling_min": 90 if kind == "review" else 240,
               "started": f"{rid[7:11]}-{rid[11:13]}-{rid[13:15]}T{rid[16:18]}:{rid[18:20]}:{rid[20:22]}+00:00",
               "pid": RUNNER_PIDS.get(rid, DEAD_PID), "collected": False, **more,
               **({k: _h(v) if k == "end_head" and v else v for k, v in end.items()} if end else {})}
        (prompts / f"{rid}.md").write_text(f"THE PROMPT of {rid}\n", encoding="utf-8", newline="\n")
        coord.write_json(runs / f"{rid}.json", rec)
        records[rid] = rec
    return rows, records


def case_040_replay_the_live_run_records_are_adopted_once_as_jobs_their_runners_kept(expect):
    inc = REVIEW_LANE["adoption-20261213"]
    c = _cdir("d")
    at = dt.datetime.fromisoformat(inc["at"])
    rows, records = _plant_runs(c, inc)
    runs = review_lane.lane_dir(c) / "runs"
    live = set(RUNNER_PIDS)
    started, said = [], []
    with Runners(set(RUNNER_PIDS.values())):
        _tick(c, rows, started, said, at, max_agents=5)
    adopted = {j.id: j for j in jobs.load(c) if j.id in records}
    expect.equal("one tick adopts every run record as a job of the same id, and leaves no record",
                 (sorted(adopted), sorted(p.name for p in runs.glob("*.json"))), (sorted(records), []))
    if len(adopted) != len(records):
        return
    expect.equal("the runs with no end are the jobs with no result; every ended run is an ENDED job, who ended it kept",
                 ({i for i, j in adopted.items() if j.outcome is None},
                  {i: (j.outcome, j.end or f"exit {j.rc}") for i, j in adopted.items() if i not in live}),
                 (live, {i: ("ENDED", (end or {}).get("outcome") or f"exit {(end or {}).get('rc')}")
                         for i, _, _, _, end, _ in inc["runs"] if i not in live}))
    expect("each job keeps its run's role, branch, head, round, findings file, command, deadline, log, prompt and the "
           "lane's marks", all((j.role, j.subject, j.head, j.round, j.findings, j.argv, j.deadline_min, j.logs, j.brief,
                                j.published, j.judged, j.ends_at_exit)
                               == (review_lane.JOB_ROLE[r["kind"]], r["branch"], r["head"], r["round"], r["findings"],
                                   r["argv"], r["ceiling_min"], [r["log"]], r["prompt"], r.get("published"),
                                   bool(r.get("judged")), True)
                               for i, j in adopted.items() for r in [records[i]]), "")
    expect("a run with no end stays alive under its own runner (the adoption beats its job while that runner runs)",
           all(jobs.alive(adopted[i], at.timestamp(), stands=lambda job: True) and adopted[i].heartbeat == at.timestamp()
               for i in live), str([(adopted[i].heartbeat, at.timestamp()) for i in live]))
    news = [j for j in review_lane.agents(jobs.load(c)) if j.id not in records]
    expect.equal("no second agent starts for a run with no end: the tick starts the stops' finishers and the waiting "
                 "review only", (sorted((review_lane.kind_of(j), j.subject) for j in news), len(started)),
                 ([(review_lane.CONFLICT, "e1"), (review_lane.REFUSAL, "f1"), (review_lane.REVIEW, "b1")], 3))
    expect("... and says why for each live one", any("c1: its findings finisher is running" in s for s in said)
           and any("g1: its reviewer is running" in s for s in said), str(said))
    # The reviewer's runner, `review_lane.py run <record>`, ends: as that code does, it writes the end into its record
    # (land_lane.update writes a record it does not find), and the next pass records it on the job.
    g1 = "000853-20261213T192500Z-review-g1"
    land_lane.update({**records[g1], "_path": str(runs / f"{g1}.json")},
                     {"rc": 0, "ended": (at + dt.timedelta(minutes=3)).isoformat(), "end_head": _h("91"),
                      "verdict": "CLEAN"})
    with Runners({RUNNER_PIDS["000852-20261213T190409Z-findings-c1"]}):
        spawned = _jobs_step(c, rows, said)
    done = jobs.get(c, g1)
    c1 = "000852-20261213T190409Z-findings-c1"
    expect.equal("the runner's own end, written after the adoption, is recorded on its job by the next pass, and its "
                 "record removed; the findings finisher whose runner still runs is not resumed",
                 (done.outcome, done.rc, done.verdict, done.end_head, [p.name for p in runs.glob("*.json")],
                  spawned.of(g1), spawned.of(c1)), ("ENDED", 0, "CLEAN", _h("91"), [], [], []))
    expect("the directory stays while an adopted run's runner runs (its end is written there)", runs.is_dir())
    # The findings finisher's runner dies with no end (a host restart): its job is dead, and the jobs step resumes it.
    with Runners(set()):
        spawned = _jobs_step(c, rows, said)
    job = jobs.get(c, c1)
    mine = spawned.of(c1)
    expect.equal("a runner gone with no end: its job is resumed (1 of RESUME_MAX) under the jobs runner, a fresh "
                 "agent", (job.resumes, job.outcome, len(mine), _fresh_session(job)), (1, None, 1, True))
    expect("the resumed agent's prompt is the lane's preamble above the run's own prompt",
           bool(mine) and _prompt(mine[0]).startswith("RESUMED BY THE LANE")
           and _prompt(mine[0]).endswith(f"THE PROMPT of {c1}\n"), _prompt(mine[0])[-300:] if mine else "")
    expect("no record is left and no runner of one runs: the directory is gone", not runs.exists())


def case_050_replay_the_readers_answer_over_the_adopted_directory_as_over_the_run_records(expect):
    inc = REVIEW_LANE["adoption-20261213"]
    c = _cdir("e")
    at = dt.datetime.fromisoformat(inc["at"])
    rows, records = _plant_runs(c, inc)
    said: list[str] = []
    with Runners(set(RUNNER_PIDS.values())):
        spawned = _jobs_step(c, rows, said, at)
    expect.equal("one jobs step adopted every record, left none and started nothing (the live runs' runners run)",
                 (sorted(j.id for j in jobs.load(c)),
                  [p.name for p in (review_lane.lane_dir(c) / "runs").glob("*.json")], spawned.argvs),
                 (sorted(records), [], []))
    root = str(c.parent)

    def norm(line: str) -> str:
        return line.replace(root, "<root>").replace("\\", "/")
    js = review_lane.view(c).jobs
    stall: list[str] = []
    review_lane.stalled(c, rows, js, at, stall.append)
    review_lane.stalled(c, rows, js, at + dt.timedelta(minutes=review_lane.IDLE_ALERT_MIN + 1), stall.append)
    got = {"paths": [[p.path, p.step, p.head, norm(p.why)] for p in landing_driver.paths(c, owner.mine(c))],
           "agent_work": [norm(w) for w in review_lane.agent_work(c, at)],
           "status": [norm(s) for s in review_lane.status_lines(
               c, at, publication_of=lambda wt, b, t: review_lane.Publication(review_lane.PUSHED, t))],
           "stall": [norm(s) for s in stall]}
    for what in ("paths", "agent_work", "status", "stall"):
        expect.equal(f"{what}: the same answers over the adopted directory as the run-record readers gave",
                     got[what], inc["pinned"][what])


def case_060_a_carried_part_gets_no_agent_from_the_review_lane_s_start_or_the_jobs_step_s_resume(expect):
    """(F) DESIGN-landing-pipeline.md section 7.4: a row the survey reads carried is its carrier's, so no lane step starts
    an agent on it. The review lane's START starts no registered job of it (`due_starts` reads no state: the tick keeps
    the carried rows off every arm, beside the HELD ones), and the jobs step resumes no dead job of it (it waits,
    untouched, as a HELD branch's does). CONTROL: the same parts as the survey reads them with no carrier: the review
    lane starts the registered job, and the jobs step resumes the dead one."""
    t0 = dt.datetime.now(dt.timezone.utc)
    for carrier in ("integration-all", ""):
        c = _cdir("carried" if carrier else "carried-control")
        brief = c / "scratch" / "red-gate-brief.md"
        brief.write_text("the lane's record of the red gate\n", encoding="utf-8", newline="\n")
        heads = {"w1a-due": _h("d1"), "w1b-dead": _h("e2")}
        # The worktrees are names under the case's own scratch, absolute on every host: the jobs step is the real one and
        # runs git in a job's worktree, and a path of one host's form is a relative one on another, inside this tree.
        wt = {b: str(c.parent / "wt" / b) for b in heads}
        due = jobs.register(c, subject="w1a-due", role=jobs.RED_GATE, now=t0.timestamp() - jobs.DUE_GRACE_S - 60,
                            worktree=wt["w1a-due"], head=heads["w1a-due"], job_id="red-w1a-due",
                            argv=["claude", "-p"], brief=str(brief))
        dead = jobs.register(c, subject="w1b-dead", role="main", now=t0.timestamp() - 2 * jobs.HEARTBEAT_MAX_S,
                             worktree=wt["w1b-dead"], head=heads["w1b-dead"], job_id="main-w1b-dead", pid=DEAD_PID,
                             argv=["claude", "-p"], brief=str(brief))
        why = f"contained in {carrier} (a hand integration, DECISION), which lands it" if carrier else "parked"
        rows = _survey(c, [{"name": b, "state": "IN FLIGHT" if carrier else "DECISION", "carrier": carrier, "why": why,
                            "tip": head, "worktree": wt[b], "report": str(c / "scratch" / "reports" / f"{b}.md")}
                           for b, head in heads.items()], t0)
        started: list = []
        said: list = []
        _tick(c, rows, started, said, t0)
        spawned = _jobs_step(c, rows, said)
        expect.equal(f"{'carried by ' + carrier if carrier else 'CONTROL, carried by nothing'}: the registered job "
                     f"{'is not' if carrier else 'is'} started and the dead one {'not ' if carrier else ''}resumed",
                     (len(started), jobs.started(jobs.get(c, due.id)), len(spawned.of(dead.id)),
                      jobs.get(c, dead.id).resumes),
                     (0, False, 0, 0) if carrier else (1, True, 1, 1))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
