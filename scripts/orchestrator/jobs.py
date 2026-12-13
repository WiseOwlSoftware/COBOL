#!/usr/bin/env python3
"""jobs.py — THE LANE SUPERVISES ITS AGENTS (docs/rearchitecture/DESIGN-landing-pipeline.md section 8, rules 6 and 7).

    python scripts/orchestrator/jobs.py register --subject S --role R [--worktree W] [--branch B] [--scratch D] [--head H] [--pid P] [--brief F]
                                                 [--agent A [--model M] [--deadline-min N]]
    python scripts/orchestrator/jobs.py start <id>                             # the first start of a job with an --agent
    python scripts/orchestrator/jobs.py beat <id> [--pid P] [--session S]      # the runner's heartbeat, each poll
    python scripts/orchestrator/jobs.py finish <id> --outcome DONE|BLOCKED [--prose F] [--worktree W] [--branch B]
    python scripts/orchestrator/jobs.py list                                   # every job and whether it is alive
    python scripts/orchestrator/jobs.py decide <branch> --brief F [--model M]  # the `decide` unit's FINISH (7.5)

THE JOB RECORD (8.1). Every agent a lane or a dispatch starts (an implementer, a reviewer, a conflict, findings, bounce
or main finisher) is one file, `<coord>/jobs/<id>.json`: the subject (a dispatch group's slug, or a branch), the role,
the worktree and branch the agent actually works in, its scratch directory, the brief, the head at the start, the
runner's pid, the agent's session id, a heartbeat, the resumes so far and the outcome. A job binds its agent to its
subject by REGISTRATION: whoever starts the agent registers the job, so nothing reads the subject back out of the
agent's prompt (a prompt that named no dispatch spec left three running groups NOT STARTED, `progress.py`).

ALIVE, DEAD, RESUMED (8.2). A job is alive while it has no outcome, its runner's pid (when it has one) is alive, and its
last act (`last_act`: the heartbeat, and the newest file of its scratch directory, where an implementer's every
checkpoint and gate log lands) is under HEARTBEAT_MAX_S old. A job dead with no outcome is the lane's: `recover` reads
the worktree (the commits since the job's start head, whether the tree is clean) and starts the job again under a
preamble the lane writes (`preamble`), resuming the agent's own session when its id is known, at most RESUME_MAX
times; after that the subject is PARKED with the job's logs. Every start, the first and each resume, is `launch`: the
prompt beside the job record, a log per start, and `jobs.py run` detached, whose runner ends an agent that outlives the
job's `deadline_min`.

TURNED BACK (DESIGN-landing-pipeline.md section 7.4). A branch whose report a lane turned SPLIT (reports.TURN_BACKS) has
one finisher job per turn-back, `turn_back_id`; `turn_back` is the one rule of what its owner step does now: the review
lane STARTs it from the lane's own brief, the jobs step CLOSEs it READY when it returns DONE (`close_tip`, no gate of its
own: the next train gates it), and a job that ended BLOCKED or PARKED, or a turn-back at a head whose earlier job
returned DONE, leaves the branch PARKED: the survey reads DECISION, the `decide` unit's.

THE `decide` UNIT'S FINISH (DESIGN-landing-pipeline.md section 7.5). A PARKED subject (the survey's `parked`) is the
`decide` unit's and the operator's, and their FINISH answer is a job: `jobs.py decide <branch>` (`start_decided`, the one
start of a `decide` job, refused unless the fresh survey reads the branch parked with a report naming its head). From its
registration until the lane closes its DONE the job holds the subject (`holding`), so the survey reads it IN FLIGHT and
the chooser asks no unit about it; the lane closes that DONE at the tip, moved or not, once (`subjects`, `close_job`):
gated and written DONE, or written READY when a lane turned the branch back. A job that ended BLOCKED holds nothing, and
the branch is the `decide` unit's again.

THE LANE CLOSES A JOB AND WRITES THE HEAD (8.3). An agent returns a result (`finish`: DONE or BLOCKED, and prose) and
never edits a field a lane decides by. For every subject whose pushed tip is past its report's head, whoever moved it,
`close_tip` runs: no live job; the worktree brought to the branch's pushed tip when an agent pushed from elsewhere
(fast-forward only, a clean tree); the tip published; a GREEN gate record at the tip (the lane gates the worktree when
none covers it; a RED gate starts a finisher job); then the lane writes the report (`reports.write_lane_head`). The
subject is then WAITING FOR REVIEW by the survey's own rule; a turned-back subject is written READY, ungated, and the
next train carries it.

Every function is an ENSURE over effects the caller hands in (`CloseEffects`, `RecoverEffects`): the replays drive
them with planted worlds (`scripts/selftests/orchestrator/jobs/`).
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import os
import pathlib
import sys
import time
from typing import Any, Callable, Iterable, Protocol

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import owner  # noqa: E402  (the account a job belongs to: only its own lanes resume it)
from landing_states import STATES, TURNED_BACK, held  # noqa: E402  (the state whose owner step is a job of this module's; the
# question every starter asks: a branch the rule of evidence holds gets no agent and no gate, section 7.5)
from standard_streams import ensure_utf8  # noqa: E402

JOBS = "jobs"
#: A job whose last act is older than this is not alive: an agent acts at least once per foreground wait (580 s,
#: MANDATORY-PRACTICES step 13), so this is three missed waits (agent_evidence.HOLD_IDLE_MIN).
HEARTBEAT_MAX_S = 30 * 60
#: The starts after the first a dead job gets before its subject is PARKED (8.2).
RESUME_MAX = 2
#: Files of a job's scratch directory read for its newest act.
SCRATCH_SCAN_MAX = 5000
#: The finisher of a branch a lane turned back (section 7.4, `turn_back`), which the review lane starts.
TURN_BACK = "turn-back"
#: The `decide` unit's FINISH of a PARKED subject (section 7.5, `decide_refusal`), or the operator's: the lane closes it
#: on its DONE (`subjects`).
DECIDE = "decide"
ROLES = ("implementer", "reviewer", "conflict", "findings", "bounce", "main", DECIDE, TURN_BACK)
OUTCOMES = ("DONE", "BLOCKED", "PARKED")


@dataclasses.dataclass
class Job:
    """One job record (module doc, 8.1). `heartbeat` and `started` are epoch seconds."""
    id: str
    subject: str
    role: str
    started: float
    heartbeat: float
    worktree: str | None = None
    branch: str | None = None
    scratch: str | None = None
    brief: str | None = None
    head: str | None = None
    pid: int | None = None
    session: str | None = None
    resumes: int = 0
    outcome: str | None = None
    prose: str | None = None
    logs: list[str] = dataclasses.field(default_factory=list)
    why: str = ""
    #: the agent's command and directory: a job that carries them is one the lane starts (`run`) and resumes (8.2)
    argv: list[str] | None = None
    cwd: str | None = None
    #: the minutes one start of the agent may run: past them the runner ends it, and the job is dead for `recover`
    deadline_min: int | None = None
    #: the account lane that registered it (owner.mine): only that account's jobs step resumes it, as each account's
    #: lanes act only on their own branches
    account: str | None = None
    #: the tip at which the lane closed the subject on this job's DONE (`close_job`): a `decide` job's answer is closed
    #: once, so a subject parked again later is the `decide` unit's again and never closed a second time on it
    closed: str | None = None


def jobs_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / JOBS


def _path(cdir: pathlib.Path, job_id: str) -> pathlib.Path:
    return jobs_dir(cdir) / f"{job_id}.json"


def save(cdir: pathlib.Path, job: Job) -> Job:
    jobs_dir(cdir).mkdir(parents=True, exist_ok=True)
    coord.write_json(_path(cdir, job.id), dataclasses.asdict(job))
    return job


def get(cdir: pathlib.Path, job_id: str) -> Job | None:
    rec = coord.read_json(_path(cdir, job_id), None)
    if not isinstance(rec, dict):
        return None
    known = {f.name for f in dataclasses.fields(Job)}
    return Job(**{k: v for k, v in rec.items() if k in known})


def load(cdir: pathlib.Path) -> list[Job]:
    """Every job, oldest start first (a record that does not read as a job is left out)."""
    out = [j for p in sorted(jobs_dir(cdir).glob("*.json")) if (j := get(cdir, p.stem)) is not None]
    return sorted(out, key=lambda j: (j.started, j.id))


def for_subject(cdir: pathlib.Path, subject: str, jobs: Iterable[Job] | None = None) -> Job | None:
    """The NEWEST job registered for `subject` (a group slug, or a branch), or None: a resumed or later job is the one
    that holds the subject now."""
    mine = [j for j in (load(cdir) if jobs is None else jobs) if j.subject == subject]
    return mine[-1] if mine else None


def register(cdir: pathlib.Path, *, subject: str, role: str, now: float | None = None, worktree: str | None = None,
             branch: str | None = None, scratch: str | None = None, brief: str | None = None, head: str | None = None,
             pid: int | None = None, session: str | None = None, job_id: str | None = None, why: str = "",
             argv: list[str] | None = None, cwd: str | None = None, deadline_min: int | None = None) -> Job:
    """Register one job (8.1) and return it. An ENSURE on `job_id`: a job already registered under it is returned as
    it stands, so a starter that crashed after the registration registers nothing twice. `argv` (the agent's command,
    run in `cwd`) makes it a job the lane starts and resumes (`launch`, `recover`); `brief` is then the file holding
    the agent's whole prompt. The job is the registering process's account's (owner.mine)."""
    if role not in ROLES:
        raise ValueError(f"{role!r} is not a job role ({', '.join(ROLES)})")
    t = time.time() if now is None else now
    jid = job_id or f"{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(t))}-{role}-{coord_slug(subject)}"
    if (old := get(cdir, jid)) is not None:
        return old
    return save(cdir, Job(jid, subject, role, t, t, worktree, branch, scratch, brief, head, pid, session, why=why,
                          argv=argv, cwd=cwd, deadline_min=deadline_min, account=owner.mine(cdir)))


