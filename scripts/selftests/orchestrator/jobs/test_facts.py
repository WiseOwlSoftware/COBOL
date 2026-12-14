#!/usr/bin/env python3
"""Cases of what a job record holds between its registration and the lane's close, and of where a closed job goes
(DESIGN-landing-pipeline.md sections 8.4 and 10.1): THE FACTS OF A JOB, each written at its source, and what one start
did in its worktree, read from the records its own tools leave there (a real repository: the merge commit, the gate
runs of the run store, the pushes in the reflog of the remote-tracking ref); the phases of a job's wall time (the gaps
between consecutive facts, which sum to it), their table per role and the line of a finisher in flight past its
phase; THE RETIRED STORE, the replay of the jobs directory `jobs-directory-20261214` (`fixtures.INCIDENTS`): one tick
retires exactly the jobs the lanes read no more, the next retires nothing and journals nothing, a job a standing MAIN
RED record names stays, and a retired id registered again is the retired job, back beside the live ones; and what the
lanes' lines tell of a job with no result that is not running. Every case fails on the code before the change, which
has none of these functions; each control arm shows the reading that code gave.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_facts.py"""
from __future__ import annotations

import datetime as dt
import os
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import coord  # noqa: E402
import gate_runs  # noqa: E402  (scripts/: the run store's names)
import lane_health  # noqa: E402
import lane_measure  # noqa: E402
import owner  # noqa: E402
import review_lane  # noqa: E402
import train_lane  # noqa: E402  (the MAIN RED record's name)
import train_state  # noqa: E402  (the account lane's journal)

from fixtures import INCIDENTS  # noqa: E402

#: The clock of every case, planted: no case reads the wall clock.
T0 = 1_797_000_000
DAY = 86400
REPO = Path("repo")
#: A runner that is gone: no process has this pid (no Windows pid is odd, and it is over Linux's largest pid_max).
GONE = 2 ** 22 + 12345
BASE = "ba5e" * 10


def _cdir(tag: str) -> Path:
    c = scratch_dir(f"job-facts-{tag}-") / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    jobs.jobs_dir(c).mkdir(parents=True)
    return c


def _through(repo: ScratchRepo):
    """git in a job's worktree as the runner asks it (exit code, then stdout, or stderr of a failure), run through the
    fixture."""
    def git(*args: str) -> tuple[int, str]:
        r = repo.run(*args)
        return r.returncode, (r.stdout if r.returncode == 0 else r.stderr).strip()
    return git


def _gate_run(worktree: Path, n: int, began: float, ended: float | None) -> None:
    """One gate run of the run store as the gate leaves it: its pid file written at its start, its verdict at its end
    (none: a gate cut off)."""
    run = worktree / gate_runs.RUN_ROOT / f"{n:06d}-{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(began))}"
    run.mkdir(parents=True)
    for name, at in ((gate_runs.PID_FILE, began), (gate_runs.VERDICT_FILE, ended)):
        if at is not None:
            (run / name).write_text("{}\n", encoding="utf-8", newline="\n")
            os.utime(run / name, (at, at))


def _job(c: Path, jid: str, role: str, subject: str, started: float, *, ended: float | None = None,
         outcome: str | None = None, account: str | None = "", files: bool = False, facts: list | None = None,
         **fields) -> "jobs.Job":
    """One job record planted as its writers leave it: registered at `started`, ended at `ended` with `outcome`, its
    brief and its first start's prompt beside it when `files`. `account` "" is the reading account."""
    d = jobs.jobs_dir(c)
    brief = d / f"{jid}-brief.md"
    if files:
        for p in (brief, d / f"{jid}-0.md"):
            p.write_text(f"the text of {p.name}\n", encoding="utf-8", newline="\n")
    if facts is None:
        facts = [[jobs.REGISTERED, started], *([[jobs.END, ended]] if ended is not None else [])]
    return jobs.save(c, jobs.Job(jid, subject, role, started, ended or started, brief=str(brief) if files else None,
                                 outcome=outcome, ended=ended, account=owner.mine(c) if account == "" else account,
                                 facts=facts, **fields))


