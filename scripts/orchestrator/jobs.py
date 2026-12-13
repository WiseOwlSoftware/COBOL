#!/usr/bin/env python3
"""jobs.py — THE LANE SUPERVISES ITS AGENTS (docs/rearchitecture/DESIGN-landing-pipeline.md section 8, rules 6 and 7).

    python scripts/orchestrator/jobs.py register --subject S --role R [--worktree W] [--branch B] [--scratch D] [--head H] [--pid P] [--brief F]
    python scripts/orchestrator/jobs.py beat <id> [--pid P] [--session S]      # the runner's heartbeat, each poll
    python scripts/orchestrator/jobs.py finish <id> --outcome DONE|BLOCKED [--prose F] [--worktree W] [--branch B]
    python scripts/orchestrator/jobs.py list                                   # every job and whether it is alive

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
times; after that the subject is PARKED with the job's logs.

THE LANE CLOSES A JOB AND WRITES THE HEAD (8.3). An agent returns a result (`finish`: DONE or BLOCKED, and prose) and
never edits a field a lane decides by. For every subject whose pushed tip is past its report's head, whoever moved it,
`close_tip` runs: no live job; the worktree brought to the branch's pushed tip when an agent pushed from elsewhere
(fast-forward only, a clean tree); the tip published; a GREEN gate record at the tip (the lane gates the worktree when
none covers it; a RED gate starts a finisher job); then the lane writes the report (`reports.write_lane_head`). The
subject is then WAITING FOR REVIEW by the survey's own rule.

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
from standard_streams import ensure_utf8  # noqa: E402

JOBS = "jobs"
#: A job whose last act is older than this is not alive: an agent acts at least once per foreground wait (580 s,
#: MANDATORY-PRACTICES step 13), so this is three missed waits (agent_evidence.HOLD_IDLE_MIN).
HEARTBEAT_MAX_S = 30 * 60
#: The starts after the first a dead job gets before its subject is PARKED (8.2).
RESUME_MAX = 2
#: Files of a job's scratch directory read for its newest act.
SCRATCH_SCAN_MAX = 5000
ROLES = ("implementer", "reviewer", "conflict", "findings", "bounce", "gate", "main", "decide")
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
             argv: list[str] | None = None, cwd: str | None = None) -> Job:
    """Register one job (8.1) and return it. An ENSURE on `job_id`: a job already registered under it is returned as
    it stands, so a starter that crashed after the registration registers nothing twice. `argv` and `cwd`: the agent's
    command and directory, for a job the lane itself starts and resumes (`run`, `recover`); a job registered without
    them is only supervised (alive or dead), never started again."""
    if role not in ROLES:
        raise ValueError(f"{role!r} is not a job role ({', '.join(ROLES)})")
    t = time.time() if now is None else now
    jid = job_id or f"{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(t))}-{role}-{coord_slug(subject)}"
    if (old := get(cdir, jid)) is not None:
        return old
    return save(cdir, Job(jid, subject, role, t, t, worktree, branch, scratch, brief, head, pid, session, why=why,
                          argv=list(argv) if argv else None, cwd=cwd))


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
    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str) -> None: ...
    def finisher(self, s: Subject, tip: str, gate_line: str) -> str | None: ...   # None: its job runs; else why HELD
    def prose(self, s: Subject) -> str: ...                        # the last finished job's prose for the subject


@dataclasses.dataclass(frozen=True)
class Close:
    state: str     # NOTHING | WAIT | GATING | FINISHER | HELD | CLOSED
    why: str
    tip: str = ""


def same_commit(a: str | None, b: str | None) -> bool:
    return bool(a) and bool(b) and (a.startswith(b) or b.startswith(a))


def close_tip(s: Subject, fx: CloseEffects) -> Close:
    """8.3 for one subject (module doc). An ENSURE: a tip the report's head already covers is NOTHING; each step reads
    the world before it acts, so a tick that dies anywhere is repeated by the next with nothing done twice."""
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
    elif not s.past_head:
        return Close("NOTHING", "the report covers the tip", tip)
    if same_commit(tip, s.report_head):
        return Close("NOTHING", "the report's head is the tip", tip)
    if why := fx.live(s):
        return Close("WAIT", why, tip)
    if not fx.clean(s.worktree):
        return Close("WAIT", "the worktree is not clean", tip)
    if not same_commit(origin, tip) and (err := fx.publish(s.worktree, s.branch, tip)):
        return Close("WAIT", f"the tip {tip[:12]} is not published: {err}", tip)
    state, line = fx.gate(s.worktree, tip)
    if state == "RUNNING":
        return Close("GATING", f"a gate of the tip runs: {line}", tip)
    if state == "NONE":
        pid = fx.launch_gate(s.worktree)
        return Close("GATING", f"no GREEN gate covers {tip[:12]}: the lane gates it (pid {pid})", tip)
    if state == "RED":
        if held := fx.finisher(s, tip, line):
            return Close("HELD", held, tip)
        return Close("FINISHER", f"the gate of {tip[:12]} is RED: the lane's gate finisher job takes the reds ({line})", tip)
    fx.write(s, tip, line, fx.commits(s.worktree, s.report_head, tip), fx.prose(s))
    return Close("CLOSED", f"the lane wrote the report's head {tip[:12]}, Status DONE and the gate's line", tip)


class RealClose:
    """close_tip's effects on the real world: git in the worktree, the gate's run store, the job registry."""

    def __init__(self, cdir: pathlib.Path, repo: pathlib.Path, say: Callable[[str], None], now: float | None = None,
                 start: Callable[[Job, str], int] | None = None, claude: Iterable[str] = ("claude",),
                 mode: str = "bypassPermissions"):
        self.cdir, self.repo, self.say = cdir, repo, say
        self.now = time.time() if now is None else now
        self.start = start or RealRecover(cdir, say).start   # the one starter of a lane-run job (`jobs.py run`)
        self.claude, self.mode = tuple(claude), mode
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
        import git_batch  # noqa: PLC0415  (scripts/: BASE, the main ref the one coverage rule excludes)
        t = enqueue.tested_locally(pathlib.Path(worktree), tip, git_batch.BASE)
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

    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str) -> None:
        import reports  # noqa: PLC0415
        moved = s.report_branch and s.report_branch != s.branch
        reports.write_lane_head(pathlib.Path(s.report), tip, s.report_head, gate_line, commits, prose,
                                branch=s.branch if moved else None, worktree=s.worktree if moved else None)
        self.say(f"jobs: {s.branch}: the lane wrote the report's head {tip[:12]} (DONE, {gate_line[:80]})")

    def finisher(self, s: Subject, tip: str, gate_line: str) -> str | None:
        """8.3 step 3's RED arm: ONE gate finisher job per tip, registered WITH its agent's command (so `recover` resumes
        it when it dies) and started here through `jobs.py run`. None while it runs or has just started; once it has an
        outcome and the tip is unchanged and still RED, the subject is HELD: the account's mailbox is told (one open
        message per subject) and no second finisher starts at that tip."""
        jid = f"red-{coord_slug(s.branch)}-{tip[:12]}"
        job = get(self.cdir, jid)
        if job is None:
            import review_lane  # noqa: PLC0415  (the one headless-session command, the agent's scratch directory)
            scratch = review_lane.scratch_path(self.cdir, "gate", s.branch)
            scratch.mkdir(parents=True, exist_ok=True)
            brief = jobs_dir(self.cdir) / f"{jid}-brief.md"
            brief.parent.mkdir(parents=True, exist_ok=True)
            brief.write_text(gate_brief(s, tip, gate_line, jid, self.cdir, self.repo, str(scratch)), encoding="utf-8",
                             newline="\n")
            argv = review_lane.claude_argv(list(self.claude), review_lane.FINDINGS, self.mode)
            job = register(self.cdir, subject=s.branch, role="gate", worktree=s.worktree, branch=s.branch, head=tip,
                           scratch=str(scratch), brief=str(brief), job_id=jid, argv=argv, cwd=str(self.repo),
                           session=argv[argv.index("--session-id") + 1],
                           why=f"the lane's gate of {tip[:12]} is RED: {gate_line}")
        if job.outcome is not None:
            import land_lane  # noqa: PLC0415  (the account's mailbox: notify_account)
            why = (f"its gate finisher job {jid} ended {job.outcome} with {s.branch} still at {tip[:12]} and that tip's "
                   f"gate RED ({gate_line}): held for the operator; no second finisher starts at this tip")
            land_lane.notify_account(self.cdir, f"Gate finisher ended, the tip still RED: {s.branch}", why,
                                     str(_path(self.cdir, jid)), self.say)
            return why
        if job.pid is None:   # registered and never started: a tick that died between the two starts it now
            job.pid = self.start(job, "")
            job.heartbeat = self.now
            save(self.cdir, job)
            self.say(f"jobs: {s.branch}: gate finisher job {jid} started (pid {job.pid})")
        return None

    def prose(self, s: Subject) -> str:
        done = [j for j in load(self.cdir) if j.subject == s.branch and j.outcome == "DONE" and j.prose]
        return done[-1].prose or "" if done else ""


def subjects(rows: list[dict[str, Any]], jobs: list[Job], tip_of: Callable[[str], str | None]) -> list[Subject]:
    """The subjects `close_tip` considers, from the landing lane's survey rows: an own branch with a worktree and a
    finished report that names a head. A finished job that worked in another worktree or on another branch than the one
    it was given names the worktree and branch it actually ran in (8.3, `finish`): the subject is read there, and the
    lane's write names them in the report."""
    moved = {j.subject: j for j in jobs if j.outcome == "DONE" and j.worktree}
    out = []
    for r in rows:
        if r.get("foreign") or not r.get("finished") or not r.get("report") or not r.get("report_head"):
            continue
        branch, wt, tip = str(r["name"]), r.get("worktree"), str(r.get("tip") or "")
        j, past = moved.get(branch), bool(r.get("past_head"))
        if j is not None and (j.worktree != wt or (j.branch and j.branch != branch)):
            branch, wt, tip = j.branch or branch, j.worktree, tip_of(str(j.worktree)) or ""
            past = past or not same_commit(tip, str(r["report_head"]))
        if wt and tip:
            out.append(Subject(branch, str(wt), str(r["report"]), str(r["report_head"]), tip, str(r["name"]), past))
    return out


