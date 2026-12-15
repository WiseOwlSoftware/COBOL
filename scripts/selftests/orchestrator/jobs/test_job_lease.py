#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — a lease's heartbeat is a file's modification time, which the cases compare with the Python clock
"""Cases of the job's worktree lease and an operator's hold (DESIGN-landing-pipeline.md sections 8.2 and 9.1): the job
runner is the one holder of a job's lease. Every role has one answer to whether its job takes a lease (the drift case);
a reviewer takes none; a red gate's finisher and a `decide` job start under a `job` lease their prompt names; a worktree
another holder leases starts no job, said once, and the job starts once the lease is released; a dead job resumes under
its own lease, its own stale lease is taken over and journaled, and another holder's live lease makes its resume wait,
unparked; the runner presents its lease to its agent, beats it and gives it back whatever the end; a gate beside a
running finisher job is BUSY and a landing refused, while the finisher's own gate nests (TreeMoved); the close names a
live lease's holder, read through the stale layer a killed gate leaves over it, and reads a BUSY gate as no verdict; a
worktree an operator holds starts and resumes no job of any role until the hold is lifted; and a `decide` job on a
parked branch no worktree holds starts in one born leased to it, which a hold then stops, while `jobs.py register`
refuses a writing job with an agent and no worktree. Each replay fails on the code before the change.
Run: python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_job_lease.py"""
from __future__ import annotations

import dataclasses
import datetime as dt
import json
import os
import sys
import time
from pathlib import Path

import selftest_cases
from scratch_repo import ScratchRepo, isolate, scratch_dir
from standard_streams import ensure_utf8

jobs = selftest_cases.subject(__file__)   # scripts/orchestrator/jobs.py
import gate  # noqa: E402  (scripts/: the gate, a lease holder that nests under a presented lease)
import gate_runs  # noqa: E402  (scripts/: the run store the close reads)
import lane_health  # noqa: E402  (the leases' line)
import review_lane  # noqa: E402  (its status's word for a job)
import train  # noqa: E402  (the lanes' one creator of a worktree: its git runs in train.REPO)
from pipeline import worktree_lease as wl  # noqa: E402  (scripts/: THE worktree lease)
from pipeline import job_step  # noqa: E402  (who ended a start)
from gate_fake_host import FakeHost  # noqa: E402  (scripts/: a planted machine for the gate)

sys.path.insert(0, str(Path(jobs.__file__).resolve().parents[1] / "hooks"))
import dispatch_guard  # noqa: E402  (scripts/hooks/: the refusal of a dispatch into a leased worktree)

#: An operator's hold, as `git worktree lock --reason` writes it (worktree_lease.hold_of reads it).
HOLD = "HELD by the operator 2000-01-01: a fixture hold, frozen until the operator says otherwise"
#: The finisher's agent command a job carries: the lane starts it (`launch`); the spawn below stands in for the runner.
ARGV = ["claude", "-p", "--agent", "cobol-finisher"]


def _world(tag: str, n: int = 1) -> tuple[Path, ScratchRepo, list[Path]]:
    """(coordination directory, repository, its linked worktrees): each worktree under a `worktrees` directory, as the
    lanes' are (the dispatch guard reads a worktree's path by that directory)."""
    isolate()
    os.environ.pop(wl.PRESENT_ENV, None)   # the cases' own process presents no lease
    root = scratch_dir(f"job-lease-{tag}-")
    repo = ScratchRepo.init(root / "repo")
    repo.commit("base", {"a.txt": "a"})
    wts = []
    for i in range(1, n + 1):
        wt = root / "worktrees" / f"wt-PB{i}"
        repo.worktree(wt, branch=f"pb{i}-branch")
        wts.append(wt)
    c = root / "coord"
    (c / "scratch" / "reports").mkdir(parents=True)
    return c, repo, wts


def _job(c: Path, wt: Path, role: str, jid: str, *, subject: str = "pb1-branch", argv: list[str] | None = None,
         ends: bool = False) -> jobs.Job:
    """A job the lane starts (it carries its agent's command and its brief), registered in `wt`."""
    brief = jobs.jobs_dir(c) / f"{jid}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    brief.write_text(f"THE BRIEF of {jid}: the work in {wt}.\n", encoding="utf-8", newline="\n")
    return jobs.register(c, subject=subject, role=role, worktree=str(wt), branch=subject, brief=str(brief),
                         head="0" * 40, job_id=jid, argv=argv or list(ARGV), cwd=str(c), ends_at_exit=ends)


class Spawn:
    """The detached start of `jobs.py run` (`launch`'s `spawn`): each argv recorded, a pid answered (`pid`, for a case
    that runs the runner in this process: the start is then this process's, as the runner's first act requires)."""

    def __init__(self, pid: int | None = None):
        self.argv: list[list[str]] = []
        self.pid = pid

    def __call__(self, argv: list[str], log: Path) -> int:
        self.argv.append(argv)
        return self.pid if self.pid is not None else 4300 + len(self.argv)