def coord_slug(text: str) -> str:
    return "".join(c if c.isalnum() or c in "-_." else "-" for c in text)[:80]


def beat(cdir: pathlib.Path, job_id: str, now: float | None = None, *, pid: int | None = None,
         session: str | None = None) -> Job | None:
    """The runner's heartbeat (8.1): its time, and the pid and session once they are known."""
    job = get(cdir, job_id)
    if job is None:
        return None
    job.heartbeat = time.time() if now is None else now
    job.pid = pid if pid is not None else job.pid
    job.session = session or job.session
    return save(cdir, job)


def finish(cdir: pathlib.Path, job_id: str, outcome: str, *, prose: str | None = None, worktree: str | None = None,
           branch: str | None = None, now: float | None = None) -> Job | None:
    """The agent's result (8.3): DONE or BLOCKED, its prose, and the worktree and branch it actually worked in when they
    differ from the ones it was given (an isolated finisher cannot write in its predecessor's worktree)."""
    if outcome not in OUTCOMES:
        raise ValueError(f"{outcome!r} is not a job outcome ({', '.join(OUTCOMES)})")
    job = get(cdir, job_id)
    if job is None:
        return None
    job.outcome, job.prose = outcome, prose or job.prose
    job.worktree, job.branch = worktree or job.worktree, branch or job.branch
    job.heartbeat = time.time() if now is None else now
    return save(cdir, job)


def close_job(cdir: pathlib.Path, job_id: str, tip: str) -> Job | None:
    """The lane closed the subject of a job's DONE at `tip` (8.3, `real_step`): recorded on the job (`Job.closed`), so a
    `decide` job's answer is closed once."""
    job = get(cdir, job_id)
    if job is None:
        return None
    job.closed = tip
    return save(cdir, job)


def scratch_act(scratch: str | None) -> float:
    """The newest mtime under a job's scratch directory (the directory itself included), 0.0 when there is none."""
    if not scratch:
        return 0.0
    top = pathlib.Path(scratch)
    newest, seen = 0.0, 0
    try:
        newest = top.stat().st_mtime
    except OSError:
        return 0.0
    for root, _dirs, files in os.walk(top):
        for name in [*_dirs, *files]:
            seen += 1
            try:
                newest = max(newest, (pathlib.Path(root) / name).stat().st_mtime)
            except OSError:
                pass
            if seen >= SCRATCH_SCAN_MAX:
                return newest
    return newest


def last_act(job: Job) -> float:
    """The job's newest act: its heartbeat or the newest file of its scratch directory."""
    return max(job.heartbeat, scratch_act(job.scratch))