def gate_brief(s: Subject, tip: str, gate_line: str, job_id: str, cdir: pathlib.Path, repo: pathlib.Path,
               scratch: str) -> str:
    """The prompt of the gate finisher job close_tip starts for a RED gate of a tip (8.3 step 3): the review lane's
    authorization, stop and scratch sentences, the finisher brief's UNTESTED stop with the RED gate's own line, and the
    result returned through `jobs.py finish`."""
    import review_lane  # noqa: PLC0415
    return (review_lane.AUTH + f"You are the GATE FINISHER for branch {s.branch} (kb/Work PB7080; "
            "DESIGN-landing-pipeline.md section 8.3). Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow it, "
            f"the UNTESTED stop first: no GREEN gate covers the tip {tip} because the lane's gate of it read RED ({gate_line}). "
            "Root-cause each red case of that run (its run directory under TestResults/build-local in the worktree) and fix it "
            "on the branch; a red already on main is reported with its cause, never relabelled a flake. A train's branch "
            f"(`train-<id>`) is fixed on the train's own branch. Branch {s.branch}; worktree {s.worktree}; its report "
            f"{s.report}. " + review_lane.stop_line(cdir) + "checkpoint-commit, write STATUS.md NEXT and your report, and stop "
            "with SPLIT. " + review_lane.scratch_line({"scratch": scratch})
            + f"When you end, return your result to the lane: `python scripts/orchestrator/jobs.py finish {job_id} --outcome "
              "DONE` (or BLOCKED) `--prose <your report's ## Finisher section, a file>`; the lane writes the report's head, "
              "status and gate line once your pushed tip is gated GREEN. This is a headless session with no StructuredOutput "
              "tool: your LAST message is the line `FINISHER RESULT: <DONE|SPLIT|BLOCKED|GATE-PENDING> <head> <gate verdict "
              f"line>`; DONE means your commits are PUSHED to the branch (`git push origin {s.branch}`, never main).\n")