class Resume:
    """`recover`'s effects with the worktree's git answers planted: its start is the real one (`launch`)."""

    def __init__(self, c: Path, spawn: Spawn):
        self.c, self.spawn, self.parked = c, spawn, []

    def commits(self, worktree, since):
        return []

    def clean(self, worktree):
        return True

    def start(self, job, preamble):
        return jobs.launch(self.c, job, preamble + Path(job.brief).read_text(encoding="utf-8"), self.spawn)

    def park(self, job, why):
        self.parked.append(why)


def _lock(wt: Path) -> wl.Lease | None:
    return wl.Lease.parse(wl.read_reason(wt))


def _events(c: Path) -> list[dict]:
    p = c / "landing" / "leases.jsonl"
    return [json.loads(x) for x in p.read_text(encoding="utf-8").splitlines()] if p.is_file() else []


def _dead(job: jobs.Job) -> float:
    """A time at which `job` is dead to `recover` (its heartbeat past HEARTBEAT_MAX_S), its lease's file clock unmoved."""
    return time.time() + jobs.HEARTBEAT_MAX_S + 60


def _quiet(wt: Path) -> None:
    """The worktree's lease taken, and its heartbeat file last touched, past JOB_QUIET_S ago: its runner died that long
    ago (a host restart reads the same: another boot's lease is stale too, worktree_lease.alive)."""
    lease = _lock(wt)
    old = time.time() - wl.JOB_QUIET_S - 120
    when = dt.datetime.fromtimestamp(old, dt.timezone.utc).isoformat(timespec="seconds")
    wl._replace(wl.lock_path(wt), dataclasses.replace(lease, taken=when).reason())
    for f in lease.heartbeat.get("files", []):
        Path(f).parent.mkdir(parents=True, exist_ok=True)
        Path(f).write_text("", encoding="utf-8", newline="\n")
        os.utime(f, (old, old))


# ── the rule ──────────────────────────────────────────────────────────────────────────────────────────────────────
def case_010_every_role_has_one_answer_to_whether_its_job_takes_its_worktree_s_lease(expect):
    """THE DRIFT CASE (section 9.1): `jobs.WRITES` answers for every role of `jobs.ROLES` and for no other, so a new role
    is a decision, never a job that starts beside a finisher with no lease: an implementer and every finisher write
    their worktree, a reviewer reads it."""
    expect.equal("WRITES answers for every role and no other", sorted(jobs.WRITES), sorted(jobs.ROLES))
    expect("each answer is a plain yes or no", all(isinstance(v, bool) for v in jobs.WRITES.values()), str(jobs.WRITES))
    expect.equal("an implementer and every finisher write; a reviewer does not",
                 (jobs.WRITES["implementer"], jobs.WRITES["reviewer"], all(jobs.WRITES[r] for r in jobs.FINISHER_ROLES)),
                 (True, False, True))


def case_020_a_reviewer_s_job_takes_no_lease(expect):
    """A reviewer reads its worktree and records in the coordination directory alone: its start takes no lease, and
    its prompt is its brief."""
    c, repo, (wt,) = _world("reviewer")
    spawn, said = Spawn(), []
    j = _job(c, wt, "reviewer", "PB1-review", ends=True)
    rc = jobs.start_registered(c, j.id, said.append, spawn)
    got = jobs.get(c, j.id)
    expect.equal("the reviewer starts with no lease: none in the lock, none on the job, its prompt its brief",
                 (rc, jobs.started(got), wl.read_reason(wt), got.lease,
                  (jobs.jobs_dir(c) / f"{j.id}-0.md").read_text(encoding="utf-8") ==
                  Path(j.brief).read_text(encoding="utf-8")),
                 (0, True, None, None, True))


# ── the takers ────────────────────────────────────────────────────────────────────────────────────────────────────
def case_030_a_red_gate_s_finisher_and_a_decide_job_each_start_under_a_job_lease_their_prompt_names(expect):
    """The close's red gate registers a finisher job (`RealClose.finisher`) and the `decide` unit starts one
    (`start_decided`): each start takes its worktree's `job` lease, held by the job's id, writes its id on the job
    before the runner reads it, and ends its prompt with it, so the agent's own dispatches into the worktree carry it
    past the dispatch guard. On the code before, neither took a lease: the worktree stood unlocked under a finisher."""
    c, repo, (wt1, wt2) = _world("takers", 2)
    spawn, said = Spawn(), []
    tip = repo.git("rev-parse", "HEAD")
    s = jobs.Subject("pb1-branch", str(wt1), str(c / "scratch" / "reports" / "pb1-PB1-report.md"), "0" * 12, tip,
                     past_head=True)
    jobs.RealClose(c, repo.path, said.append).finisher(s, tip, "=== BUILD-LOCAL GATE: RED (1 failed)")
    red = jobs.red_gate_id("pb1-branch", tip)
    rc_red = jobs.start_registered(c, red, said.append, spawn)
    row = {"name": "pb2-branch", "parked": True, "report": str(c / "scratch" / "reports" / "pb2-PB2-report.md"),
           "report_head": "0" * 12, "tip": tip, "worktree": str(wt2), "state": "DECISION"}
    rc_decide = jobs.start_decided(c, repo.path, "pb2-branch", "Finish it: the parked stop names the cause.",
                                   said.append, rows=[row], spawn=spawn)
    decide = jobs.decide_id("pb2-branch", tip)
    for jid, wt, rc in ((red, wt1, rc_red), (decide, wt2, rc_decide)):
        job, lease = jobs.get(c, jid), _lock(wt)
        prompt = (jobs.jobs_dir(c) / f"{jid}-0.md").read_text(encoding="utf-8")
        expect.equal(f"{job.role}: started under a `job` lease held by its id, the id on the job",
                     (rc, jobs.started(job), lease and lease.kind, lease and lease.holder, lease and lease.id == job.lease),
                     (0, True, "job", jid, True))
        expect(f"{job.role}: its prompt ends naming the lease, so a dispatch it makes into the worktree passes the "
               "guard, and the brief alone (no lease named) is refused",
               lease is not None and lease.id in prompt.rsplit("\n\n", 1)[-1] and str(wt) in prompt
               and dispatch_guard.leased_refusal(prompt) is None
               and dispatch_guard.leased_refusal(Path(job.brief).read_text(encoding="utf-8")) is not None, prompt[-400:])
        wl.release(wt, lease.id if lease else "")