def pid_alive(pid: int) -> bool:
    from detached import pid_alive as alive  # noqa: PLC0415  (scripts/)
    return alive(pid)


def alive(job: Job, now: float, pid_alive: Callable[[int], bool] = pid_alive) -> bool:
    """8.2: no outcome, the runner's pid (when the job has one) alive, and the last act under HEARTBEAT_MAX_S old."""
    if job.outcome is not None:
        return False
    if job.pid is not None and not pid_alive(job.pid):
        return False
    return now - last_act(job) <= HEARTBEAT_MAX_S


def holding(cdir: pathlib.Path, subject: str, now: float, jobs: Iterable[Job] | None = None,
            pid_alive: Callable[[int], bool] = pid_alive) -> Job | None:
    """THE JOB THAT HAS A SUBJECT NOW (8.2), or None: the subject's newest job (`for_subject`) while it has no outcome
    and is alive or is dead with the command the jobs step resumes (`argv`, `recover`), or while it is a `decide` job
    whose DONE the lane has not closed yet (`subjects`, `Job.closed`). A parked subject a job has is that job's, never
    the `decide` unit's again (DESIGN-landing-pipeline.md section 7.5): the survey reads it IN FLIGHT
    (`prune_worktrees.job_rows`) and the chooser asks no unit about it (`next_unit.triage`)."""
    job = for_subject(cdir, subject, jobs)
    if job is None:
        return None
    if job.outcome is None:
        return job if job.argv or alive(job, now, pid_alive) else None
    return job if job.role == DECIDE and job.outcome == "DONE" and not job.closed else None


# ── 8.2: a dead job is resumed, then parked ────────────────────────────────────────────────────────────────────────
class RecoverEffects(Protocol):
    def commits(self, worktree: str, since: str) -> list[str]: ...          # `<sha> <subject>` newest first
    def clean(self, worktree: str) -> bool: ...
    def start(self, job: Job, preamble: str) -> int: ...                     # the new runner's pid
    def park(self, job: Job, why: str) -> None: ...


def preamble(job: Job, commits: list[str], clean: bool) -> str:
    """What the lane writes above a resumed job's brief (8.2 step 2)."""
    done = "\n".join(f"- {c}" for c in commits) or "- none"
    return (f"RESUMED BY THE LANE (resume {job.resumes} of {RESUME_MAX}): the agent of job {job.id} ({job.role} of "
            f"{job.subject}) died with no result. Its worktree {job.worktree} holds these commits since {job.head or '?'}:\n"
            f"{done}\nThe tree is {'clean' if clean else 'NOT clean: read `git status` first'}. Continue from here; do not "
            f"redo a commit above. Return DONE or BLOCKED through `jobs.py finish {job.id}`; the lane writes the report's "
            f"head, status and gate line.\n\n")


def recover(cdir: pathlib.Path, job: Job, fx: RecoverEffects, now: float, say: Callable[[str], None],
            pid_alive: Callable[[int], bool] = pid_alive) -> str:
    """8.2 for one job: nothing while it is alive or has an outcome; a dead one is started again (RESUME_MAX times),
    then PARKED. -> "alive" | "finished" | "resumed" | "parked"."""
    if job.outcome is not None:
        return "finished"
    if alive(job, now, pid_alive):
        return "alive"
    if job.resumes >= RESUME_MAX:
        job.outcome, job.why = "PARKED", f"dead after {job.resumes} resume(s)"
        save(cdir, job)
        fx.park(job, f"job {job.id} died {job.resumes + 1} times with no result; its logs: {', '.join(job.logs) or 'none'}")
        say(f"jobs: {job.subject}: job {job.id} PARKED (dead after {job.resumes} resumes)")
        return "parked"
    commits = fx.commits(job.worktree, job.head) if job.worktree and job.head else []
    clean = fx.clean(job.worktree) if job.worktree else True
    job.resumes += 1
    job.pid = fx.start(job, preamble(job, commits, clean))
    job.heartbeat = now
    save(cdir, job)
    say(f"jobs: {job.subject}: job {job.id} was dead with no result: resumed ({job.resumes} of {RESUME_MAX}) at "
        f"{len(commits)} commit(s) since its start head")
    return "resumed"


# ── 7.4 TURNED BACK: the lane's finisher job of a branch a lane turned back ─────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class TurnBack:
    """The owner step of one turned-back branch now: START (the review lane starts its finisher job), WAIT (a job of
    the subject is alive, or dead and the jobs step resumes it), CLOSE (its job returned DONE: the jobs step writes
    READY at the tip) or PARKED (the lane gave it up: the survey reads DECISION, the `decide` unit's)."""
    step: str
    job_id: str
    why: str


#: The id prefix of a turned-back branch's finisher job (`turn_back_id`).
TURN_BACK_PREFIX = "tb-"


def turn_back_id(branch: str, head: str, n: int) -> str:
    """The finisher job of the `n`-th turn-back of a report whose head is `head`: one job per turn-back, so a report the
    lane wrote READY and a train turned back again gets a new one."""
    return f"{TURN_BACK_PREFIX}{coord_slug(branch)}-{head[:12]}-{n}"


def turn_backs_running(jobs: Iterable[Job], now: float, pid_alive: Callable[[int], bool] = pid_alive) -> int:
    """The turned-back branches' finisher jobs alive now: agents of the review lane's, which its MAX_AGENTS counts."""
    return sum(1 for j in jobs if j.id.startswith(TURN_BACK_PREFIX) and alive(j, now, pid_alive))