#: The loop-session mark (coord.LOOP_UNIT_ENV) of every agent a job runs: a lane's agent answers no inbox, as the review
#: lane's (review_lane.LANE_UNIT).
LANE_UNIT = "jobs"


def job_argv(job: Job) -> list[str]:
    """The command `run` starts: the job's own on its first start; on a resume (`resumes` > 0) with the agent's session
    known, that session resumed (`--resume`) in place of the fresh `--session-id` the first start was given."""
    argv = list(job.argv or [])
    if job.resumes and job.session:
        if "--session-id" in argv:
            i = argv.index("--session-id")
            del argv[i:i + 2]
        argv += ["--resume", job.session]
    return argv


# ── the runner and the lane's step ─────────────────────────────────────────────────────────────────────────────────
POLL_S = 30.0


def run_job(cdir: pathlib.Path, job_id: str, prompt: pathlib.Path) -> int:
    """THE RUNNER of a job the lane starts (`RealRecover.start`): the agent's argv (with `--resume <session>` when the
    job knows its agent's session) on the prompt, its output in the job's newest log, a heartbeat every POLL_S. The
    agent's result is its own `finish`; a runner that ends with none leaves the job dead, for `recover`."""
    import subprocess  # noqa: PLC0415
    job = get(cdir, job_id)
    if job is None or not job.argv:
        print(f"jobs: {job_id}: no job with a command to run")
        return 2
    argv = job_argv(job)
    log = pathlib.Path(job.logs[-1]) if job.logs else cdir / "logs" / f"job-{job_id}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    with open(prompt, "rb") as stdin, open(log, "ab") as out:
        proc = subprocess.Popen(argv, cwd=job.cwd or None, stdin=stdin, stdout=out, stderr=subprocess.STDOUT,
                                env={**os.environ, "COBOL_COORD_DIR": str(cdir), coord.LOOP_UNIT_ENV: LANE_UNIT})
        while proc.poll() is None:
            beat(cdir, job_id)
            time.sleep(POLL_S)
    return proc.returncode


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
        from detached import spawn_detached  # noqa: PLC0415  (scripts/)
        brief = pathlib.Path(job.brief).read_text(encoding="utf-8") if job.brief and pathlib.Path(job.brief).is_file() else ""
        prompt = jobs_dir(self.cdir) / f"{job.id}-resume-{job.resumes}.md"
        prompt.write_text(preamble_text + brief, encoding="utf-8", newline="\n")
        log = self.cdir / "logs" / f"job-{job.id}-resume-{job.resumes}.log"
        log.parent.mkdir(parents=True, exist_ok=True)
        job.logs.append(str(log))
        return spawn_detached([sys.executable, str(pathlib.Path(__file__).resolve()), "--coord", str(self.cdir), "run",
                               job.id, "--prompt", str(prompt)], log)

    def park(self, job: Job, why: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox: notify_account)
        land_lane.notify_account(self.cdir, f"Job parked: {job.subject}", why, str(_path(self.cdir, job.id)), self.say)