def case_040_replay_a_worktree_a_hand_leases_starts_no_job_says_so_once_and_starts_it_once_released(expect):
    """Replays the two-takers class (two_takers_of_one_worktree, scripts/orchestrator/testdata/lane_replay): an
    operator's hand lease holds the worktree when the lane starts a finisher job there. The job is registered and not
    started, nothing of the start written, the refusal said once and asked again each tick (`due` at once); released,
    the next start runs it under a lease of its own. On the code before, the job started beside the operator's work."""
    c, repo, (wt,) = _world("hand")
    hand = wl.take(wt, "hand", "an operator's session", "hand work", {}, coord_dir=c)
    spawn, said = Spawn(), []
    j = _job(c, wt, "conflict", "PB1-conflict", ends=True)
    first = jobs.start_registered(c, j.id, said.append, spawn)
    again = jobs.start_registered(c, j.id, said.append, spawn)
    got = jobs.get(c, j.id)
    lines = [x for x in said if "is not started" in x]
    expect.equal("registered and not started, nothing written, the hand lease untouched, said once naming the holder, "
                 "and due again at once",
                 (first, again, jobs.started(got), got.logs, spawn.argv, _lock(wt) == hand, len(lines),
                  "an operator's session" in (got.refused or ""), jobs.due(got, time.time())),
                 (jobs.EXIT_REFUSED, jobs.EXIT_REFUSED, False, [], [], True, 1, True, True))
    wl.release(wt, hand.id)
    rc = jobs.start_registered(c, j.id, said.append, spawn)
    got, lease = jobs.get(c, j.id), _lock(wt)
    expect.equal("released, the next start runs it under a `job` lease of its own, the refusal cleared",
                 (rc, jobs.started(got), lease and lease.holder, lease and lease.id == got.lease, got.refused),
                 (0, True, j.id, True, None))
    wl.release(wt, got.lease or "")


# ── the resume rule ───────────────────────────────────────────────────────────────────────────────────────────────
def case_050_replay_a_dead_job_resumes_under_its_own_lease_with_no_take_over(expect):
    """A job whose runner died while its lease was fresh (section 8.2) is resumed under that lease, the same id,
    wherever it stands: nothing journaled, no lease-stolen. On the code before, the resume took no lease at all."""
    c, repo, (wt,) = _world("own")
    spawn, said = Spawn(), []
    j = _job(c, wt, "conflict", "PB1-conflict")
    jobs.start_registered(c, j.id, said.append, spawn)
    first = jobs.get(c, j.id)
    taken = first.lease   # `recover` writes the lease of its start on the job it is handed
    got = jobs.recover(c, first, Resume(c, spawn), _dead(first), said.append, stands=lambda job: False)
    after = jobs.get(c, j.id)
    resumed = (jobs.jobs_dir(c) / f"{j.id}-1.md").read_text(encoding="utf-8")
    expect.equal("resumed under its own lease: the same id in the lock and on the job, named in the resume's prompt, "
                 "nothing journaled",
                 (got, after.resumes, taken is not None, after.lease == taken,
                  _lock(wt) is not None and _lock(wt).id == taken, str(taken) in resumed, _events(c)),
                 ("resumed", 1, True, True, True, True, []))
    wl.release(wt, after.lease or "")


def case_060_replay_a_job_s_own_stale_lease_is_taken_over_by_its_resume_and_the_health_line_names_the_job(expect):
    """A host restart leaves every lease stale (another boot's), and so does a runner dead past JOB_QUIET_S: the
    resume's take wins the stale lease by its atomic take-over, journaled `lease-stolen`, which the lanes' health line
    prints as a `job` lease held by the job. On the code before, no lease was taken and nothing was journaled."""
    c, repo, (wt,) = _world("stale")
    spawn, said = Spawn(), []
    j = _job(c, wt, "conflict", "PB1-conflict")
    jobs.start_registered(c, j.id, said.append, spawn)
    first = jobs.get(c, j.id)
    taken = first.lease   # `recover` writes the lease of its start on the job it is handed
    _quiet(wt)
    got = jobs.recover(c, first, Resume(c, spawn), _dead(first), said.append, stands=lambda job: False)
    after = jobs.get(c, j.id)
    ev = _events(c)
    line = lane_health.lease_line(c, time.time()) or ""
    expect.equal("the stale lease is taken over by a new `job` lease of the job, journaled lease-stolen",
                 (got, after.lease is not None and after.lease != taken, _lock(wt) and _lock(wt).id == after.lease,
                  [e["event"] for e in ev], ev and ev[-1]["holder"], ev and str(taken) in ev[-1]["stale"]),
                 ("resumed", True, True, ["lease-stolen"], j.id, True))
    expect("the health line's leases name the job that took it over",
           f"taken by a job lease {after.lease} held by {j.id}" in line, line)
    wl.release(wt, after.lease or "")