def turn_back(branch: str, head: str, n: int, jobs: Iterable[Job], now: float,
              pid_alive: Callable[[int], bool] = pid_alive) -> TurnBack:
    """THE ONE RULE OF A TURNED-BACK BRANCH (DESIGN-landing-pipeline.md section 7.4): what its owner step does now,
    read by the survey (TURNED BACK, or DECISION once the lane parked it), the review lane (START) and the jobs step
    (CLOSE). Its job is `turn_back_id(branch, head, n)`: `head` the head the report describes, `n` the turn-backs it
    carries. A job of a turn-back at a head whose earlier turn-back's job already returned DONE is not started: the
    finisher claimed a fix the train turned back unchanged, and the lane parks it."""
    jid = turn_back_id(branch, head, n)
    mine = [j for j in jobs if j.subject == branch]
    if live := [j for j in mine if alive(j, now, pid_alive)]:
        return TurnBack("WAIT", jid, f"job {live[-1].id} ({live[-1].role}) is alive")
    job = next((j for j in mine if j.id == jid), None)
    if job is None:
        stem = jid.rsplit("-", 1)[0] + "-"
        if done := [j for j in mine if j.id.startswith(stem) and j.outcome == "DONE"]:
            return TurnBack("PARKED", jid, f"its finisher job {done[-1].id} returned DONE at this head and a train "
                                           "turned it back again")
        return TurnBack("START", jid, "no finisher job yet: the review lane starts one from the lane's brief")
    if job.outcome is None:
        return TurnBack("WAIT", jid, f"its finisher job {jid} is dead with no result: the jobs step resumes it")
    if job.outcome == "DONE":
        return TurnBack("CLOSE", jid, f"its finisher job {jid} returned DONE: the lane writes READY at the tip")
    return TurnBack("PARKED", jid, f"its finisher job {jid} ended {job.outcome}" + (f" ({job.why})" if job.why else ""))


def launch(cdir: pathlib.Path, job: Job, prompt_text: str,
           spawn: Callable[[list[str], pathlib.Path], int] | None = None) -> int:
    """START A JOB'S AGENT (8.1, 8.2), the first start and every resume: the prompt written beside the job record, a new
    log for this start, and `jobs.py run <id>` started detached (scripts/detached.py, the one launch that outlives its
    caller); -> the runner's pid. The caller saves the job with it."""
    prompt = jobs_dir(cdir) / f"{job.id}-{job.resumes}.md"
    prompt.parent.mkdir(parents=True, exist_ok=True)
    prompt.write_text(prompt_text, encoding="utf-8", newline="\n")
    log = cdir / "logs" / f"job-{job.id}-{job.resumes}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    job.logs.append(str(log))
    if spawn is None:
        from detached import spawn_detached as spawn  # noqa: PLC0415  (scripts/)
    return spawn([sys.executable, str(pathlib.Path(__file__).resolve()), "--coord", str(cdir), "run", job.id, "--prompt",
                  str(prompt)], log)


# ── 8.3: the lane closes a tip and writes the head ─────────────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class Subject:
    """One branch whose report a lane may close: the report's path and head, the worktree the lanes read and its HEAD."""
    branch: str
    worktree: str
    report: str
    report_head: str
    tip: str
    #: the branch the report names, when a finished job worked on another one (the lane rewrites the report's field)
    report_branch: str = ""
    #: the tip carries commits no report describes, mechanical ones aside (the survey's `report_since`); a tip past the
    #: head only by a merge of main or a DEVLOG stamp is covered, and nothing is closed for it
    past_head: bool = False
    #: a branch a lane turned back whose finisher job returned DONE (`turn_back`: CLOSE): closed READY at its tip, with
    #: or without new commits, and never gated alone: the next train is the gate of a READY branch
    turned_back: bool = False
    #: the `decide` job (its id) whose DONE answers a PARKED subject (`subjects`): the subject is closed at its tip, with
    #: or without new commits, once (`close_job`); READY when a lane turned it back, else gated and DONE
    decided: str = ""


class CloseEffects(Protocol):
    def live(self, s: Subject) -> str | None: ...                 # a live job or lease on the subject: why, else None
    def clean(self, worktree: str) -> bool: ...
    def pushed(self, branch: str) -> str | None: ...              # origin's head of the branch, None when it has none
    def ancestor(self, older: str, newer: str) -> bool: ...
    def fast_forward(self, worktree: str, sha: str) -> str | None: ...   # None, or git's words
    def publish(self, worktree: str, branch: str, tip: str) -> str | None: ...
    def gate(self, worktree: str, tip: str) -> tuple[str, str]: ...      # (GREEN|RED|RUNNING|NONE, the gate's line)
    def launch_gate(self, worktree: str) -> int: ...
    def commits(self, worktree: str, since: str, tip: str) -> list[str]: ...
    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str, status: str) -> None: ...
    def finisher(self, s: Subject, tip: str, gate_line: str) -> None: ...
    def prose(self, s: Subject) -> str: ...                        # the last finished job's prose for the subject


@dataclasses.dataclass(frozen=True)
class Close:
    state: str     # NOTHING | WAIT | GATING | FINISHER | CLOSED
    why: str
    tip: str = ""


def same_commit(a: str | None, b: str | None) -> bool:
    return bool(a) and bool(b) and (a.startswith(b) or b.startswith(a))


#: The gate line of a turned-back branch the lane closes READY: no gate of its own runs (8.3 step 3).
TRAIN_GATES = "none of its own: the next train gates it"


def close_tip(s: Subject, fx: CloseEffects) -> Close:
    """8.3 for one subject (module doc). An ENSURE: a tip the report's head already covers is NOTHING; each step reads
    the world before it acts, so a tick that dies anywhere is repeated by the next with nothing done twice. A
    turned-back subject (`Subject.turned_back`) is closed READY at its tip even when the tip did not move, and is not
    gated: the train it rides gates it. A decided one (`Subject.decided`) is closed at its tip even when the tip did not
    move and, unless a lane turned it back too, gated like any other: a stale branch the `decide` unit finished is the
    review lane's again."""
    tip = s.tip
    origin = fx.pushed(s.branch)
    if origin and not same_commit(origin, tip) and fx.ancestor(tip, origin):
        # an agent pushed the branch from another worktree: the lanes' worktree is brought to it (fast-forward only)
        if not fx.clean(s.worktree):
            return Close("WAIT", f"origin/{s.branch} is at {origin[:12]}, past the worktree's {tip[:12]}, and the "
                                 "worktree is not clean: nothing is moved")
        if err := fx.fast_forward(s.worktree, origin):
            return Close("WAIT", f"the worktree could not be fast-forwarded to origin/{s.branch} {origin[:12]}: {err}")
        tip = origin
    elif not s.past_head and not s.turned_back and not s.decided:
        return Close("NOTHING", "the report covers the tip", tip)
    if same_commit(tip, s.report_head) and not s.turned_back and not s.decided:
        return Close("NOTHING", "the report's head is the tip", tip)
    if why := fx.live(s):
        return Close("WAIT", why, tip)
    if not fx.clean(s.worktree):
        return Close("WAIT", "the worktree is not clean", tip)
    if not same_commit(origin, tip) and (err := fx.publish(s.worktree, s.branch, tip)):
        return Close("WAIT", f"the tip {tip[:12]} is not published: {err}", tip)
    if s.turned_back:
        fx.write(s, tip, TRAIN_GATES, fx.commits(s.worktree, s.report_head, tip), fx.prose(s), "READY")
        return Close("CLOSED", f"the lane wrote the report's head {tip[:12]} and Status READY: the next train gates it",
                     tip)
    state, line = fx.gate(s.worktree, tip)
    if state == "RUNNING":
        return Close("GATING", f"a gate of the tip runs: {line}", tip)
    if state == "NONE":
        pid = fx.launch_gate(s.worktree)
        return Close("GATING", f"no GREEN gate covers {tip[:12]}: the lane gates it (pid {pid})", tip)
    if state == "RED":
        fx.finisher(s, tip, line)
        return Close("FINISHER", f"the gate of {tip[:12]} is RED: a finisher job takes the reds ({line})", tip)
    fx.write(s, tip, line, fx.commits(s.worktree, s.report_head, tip), fx.prose(s), "DONE")
    return Close("CLOSED", f"the lane wrote the report's head {tip[:12]}, Status DONE and the gate's line", tip)