# ── the facts of a job ─────────────────────────────────────────────────────
def case_010_a_start_s_acts_are_read_from_its_worktree_and_each_fact_is_written_at_its_source(expect):
    """Section 10.1: a conflict finisher's hour was one number, its start to its end. Each fact is written where it
    happens (`register`, `start_completed`, `finish`, `end_start`, `close_job`), and what the start did in its worktree
    is read as it ends from what git and the gate leave there (`worktree_acts`), in a real repository here."""
    root = scratch_dir("job-facts-acts-")
    repo = ScratchRepo.init(root / "wt")
    repo.commit("the base", {"a.txt": "a\n"}, when=T0)
    origin = repo.origin(root / "origin.git")
    repo.git("push", "-q", "origin", "main", when=T0)
    repo.git("checkout", "-q", "-b", "b1")
    repo.commit("the work", {"b.txt": "b\n"}, when=T0 + 100)
    repo.git("push", "-q", "origin", "b1", when=T0 + 110)        # before the start: no act of it
    head = repo.git("rev-parse", "HEAD")
    other = ScratchRepo.clone(origin.path, root / "another")      # another's push, which this worktree only fetches
    other.git("checkout", "-q", "b1")
    other.commit("another's commit", {"d.txt": "d\n"}, when=T0 + 650)
    other.git("push", "-q", "origin", "b1", when=T0 + 660)
    repo.git("fetch", "-q", "origin", when=T0 + 700)             # moves the remote-tracking ref: no push of this start
    repo.git("merge", "-q", "--ff-only", "origin/b1")
    repo.git("checkout", "-q", "main")
    repo.commit("main moves", {"c.txt": "c\n"}, when=T0 + 200)
    repo.git("checkout", "-q", "b1")
    repo.git("merge", "-q", "--no-ff", "-m", "merge main", "main", when=T0 + 900)
    _gate_run(repo.path, 1, T0 + 300, T0 + 400)                  # before the start: no act of it
    _gate_run(repo.path, 2, T0 + 1000, T0 + 2200)
    _gate_run(repo.path, 3, T0 + 2300, None)                     # cut off: a start and no end
    repo.git("push", "-q", "origin", "b1", when=T0 + 2500)
    since = float(T0 + 600)
    acts = jobs.worktree_acts(str(repo.path), "b1", head, since, git=_through(repo))
    expect.equal("a start's acts, oldest first: the merge commit the branch gained over the job's head, each gate run "
                 "begun since the start (one with no verdict has only its start) and each push of the branch (a fetch "
                 "that moved the same ref is no push); nothing from before the start",
                 acts, [[jobs.MERGE, T0 + 900.0], [jobs.GATE_START, T0 + 1000.0], [jobs.GATE_END, T0 + 2200.0],
                        [jobs.GATE_START, T0 + 2300.0], [jobs.PUSH, T0 + 2500.0]])
    expect.equal("what cannot be read is no fact: a worktree git refuses gives its gate runs alone, a job with no "
                 "worktree nothing, and a start that began after the last act nothing",
                 (jobs.worktree_acts(str(repo.path), "b1", head, since, git=lambda *a: (128, "fatal: not a repository")),
                  jobs.worktree_acts(None, "b1", head, since),
                  jobs.worktree_acts(str(repo.path), "b1", head, T0 + 2600.0, git=_through(repo))),
                 ([[jobs.GATE_START, T0 + 1000.0], [jobs.GATE_END, T0 + 2200.0], [jobs.GATE_START, T0 + 2300.0]], [], []))
    c = _cdir("sources")
    job = jobs.register(c, subject="b1", role="conflict", now=T0 + 500, job_id="000001-conflict-b1",
                        worktree=str(repo.path), branch="b1", head=head)
    jobs.update(c, job.id, lambda j: jobs.start_completed(j, {"start": 0, "log": str(c / "logs" / "x.log")},
                                                          os.getpid(), since))
    jobs.finish(c, job.id, "DONE", prose="merged main", now=T0 + 2550)
    jobs.end_start(c, job.id, rc=0, end_head=head, now=T0 + 2600, acts=acts)
    job = jobs.close_job(c, job.id, head, now=T0 + 3000)
    expect.equal("each fact is on the record in the order it happened, written at its source: the registration, the "
                 "start, the start's acts with its end, the agent's finish, the lane's close",
                 job.facts, [[jobs.REGISTERED, T0 + 500], [jobs.START, since], [jobs.FINISH, T0 + 2550], *acts,
                             [jobs.END, T0 + 2600], [jobs.CLOSE, T0 + 3000]])
    expect("every kind a writer writes is a kind of FACTS", {k for k, _ in job.facts} <= set(jobs.FACTS), str(job.facts))
    got = lane_measure.phases(job)
    expect.equal("the phases are the gaps between consecutive facts in time, each under the phase the earlier fact "
                 "begins, a cut-off gate's wait counted as gating",
                 got, {"waiting for its start": 100.0, "at work, before its first recorded act": 300.0,
                       "after its merge": 100.0, "gating": 1400.0, "after a gate": 100.0, "after its push": 50.0,
                       "after its finish": 50.0, "ended, waiting for the lane": 400.0})
    expect.equal("so they sum to the job's wall time, its registration to the lane's close", sum(got.values()), 2500.0)
    expect.equal("a job with one fact, or none (every record written before the facts were), has no phase",
                 (lane_measure.phases(jobs.Job("x", "b", "conflict", T0, T0, facts=[[jobs.REGISTERED, T0]])),
                  lane_measure.phases(jobs.Job("y", "b", "conflict", T0, T0))), ({}, {}))