def case_070_replay_another_holder_took_the_worktree_and_the_dead_job_waits_unparked_with_no_resume_counted(expect):
    """A dead job's lease went stale and an operator took the worktree (a hand lease, over the stale one): the resume is
    refused, said once across two ticks, no resume counted and nothing parked, the job left with no result; released,
    the next tick resumes it under a lease of its own. On the code before, the job was resumed beside the operator's
    work, and parked on its next death."""
    c, repo, (wt,) = _world("taken")
    spawn, said = Spawn(), []
    j = _job(c, wt, "conflict", "PB1-conflict")
    jobs.start_registered(c, j.id, said.append, spawn)
    jobs.update(c, j.id, lambda x: setattr(x, "resumes", jobs.RESUME_MAX - 1))
    _quiet(wt)
    hand = wl.take(wt, "hand", "an operator's session", "hand work", {}, coord_dir=c)
    fx = Resume(c, spawn)
    gots = [jobs.recover(c, jobs.get(c, j.id), fx, _dead(j), said.append, stands=lambda job: False)
            for _ in range(2)]
    got = jobs.get(c, j.id)
    lines = [x for x in said if "is not resumed" in x]
    expect.equal("refused twice, said once naming the holder, no resume counted, nothing parked, no result",
                 (gots, len(lines), "an operator's session" in (lines[0] if lines else ""), got.resumes,
                  fx.parked, got.outcome, len(spawn.argv), _lock(wt) == hand),
                 (["refused", "refused"], 1, True, jobs.RESUME_MAX - 1, [], None, 1, True))
    wl.release(wt, hand.id)
    back = jobs.recover(c, jobs.get(c, j.id), fx, _dead(j), said.append, stands=lambda job: False)
    got = jobs.get(c, j.id)
    expect.equal("released, the next tick resumes it under a `job` lease of its own",
                 (back, got.resumes, _lock(wt) and _lock(wt).holder, got.refused), ("resumed", jobs.RESUME_MAX, j.id, None))
    wl.release(wt, got.lease or "")


# ── the runner ────────────────────────────────────────────────────────────────────────────────────────────────────
#: The stub agent. `until-beaten` runs until the file named by its third argument (its lease's heartbeat) exists, so
#: the runner beats while it runs however long the runner takes to reach its first poll; it gives up after the 600 s
#: a `hang` lasts, which leaves the heartbeat absent and the case RED.
STUB = ("import os, pathlib, sys, time\nmode = sys.argv[1]\nsys.stdin.read()\n"
        f"pathlib.Path(sys.argv[2]).write_text(os.environ.get({wl.PRESENT_ENV!r}, ''), encoding='utf-8')\n"
        "if mode == 'hang':\n    time.sleep(600)\n"
        "if mode == 'until-beaten':\n    beaten, end = pathlib.Path(sys.argv[3]), time.monotonic() + 600\n"
        "    while not beaten.is_file() and time.monotonic() < end:\n        time.sleep(0.01)\n"
        "sys.exit(0 if mode in ('ok', 'until-beaten') else 3)\n")