class RealClose:
    """close_tip's effects on the real world: git in the worktree, the gate's run store, the job registry."""

    def __init__(self, cdir: pathlib.Path, repo: pathlib.Path, say: Callable[[str], None], now: float | None = None):
        self.cdir, self.repo, self.say = cdir, repo, say
        self.now = time.time() if now is None else now
        self._origin: dict[str, str] | None = None

    @staticmethod
    def _git(where: str | pathlib.Path, *args: str) -> tuple[int, str]:
        import subprocess  # noqa: PLC0415
        p = subprocess.run(["git", "-C", str(where), *args], capture_output=True, text=True, encoding="utf-8",
                           errors="replace")
        return p.returncode, (p.stdout if p.returncode == 0 else p.stderr).strip()

    def live(self, s: Subject) -> str | None:
        import enqueue  # noqa: PLC0415  (the gate lock's one reader)
        if busy := enqueue.gate_busy(pathlib.Path(s.worktree)):
            return f"a gate holds the worktree: {busy}"
        job = for_subject(self.cdir, s.branch)
        if job is not None and alive(job, self.now):
            return f"job {job.id} ({job.role}) is alive"
        locked = pathlib.Path(s.worktree)
        import prune_worktrees  # noqa: PLC0415  (the worktree's git directory, read with no git process)
        lock = prune_worktrees.worktree_git_dir(str(locked)) / "locked"
        return f"the worktree is locked ({lock})" if lock.is_file() else None

    def clean(self, worktree: str) -> bool:
        rc, out = self._git(worktree, "status", "--porcelain", "--untracked-files=no")
        return rc == 0 and not out

    def pushed(self, branch: str) -> str | None:
        if self._origin is None:   # every origin ref read once per step: one git process, not one per subject
            rc, out = self._git(self.repo, "for-each-ref", "--format=%(refname:lstrip=3) %(objectname)", "refs/remotes/origin")
            self._origin = dict(line.split(" ", 1) for line in out.splitlines() if " " in line) if rc == 0 else {}
        return self._origin.get(branch)

    def ancestor(self, older: str, newer: str) -> bool:
        return self._git(self.repo, "merge-base", "--is-ancestor", older, newer)[0] == 0

    def fast_forward(self, worktree: str, sha: str) -> str | None:
        rc, out = self._git(worktree, "merge", "--ff-only", "--quiet", sha)
        return None if rc == 0 else (out or f"git merge exit {rc}")

    def publish(self, worktree: str, branch: str, tip: str) -> str | None:
        import review_lane  # noqa: PLC0415  (the one push rule: a fast-forward, never forced)
        return review_lane.push_tip(worktree, branch, tip)

    def gate(self, worktree: str, tip: str) -> tuple[str, str]:
        import enqueue  # noqa: PLC0415  (THE evidence a landing reads: tested_locally)
        if busy := enqueue.gate_busy(pathlib.Path(worktree)):
            return "RUNNING", busy
        rc, base = self._git(worktree, "merge-base", tip, "refs/remotes/origin/main")
        t = enqueue.tested_locally(pathlib.Path(worktree), tip, base if rc == 0 else tip)
        if t.ok:
            return "GREEN", t.text
        import gate_runs  # noqa: PLC0415  (scripts/: the run store)
        import gate_verdict  # noqa: PLC0415  (scripts/: the one reader of a verdict)
        runs = gate_runs.run_dirs(pathlib.Path(worktree) / gate_runs.RUN_ROOT)
        rec = gate_runs.read_record(runs[-1]) if runs else None
        if rec and same_commit(str(rec.get("head") or ""), tip) \
                and gate_verdict.read_verdict(str(rec.get("verdict", ""))) == gate_verdict.RED_READING:
            return "RED", f"run {runs[-1].name}: {str(rec.get('verdict'))[:160]}"
        return "NONE", t.text

    def launch_gate(self, worktree: str) -> int:
        import train_lane  # noqa: PLC0415  (the one detached gate launcher)
        log = self.cdir / "logs" / f"close-tip-gate-{coord_slug(pathlib.Path(worktree).name)}.log"
        log.parent.mkdir(parents=True, exist_ok=True)
        return train_lane.launch_detached_gate(worktree, log)

    def commits(self, worktree: str, since: str, tip: str) -> list[str]:
        rc, out = self._git(worktree, "log", "--format=%H %s", f"{since}..{tip}")
        return out.splitlines() if rc == 0 else []

    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str, status: str) -> None:
        import reports  # noqa: PLC0415
        moved = s.report_branch and s.report_branch != s.branch
        reports.write_lane_head(pathlib.Path(s.report), tip, s.report_head, gate_line, commits, prose,
                                branch=s.branch if moved else None, worktree=s.worktree if moved else None, status=status)
        self.say(f"jobs: {s.branch}: the lane wrote the report's head {tip[:12]} ({status}, {gate_line[:80]})")

    def finisher(self, s: Subject, tip: str, gate_line: str) -> None:
        register(self.cdir, subject=s.branch, role="findings", worktree=s.worktree, branch=s.branch, head=tip,
                 job_id=f"red-{coord_slug(s.branch)}-{tip[:12]}", why=f"the lane's gate of {tip[:12]} is RED: {gate_line}")

    def prose(self, s: Subject) -> str:
        done = [j for j in load(self.cdir) if j.subject == s.branch and j.outcome == "DONE" and j.prose]
        return done[-1].prose or "" if done else ""