def case_020_the_runner_writes_a_start_s_acts_with_its_end_and_a_reading_that_fails_loses_no_end(expect):
    """Section 10.1: the runner reads the worktree as its agent exits, while the worktree still holds the records, and
    writes the acts in the same write as the end. The reading is a measurement: whatever it meets, the end is recorded
    (a job with no end recorded is a dead job, which the lane resumes)."""
    c = _cdir("runner")
    stub = c.parent / "stub.py"
    stub.write_text("import sys\nsys.stdin.read()\nsys.exit(0)\n", encoding="utf-8", newline="\n")
    wt = ScratchRepo.init(c.parent / "wt")
    wt.commit("the head", allow_empty=True)
    head = wt.git("rev-parse", "HEAD")

    def run(name: str, reading) -> "jobs.Job":
        jobs.register(c, subject=name, role="conflict", job_id=name, head=head, worktree=str(wt.path), branch=name,
                      argv=[sys.executable, str(stub)], ends_at_exit=True, pid=os.getpid())   # its start, this runner's
        prompt = c / f"{name}.prompt"
        prompt.write_text("the brief\n", encoding="utf-8", newline="\n")
        real, jobs.worktree_acts = jobs.worktree_acts, reading
        try:
            jobs.run_job(c, name, prompt)
        finally:
            jobs.worktree_acts = real
        return jobs.get(c, name)

    asked: list = []
    poll, jobs.POLL_S = jobs.POLL_S, 0.05
    try:
        read = run("R1", lambda worktree, branch, at, since: asked.append((worktree, branch, at)) or [[jobs.PUSH, 7.0]])

        def broken(worktree, branch, at, since):
            raise RuntimeError("the run store is not what it was")
        lost = run("R2", broken)
    finally:
        jobs.POLL_S = poll
    expect.equal("the runner asks for the acts of the worktree, branch and head its job names, and writes them before "
                 "the end in one write", (asked, [k for k, _ in read.facts], read.outcome),
                 ([(str(wt.path), "R1", head)], [jobs.REGISTERED, jobs.PUSH, jobs.END], jobs.ENDED))
    expect.equal("a reading that raises costs the acts and nothing else: the end is recorded, the job ENDED with its "
                 "exit code", ([k for k, _ in lost.facts], lost.outcome, lost.rc),
                 ([jobs.REGISTERED, jobs.END], jobs.ENDED, 0))