def case_080_the_runner_presents_its_lease_beats_it_and_gives_it_back_whatever_the_end(expect):
    """THE RUNNER (`run_job`, section 8.1): it presents the start's lease to its agent and to no other (a lease its own
    environment carried is not passed on), touches the lease's heartbeat each poll, and gives the lease back once the
    agent has exited, before the end is recorded: after a result, a failure, STALLED, STOPPED, and an agent that never
    started. On the code before, no job held a lease for the runner to present or give back."""
    c, repo, wts = _world("runner", 6)
    stub = c.parent / "stub.py"
    stub.write_text(STUB, encoding="utf-8", newline="\n")
    spawn, said = Spawn(pid=os.getpid()), []

    def started(i: int, mode: str, *, deadline: float | None = None, cdir: Path = c,
                argv: list[str] | None = None) -> tuple[jobs.Job, Path, Path]:
        seen = c.parent / f"seen-{i}.txt"
        jid = f"PB1-runner-{i}"
        _job(cdir, wts[i], "conflict", jid, ends=True, argv=argv or [sys.executable, str(stub), mode, str(seen)])
        if deadline is not None:
            jobs.update(cdir, jid, lambda x: setattr(x, "deadline_min", deadline))
        jobs.start_registered(cdir, jid, said.append, spawn)
        return jobs.get(cdir, jid), jobs.jobs_dir(cdir) / f"{jid}-0.md", seen
    poll, carried = jobs.POLL_S, os.environ.get(wl.PRESENT_ENV)
    jobs.POLL_S = 0.05
    os.environ[wl.PRESENT_ENV] = "L-not-this-job-s"
    try:
        hb = Path(wl.heartbeat_file(wts[0], "PB1-runner-0")["files"][0])
        j0, p0, seen0 = started(0, "until-beaten",
                                argv=[sys.executable, str(stub), "until-beaten", str(c.parent / "seen-0.txt"), str(hb)])
        before = time.time() - 1
        rc0 = jobs.run_job(c, j0.id, p0)
        expect.equal("its agent is handed the job's own lease, never the runner's; the lease is beaten while the "
                     "agent runs and given back once it exits; the job ENDED with its exit",
                     (rc0, seen0.read_text(encoding="utf-8"), hb.is_file() and hb.stat().st_mtime > before,
                      wl.read_reason(wts[0]), jobs.get(c, j0.id).outcome),
                     (0, j0.lease, True, None, jobs.ENDED))
        j1, p1, _ = started(1, "fail")
        rc1 = jobs.run_job(c, j1.id, p1)
        j2, p2, _ = started(2, "hang", deadline=0.0001)
        jobs.run_job(c, j2.id, p2)
        cs = c.parent / "coord-stopped"
        (cs / "scratch" / "reports").mkdir(parents=True)
        (cs / "STOP").write_text("", encoding="utf-8", newline="\n")
        j3, p3, _ = started(3, "hang", cdir=cs)
        jobs.run_job(cs, j3.id, p3)
        expect.equal("a failed agent, one past its deadline (STALLED) and one a loop stop ended (STOPPED) each give the "
                     "lease back",
                     (rc1, [wl.read_reason(w) for w in wts[1:4]],
                      [jobs.get(c, j2.id).end, jobs.get(cs, j3.id).end], all((j1.lease, j2.lease, j3.lease))),
                     (3, [None, None, None], [job_step.STALLED, jobs.STOPPED], True))
        j4, p4, _ = started(4, "ok", argv=[str(c.parent / "no-such-agent.exe")])
        try:
            jobs.run_job(c, j4.id, p4)
            crashed = False
        except OSError:
            crashed = True
        expect("an agent that never started gives the lease back too", j4.lease is not None and crashed
               and wl.read_reason(wts[4]) is None, f"{j4.lease} {crashed} {wl.read_reason(wts[4])}")
    finally:
        jobs.POLL_S = poll
        if carried is None:
            os.environ.pop(wl.PRESENT_ENV, None)
        else:
            os.environ[wl.PRESENT_ENV] = carried


# ── TreeMoved and the close ───────────────────────────────────────────────────────────────────────────────────────
def case_090_replay_a_gate_beside_a_running_finisher_job_is_busy_and_a_landing_refused_while_its_own_gate_nests(expect):
    """Replays the TreeMoved class (gate-beside-a-finisher-20261212T220115Z, scripts/orchestrator/testdata/lane_replay:
    a gate started in a worktree a findings finisher's agent worked in, whose commit moved the tree the gate measured).
    With the finisher's job started by the lane, a gate that does not present its lease ends BUSY naming the job, and a
    landing's take is refused; the finisher's own gate, which presents it, nests over it, and the job's heartbeat reaches
    its lease beneath that gate. On the code before, the job held no lease: the gate ran beside it."""
    c, repo, (wt,) = _world("treemoved")
    spawn, said = Spawn(), []
    j = _job(c, wt, "findings", "PB1-findings", ends=True)
    jobs.start_registered(c, j.id, said.append, spawn)
    job = jobs.get(c, j.id)
    d = c.parent / "gate"
    d.mkdir()
    host = FakeHost(d, d / "gate.lock", repo=wt)
    o = gate.Gate(host, d / "runs", say=lambda s: None).run()
    expect.equal("a gate that does not present the finisher's lease is BUSY naming the job, took no slot, and left "
                 "the lease", (o.verdict, j.id in o.line, host.slots_taken, _lock(wt) and _lock(wt).id),
                 ("BUSY", True, 0, job.lease))
    try:
        wl.hold(wt, "land", "enqueue.py land pb1-branch", "a landing")
        landed = "taken"
    except wl.LeaseHeld as e:
        landed = str(e)
    expect("a landing's take (enqueue.py land's lease, exit 13) is refused, naming the job", j.id in landed, landed)
    own = wl.hold(wt, "gate", "gate.py (the finisher's own)", "a gate run", present=job.lease)
    try:
        nested = _lock(wt)
        beaten = wl.beat(wt, job.lease or "")
    finally:
        if own is not None:
            own.release()
    expect.equal("the finisher's own gate nests over its lease, the runner's beat reaches the lease beneath it, and "
                 "the lease is back on top when the gate ends",
                 (nested and nested.kind, nested and wl.Lease.parse(nested.under) and wl.Lease.parse(nested.under).id,
                  beaten, _lock(wt) and _lock(wt).id),
                 ("gate", job.lease, True, job.lease))
    wl.release(wt, job.lease or "")