def real_step(cdir: pathlib.Path, repo: pathlib.Path, rows: list[dict[str, Any]], say: Callable[[str], None]) -> None:
    """The landing lane's jobs step (land_lane.py step 5): every dead job the lane can start again is resumed or parked
    (8.2), then every subject past its report's head is closed (8.3). Neither step raises into the tick: a failure is
    said and the next subject goes on."""
    now = time.time()
    rec = RealRecover(cdir, say)
    jobs = load(cdir)
    for job in jobs:
        if job.argv and job.outcome is None:
            try:
                recover(cdir, job, rec, now, say)
            except (OSError, ValueError) as exc:
                say(f"jobs: {job.id}: not recovered ({type(exc).__name__}: {exc})")
    fx = RealClose(cdir, repo, say, now)
    for s in subjects(rows, jobs, lambda wt: RealClose._git(wt, "rev-parse", "HEAD")[1] or None):
        try:
            c = close_tip(s, fx)
        except (OSError, ValueError) as exc:
            say(f"jobs: {s.branch}: the tip was not closed ({type(exc).__name__}: {exc})")
            continue
        if c.state != "NOTHING":
            say(f"jobs: {s.branch}: close_tip {c.state}: {c.why}")


# ── the command ─────────────────────────────────────────────────────────────────────────────────────────────────────
def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("register")
    r.add_argument("--subject", required=True)
    r.add_argument("--role", required=True, choices=ROLES)
    for f in ("worktree", "branch", "scratch", "head", "brief", "session", "id", "why", "cwd"):
        r.add_argument(f"--{f}")
    r.add_argument("--pid", type=int)
    r.add_argument("--argv", help="the agent's command as a JSON list: a job the lane starts and resumes (`run`, 8.2)")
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
    rn = sub.add_parser("run")
    rn.add_argument("id")
    rn.add_argument("--prompt", required=True, type=pathlib.Path)
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "run":
        return run_job(cdir, a.id, a.prompt)
    if a.verb == "register":
        job = register(cdir, subject=a.subject, role=a.role, worktree=a.worktree, branch=a.branch, scratch=a.scratch,
                       brief=a.brief, head=a.head, pid=a.pid, session=a.session, job_id=a.id, why=a.why or "",
                       argv=json.loads(a.argv) if a.argv else None, cwd=a.cwd)
        print(job.id)
        return 0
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