# ── the phases ───────────────────────────────────────────────────────
def _ended(jid: str, role: str, *facts: tuple[str, float], account: str = "mythos", outcome: str | None = "ENDED"):
    return jobs.Job(jid, f"b-{jid}", role, T0 + facts[0][1] if facts else T0, T0, outcome=outcome, account=account,
                    facts=[[kind, T0 + at] for kind, at in facts])


def case_030_the_measurement_prints_where_each_role_s_wall_time_went_the_conflict_finisher_first(expect):
    """Section 10.1: per role, each phase's jobs, median and 90th percentile in minutes and its share of the role's
    wall time. The replay of the recorded directory's other property: no record of it carried a fact, and a job with no
    facts is counted apart, never as a job whose phases took no time."""
    inc = INCIDENTS["jobs-directory-20261214"]
    R, S, M, G, E, P, X, C = (jobs.REGISTERED, jobs.START, jobs.MERGE, jobs.GATE_START, jobs.GATE_END, jobs.PUSH,
                              jobs.END, jobs.CLOSE)
    measured = [
        _ended("c1", "conflict", (R, 0), (S, 60), (M, 660), (G, 720), (E, 1920), (P, 1980), (X, 2040), (C, 2640)),
        _ended("c2", "conflict", (R, 0), (S, 120), (G, 420), (E, 2220), (X, 2280)),
        _ended("c3", "conflict", (R, 0), (S, 30), (X, 930)),
        _ended("r1", "reviewer", (R, 0), (S, 12), (X, 312)),
    ]
    as_recorded = [_ended("c0", "conflict"), _ended("r0", "reviewer"), _ended("r9", "reviewer", (R, 0))]
    in_flight = _ended("c9", "conflict", (R, 0), (S, 60), outcome=None)
    table = lane_measure.phase_table([*measured, *as_recorded, in_flight])
    expect.equal("the recorded directory held no fact, so its jobs have no phase: each is counted apart, and a job "
                 "with no result is not in the table",
                 (inc["facts"], {role: (t["jobs"], t["unmeasured"]) for role, t in table.items()}),
                 (0, {"conflict": (3, 1), "reviewer": (1, 2)}))
    conflict = table["conflict"]
    expect.equal("the conflict role: its measured jobs' wall time, and per phase the jobs that had it, its median and "
                 "90th percentile in minutes and its share of that wall time, in the order a start meets them",
                 (conflict["wall_min"], list(conflict["phases"].items())),
                 (97.5, [("waiting for its start", {"jobs": 3, "median_min": 1.0, "p90_min": 2.0, "share": 0.036}),
                         ("at work, before its first recorded act",
                          {"jobs": 3, "median_min": 10.0, "p90_min": 15.0, "share": 0.308}),
                         ("after its merge", {"jobs": 1, "median_min": 1.0, "p90_min": 1.0, "share": 0.01}),
                         ("gating", {"jobs": 2, "median_min": 25.0, "p90_min": 30.0, "share": 0.513}),
                         ("after a gate", {"jobs": 2, "median_min": 1.0, "p90_min": 1.0, "share": 0.021}),
                         ("after its push", {"jobs": 1, "median_min": 1.0, "p90_min": 1.0, "share": 0.01}),
                         ("ended, waiting for the lane", {"jobs": 1, "median_min": 10.0, "p90_min": 10.0, "share": 0.103})]))
    expect("the shares are of one wall time: they sum to it",
           abs(sum(p["share"] for p in conflict["phases"].values()) - 1.0) < 0.005, str(conflict["phases"]))
    lines = lane_measure.render_phases(table)
    expect.equal("the conflict role prints first, whatever the others' wall time, each role with the jobs it could "
                 "not measure",
                 [ln for ln in lines if ln.startswith("  phases, ")],
                 ["  phases, conflict: 3 job(s), 1.6 h of wall time; 1 more with no facts",
                  "  phases, reviewer: 1 job(s), 0.1 h of wall time; 2 more with no facts"])
    expect("each phase is a line under its role", "    gating: 2 job(s), median 25.0 min, p90 30.0 min, 51 % of the wall "
           "time" in lines, str(lines))
    expect.equal("the 90th percentile is the nearest rank: the smallest value at or above nine tenths of them",
                 [lane_measure.percentile90(list(range(1, n + 1))) for n in (1, 2, 5, 10, 20)], [1, 2, 5, 9, 18])