def case_100_the_close_names_another_holder_s_live_lease_and_reads_a_busy_gate_as_no_verdict(expect):
    """The close at a tip (section 8.3): it waits while another holder's live lease holds the worktree, naming the
    holder, and a stale lease holds nothing (the gate it starts takes it over); a gate that ended BUSY ran nothing and
    reads NONE, never RED, so the close gates again once the worktree is free and asks no finisher. On the code before,
    any lock read "the worktree is locked" with no holder, a stale lease included."""
    c, repo, (wt,) = _world("close")
    tip = repo.git("rev-parse", "HEAD")
    s = jobs.Subject("pb1-branch", str(wt), str(c / "scratch" / "reports" / "pb1-PB1-report.md"), "0" * 12, tip,
                     past_head=True)
    fx = jobs.RealClose(c, repo.path, lambda x: None)
    hand = wl.take(wt, "hand", "an operator's session", "hand work", {}, coord_dir=c)
    held = fx.live(s)
    wl.release(wt, hand.id)
    stale = wl.take(wt, "job", "PB2-gone", "a finisher whose runner died", wl.heartbeat_file(wt, "PB2-gone"),
                    coord_dir=c)
    _quiet(wt)
    expect.equal("another holder's live lease holds the close, named; a stale one and none hold nothing",
                 (held and "an operator's session" in held and hand.id in held, fx.live(s)), (True, None))
    os.remove(wl.lock_path(wt))
    runs = wt / gate_runs.RUN_ROOT
    for name, verdict, rc in (("000001-20000101T000000Z", "BUSY", 3), ("000002-20000101T000100Z", "RED", 1)):
        (runs / name).mkdir(parents=True)
        line = f"=== BUILD-LOCAL GATE: {verdict} — the planted run {name}"
        (runs / name / gate_runs.VERDICT_FILE).write_text(json.dumps({"verdict": verdict, "line": line, "head": tip,
                                                                       "exit_code": rc}), encoding="utf-8", newline="\n")
        if verdict == "BUSY":
            busy = fx.gate(str(wt), tip)
    red = fx.gate(str(wt), tip)
    expect.equal("a BUSY gate at the tip reads NONE (the close gates again); a RED one reads RED",
                 (busy[0], red[0]), ("NONE", "RED"))
    del stale


# ── an operator's hold ────────────────────────────────────────────────────────────────────────────────────────────
def _hold(repo: ScratchRepo, wt: Path) -> None:
    """The operator holds the worktree: any lock it carries is lifted first (`git worktree lock` refuses a locked one)."""
    repo.run("worktree", "unlock", str(wt))
    repo.git("worktree", "lock", "--reason", HOLD, str(wt))


def case_110_replay_a_dead_job_in_a_worktree_the_operator_holds_is_neither_resumed_nor_parked_until_the_hold_is_lifted(
        expect):
    """Replays a turned-back branch's finisher job alive when the operator held its worktree and ended its process tree:
    the jobs step read it dead with resumes left and resumed it, and the operator had to close it by hand to keep it
    dead. Now the hold is read first: the dead job is not resumed, no resume is counted and it is not parked (a
    reviewer's job, read-only and its resumes spent, likewise), each said once in the hold's own words across two
    ticks, and every line that names the job calls it held by the operator. A first start on a held worktree starts
    nothing and takes no lease. Lifted, the next tick resumes the job. On the code before, `recover` resumed it."""
    c, repo, (wt1, wt2, wt3) = _world("hold", 3)
    spawn, said = Spawn(), []
    tb = _job(c, wt1, jobs.TURN_BACK, jobs.turn_back_id("pb1-branch", "0" * 12, 1))
    jobs.start_registered(c, tb.id, said.append, spawn)
    rv = _job(c, wt2, "reviewer", "PB2-review", subject="pb2-branch", ends=True)
    jobs.start_registered(c, rv.id, said.append, spawn)
    jobs.update(c, rv.id, lambda x: setattr(x, "resumes", jobs.RESUME_MAX))
    _hold(repo, wt1)
    _hold(repo, wt2)
    fx = Resume(c, spawn)
    starts = len(spawn.argv)
    ticks = [[jobs.recover(c, jobs.get(c, jid), fx, _dead(tb), said.append, stands=lambda job: False)
              for jid in (tb.id, rv.id)] for _ in range(2)]
    got_tb, got_rv = jobs.get(c, tb.id), jobs.get(c, rv.id)
    lines = [x for x in said if HOLD in x]
    expect.equal("neither job is resumed nor parked, no resume counted, the lock left as the operator wrote it",
                 (ticks, len(spawn.argv) - starts, got_tb.resumes, got_rv.resumes, fx.parked,
                  got_tb.outcome, got_rv.outcome, wl.read_reason(wt1), wl.read_reason(wt2)),
                 ([["held", "held"], ["held", "held"]], 0, 0, jobs.RESUME_MAX, [], None, None, HOLD, HOLD))
    expect.equal("each is said once in the hold's own words over two ticks", len(lines), 2, )
    words = (jobs.standing(got_tb, _dead(tb), lambda job: False),
             jobs.RealClose(c, repo.path, lambda x: None, _dead(tb)).live(
                 jobs.Subject("pb1-branch", str(wt1), str(c / "scratch" / "reports" / "pb1-PB1-report.md"), "0" * 12,
                              "f" * 40, past_head=True)),
             jobs.turn_back("pb1-branch", "0" * 40, 1, jobs.load(c), _dead(tb), lambda job: False).why,
             review_lane.end_word(got_tb, _dead(tb)))
    expect("the job list, the close's wait, the turned-back branch's WAIT and the review lane's status call it held by "
           "the operator, in the hold's words, never dead or running",
           all(HOLD in w and "held by the operator" in w
               and not any(x in w for x in ("DEAD", "dead", "RUNNING", "starts or resumes it")) for w in words),
           str(words))
    nj = _job(c, wt3, "conflict", "PB1-conflict-held", ends=True)
    _hold(repo, wt3)
    firsts = [jobs.start_registered(c, nj.id, said.append, spawn) for _ in range(2)]
    expect.equal("a first start on a held worktree starts nothing and takes no lease, said once",
                 (firsts, jobs.started(jobs.get(c, nj.id)), wl.read_reason(wt3), len([x for x in said if HOLD in x])),
                 ([jobs.EXIT_REFUSED, jobs.EXIT_REFUSED], False, HOLD, 3))
    repo.git("worktree", "unlock", str(wt1))
    back = jobs.recover(c, jobs.get(c, tb.id), fx, _dead(tb), said.append, stands=lambda job: False)
    got_tb = jobs.get(c, tb.id)
    expect.equal("lifted, the next tick resumes it at its commits, under a lease of its own",
                 (back, got_tb.resumes, _lock(wt1) and _lock(wt1).holder), ("resumed", 1, tb.id))
    wl.release(wt1, got_tb.lease or "")