def subjects(rows: list[dict[str, Any]], jobs: list[Job], tip_of: Callable[[str], str | None],
             now: float | None = None) -> list[Subject]:
    """The subjects `close_tip` considers, from the landing lane's survey rows: an own branch with a worktree and a
    finished report that names a head, a TURNED BACK branch whose finisher job returned DONE (`turn_back`: CLOSE), and a
    branch with a report naming a head whose newest job is a `decide` job that returned DONE and that the lane has not
    closed (`Job.closed`): the `decide` unit's FINISH of a parked branch (section 7.5), which has the branch until then
    (`holding`: the survey reads it IN FLIGHT). An abandoned or LANDED branch is closed for nobody.
    A finished job that worked in another worktree or on another branch than the one it was given names the worktree
    and branch it actually ran in (8.3, `finish`): the subject is read there, and the lane's write names them in the
    report. A branch the survey reads HELD is none (`held`: no gate while a better-evidenced branch goes on)."""
    t = time.time() if now is None else now
    moved = {j.subject: j for j in jobs if j.outcome == "DONE" and j.worktree}
    newest = {j.subject: j for j in jobs}   # `jobs` in start order (`load`): each subject's newest job
    out = []
    evidence_held = held(rows)
    for r in rows:
        turned = r.get("state") == TURNED_BACK
        d = newest.get(str(r.get("name")))
        decided = d.id if (d is not None and d.role == DECIDE and d.outcome == "DONE" and not d.closed
                           and not r.get("abandoned") and r.get("state") != "LANDED") else ""
        if r.get("foreign") or r.get("name") in evidence_held or not (r.get("finished") or turned or decided) \
                or not r.get("report") or not r.get("report_head"):
            continue
        if turned and turn_back(str(r["name"]), str(r["report_head"]), int(r.get("turn_backs") or 0), jobs,
                                t).step != "CLOSE":
            continue
        branch, wt, tip = str(r["name"]), r.get("worktree"), str(r.get("tip") or "")
        j, past = moved.get(branch), bool(r.get("past_head"))
        if j is not None and (j.worktree != wt or (j.branch and j.branch != branch)):
            branch, wt, tip = j.branch or branch, j.worktree, tip_of(str(j.worktree)) or ""
            past = past or not same_commit(tip, str(r["report_head"]))
        if wt and tip:
            out.append(Subject(branch, str(wt), str(r["report"]), str(r["report_head"]), tip, str(r["name"]), past,
                               turned or bool(decided and r.get("turned_back")), decided))
    return out


# ── the runner and the lane's step ─────────────────────────────────────────────────────────────────────────────────
POLL_S = 30.0


def agent_argv(job: Job) -> list[str]:
    """The agent's command for this start (8.2): its argv, and once it has started before, its own session resumed: a
    `--session-id <id>` the lane gave it becomes `--resume <id>`, else a session its agent reported (`beat`) is resumed."""
    argv = list(job.argv or [])
    if not job.resumes:
        return argv
    if "--session-id" in argv[:-1]:
        i = argv.index("--session-id")
        return [*argv[:i], "--resume", argv[i + 1], *argv[i + 2:]]
    return [*argv, "--resume", job.session] if job.session else argv


def run_job(cdir: pathlib.Path, job_id: str, prompt: pathlib.Path) -> int:
    """THE RUNNER of a job the lane starts (`launch`): the agent's command (`agent_argv`) on the prompt, its output in the
    job's newest log, a heartbeat every POLL_S. The agent's result is its own `finish`; a runner that ends with none
    leaves the job dead, for `recover`. An agent still running `deadline_min` after this start is ended (its process
    tree) and the job's `why` says so: past its deadline a job is recovered, then PARKED (8.2)."""
    import subprocess  # noqa: PLC0415
    job = get(cdir, job_id)
    if job is None or not job.argv:
        print(f"jobs: {job_id}: no job with a command to run")
        return 2
    log = pathlib.Path(job.logs[-1]) if job.logs else cdir / "logs" / f"job-{job_id}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    started = time.time()
    with open(prompt, "rb") as stdin, open(log, "ab") as out:
        proc = subprocess.Popen(agent_argv(job), cwd=job.cwd or None, stdin=stdin, stdout=out, stderr=subprocess.STDOUT,
                                env={**os.environ, "COBOL_COORD_DIR": str(cdir)})
        while proc.poll() is None:
            if job.deadline_min and time.time() - started > job.deadline_min * 60:
                from detached import kill_tree  # noqa: PLC0415  (scripts/)
                kill_tree(proc.pid)
                if (now := get(cdir, job_id)) is not None and now.outcome is None:
                    now.why = f"ended by its runner past its deadline ({job.deadline_min} min) at resume {now.resumes}"
                    save(cdir, now)
                break
            beat(cdir, job_id)
            time.sleep(POLL_S)
        proc.wait()
    return proc.returncode


def start_registered(cdir: pathlib.Path, job_id: str, say: Callable[[str], None],
                     spawn: Callable[[list[str], pathlib.Path], int] | None = None, now: float | None = None) -> int:
    """`jobs.py start <id>`: the first start of a registered job that carries its agent's command, on its brief (the
    whole prompt), through `launch`. An ENSURE: a job already started (a runner's pid, or an outcome) is left alone.
    -> 0, or 2 when the job cannot be started."""
    job = get(cdir, job_id)
    if job is None or not job.argv or not job.brief or not pathlib.Path(job.brief).is_file():
        say(f"jobs: {job_id}: no registered job with an agent's command and a brief file to start")
        return 2
    if job.pid is not None or job.outcome is not None:
        say(f"jobs: {job_id}: already started (pid {job.pid}, outcome {job.outcome or 'none'})")
        return 0
    job.pid = launch(cdir, job, pathlib.Path(job.brief).read_text(encoding="utf-8"), spawn)
    job.heartbeat = time.time() if now is None else now
    save(cdir, job)
    say(f"jobs: {job_id}: {job.role} of {job.subject} started (pid {job.pid}, {job.logs[-1]})")
    return 0