def _finisher(c: Path, jid: str, gate_min: float, registered: float, *, done: bool = True, role: str = "conflict"):
    """A finisher whose gate began two minutes after its registration: ended a minute after a gate of `gate_min`
    minutes, or in flight, its record holding what a record holds while a start runs: the registration and the start."""
    facts = [[jobs.REGISTERED, registered], [jobs.START, registered + 60]]
    end = registered + 180 + gate_min * 60
    if done:
        facts += [[jobs.GATE_START, registered + 120], [jobs.GATE_END, registered + 120 + gate_min * 60], [jobs.END, end]]
    return _job(c, jid, role, f"b-{jid}", registered, ended=end if done else None, outcome="ENDED" if done else None,
                facts=facts, worktree=f"wt-{jid}", branch=f"b-{jid}", head="ab" * 20)


def case_040_a_finisher_in_flight_past_the_90th_percentile_of_its_phase_is_one_line_of_the_health_report(expect):
    """Section 10.1: the health report names a finisher whose present phase has run longer than nine tenths of that
    phase's runs in the window, read from the live records and the retired store alike. A start's acts reach the
    record only when the start ends, so the line reads the present start's acts from the job's worktree: the record of
    a finisher in its gate holds its registration and its start and nothing more."""
    c = _cdir("finishers")
    now = float(T0 + 40 * DAY)
    for n, gate_min in enumerate((10, 12, 14, 16), 1):
        _finisher(c, f"00000{n}-conflict", gate_min, now - DAY - n * 3600)
    flying = _finisher(c, "000009-conflict", 0, now - 32 * 60, done=False)
    _finisher(c, "000010-reviewer", 0, now - 32 * 60, done=False, role="reviewer")
    asked: list = []

    def gating(worktree, branch, head, since):
        """The flying finisher's worktree: a gate begun two minutes after its registration, still running."""
        asked.append((worktree, branch, head, since))
        return [[jobs.GATE_START, flying.started + 120]]
    line = lambda at, days=lane_health.WINDOW_DAYS, acts=gating: lane_health.finisher_line(c, at, days, acts)  # noqa: E731
    expect.equal(f"a phase fewer than {lane_health.PHASE_MIN} jobs of the window had has no percentile to be past",
                 line(now), None)
    fifth = _finisher(c, "000005-conflict", 18, now - 6 * DAY)
    jobs.retire(c, fifth)
    expect.equal("the fifth is in the retired store, inside the window: the line reads it there, and names the "
                 "finisher, its phase, its minutes and the percentile it is past; a reviewer is no finisher",
                 line(now),
                 f"⛔ finishers past their phase, {lane_health.WINDOW_DAYS:g} d: {flying.id} (conflict of {flying.subject}): "
                 "gating for 30 min, past the 90th percentile of 18.0 min over 5 job(s)")
    expect.equal("the present start's acts are asked of the finisher's own worktree, branch and head, since its start",
                 asked[-1], (flying.worktree, flying.branch, flying.head, flying.started + 60))
    expect.equal("the same finisher fifteen minutes into its gate is past nothing", line(now - 15 * 60), None)
    expect.equal("a window that ends before the measured jobs has none of them", line(now, days=0.5), None)
    expect.equal("the record alone would read that finisher as one that has done nothing since its start (the reading "
                 "before the worktree is asked): 31 minutes at work with no recorded act, where the window's five took "
                 "one",
                 line(now, acts=lambda *a: []),
                 f"⛔ finishers past their phase, {lane_health.WINDOW_DAYS:g} d: {flying.id} (conflict of {flying.subject}): "
                 "at work, before its first recorded act for 31 min, past the 90th percentile of 1.0 min over 5 job(s)")

    def unreadable(*a):
        raise OSError("the worktree is gone")
    expect.equal("a finisher whose worktree cannot be read is one the line says nothing of",
                 line(now, acts=unreadable), None)
    waiting = _job(c, "000011-conflict", "conflict", "b-waiting", now - 20 * 60,
                   facts=[[jobs.REGISTERED, now - 20 * 60]])
    expect.equal("a finisher that waits for its start is read from its record, and no worktree is asked for it",
                 (line(now, acts=unreadable),
                  lane_health.seen_now(waiting, unreadable) == waiting),
                 (f"⛔ finishers past their phase, {lane_health.WINDOW_DAYS:g} d: {waiting.id} (conflict of b-waiting): "
                  "waiting for its start for 20 min, past the 90th percentile of 1.0 min over 5 job(s)", True))