def case_120_the_close_reads_the_live_holder_under_a_dead_gate_s_layer(expect):
    """The close's lock reading (`jobs.lock_holder`) is the lock's live holder read through its stale layers
    (worktree_lease.live_holder): a gate killed over another holder's live lease leaves that holder holding the
    worktree, named; over a stale lease nothing holds it. A reading of the top layer alone takes the dead gate's layer
    for nothing holding the worktree, and the close starts a gate the live lease beneath refuses."""
    c, repo, (wt,) = _world("close-layers")
    hand = wl.take(wt, "hand", "an operator's session", "hand work", {}, coord_dir=c)
    gone = {"pid": 2 ** 31 - 3, "started_at": hand.taken}
    gate = wl.take(wt, "gate", "gate.py", "a gate killed mid-run", gone, present=hand.id, coord_dir=c)
    over_live = jobs.lock_holder(str(wt))
    wl.surrender(wt, hand.id)
    wl.take(wt, "job", "PB2-gone", "a finisher whose runner died", wl.heartbeat_file(wt, "PB2-gone"), coord_dir=c)
    _quiet(wt)
    wl._replace(wl.lock_path(wt), dataclasses.replace(gate, under=wl.read_reason(wt)).reason())
    expect.equal("a gate killed over another holder's live lease leaves that holder holding the worktree, named; over a "
                 "stale lease nothing holds it",
                 (over_live is not None and "an operator's session" in over_live and hand.id in over_live,
                  jobs.lock_holder(str(wt))), (True, None))