# ── 7.5: the `decide` unit's FINISH of a PARKED subject ────────────────────────────────────────────────────────────
def decide_refusal(row: dict[str, Any] | None) -> str | None:
    """Why a `decide` job may not start on a survey row (DESIGN-landing-pipeline.md section 7.5), or None. The `decide`
    unit's subjects are this account's PARKED rows (the survey's `parked`: no finisher, lane step or job owns it, and no
    abandon record ends it), and its FINISH needs a report naming the branch's head: the lane closes the job's DONE by
    writing that report (`subjects`, 8.3), so a job on a branch without one would end where no step moves it."""
    if row is None:
        return "the landing lane's survey has no row of it"
    if row.get("foreign"):
        return f"it reads {row['foreign']}: its own account's lanes decide it"
    if row.get("abandoned"):
        return f"an abandon record ends it ({row['abandoned']})"
    if not row.get("parked"):
        return f"the survey reads it {row.get('state')}, not parked: that state's owner moves it, not the `decide` unit"
    if not (row.get("report") and row.get("report_head")):
        return "it has no report naming a head, so nothing would close the job's DONE (8.3): abandon it, or ask the owner"
    return None


def decide_id(branch: str, tip: str) -> str:
    """The `decide` job of a parked branch at `tip`: one per decision at a tip, so a unit that runs again registers
    nothing twice (`register` is an ENSURE on the id)."""
    return f"{DECIDE}-{coord_slug(branch)}-{tip[:12]}"


def decide_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path, task: str) -> str:
    """THE BRIEF of a `decide` job (DESIGN-landing-pipeline.md section 7.5): the lane's own lines (who asks, the stops,
    the agent's scratch directory, the job it returns through) around the `decide` unit's words (`task`: why the branch
    is parked and what finishing it means). The agent returns through `jobs.py finish`; the lane writes the report's
    status and head (section 8.3)."""
    import review_lane  # noqa: PLC0415  (the lane prompts' own lines: AUTH, stop_line, scratch_line)
    turned = ("Run no whole gate: a lane turned this branch back, so when you return DONE the lane writes READY at your "
              "pushed head and the next train gates it. " if r["turned_back"] else
              "When you return DONE the lane gates your pushed head when no GREEN gate record covers it, and writes the "
              "report DONE: the review lane then reviews it. ")
    worktree = r["worktree"] or "none: add one for the branch, and name it when you finish"
    return (review_lane.AUTH + f"You are the FINISHER of branch {r['branch']}, which the landing lane parked and the "
            "`decide` unit decided to finish (DESIGN-landing-pipeline.md section 7.5). Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow "
            f"it, the PARKED stop first. Branch {r['branch']}; worktree {worktree}; its report {r['report']}; head "
            f"{r['head']}; your job {r['job']}. {review_lane.stop_line(cdir)}"
            "checkpoint-commit, push, and return BLOCKED through `jobs.py finish` saying where you stopped. "
            + review_lane.scratch_line(r) + turned + f"Push your commits to the branch (`git push origin {r['branch']}`, "
            "never main). Never write the report's status or HEAD: the lane writes them. Return through "
            f"`python scripts/orchestrator/jobs.py finish {r['job']} --outcome DONE|BLOCKED --prose <a file in your "
            "scratch directory>` (DONE: the work is pushed; BLOCKED: what stops you, which the `decide` unit reads), with "
            "`--worktree W --branch B` when you worked anywhere else; your LAST message is the line `FINISHER RESULT: "
            "<DONE|BLOCKED> <head>`. WHY THE `decide` UNIT FINISHES IT (its own words):\n\n" + task.strip() + "\n")


def start_decided(cdir: pathlib.Path, repo: pathlib.Path, branch: str, task: str, say: Callable[[str], None], *,
                  rows: list[dict[str, Any]] | None = None, model: str | None = None, now: float | None = None,
                  spawn: Callable[[list[str], pathlib.Path], int] | None = None) -> int:
    """`jobs.py decide <branch>`: THE ONE START OF A `decide` JOB (DESIGN-landing-pipeline.md section 7.5), the `decide`
    unit's FINISH of a PARKED subject and the operator's. Refused unless this account's fresh survey (`rows`, else
    `land_lane.fresh_rows`) reads the branch parked with a report naming its head (`decide_refusal`); registered as
    `decide_id` (an ENSURE) with the finisher's command, the branch's worktree and tip and a scratch directory of its
    own, then started (`start_registered`). The job holds the subject from its registration (`holding`), the jobs step
    resumes it dead (8.2) and closes its DONE (`subjects`). -> 0 started (or already), 1 refused, 2 not started."""
    t = time.time() if now is None else now
    if rows is None:
        import land_lane  # noqa: PLC0415  (the survey's one reader; it imports this module back)
        rows, stale = land_lane.fresh_rows(cdir)
        if stale:
            say(f"jobs: no {DECIDE} job on {branch}: {stale}")
            return 1
    row = next((r for r in rows if r.get("name") == branch), None)
    if why := decide_refusal(row):
        say(f"jobs: no {DECIDE} job on {branch}: {why}")
        return 1
    tip = str(row["tip"])
    jid = decide_id(branch, tip)
    scratch = cdir / "scratch" / f"{DECIDE}-{coord_slug(branch)}"
    scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
    brief = jobs_dir(cdir) / f"{jid}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    if get(cdir, jid) is None:
        brief.write_text(decide_prompt({"branch": branch, "worktree": row.get("worktree"), "report": row["report"],
                                        "head": tip, "job": jid, "scratch": str(scratch),
                                        "turned_back": row.get("turned_back")}, cdir, repo, task),
                         encoding="utf-8", newline="\n")
    import review_lane  # noqa: PLC0415  (the one headless command of an agent: claude_argv)
    job = register(cdir, subject=branch, role=DECIDE, now=t, worktree=row.get("worktree"), branch=branch,
                   scratch=str(scratch), brief=str(brief), head=tip, job_id=jid,
                   why=f"the `decide` unit's FINISH of a parked branch at {tip[:12]}",
                   argv=review_lane.claude_argv(["claude"], "cobol-finisher", "bypassPermissions", model), cwd=str(repo),
                   # one start runs at most a finisher's deadline, the one a turned-back branch's job runs to
                   deadline_min=STATES[TURNED_BACK].deadline_min)
    return start_registered(cdir, job.id, say, spawn, t)