# ── the retired store ───────────────────────────────────────────────────�
def _events(c: Path) -> list[dict]:
    return [e for e in train_state.lane_events(c / train_state.LANES / owner.mine(c)) if e.get("event") == "jobs-retired"]


def case_050_replay_one_tick_retires_exactly_the_jobs_the_lanes_read_no_more(expect):
    """Section 8.4, the recorded directory: 877 records, every one with an outcome, 459 of them ended over seven days
    before, and every tick read them all. Planted in the recorded roles: jobs alive, ended inside the window and ended
    past it. One tick retires exactly the jobs past the window whose subject nothing reads any more; the next retires
    nothing and journals nothing."""
    inc = INCIDENTS["jobs-directory-20261214"]
    c = _cdir("retire")
    now = float(T0 + 40 * DAY)
    old, recent = now - 20 * DAY, now - 2 * DAY
    rows = [{"name": "live1"}, {"name": "origin/live2"}]
    keep = [
        _job(c, "000001-reviewer-gone-a", "reviewer", "gone-a", old),                                    # no outcome
        _job(c, "000002-conflict-gone-b", "conflict", "gone-b", recent - 600, ended=recent, outcome="ENDED"),
        _job(c, "000003-reviewer-live1", "reviewer", "live1", old - 600, ended=old, outcome="ENDED"),
        _job(c, "000004-conflict-moved", "conflict", "moved", old - 600, ended=old, outcome="DONE", branch="live2"),
        _job(c, "000005-reviewer-gone-c", "reviewer", "gone-c", old - 600, ended=old, outcome="ENDED", account="other"),
        _job(c, jobs.main_id(BASE), jobs.MAIN, jobs.main_branch(BASE), old - 600, ended=old, outcome="BLOCKED"),
    ]
    gone = [_job(c, f"0001{n:02d}-{role}-gone", role, f"gone-{role}", old - n * 3600, ended=old, outcome="ENDED",
                 files=True) for n, role in enumerate(sorted(inc["roles"]))]
    gone.append(_job(c, "000120-conflict-nobody-s", "conflict", "gone-n", old - 600, ended=old, outcome="ENDED",
                     account=None))
    red = c / train_state.LANES / owner.mine(c) / train_lane.MAIN_RED
    red.parent.mkdir(parents=True)
    coord.write_json(red, {"base": BASE, "checks": ["a check"], "job": jobs.main_id(BASE)})
    ids = lambda js: sorted(j.id for j in js)   # noqa: E731
    expect.equal("the recorded roles are the lanes' own, and before the tick one reading of the directory is every "
                 "record in it (the reading the code before gave for ever)",
                 (sorted(inc["roles"]), ids(jobs.load(c))),
                 (["bounce", "conflict", "findings", "reviewer", "turn-back"], ids([*keep, *gone])))
    said: list[str] = []
    expect.equal("a survey with no row is no evidence that a subject is closed: it retires nothing",
                 (jobs.retire_step(c, [], now, said.append), said), ([], []))
    retired = jobs.retire_step(c, rows, now, said.append)
    expect.equal("one tick retires exactly the jobs with an outcome, past the window, whose subject and branch no row "
                 "names and no MAIN RED record names, this account's and the accountless one; never a job with no "
                 "outcome, whatever its age", (sorted(retired), ids(jobs.load(c)), ids(jobs.load_retired(c))),
                 (ids(gone), ids(keep), ids(gone)))
    store = jobs.retired_dir(c)
    left = sorted(p.name for p in jobs.jobs_dir(c).iterdir() if p.is_file())
    month = time.strftime("%Y-%m", time.gmtime(gone[0].started))
    expect.equal("each retired job's record, brief and prompt are in the store's directory of the month it was "
                 "registered in, and nothing of it is left beside the live records",
                 (sorted(p.name for p in (store / month).iterdir() if p.name.startswith(gone[0].id)),
                  [n for n in left if any(n.startswith(j.id) for j in gone)]),
                 ([f"{gone[0].id}-0.md", f"{gone[0].id}-brief.md", f"{gone[0].id}.json"], []))
    expect.equal("the tick says so once and journals it once",
                 ([s for s in said if s.startswith("jobs: retired")], [(e["jobs"], e["first"], e["last"]) for e in _events(c)]),
                 ([f"jobs: retired {len(gone)} job(s) the lanes read no more, each ended over {jobs.RETAIN_DAYS} days ago, "
                   f"to {store}"], [(len(gone), retired[0], retired[-1])]))
    again: list[str] = []
    expect.equal("the next tick retires nothing, says nothing and journals nothing",
                 (jobs.retire_step(c, rows, now + 300, again.append), again, len(_events(c))), ([], [], 1))
    expect.equal("a job another step retired since it was read is moved by neither: the second retirement of one "
                 "record moves nothing and is counted by no step", jobs.retire(c, gone[1]), None)
    one = gone[0]
    expect.equal("a retired job is in no reading of the live records, and a starter that asks whether its id ever ran "
                 "is told it did", (jobs.get(c, one.id), jobs.known(c, one.id).outcome), (None, "ENDED"))
    back = jobs.register(c, subject=one.subject, role=one.role, job_id=one.id, now=now, why="a second starter")
    expect.equal("registered again, the id is the retired job, with its outcome and its own registration, back beside "
                 "the live records with its files, and out of the store",
                 ((back.outcome, back.started, back.why), jobs.get(c, one.id) == back,
                  sorted(p.name for p in jobs.jobs_dir(c).iterdir() if p.name.startswith(one.id)),
                  one.id in ids(jobs.load_retired(c))),
                 (("ENDED", one.started, one.why), True, [f"{one.id}-0.md", f"{one.id}-brief.md", f"{one.id}.json"], False))
    red.unlink()
    expect.equal("the job a MAIN RED record named stays while the record stands, and is retired once it is gone; the "
                 "job brought back is retired again, its subject still read by nothing",
                 sorted(jobs.retire_step(c, rows, now + 600, again.append)), sorted([jobs.main_id(BASE), one.id]))
    expect.equal("the measurement's window and the days a closed job is kept are one number",
                 jobs.RETAIN_DAYS, lane_health.WINDOW_DAYS)
    expect.equal("the measurement reads the account's jobs registered in its window, the retired store's among them",
                 ids(lane_measure.window_jobs(c, owner.mine(c), old - 2 * 3600, now)),
                 ids([j for j in [*keep, *gone] if j.account == owner.mine(c) and j.started >= old - 2 * 3600]))