def case_121_replay_a_decide_job_on_a_branch_no_worktree_holds_starts_born_leased_and_a_hold_stops_its_resume(expect):
    """Replays the `decide` unit's FINISH of a parked branch no worktree holds: the job was registered with none and its
    brief told the agent to add one, so the agent ran with no lease (`take_lease` and `operator_hold` read nothing of a
    job with no worktree), and its resume went on in the worktree it made after the operator held it. Now the starter
    makes the worktree before it registers the job, born leased to it (`jobs.born_leased`, the one function `main`'s
    starter calls too): the worktree stands, locked by the job's `job` lease, before the agent starts; the job names it
    and starts under that very lease; and a hold the operator places on it once the runner died stops the resume, said
    once. `jobs.py register` refuses a writing job with an agent and no worktree, so no hand registration starts one
    either. On the code before, the job named no worktree, its agent started with none, and the resume went on."""
    c, repo, _ = _world("decide-born", 0)
    tip = repo.git("rev-parse", "HEAD")
    repo.git("branch", "pb3-branch")   # parked: its worktree is gone, its branch stands
    wt = repo.path / ".claude" / "worktrees" / "pb3-branch"
    seen, said = [], []

    def spawn(argv: list[str], log: Path) -> int:
        lease = _lock(wt) if (wt / ".git").exists() else None
        seen.append(((wt / ".git").exists(), lease and (lease.kind, lease.holder)))
        return 4400 + len(seen)
    row = {"name": "pb3-branch", "parked": True, "report": str(c / "scratch" / "reports" / "pb3-PB3-report.md"),
           "report_head": "0" * 12, "tip": tip, "worktree": None, "state": "DECISION"}
    saved, train.REPO = train.REPO, repo.path
    try:
        rc = jobs.start_decided(c, repo.path, "pb3-branch", "Finish it: the parked stop names the cause.", said.append,
                                rows=[row], spawn=spawn)
    finally:
        train.REPO = saved
    jid = jobs.decide_id("pb3-branch", tip)
    job = jobs.get(c, jid)
    lock = _lock(wt) if (wt / ".git").exists() else None
    expect.equal("the worktree stands, leased to the job, before its agent starts: the job names it, on its branch, "
                 "and starts under that very lease",
                 (rc, seen, job and job.worktree, job and lock and job.lease == lock.id,
                  (wt / ".git").exists() and repo.git("rev-parse", "--abbrev-ref", "HEAD", cwd=wt)),
                 (0, [(True, ("job", jid))], str(wt), True, "pb3-branch"))
    prompt = (jobs.jobs_dir(c) / f"{jid}-0.md").read_text(encoding="utf-8")
    expect("its prompt names that worktree, and never tells the agent to add one",
           str(wt) in prompt and "add one" not in prompt, prompt[:400])
    if (wt / ".git").exists():
        _hold(repo, wt)
    fx = Resume(c, Spawn())
    got = [jobs.recover(c, jobs.get(c, jid), fx, _dead(job), said.append, stands=lambda job: False)
           for _ in range(2)] if job else []
    expect.equal("its runner died and the operator held the worktree: the resume stops, no resume counted, nothing "
                 "parked, the lock as the operator wrote it, said once in the hold's words",
                 (got, jobs.get(c, jid).resumes if job else None, len(fx.spawn.argv), fx.parked,
                  (wt / ".git").exists() and wl.read_reason(wt), len([x for x in said if HOLD in x])),
                 (["held", "held"], 0, 0, [], HOLD, 1))
    brief = jobs.jobs_dir(c) / "pb4-brief.md"
    brief.write_text("THE BRIEF of a stop.\n", encoding="utf-8", newline="\n")
    try:
        cli = jobs.main(["--coord", str(c), "register", "--subject", "pb4-branch", "--role", jobs.STOP,
                         "--agent", "cobol-finisher", "--brief", str(brief)])
    except SystemExit as exc:
        cli = exc.code
    expect.equal("`jobs.py register` refuses a writing job with an agent and no worktree: nothing is registered",
                 (cli, jobs.for_subject(c, "pb4-branch")), (2, None))


def case_130_replay_the_close_starts_its_gate_through_the_one_launcher_under_no_lease_of_its_own(expect):
    """Replays the recorded jobs step: the close of a branch at its tip found no GREEN gate and called
    `RealClose.launch_gate`, which called `train_lane.launch_detached_gate(worktree, log)` after the launcher had gained
    its `lease` parameter, so every jobs step failed with a TypeError and no tip past its report's head was gated. The
    close starts its gate only when nothing holds the worktree (`live` read no live lease or lock, 8.3 step 1), so the
    gate presents no lease: it takes its own `gate` lease (section 9.1). Driven here through the real launcher, its
    detached spawn the one thing planted. And the call shape is held: every call of `launch_detached_gate` under
    scripts/ binds to the launcher's signature, read from the source, so a launcher that changes its parameters
    without its callers fails here. On the code before, the launch raised TypeError."""
    import ast  # noqa: PLC0415
    import inspect  # noqa: PLC0415
    import detached  # noqa: PLC0415  (scripts/: the detached spawn the launcher calls)
    import train_lane  # noqa: PLC0415  (the one detached gate launcher)
    c, repo, (wt,) = _world("close-launch")
    seen: list[tuple[list[str], Path, str | None]] = []
    spawn = detached.spawn_detached
    detached.spawn_detached = lambda argv, log, cwd=None: seen.append((argv, log, cwd)) or 4747
    try:
        try:
            pid = jobs.RealClose(c, repo.path, lambda x: None).launch_gate(str(wt))
        except TypeError as exc:
            pid = f"TypeError: {exc}"
    finally:
        detached.spawn_detached = spawn
    command = seen[0][0][-1] if seen else ""
    expect.equal("the close's gate starts through the real launcher: build-local in the worktree, detached, its log "
                 "under the coordination directory's logs, no lease presented",
                 (pid, len(seen), seen and seen[0][2], "& ./scripts/build-local.ps1 -Priority BelowNormal" in command,
                  wl.PRESENT_ENV in command, seen and seen[0][1].parent == c / "logs"),
                 (4747, 1, str(wt), True, False, True))
    sig = inspect.signature(train_lane.launch_detached_gate)
    scripts = Path(train_lane.__file__).resolve().parents[1]
    calls, unbound = 0, []
    for path in sorted(scripts.rglob("*.py")):
        if "selftests" in path.parts:
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        if "launch_detached_gate(" not in text:
            continue
        for node in ast.walk(ast.parse(text)):
            if isinstance(node, ast.Call) and (getattr(node.func, "attr", None) == "launch_detached_gate"
                                               or getattr(node.func, "id", None) == "launch_detached_gate"):
                calls += 1
                try:
                    sig.bind(*(None for _ in node.args), **{k.arg: None for k in node.keywords if k.arg})
                except TypeError as exc:
                    unbound.append(f"{path.relative_to(scripts).as_posix()}:{node.lineno}: {exc}")
    expect.equal("every call of the launcher under scripts/ binds to its signature", (calls > 0, unbound), (True, []))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