class RealRecover:
    """recover's effects on the real world: git in the job's worktree, and `jobs.py run` started detached."""

    def __init__(self, cdir: pathlib.Path, say: Callable[[str], None]):
        self.cdir, self.say = cdir, say

    def commits(self, worktree: str, since: str) -> list[str]:
        rc, out = RealClose._git(worktree, "log", "--format=%H %s", f"{since}..HEAD")
        return out.splitlines() if rc == 0 else []

    def clean(self, worktree: str) -> bool:
        rc, out = RealClose._git(worktree, "status", "--porcelain", "--untracked-files=no")
        return rc == 0 and not out

    def start(self, job: Job, preamble_text: str) -> int:
        brief = pathlib.Path(job.brief).read_text(encoding="utf-8") if job.brief and pathlib.Path(job.brief).is_file() else ""
        return launch(self.cdir, job, preamble_text + brief)

    def park(self, job: Job, why: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox: notify_account)
        land_lane.notify_account(self.cdir, f"Job parked: {job.subject}", why, str(_path(self.cdir, job.id)), self.say)


def real_step(cdir: pathlib.Path, repo: pathlib.Path, rows: list[dict[str, Any]], say: Callable[[str], None]) -> None:
    """The landing lane's jobs step (land_lane.py step 5): every dead job of this account the lane can start again is
    resumed or parked (8.2), but one whose branch the survey reads HELD (`held`: it waits, untouched, for the hold's
    end), then every subject past its report's head, every turned-back one whose job returned DONE, and every parked one
    whose `decide` job returned DONE, is closed (8.3; the `decide` job is marked closed, `close_job`). Neither step
    raises into the tick: a failure is said and the next subject goes on."""
    now = time.time()
    rec = RealRecover(cdir, say)
    mine = owner.mine(cdir)
    evidence_held = held(rows)
    for job in load(cdir):
        if job.argv and job.outcome is None and job.account == mine and job.subject not in evidence_held:
            try:
                recover(cdir, job, rec, now, say)
            except (OSError, ValueError) as exc:
                say(f"jobs: {job.id}: not recovered ({type(exc).__name__}: {exc})")
    fx = RealClose(cdir, repo, say, now)
    for s in subjects(rows, load(cdir), lambda wt: RealClose._git(wt, "rev-parse", "HEAD")[1] or None, now):
        try:
            c = close_tip(s, fx)
        except (OSError, ValueError) as exc:
            say(f"jobs: {s.branch}: the tip was not closed ({type(exc).__name__}: {exc})")
            continue
        if c.state != "NOTHING":
            say(f"jobs: {s.branch}: close_tip {c.state}: {c.why}")
        if c.state == "CLOSED" and s.decided:
            close_job(cdir, s.decided, c.tip)


# ── the command ─────────────────────────────────────────────────────────────────────────────────────────────────────
def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("register")
    r.add_argument("--subject", required=True)
    r.add_argument("--role", required=True, choices=[x for x in ROLES if x != DECIDE],
                   help=f"a `{DECIDE}` job starts through `decide`, which refuses a branch the survey does not read parked")
    for f in ("worktree", "branch", "scratch", "head", "brief", "session", "id", "why", "model"):
        r.add_argument(f"--{f}")
    r.add_argument("--pid", type=int)
    r.add_argument("--agent", help="the agent the job runs (`.claude/agents/<agent>.md`): the lane's headless command "
                                   "for it, in this checkout; `start` then runs it on the --brief file")
    r.add_argument("--deadline-min", type=int, help="the minutes one start may run before its runner ends it")
    s = sub.add_parser("start", help="start a registered job's agent on its brief (`launch`): the first start")
    s.add_argument("id")
    b = sub.add_parser("beat")
    b.add_argument("id")
    b.add_argument("--pid", type=int)
    b.add_argument("--session")
    f = sub.add_parser("finish")
    f.add_argument("id")
    f.add_argument("--outcome", required=True, choices=("DONE", "BLOCKED"))
    for x in ("prose", "worktree", "branch"):
        f.add_argument(f"--{x}")
    sub.add_parser("list")
    d = sub.add_parser(DECIDE, help="the `decide` unit's FINISH of a PARKED branch: its finisher job, registered and "
                                    "started (DESIGN-landing-pipeline.md section 7.5)")
    d.add_argument("branch")
    d.add_argument("--brief", required=True, type=pathlib.Path,
                   help="the unit's own words: why the branch is parked and what finishing it means")
    d.add_argument("--model", help="the model the finisher runs on (default: the agent definition's)")
    rn = sub.add_parser("run")
    rn.add_argument("id")
    rn.add_argument("--prompt", required=True, type=pathlib.Path)
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "run":
        return run_job(cdir, a.id, a.prompt)
    if a.verb == "register":
        argv = None
        if a.agent:
            import review_lane  # noqa: PLC0415  (the one headless command of an agent: claude_argv)
            argv = review_lane.claude_argv(["claude"], a.agent, "bypassPermissions", a.model)
        job = register(cdir, subject=a.subject, role=a.role, worktree=a.worktree, branch=a.branch, scratch=a.scratch,
                       brief=a.brief, head=a.head, pid=a.pid, session=a.session, job_id=a.id, why=a.why or "",
                       argv=argv, cwd=str(coord.REPO) if argv else None, deadline_min=a.deadline_min)
        print(job.id)
        return 0
    if a.verb == "start":
        return start_registered(cdir, a.id, print)
    if a.verb == DECIDE:
        return start_decided(cdir, coord.REPO, a.branch, a.brief.read_text(encoding="utf-8"), print, model=a.model)
    if a.verb == "beat":
        return 0 if beat(cdir, a.id, pid=a.pid, session=a.session) else 2
    if a.verb == "finish":
        prose = pathlib.Path(a.prose).read_text(encoding="utf-8") if a.prose and pathlib.Path(a.prose).is_file() else a.prose
        return 0 if finish(cdir, a.id, a.outcome, prose=prose, worktree=a.worktree, branch=a.branch) else 2
    now = time.time()
    for j in load(cdir):
        state = j.outcome or ("alive" if alive(j, now) else "DEAD")
        print(f"{j.id}: {j.role} of {j.subject}: {state}, resumes {j.resumes}, last act "
              f"{(now - last_act(j)) / 60:.0f} min ago{', worktree ' + j.worktree if j.worktree else ''}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