def case_060_the_jobs_step_runs_the_housekeeping_after_its_close_at_the_step_s_own_clock(expect):
    """Section 8.4: the retirement is the last act of the landing lane's jobs step (`real_step`), at the clock the step
    is handed, and a failure of it is said and never raised into the tick."""
    c = _cdir("step")
    now = float(T0 + 40 * DAY)
    gone = _job(c, "000001-conflict-gone", "conflict", "gone", now - 20 * DAY, ended=now - 19 * DAY, outcome="ENDED")
    kept = _job(c, "000002-conflict-recent", "conflict", "gone", now - 3 * DAY, ended=now - 2 * DAY, outcome="ENDED")
    said: list[str] = []
    jobs.real_step(c, REPO, [{"name": "live1"}], said.append, now - 15 * DAY)
    early = sorted(j.id for j in jobs.load(c))
    jobs.real_step(c, REPO, [{"name": "live1"}], said.append, now)
    expect.equal("a step at a clock inside the job's window keeps it; the step at a clock past it retires it, and "
                 "keeps the one that ended inside the window",
                 (early, sorted(j.id for j in jobs.load(c)), [j.id for j in jobs.load_retired(c)]),
                 ([gone.id, kept.id], [kept.id], [gone.id]))
    real, jobs.retire = jobs.retire, lambda cdir, job: (_ for _ in ()).throw(OSError("the store is read-only"))
    try:
        jobs.real_step(c, REPO, [{"name": "live1"}], said.append, now + 30 * DAY)
    finally:
        jobs.retire = real
    expect("a job the store refuses is said, stays where every reader finds it, and the tick goes on",
           any(s == f"jobs: {kept.id}: not retired (OSError: the store is read-only)" for s in said)
           and [j.id for j in jobs.load(c)] == [kept.id], str(said))


# ── what is told of a job with no result ──────────────────────────────────────────────
def case_070_a_job_that_waits_is_told_as_waiting_with_what_it_waits_for(expect):
    """The lanes' lines said a job "is running" from its record's missing outcome alone, so a finisher registered and
    refused its worktree, or never started, read as running for as long as it waited. Each line now says what the job
    waits for, in the words its refused start wrote, through the one reader of a job (`jobs.narration`)."""
    now = float(T0)
    head = "ab" * 20
    lease = "E:/wt/b1 is leased to pid 4242 (train) since 2026-12-13T19:00:00Z"

    def job(jid: str, role: str, heartbeat: float = now - 600, **fields) -> "jobs.Job":
        return jobs.Job(jid, "b1", role, now - 600, heartbeat, head=head, argv=["claude"], ends_at_exit=True, **fields)
    refused = job("000001-conflict-b1", "conflict", refused=lease)
    registered = job("000002-refusal-b1", jobs.REFUSAL)
    dead = job("000003-conflict-b1", "conflict", pid=GONE, logs=["x.log"])
    running = job("000004-reviewer-b1", "reviewer", pid=os.getpid(), logs=["x.log"], heartbeat=now)
    expect.equal("one reader says how each stands: a refused start waits for its worktree in the refusal's own words, "
                 "a job never started is registered and not started, a started one whose runner is gone is DEAD, a "
                 "live one alive",
                 (jobs.narration(refused, now), jobs.narration(registered, now), jobs.narration(dead, now),
                  jobs.narration(running, now, stands=lambda j: True)),
                 (f"waiting for its worktree ({lease})", "registered, not started", "DEAD", "alive"))
    expect.equal("the reading the code before gave of the first three, and still gives where only dead or alive is "
                 "asked (the jobs step's recovery): DEAD",
                 [jobs.standing(j, now) for j in (refused, registered, dead)], ["DEAD", "DEAD", "DEAD"])
    row = {"name": "b1", "tip": head}
    expect.equal("the conflict plan says a refused finisher is not running and what it waits for, and a dead one is "
                 "running (the jobs step resumes it)",
                 (review_lane.plan_conflict(row, [refused]).why, review_lane.plan_conflict(row, [dead]).why),
                 (f"its conflict finisher ({refused.id}) is not running: waiting for its worktree ({lease})",
                  f"its conflict finisher ({dead.id}) is running"))
    expect.equal("a stop's plan says a registered finisher is not started",
                 review_lane.plan_stop(review_lane.REFUSAL, row, [registered]).why,
                 f"its refusal finisher ({registered.id}) is not running: registered, not started")
    waiting = job("000005-reviewer-b1", "reviewer", refused=lease)
    at = dt.datetime.fromtimestamp(now, dt.timezone.utc)
    expect.equal("the review plan says a refused reviewer is not running, and the status line's word for it is the "
                 "same reader's",
                 (review_lane.plan_review(row, Path("coord"), [waiting], at, lambda s: None).why,
                  review_lane.end_word(waiting, now), review_lane.end_word(dead, now)),
                 (f"its reviewer is not running: waiting for its worktree ({lease})",
                  f"waiting for its worktree ({lease})", "RUNNING"))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
