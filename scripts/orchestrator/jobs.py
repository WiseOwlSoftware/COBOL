#!/usr/bin/env python3
"""jobs.py — THE LANE SUPERVISES ITS AGENTS (docs/rearchitecture/DESIGN-landing-pipeline.md section 8, rules 6 and 7).

    python scripts/orchestrator/jobs.py register --subject S --role R [--worktree W] [--branch B] [--scratch D] [--head H] [--pid P] [--brief F]
                                                 [--agent A [--model M] [--deadline-min N]]
    python scripts/orchestrator/jobs.py start <id>                             # the first start of a job with an --agent
                                                                               # (exit 3: its worktree refused it)
    python scripts/orchestrator/jobs.py beat <id> [--pid P] [--session S]      # the runner's heartbeat, each poll
    python scripts/orchestrator/jobs.py finish <id> --outcome DONE|BLOCKED [--prose F] [--worktree W] [--branch B]
    python scripts/orchestrator/jobs.py list [--retired]                       # every job and how it stands
    python scripts/orchestrator/jobs.py decide <branch> --brief F [--model M]  # the `decide` unit's FINISH (7.5)

THE JOB RECORD (8.1). A job is one file, `<coord>/jobs/<id>.json`: the subject (a dispatch group's slug, or a branch),
the role, the worktree and branch the agent actually works in, its scratch directory, the brief, the head at the start,
the runner's pid, the agent's session id, a heartbeat, the resumes so far and the outcome. The agents that are jobs the
lane starts and resumes (they carry the agent's command, `argv`): the review lane's reviewer and its conflict, refusal,
bounce and findings finishers (`review_lane.launch`), a red gate's finisher (`RealClose.finisher`), a turned-back
branch's finisher (the review lane's `start_turn_back`), the finisher of `main` while MAIN RED stands (the review
lane's `start_main`), the `decide` unit's finisher (`start_decided`) and any agent registered with `jobs.py register
--agent` (the enqueue unit's finisher of a landing stop). A dispatch's implementer is a job with no command: the
dispatch registers it to bind its group and starts its agent itself, and the lane neither starts nor resumes it. A
field any reader or rule reads after the start is a field of this one shape, whatever the role (a reviewer's round
and findings file, the end of a start); what only the agent's prompt reads stays in its brief. A job binds its agent
to its subject by REGISTRATION: whoever starts the agent registers the job, so nothing reads the subject back out of
the agent's prompt (a prompt that named no dispatch spec left three running groups NOT STARTED, `progress.py`). Every
write after the registration is `update`'s: the record read again under its lock.

ALIVE, DEAD, RESUMED (8.2). A job the lane starts (it carries its agent's command) is alive while it has no outcome and
its runner stands (`runner_stands`: the recorded pid is a running Python whose command line names the job,
coord.runs_python, started when the record says it was), whatever its heartbeat's age. Any other job is alive while it
has no outcome, its pid (when it has one) is alive, and its last act (`last_act`: the heartbeat, and the newest file of
its scratch directory, where an implementer's every checkpoint and gate log lands) is under HEARTBEAT_MAX_S old. A job
dead with no outcome is the lane's: `recover` first ends the process tree of an agent that outlived its runner
(`end_agent`: no start runs beside a process of the one before), then reads the worktree (the commits since the job's
start head, whether the tree is clean) and starts the job again under a preamble the lane writes (`preamble`), resuming
the agent's own session when its id is known, at most RESUME_MAX times; after that the subject is PARKED with the job's
logs. Every start, the first and each resume, is CLAIMED first (`claim`: under the record's lock, a job with an
outcome, one whose start another starter claimed, or one started since it was read is not started), then `launch`: the
prompt beside the job record, a log per start, and `jobs.py run` detached. The start's record completes the claim
(`start_recorded`, or the runner's own first act, `take_start`), so one start runs one runner.

THE RUNNER AND THE END OF A START (8.1, 8.2). `run_job` runs every job's agent, marked a loop session (`LANE_UNIT`), and
beats each poll. Its first act takes the start it was spawned for (`take_start`): a runner of a job with an outcome, or
of a start another runner took, runs nothing. It records its agent's process on the job at the spawn (`Job.agent`). It
ends an agent that outlives the job's `deadline_min` (the deadline of the row of section 7.4 whose owner step the job
is: the one copy of each role's ceiling), and the agent of a job whose exit is its result on a loop stop, then records
the end of the start once (`end_start`: the exit code, the worktree's head, a reviewer's verdict, and STALLED or STOPPED
when the runner ended it). A job whose exit is its result (`ends_at_exit`: the review lane's agents, whose prompts end on
a result line and whose work the lane reads from the worktree and the findings file) is ENDED by that record, STALLED
and STOPPED included; any other returns through `finish`, so a start that ends with no result leaves it dead, for
`recover`, and one ended past its deadline says so in its `why`. However else its loop ends (an exception, or its lease
gone from the worktree's lock on LEASE_MISSES polls running), the runner ends its agent's process tree and says why in
the job's `why`, recording no end: the job is dead with no result, for `recover`.

THE WORKTREE'S LEASE (DESIGN-landing-pipeline.md section 9.1). The runner is the one holder of a job's lease. A job
whose role writes its worktree (WRITES: an implementer and every finisher; a reviewer writes none) starts only under
that worktree's `job` lease, held by the job's id: every start takes it (`launch`, `take_lease`), the first and each
resume, records its id on the job (`lease`) before the runner reads it, and names it in the start's prompt, so the
agent's own dispatches into the worktree pass the dispatch guard. The runner presents it to its agent
(worktree_lease.PRESENT_ENV: the agent's gate nests under it, its commits pass the commit guard), touches its heartbeat
each poll, and gives it back once its agent has exited, whatever the end. Another holder's live lease refuses a start:
nothing of the start is written, the refusal is recorded (`refused`) and said once per holder, and the start is asked
again each tick (`due`: at once; `recover`: no resume counted, nothing parked). A resume goes on under the job's own
live lease, which its dead runner left; a stale one (another boot's, or quiet past worktree_lease.JOB_QUIET_S) is taken
over, journaled `lease-stolen`. A writing job never starts without its worktree: where none holds its branch, its
starter makes one before it registers the job, born leased to it (`born_leased`: `main`'s, the review lane's
`start_main`, and a parked branch's `decide` job, `start_decided`), and every start's take goes on under that lease;
`jobs.py register --agent` refuses a writing role that names no worktree.

AN OPERATOR'S HOLD (DESIGN-landing-pipeline.md sections 8.2 and 9.1). A worktree an operator holds (a `HELD` lock, read
by the survey's one reader of a hold, prune_worktrees.hold_of, on top of the lock or under the leases nested over it:
`operator_hold`) starts no job of any role, a reviewer's included: neither a first start nor a resume. Every start reads
it first (`launch`), so a held worktree's lease is never taken, and the jobs step reads it before its resume rule
(`recover`): the job stays as it stands, registered and not started or dead with no result, no resume is counted and
nothing is parked. It is said once per hold, in the hold's own words (`refuse`), and every reading of how the job
stands calls it held by the operator, never dead (`standing`). Once the operator lifts the hold, the next tick applies
the ordinary rule: the review lane's START starts it, the jobs step resumes it at its commits and then parks it.

TURNED BACK (DESIGN-landing-pipeline.md section 7.4). A branch whose report a lane turned SPLIT (reports.TURN_BACKS) has
one finisher job per turn-back, `turn_back_id`; `turn_back` is the one rule of what its owner step does now: the review
lane STARTs it from the lane's own brief, the jobs step CLOSEs it READY when it returns DONE (`close_tip`, no gate of its
own: the next train gates it), and a job that ended BLOCKED or PARKED, a turn-back at a head whose earlier job returned
DONE, or the TURN_BACK_MAX-th turn-back of one report (no landing between them), leaves the branch PARKED: the survey
reads DECISION, the `decide` unit's.

MAIN RED (DESIGN-landing-pipeline.md section 4.1). While the train lane's `main-red.json` stands with checks a probe can
ask, the red is a `main` job's, `main_id(base)`: one per red base, so two ticks and the two accounts' lanes register one.
`main_red` is the one rule of who has the red now (START, THEIRS, WAIT, CLOSE, RIDES, PARKED; NONE for a record that
names no check, the account's): the review lane STARTs the job on the lane's own branch (`main_branch`), the jobs step
closes its DONE READY at the tip, ungated and with no stamp there (`main_subjects`: the lane writes the branch's first
report, `main_report`, its lead the note the finisher filed, `main_lead`), the train lane stamps it and plans the train
of that branch alone, and `lane_health` names the job. A fix a train or its READY stamp turned back is the turn-back
rule's while its report stands so (`turn_back`): its PARKED is the red's.

A JOB'S FIRST START. A job registered with its agent's command and brief and never started (`due`) is started by the
review lane's START, the step that starts a turned-back branch's job, within its MAX_AGENTS (`lane_finishers_running`),
under no stop, in ACT and with the quota line's `go`: a red gate's finisher (`RealClose.finisher`), and any job whose
own starter registered it and did not start it. `recover` resumes only a job that started. A due job the lane moved
past (`overtaken`: a newer job of its subject replaced it, or its head is not its branch's tip) is ENDED OVERTAKEN by
the review lane's tick instead (`end_overtaken`), never started.

THE `decide` UNIT'S FINISH (DESIGN-landing-pipeline.md section 7.5). A PARKED subject (the survey's `parked`) is the
`decide` unit's and the operator's, and their FINISH answer is a job: `jobs.py decide <branch>` (`start_decided`, the one
start of a `decide` job, refused unless the fresh survey reads the branch parked with a report naming its head; a
branch no worktree holds is checked out in one born leased to the job, `born_leased`). From its registration until the
lane closes its DONE the job holds the subject (`holding`), so the survey reads it IN FLIGHT and the chooser asks no
unit about it; the lane closes that DONE at the tip, moved or not, once (`subjects`, `close_job`): gated and written
DONE, or written READY when a lane turned the branch back. A DONE that names no worktree holds nothing: the lane cannot
read the branch it closes. A job that ended BLOCKED holds nothing, and the branch is the `decide` unit's again.

THE LANE CLOSES A JOB AND WRITES THE HEAD (8.3). An agent returns a result (`finish`: DONE or BLOCKED, and prose) and
never edits a field a lane decides by. For every subject whose pushed tip is past its report's head, whoever moved it,
`close_tip` runs: no agent has the subject (a job with no result yet, alive or to be started or resumed, of the
subject's branch, of the branch its report names, or in its worktree: the review lane's reviewer and finishers
included); the worktree brought to the branch's pushed tip when an agent pushed from elsewhere (fast-forward only, a clean
tree); the tip published; a GREEN gate record at the tip (the lane gates the worktree when none covers it; a RED gate
registers a finisher job with the reds and the gate's log, which the review lane starts, and parks the branch instead
when that tip's reds have been asked already or RED_GATE_MAX have been asked since the lane last closed it: the DONE
that left it RED is PARKED; the close's line says which); then the lane writes the report
(`reports.write_lane_head`) with the prose of the job its close answers, and of no other. The subject is then WAITING
FOR REVIEW by the survey's own rule; a turned-back subject is written READY, ungated and with no stamp at the new head:
the train lane stamps it (DESIGN-landing-pipeline.md section 5.2), then a train carries it. A review-lane finisher
returns no result but its exit (ENDED): one that ended with its branch's head moved, by its own commit or anyone's, is
answered as a DONE (`exit_answer`): it holds the subject until the lane closes it at the tip, whatever the report's
status or head says, gated and written DONE, once. A branch whose newest job ended BLOCKED or PARKED (`ended_short`)
is closed for nobody: its agent stopped short, and the branch is parked, the `decide` unit's.

THE FACTS OF A JOB (DESIGN-landing-pipeline.md section 10.1). A job's record holds what happened to it and when
(`Job.facts`), each fact written at its source: its registration, each start, each start's end, its agent's `finish`
and the lane's close; and what a start did in its worktree, which the start's runner reads as it ends, while the
worktree still holds the records (`worktree_acts`): each gate it ran (the run store), the merge commit it made, each
push of its branch (git's reflog of the remote-tracking ref). The measurement's phases are the gaps between
consecutive facts (lane_measure.phases), so they sum to the job's wall time.

THE RETIRED STORE (DESIGN-landing-pipeline.md section 8.4). A tick reads every record of `<coord>/jobs/` (`load`), so a
job the lanes read no more does not stay there: one with an outcome whose subject and branch no survey row names
(the subject is closed: landed and pruned, or abandoned) and no standing MAIN RED record names (`red_subjects`: that
rule reads its job from the record, whatever the survey lists), and whose last fact is over RETAIN_DAYS old, the
measurement's window (`retirable`). The jobs step moves its record, its brief and its prompts to
`<coord>/jobs/retired/<yyyy-mm>/` after the close (`retire_step`), each account's tick its own jobs, with one line and
one journal event (`jobs-retired`) for a tick that retired any. A job with no outcome is never retired, and a survey
with no row retires nothing. `load` and `get` do not read the store; `list --retired` and the measurement do
(`load_retired`). An id that is a function of its subject (`decide_id`, `main_id`) can be formed again once its subject
is listed again, so the store has ONE DOOR BACK: `register`, the ensure on an id, moves a retired job of that id back
beside the live ones (`revive`) and returns it, with its outcome, so its starter starts nothing and every reader finds
the job where it reads; a starter that asks whether an id ever ran before it registers asks `known`.

Every function is an ENSURE over effects the caller hands in (`CloseEffects`, `RecoverEffects`): the replays drive
them with planted worlds (`scripts/selftests/orchestrator/jobs/`).
"""
from __future__ import annotations

import argparse
import dataclasses
import json
import os
import pathlib
import functools
import re
import subprocess
import sys
import time
from typing import Any, Callable, Iterable, Protocol

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import owner  # noqa: E402  (the account a job belongs to: only its own lanes resume it)
from landing_states import STATES, TURNED_BACK, carried, held  # noqa: E402  (the state whose owner step is a job of this
# module's; the questions every starter asks: a branch the rule of evidence holds gets no agent and no gate, section 7.5,
# and a branch a carrier carries is the carrier's, section 7.4)
from standard_streams import ensure_utf8  # noqa: E402
import worktree_lease  # noqa: E402  (scripts/: THE worktree lease, which a writing job's every start takes)
from pipeline import git  # noqa: E402  (the one door to git)


def git_said(p: subprocess.CompletedProcess) -> tuple[int, str]:
    """(git's exit code, its output, or its errors when it failed) of a command the door ran unchecked."""
    return p.returncode, (p.stdout if p.returncode == 0 else p.stderr).strip()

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
#: The finisher of a tip whose gate at the lane's close is RED (8.3, `RealClose.finisher`), which the review lane starts.
RED_GATE = "red-gate"
#: The red gates' finisher jobs one branch gets with no close between them: past them the lane parks the branch (8.3).
RED_GATE_MAX = 2
#: The enqueue unit's finisher of a landing stop no lane finisher takes (units/enqueue.md step 4): registered and
#: started through this command, never an Agent-tool dispatch, so the lane resumes it and closes its DONE.
STOP = "stop"
#: The finisher of `main` itself while the train lane's MAIN RED record stands (section 4.1, `main_red`), which the
#: review lane starts from the record.
MAIN = "main"
#: The review lane's finisher of a landing check's refusal (review_lane.REFUSAL), which only that lane starts.
REFUSAL = "refusal"
ROLES = ("implementer", "reviewer", "conflict", "findings", REFUSAL, "bounce", MAIN, STOP, DECIDE, TURN_BACK, RED_GATE)
#: THE ROLES WHOSE AGENT WRITES ITS WORKTREE, every role's answer (section 9.1): a job of one that works in a linked
#: worktree starts only under that worktree's lease (`take_lease`). An implementer and every finisher commit, merge and
#: push there; a reviewer reads the worktree and records in the coordination directory alone.
WRITES = {"implementer": True, "reviewer": False, "conflict": True, "findings": True, REFUSAL: True, "bounce": True,
          MAIN: True, STOP: True, DECIDE: True, TURN_BACK: True, RED_GATE: True}
#: `jobs.py start`'s exit, and `start_registered`'s answer, when the job's worktree refused its start: an operator's
#: hold on it (`operator_hold`), or another holder's live lease (section 9.1). The job stays registered and not started.
EXIT_REFUSED = 3
#: The roles only a lane step or the `decide` command registers (their ids and briefs are the lane's own).
LANE_ROLES = (DECIDE, TURN_BACK, RED_GATE, REFUSAL, MAIN)
#: A job whose exit is its result (`Job.ends_at_exit`) has ENDED once its runner recorded the end of its start
#: (`end_start`); every other outcome is an agent's `finish` or the lane's PARKED.
ENDED = "ENDED"
#: A job registered and never started that the lane moved past (`overtaken`): ended by the review lane's tick, never
#: started, no attempt of anything.
OVERTAKEN = "OVERTAKEN"
OUTCOMES = ("DONE", "BLOCKED", "PARKED", ENDED, OVERTAKEN)
#: Who ended a start other than its agent's own exit (`Job.end`): the runner past the job's deadline (STALLED), the runner
#: on a loop stop (STOPPED), or nobody, a run the review lane adopted that its runner never ended (DIED).
STALLED, STOPPED, DIED = "STALLED", "STOPPED", "DIED"
#: The loop-session mark (coord.LOOP_UNIT_ENV) the runner gives every agent it starts, as orchestrate.ps1 marks a unit's:
#: a lane's agent is the loop's, so it answers no inbox (mailbox.lane), inbox_guard never holds its turn end for a watcher,
#: and session_start names it no attended lane's skills. Unmarked, the review lane's agents read as the attended operator,
#: armed the operator's watcher, and outlived their result by up to their deadline, each holding a lane slot and re-woken
#: by every message.
LANE_UNIT = "review-lane"
#: The outcomes of an agent that stopped short of DONE (`ended_short`).
SHORT = ("BLOCKED", "PARKED")
#: A job registered with its command and not started this long after is its starter's no more: the review lane's START
#: starts it (`due`). Its starter registers and starts it in one step, so the grace keeps the two from both starting it.
DUE_GRACE_S = 120
#: A start's claim (`claim`) stands this long whether its claimer stands or not: the time a runner its claimer spawned
#: takes to take the start itself (`take_start`) should the claimer end before it records the start.
CLAIM_GRACE_S = 60
#: The seconds `end_agent` waits for an ended agent's process to be gone, and the runner for its own agent's.
AGENT_END_WAIT_S = 10.0
#: The polls running on which the worktree's lock does not hold the start's lease before the runner ends its agent: one
#: read can fall between a nested holder's setting a stale layer aside and writing the lock back (worktree_lease).
LEASE_MISSES = 2


#: THE KINDS OF A JOB'S FACTS (module doc, THE FACTS OF A JOB), in the order one start meets them.
REGISTERED, START, MERGE, GATE_START, GATE_END, PUSH, FINISH, END, CLOSE = (
    "registered", "start", "merge", "gate-start", "gate-end", "push", "finish", "end", "close")
FACTS = (REGISTERED, START, MERGE, GATE_START, GATE_END, PUSH, FINISH, END, CLOSE)
#: The days a job the lanes read no more stays beside the live ones: the measurement's window
#: (lane_health.WINDOW_DAYS, held equal by the retention's replay).
RETAIN_DAYS = 7
#: The retired store, under the jobs directory: one directory per month of registration.
RETIRED = "retired"
#: The time git's reflog shows an entry at under `--date=unix`.
REFLOG_AT = re.compile(r"@\{(\d+)\}$")
#: The reflog's word for a push of a remote-tracking ref.
PUSHED = "update by push"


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
    #: the agent's exit is its result (the review lane's agents): the end of its start (`end_start`) makes the job ENDED,
    #: and a loop stop ends its agent (STOPPED). A job without it returns through `finish`.
    ends_at_exit: bool = False
    #: the review round a reviewer records, or whose verdict a findings finisher answers, and the findings file it is in
    round: int | None = None
    findings: str | None = None
    #: THE END OF THE LAST START (`end_start`): the agent's exit code, when it ended (epoch seconds), the worktree's head
    #: then, the verdict a reviewer's findings file holds for its round, and who ended it (`end`: STALLED, STOPPED, DIED,
    #: or None for the agent's own exit). A new start clears them (`launch`).
    rc: int | None = None
    ended: float | None = None
    end_head: str | None = None
    verdict: str | None = None
    end: str | None = None
    #: the review lane's marks on an ENDED finisher (review_lane.judge): where origin stood once it held the end head,
    #: and that the lane judged the end
    published: str | None = None
    judged: bool = False
    #: THE WORKTREE'S LEASE of the last start (module doc, section 9.1): its id, written before its runner starts, which
    #: the runner presents to its agent, beats and gives back; and why the last start its worktree refused was refused
    #: (an operator's hold in its own words, or another holder's live lease, named), said once per cause and cleared by
    #: the next start
    lease: str | None = None
    refused: str | None = None
    #: THE PROCESSES OF THE START (8.2): when the runner's process started (`runner_started`, ISO: with `pid`, the
    #: runner `runner_stands` reads), the agent's process its runner started ({"pid", "started_at"}: `end_agent` ends
    #: it when it outlives its runner), and the open claim of the next start (`claim`: the claimer's process, when, the
    #: start's number and log), written before anything is spawned and cleared when the start is recorded
    runner_started: str | None = None
    agent: dict[str, Any] | None = None
    claim: dict[str, Any] | None = None
    #: THE FACTS OF THE JOB (module doc), each `[kind, epoch seconds]`, a kind of FACTS, in the order they were written
    facts: list[list[Any]] = dataclasses.field(default_factory=list)


def jobs_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / JOBS


def _path(cdir: pathlib.Path, job_id: str) -> pathlib.Path:
    return jobs_dir(cdir) / f"{job_id}.json"


def save(cdir: pathlib.Path, job: Job) -> Job:
    jobs_dir(cdir).mkdir(parents=True, exist_ok=True)
    coord.write_json(_path(cdir, job.id), dataclasses.asdict(job))
    return job


def read(path: pathlib.Path) -> Job | None:
    """The job a record file holds, or None when it does not read as one."""
    rec = coord.read_json(path, None)
    if not isinstance(rec, dict):
        return None
    known = {f.name for f in dataclasses.fields(Job)}
    return Job(**{k: v for k, v in rec.items() if k in known})


def get(cdir: pathlib.Path, job_id: str) -> Job | None:
    return read(_path(cdir, job_id))


def retired_dir(cdir: pathlib.Path) -> pathlib.Path:
    return jobs_dir(cdir) / RETIRED


def retired_record(cdir: pathlib.Path, job_id: str) -> pathlib.Path | None:
    """The record file of the retired job of that id (module doc, THE RETIRED STORE), or None."""
    months = sorted(p for p in retired_dir(cdir).glob("*") if p.is_dir())
    return next((p for month in months if (p := month / f"{job_id}.json").is_file()), None)


def get_retired(cdir: pathlib.Path, job_id: str) -> Job | None:
    """The retired job of that id, or None."""
    record = retired_record(cdir, job_id)
    return read(record) if record is not None else None


def known(cdir: pathlib.Path, job_id: str) -> Job | None:
    """The job of that id, live or retired: the answer to "did a job of this id ever run", which a starter whose id is
    a function of its subject asks before it writes a brief or registers."""
    return get(cdir, job_id) or get_retired(cdir, job_id)


def load_retired(cdir: pathlib.Path, since: float = 0.0) -> list[Job]:
    """Every retired job registered in a month that does not end before `since`, oldest start first."""
    first = time.strftime("%Y-%m", time.gmtime(since))
    out = [j for month in sorted(retired_dir(cdir).glob("*")) if month.is_dir() and month.name >= first
           for p in sorted(month.glob("*.json")) if (j := read(p)) is not None]
    return sorted(out, key=lambda j: (j.started, j.id))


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
             argv: list[str] | None = None, cwd: str | None = None, deadline_min: int | None = None,
             ends_at_exit: bool = False, round: int | None = None, findings: str | None = None,
             account: str | None = None) -> Job:
    """Register one job (8.1) and return it. An ENSURE on `job_id`, one step under the record's lock (the lock `update`
    takes): a job already registered under it is returned as it stands, so a starter that crashed after the
    registration registers nothing twice, and of two starters that register one id at once the second gets the first's
    record, and a job retired under it is brought back and returned (`revive`), so it is never registered a second time.
    `argv` (the agent's command, run in `cwd`) makes it a job the lane starts and resumes (`launch`,
    `recover`); `brief` is then the file holding the agent's whole prompt. The job is `account`'s, by default the
    registering process's (owner.mine)."""
    if role not in ROLES:
        raise ValueError(f"{role!r} is not a job role ({', '.join(ROLES)})")
    t = time.time() if now is None else now
    jid = job_id or f"{time.strftime('%Y%m%dT%H%M%SZ', time.gmtime(t))}-{role}-{coord_slug(subject)}"
    d = jobs_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    with coord.locked(d, f"{jid}.lock"):
        if (old := get(cdir, jid) or revive(cdir, jid)) is not None:
            return old
        return save(cdir, Job(jid, subject, role, t, t, worktree, branch, scratch, brief, head, pid, session, why=why,
                              argv=argv, cwd=cwd, deadline_min=deadline_min, account=account or owner.mine(cdir),
                              ends_at_exit=ends_at_exit, round=round, findings=findings, facts=[[REGISTERED, t]]))


def coord_slug(text: str) -> str:
    return "".join(c if c.isalnum() or c in "-_." else "-" for c in text)[:80]


def update(cdir: pathlib.Path, job_id: str, change: Callable[[Job], None]) -> Job | None:
    """THE ONE WRITE of a registered job (8.1): under the record's lock (coord.locked) the record is read again, `change`
    applied to it and the record written, so two writers (the runner's heartbeat and end, the agent's `finish`, the
    lane's recovery and marks) never lose each other's fields. -> the job as written, None when there is none."""
    d = jobs_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    with coord.locked(d, f"{job_id}.lock"):
        job = get(cdir, job_id)
        if job is None:
            return None
        change(job)
        return save(cdir, job)


def beat(cdir: pathlib.Path, job_id: str, now: float | None = None, *, pid: int | None = None,
         session: str | None = None) -> Job | None:
    """The runner's heartbeat (8.1): its time, and the pid and session once they are known."""
    def beaten(job: Job) -> None:
        job.heartbeat = time.time() if now is None else now
        job.pid = pid if pid is not None else job.pid
        job.session = session or job.session
    return update(cdir, job_id, beaten)


def finish(cdir: pathlib.Path, job_id: str, outcome: str, *, prose: str | None = None, worktree: str | None = None,
           branch: str | None = None, now: float | None = None) -> Job | None:
    """The agent's result (8.3): DONE or BLOCKED, its prose, and the worktree and branch it actually worked in when they
    differ from the ones it was given (an isolated finisher cannot write in its predecessor's worktree)."""
    if outcome not in OUTCOMES:
        raise ValueError(f"{outcome!r} is not a job outcome ({', '.join(OUTCOMES)})")

    def finished(job: Job) -> None:
        job.outcome, job.prose = outcome, prose or job.prose
        job.worktree, job.branch = worktree or job.worktree, branch or job.branch
        job.heartbeat = time.time() if now is None else now
        job.facts.append([FINISH, job.heartbeat])
    return update(cdir, job_id, finished)


def end_start(cdir: pathlib.Path, job_id: str, *, rc: int | None, end_head: str | None, verdict: str | None = None,
              end: str | None = None, now: float | None = None, acts: Iterable[list[Any]] = ()) -> Job | None:
    """THE END OF ONE START of a job's agent (8.1, 8.2), written by its runner (`run_job`): `end_recorded` applied
    through `update`. `acts` are the facts of what the start did in its worktree (`worktree_acts`)."""
    return update(cdir, job_id, end_recorded(rc=rc, end_head=end_head, verdict=verdict, end=end,
                                             now=time.time() if now is None else now, acts=acts))


def end_recorded(*, rc: int | None, end_head: str | None, verdict: str | None, end: str | None,
                 now: float, acts: Iterable[list[Any]] = ()) -> Callable[[Job], None]:
    """THE RECORD OF THE END OF ONE START, applied through `update` by its runner (`end_start`) and by the adoption of
    a review-lane run record that holds its run's end (review_lane.adopt_runs): the exit code, the worktree's head, a
    reviewer's verdict and who ended it (`end`: STALLED, STOPPED or DIED; None, its own exit), and no agent process of
    the start (`agent`: it exited). A job whose exit is its result (`ends_at_exit`) is ENDED by it. Any other's result
    is its own `finish`, so a start that ends without one leaves the job dead, for `recover`, and one its runner ended
    past the deadline says so in its `why`."""
    def ended(job: Job) -> None:
        job.rc, job.ended, job.end_head, job.verdict, job.end = rc, now, end_head, verdict, end
        job.agent = None
        job.facts += [*acts, [END, now]]
        if job.ends_at_exit and job.outcome is None:
            job.outcome = ENDED
        elif end == STALLED and job.outcome is None:
            job.why = f"ended by its runner past its deadline ({job.deadline_min} min) at resume {job.resumes}"
    return ended


def close_job(cdir: pathlib.Path, job_id: str, tip: str, now: float | None = None) -> Job | None:
    """The lane closed the subject of a job's DONE at `tip` (8.3, `real_step`): recorded on the job (`Job.closed`), so a
    job's answer is closed once, and its prose is written once (`answered`)."""
    def closed(job: Job) -> None:
        job.closed = tip
        job.facts.append([CLOSE, time.time() if now is None else now])
    return update(cdir, job_id, closed)


def worktree_acts(worktree: str | None, branch: str | None, head: str | None, since: float,
                  runner: Callable[..., subprocess.CompletedProcess] | None = None) -> list[list[Any]]:
    """WHAT ONE START DID IN ITS WORKTREE since `since` (module doc, THE FACTS OF A JOB), each from the record its own
    tool leaves, oldest first: every gate run begun there (the run store's own reading of a run's start,
    gate_runs.run_started; its verdict file's last write is its end, and a run with no verdict has only its start),
    the first merge commit the branch gained over `head`, the job's head when it was registered (its commit time), and
    every push of `branch` in the reflog of its remote-tracking ref. `runner(*args)` reads the worktree (default the
    door there, unchecked). What cannot be read is no fact."""
    if not worktree:
        return []
    import gate_runs  # noqa: PLC0415  (scripts/: the run store, the one listing of a worktree's gate runs)
    runs = pathlib.Path(worktree) / gate_runs.RUN_ROOT
    acts: list[list[Any]] = []
    for run in gate_runs.run_dirs(runs) if runs.is_dir() else []:
        began = gate_runs.run_started(run)
        if began is None or began < int(since):
            continue
        acts.append([GATE_START, began])
        try:
            acts.append([GATE_END, (run / gate_runs.VERDICT_FILE).stat().st_mtime])
        except OSError:
            pass
    ask = runner or functools.partial(git.run, cwd=worktree, check=False)
    if head:
        rc, out = git_said(ask("log", "--first-parent", "--min-parents=2", "--reverse", "--format=%ct",
                               f"{head}..HEAD"))
        merged = [float(t) for t in out.split() if t.isdigit() and float(t) >= int(since)] if rc == 0 else []
        acts += [[MERGE, merged[0]]] if merged else []
    if branch:
        rc, out = git_said(ask("reflog", "show", "--date=unix", "--format=%gd%x09%gs", f"refs/remotes/origin/{branch}"))
        for line in out.splitlines() if rc == 0 else []:
            entry, _, subject = line.partition("\t")
            at = REFLOG_AT.search(entry)
            if at is not None and subject.startswith(PUSHED) and float(at.group(1)) >= int(since):
                acts.append([PUSH, float(at.group(1))])
    return sorted(acts, key=lambda f: f[1])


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


def started(job: Job) -> bool:
    """Has the job's agent been started: a runner's pid, or a log of a start (`launch`)."""
    return job.pid is not None or bool(job.logs)


def runner_stands(job: Job) -> bool:
    """THE JOB'S RUNNER STANDS (8.2): for a job the lane starts (`argv`), its recorded pid is a running Python whose
    command line names the job (coord.runs_python: `jobs.py run <id>`, or an adopted run's `review_lane.py run
    <record>`, so a stranger on a reused pid is not it) that started no later than the record says
    (`runner_started`, coord.lock_held). For any other job, its pid alive."""
    if job.pid is None or not pid_alive(job.pid):
        return False
    if not job.argv:
        return True
    if not coord.runs_python(job.pid, job.id):
        return False
    return job.runner_started is None or coord.lock_held({"pid": job.pid, "started_at": job.runner_started})


def alive(job: Job, now: float, stands: Callable[[Job], bool] = runner_stands) -> bool:
    """8.2: no outcome, and for a job the lane starts (`argv`) a runner that `stands`, whatever its heartbeat's age: a
    host that slept past HEARTBEAT_MAX_S leaves its runner and its agent at work, and a resume beside them would be a
    second agent. A job with its agent's command that was never started (`due`) runs no agent: it is not alive. Any other
    job: its pid (when it has one) alive, and its last act under HEARTBEAT_MAX_S old."""
    if job.outcome is not None:
        return False
    if job.argv:
        return started(job) and stands(job)
    if job.pid is not None and not stands(job):
        return False
    return now - last_act(job) <= HEARTBEAT_MAX_S


def standing(job: Job, now: float, stands: Callable[[Job], bool] = runner_stands) -> str:
    """How a job stands, in the words of every reading of it (`jobs.py list`, the close's wait, `RealClose.live`, a
    turned-back branch's WAIT, the review lane's status): its outcome; alive; held by the operator, in the hold's own
    words, while an operator's hold stands on its worktree (`operator_hold`: the lanes neither start nor resume it then,
    so it is never called dead); else DEAD."""
    if job.outcome is not None:
        return job.outcome
    if alive(job, now, stands):
        return "alive"
    if (hold := operator_hold(job.worktree)) is not None:
        return f"held by the operator ({hold})"
    return "DEAD"


def narration(job: Job, now: float, stands: Callable[[Job], bool] = runner_stands) -> str:
    """WHAT IS TOLD OF A JOB, in every line that tells of one (`jobs.py list`, the review lane's plans and status):
    `standing`, and for a job with no outcome that is neither alive nor held what it waits for, from the fields its
    refused start wrote: its worktree's refusal in its own words (`refused`: another holder's lease, or the operator's
    hold when it was refused), or its first start (registered, never started). A job that ran and whose runner is gone
    is DEAD: the jobs step resumes it."""
    word = standing(job, now, stands)
    if word != "DEAD":
        return word
    if job.refused:
        return f"waiting for its worktree ({job.refused})"
    return "DEAD" if started(job) else "registered, not started"


def due(job: Job, now: float) -> bool:
    """A job the review lane's START starts (module doc, A JOB'S FIRST START): registered with its agent's command and
    brief, never started, with no outcome and no start of it claimed (`claim_open`), and registered over DUE_GRACE_S
    ago, or at once when its worktree refused its start (`refused`: an operator's hold or another holder's lease; its
    starter is done with it, and the lane asks again each tick)."""
    return (bool(job.argv and job.brief) and job.outcome is None and not started(job)
            and (job.refused is not None or now - job.started > DUE_GRACE_S) and not claim_open(job))


def overtaken(job: Job, lane_jobs: Iterable[Job], tip: str | None) -> str | None:
    """THE RULE OF A DUE JOB THE LANE MOVED PAST (8.2): why a job registered and never started is ENDED OVERTAKEN
    instead of started (`end_overtaken`), or None: a newer job of its subject replaced it (`lane_jobs` in start order,
    `load`), or its head is not its branch's tip (`tip`, read in its worktree; a head or tip that cannot be read decides
    nothing)."""
    seen = False
    for j in lane_jobs:
        if seen and j.subject == job.subject:
            return f"a newer job of {job.subject}, {j.id} ({j.role}), replaced it"
        seen = seen or j.id == job.id
    if job.head and tip and not same_commit(job.head, tip):
        return f"its head {job.head[:12]} is not its branch's tip {tip[:12]}"
    return None


def end_overtaken(cdir: pathlib.Path, job: Job, why: str, say: Callable[[str], None], now: float) -> bool:
    """A due job the lane moved past (`overtaken`) ENDED OVERTAKEN, never started: under the record's lock, while it
    still has no outcome, no start and no open claim (`claim_open`), so a start and the end are never both made; the
    end journaled once in its account's lane journal (`job-overtaken`) and said once. -> whether this call ended it."""
    ended: list[bool] = []

    def end(j: Job) -> None:
        if j.outcome is None and not started(j) and not claim_open(j):
            j.outcome, j.why = OVERTAKEN, why
            ended.append(True)
    update(cdir, job.id, end)
    if ended:
        journal(cdir, job, "job-overtaken", now, why=why, head=job.head)
        say(f"jobs: {job.subject}: job {job.id} ({job.role}) ended {OVERTAKEN}, never started: {why}")
    return bool(ended)


def journal(cdir: pathlib.Path, job: Job, event: str, now: float, **fields: Any) -> None:
    """One event of a job in its account's lane journal (train_state.lane_event; DESIGN-landing-pipeline.md section
    10): `job-agent-ended` (`end_agent`) and `job-overtaken` (`end_overtaken`)."""
    import train_state  # noqa: PLC0415  (the account lane's journal of events that belong to no train)
    train_state.lane_event(cdir / train_state.LANES / (job.account or owner.mine(cdir)), now, event, job=job.id,
                           subject=job.subject, role=job.role, **fields)


def ended_short(subject: str, jobs: Iterable[Job]) -> Job | None:
    """The subject's newest finisher job (FINISHER_ROLES) when it ended short of DONE (SHORT: BLOCKED, or PARKED by its
    recovery or by the lane), else None. Its agent stopped, so no lane closes the tip it left (8.3): the subject is
    parked, the `decide` unit's, until a newer job answers it (`subjects`, `prune_worktrees.lane_closes`). `jobs` in
    start order (`load`)."""
    mine = [j for j in jobs if j.subject == subject and j.role in FINISHER_ROLES]
    return mine[-1] if mine and mine[-1].outcome in SHORT else None


def holding(cdir: pathlib.Path, subject: str, now: float, jobs: Iterable[Job] | None = None,
            stands: Callable[[Job], bool] = runner_stands) -> Job | None:
    """THE JOB THAT HAS A SUBJECT NOW (8.2), or None: the subject's newest job (`for_subject`) while it has no outcome
    and is alive or carries the command the lane starts or resumes it by (`argv`: `due`, `recover`), or while it is a
    `decide` or `main` job whose DONE the lane has not closed yet and can close (`subjects`, `main_subjects`,
    `Job.closed`: the DONE names the worktree the lane reads the branch in), or a review-lane finisher that ENDED with
    the head moved (`exit_answer`) and that the lane has not closed yet. A parked subject a job has is that job's,
    never the `decide` unit's again (DESIGN-landing-pipeline.md section 7.5): the survey reads it IN FLIGHT
    (`prune_worktrees.job_rows`) and the chooser asks no unit about it (`next_unit.triage`)."""
    job = for_subject(cdir, subject, jobs)
    if job is None:
        return None
    if job.outcome is None:
        return job if job.argv or alive(job, now, stands) else None
    answers = (job.role in (DECIDE, MAIN) and job.outcome == "DONE") or exit_answer(job)
    return job if answers and not job.closed and job.worktree else None


# ── 8.2: a dead job is resumed, then parked ────────────────────────────────────────────────────────────────────────
class RecoverEffects(Protocol):
    def commits(self, worktree: str, since: str) -> list[str]: ...          # `<sha> <subject>` newest first
    def clean(self, worktree: str) -> bool: ...
    def start(self, job: Job, preamble: str) -> int: ...                     # the new runner's pid
    def park(self, job: Job, why: str) -> None: ...


def preamble(job: Job, commits: list[str], clean: bool) -> str:
    """What the lane writes above a resumed job's brief (8.2 step 2). A job whose exit is its result (`ends_at_exit`)
    ends as its brief says; any other returns through `finish`."""
    done = "\n".join(f"- {c}" for c in commits) or "- none"
    back = ("End as the brief below says, with its result line: your end is your result, and the lane reads it."
            if job.ends_at_exit else
            f"Return DONE or BLOCKED through `jobs.py finish {job.id}`; the lane writes the report's head, status and gate "
            "line.")
    return (f"RESUMED BY THE LANE (resume {job.resumes} of {RESUME_MAX}): the agent of job {job.id} ({job.role} of "
            f"{job.subject}) died with no result. Its worktree {job.worktree} holds these commits since {job.head or '?'}:\n"
            f"{done}\nThe tree is {'clean' if clean else 'NOT clean: read `git status` first'}. Continue from here; do not "
            f"redo a commit above. {back}\n\n")


def recover(cdir: pathlib.Path, job: Job, fx: RecoverEffects, now: float, say: Callable[[str], None],
            stands: Callable[[Job], bool] = runner_stands) -> str:
    """8.2 for one job: nothing while it is alive or has an outcome, or was never started (`due`: the review lane's
    START starts it); a dead one is started again (RESUME_MAX times), then PARKED. A dead job whose worktree an operator
    holds (`operator_hold`, read before the resume rule) waits for the hold's end: not resumed, no resume counted, not
    parked, and said once per hold. An agent of the job's last start that outlived its runner is ended first
    (`end_agent`): no resume starts, and nothing is parked, while a process of that start stands. The resume is claimed
    (`claim`) once the worktree is read: a job that ended, or whose start another starter claimed or recorded, since
    `job` was read is not started again. A resume another holder's live lease of its worktree refuses (`launch`,
    section 9.1) waits likewise, said once per holder (`refuse`).
    -> "alive" | "finished" | "claimed" | "unstarted" | "held" | "ending" | "resumed" | "refused" | "parked"."""
    if job.outcome is not None:
        return "finished"
    if alive(job, now, stands):
        return "alive"
    if not started(job):
        return "unstarted"
    if (hold := operator_hold(job.worktree)) is not None:
        refuse(cdir, job, held_by_operator(str(job.worktree), hold), say, "resumed")
        return "held"
    if job.agent is not None and not end_agent(cdir, job, say):
        return "ending"
    if job.resumes >= RESUME_MAX:
        parked_now: list[bool] = []

        def parked(j: Job) -> None:
            if j.outcome is None and not claim_open(j) and same_start(j, job):
                j.outcome, j.why = "PARKED", f"dead after {j.resumes} resume(s)"
                parked_now.append(True)
        job = update(cdir, job.id, parked) or job
        if not parked_now:
            return "finished" if job.outcome is not None else "claimed"
        fx.park(job, f"job {job.id} died {job.resumes + 1} times with no result; its logs: {', '.join(job.logs) or 'none'}")
        say(f"jobs: {job.subject}: job {job.id} PARKED (dead after {job.resumes} resumes)")
        return "parked"
    commits = fx.commits(job.worktree, job.head) if job.worktree and job.head else []
    clean = fx.clean(job.worktree) if job.worktree else True
    claimed, why = claim(cdir, job)
    if claimed is None:
        fresh = get(cdir, job.id)
        say(f"jobs: {job.subject}: job {job.id} is not resumed: {why}")
        return "finished" if fresh is not None and fresh.outcome is not None else "claimed"
    try:
        pid = fx.start(claimed, preamble(claimed, commits, clean))
    except (HeldByOperator, worktree_lease.LeaseHeld) as exc:
        unclaim(cdir, claimed)
        refuse(cdir, job, str(exc), say, "resumed")
        return "held" if isinstance(exc, HeldByOperator) else "refused"
    except BaseException:
        unclaim(cdir, claimed)
        raise
    job = update(cdir, job.id, start_recorded(claimed, pid, now)) or claimed
    say(f"jobs: {job.subject}: job {job.id} was dead with no result: resumed ({claimed.resumes} of {RESUME_MAX}) at "
        f"{len(commits)} commit(s) since its start head" + ("" if job.pid == pid else f" (its runner is pid {job.pid})"))
    return "resumed"


def same_start(record: Job, job: Job) -> bool:
    """Is the record's last start the one `job` was read at: the same runner's pid, resumes and logs."""
    return (record.pid, record.resumes, record.logs) == (job.pid, job.resumes, job.logs)


def claim_open(job: Job) -> bool:
    """An open claim of the job's next start (`claim`): written under CLAIM_GRACE_S ago, or by a claimer whose process
    stands (coord.lock_held). A claim past both is void, since no runner took it (`take_start`): the next claim
    replaces it."""
    c = job.claim
    if not isinstance(c, dict):
        return False
    return time.time() - float(c.get("at") or 0) <= CLAIM_GRACE_S or coord.lock_held(c.get("by"))


def claim(cdir: pathlib.Path, job: Job) -> tuple[Job | None, str]:
    """THE CLAIM OF ONE START (8.2), the one step in which every start and every resume is decided and marked: under the
    record's lock (`update`) the record is read again, and the start is claimed only while the job has no outcome, no
    other starter's claim is open (`claim_open`) and its last start is the one `job` was read at (`same_start`). The
    claim (`Job.claim`: the claimer's process, when, the start's number and its log) is written before anything is
    spawned; the start's record completes it (`start_recorded`, or the runner's own first act, `take_start`), and a
    start that does not happen gives it back (`launch`, `unclaim`). -> (the job as its start is to run, its `resumes`
    the start's number and its claim written, "") or (None, why it is not started)."""
    n = job.resumes + 1 if started(job) else job.resumes
    mine = {"by": worktree_lease.process_heartbeat(), "at": time.time(), "start": n,
            "log": str(cdir / "logs" / f"job-{job.id}-{n}.log")}
    why: list[str] = []

    def claimed(j: Job) -> None:
        if j.outcome is not None:
            why.append(f"it ended {j.outcome}")
        elif claim_open(j):
            why.append(f"another starter claimed its start (pid {(j.claim or {}).get('by', {}).get('pid')})")
        elif not same_start(j, job):
            why.append(f"another start was recorded since it was read (resume {j.resumes}, pid {j.pid})")
        else:
            j.claim = mine
    rec = update(cdir, job.id, claimed)
    if rec is None:
        return None, "it has no record"
    return (None, why[0]) if why else (dataclasses.replace(rec, resumes=n), "")


def unclaim(cdir: pathlib.Path, job: Job) -> None:
    """A claimed start that did not happen (`launch` refused or failed): its claim given back while it is still the
    record's."""
    def given(j: Job) -> None:
        if j.claim is not None and j.claim == job.claim:
            j.claim = None
    update(cdir, job.id, given)


def end_agent(cdir: pathlib.Path, job: Job, say: Callable[[str], None]) -> bool:
    """AN AGENT THAT OUTLIVED ITS RUNNER (8.2): while the agent process of the job's last start (`Job.agent`, read with
    its start time, coord.lock_held, so a stranger on a reused pid is not it) stands, no start of the job runs beside it.
    Its process tree is ended (detached.kill_tree) and, once it is gone, the end is journaled once in the account's lane
    journal (`job-agent-ended`) and the field cleared. -> whether no process of that start stands."""
    from detached import kill_tree, pid_alive as running  # noqa: PLC0415  (scripts/)
    agent = dict(job.agent or {})

    def cleared(j: Job) -> None:
        if j.agent == agent:
            j.agent = None
    if not coord.lock_held(agent):
        update(cdir, job.id, cleared)
        return True
    pid = int(agent["pid"])
    kill_tree(pid)
    deadline = time.monotonic() + AGENT_END_WAIT_S
    while running(pid) and time.monotonic() < deadline:
        time.sleep(0.2)
    if coord.lock_held(agent):
        say(f"jobs: {job.subject}: job {job.id}'s agent (pid {pid}) outlived its runner and stands after its process "
            "tree was ended: no start of the job runs beside it")
        return False
    journal(cdir, job, "job-agent-ended", time.time(), pid=pid, started_at=agent.get("started_at"), runner=job.pid)
    update(cdir, job.id, cleared)
    say(f"jobs: {job.subject}: job {job.id}'s runner (pid {job.pid}) is gone and its agent (pid {pid}) stood: its "
        "process tree is ended")
    return True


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
#: The turn-backs of one report, with no landing between them, after which the lane starts no finisher and parks the
#: branch with their records (section 7.4): a finisher's fix that a train turns back again twice is a judgment's.
TURN_BACK_MAX = 3


def turn_back_id(branch: str, head: str, n: int) -> str:
    """The finisher job of the `n`-th turn-back of a report whose head is `head`: one job per turn-back, so a report the
    lane wrote READY and a train turned back again gets a new one."""
    return f"{TURN_BACK_PREFIX}{coord_slug(branch)}-{head[:12]}-{n}"


def lane_finishers_running(jobs: Iterable[Job], now: float, stands: Callable[[Job], bool] = runner_stands) -> int:
    """The finisher jobs the review lane starts (a turned-back branch's, a red gate's, `main`'s) alive now: its
    MAX_AGENTS counts them."""
    return sum(1 for j in jobs if j.role in (TURN_BACK, RED_GATE, MAIN) and alive(j, now, stands))


def turn_back(branch: str, head: str, n: int, jobs: Iterable[Job], now: float,
              stands: Callable[[Job], bool] = runner_stands) -> TurnBack:
    """THE ONE RULE OF A TURNED-BACK BRANCH (DESIGN-landing-pipeline.md section 7.4): what its owner step does now,
    read by the survey (TURNED BACK, or DECISION once the lane parked it), the review lane (START) and the jobs step
    (CLOSE). Its job is `turn_back_id(branch, head, n)`: `head` the head the report describes, `n` the turn-backs it
    carries. A job of a turn-back at a head whose earlier turn-back's job already returned DONE is not started: the
    finisher claimed a fix the train turned back unchanged, and the lane parks it. Nor is the TURN_BACK_MAX-th turn-back's:
    a report is written READY again after each close, so `n` counts the turn-backs since its implementer wrote it, with
    no landing between them, and the lane parks the branch with their records. A job registered and never started
    (its start failed) is STARTed again. A dead job WAITs: resumed by the jobs step, or held by the operator while an
    operator holds its worktree (`standing`)."""
    jid = turn_back_id(branch, head, n)
    mine = [j for j in jobs if j.subject == branch]
    if live := [j for j in mine if alive(j, now, stands)]:
        return TurnBack("WAIT", jid, f"job {live[-1].id} ({live[-1].role}) is alive")
    job = next((j for j in mine if j.id == jid), None)
    if job is None or (job.outcome is None and not started(job)):
        stem = jid.rsplit("-", 1)[0] + "-"
        if job is None and (done := [j for j in mine if j.id.startswith(stem) and j.outcome == "DONE"]):
            return TurnBack("PARKED", jid, f"its finisher job {done[-1].id} returned DONE at this head and a train "
                                           "turned it back again")
        if job is None and n >= TURN_BACK_MAX:
            return TurnBack("PARKED", jid, f"its report carries {n} turn-backs with no landing between them (each "
                                           "section of the report is one record): the lane starts no finisher after "
                                           f"{TURN_BACK_MAX - 1}")
        return TurnBack("START", jid, "no finisher job yet: the review lane starts one from the lane's brief"
                        if job is None else f"its finisher job {jid} was registered and never started: the review lane "
                                            "starts it")
    if job.outcome is None:
        if (word := standing(job, now, stands)) != "DEAD":   # not alive (above): an operator holds its worktree
            return TurnBack("WAIT", jid, f"its finisher job {jid} is {word}: the jobs step resumes it once the hold "
                                         "is lifted")
        return TurnBack("WAIT", jid, f"its finisher job {jid} is dead with no result: the jobs step resumes it")
    if job.outcome == "DONE":
        return TurnBack("CLOSE", jid, f"its finisher job {jid} returned DONE: the lane writes READY at the tip")
    return TurnBack("PARKED", jid, f"its finisher job {jid} ended {job.outcome}" + (f" ({job.why})" if job.why else ""))


# ── 4.1 MAIN RED: the lane's finisher job of `main` itself ─────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class MainRed:
    """Who has MAIN RED now (`main_red`): NONE (the record names no check a probe can ask: the account's), START (the
    review lane starts the lane's finisher job for `main`), THEIRS (another account's job has it: this lane starts
    none), WAIT (the job, or a later finisher job of its branch, has no result: alive, registered, or dead and resumed;
    or the fix was turned back and the review lane has yet to start its finisher job), CLOSE (it returned DONE: the
    jobs step writes its branch READY), RIDES (closed: the train lane plans the train of its branch alone) or PARKED (it
    ended short, or the turn-back rule parked the fix: the red is the account's again). `job_id` is the `main` job's id,
    and `job` the job the step reads: the `main` job, or a later finisher job of its branch; None before one is
    registered."""
    step: str
    job_id: str
    branch: str
    why: str
    job: Job | None = None


#: The id prefix of the finisher job of MAIN RED (`main_id`), and the prefix of its branch (`main_branch`).
MAIN_PREFIX = "main-"
MAIN_BRANCH_PREFIX = "fix-main-"


def main_id(base: str) -> str:
    """The finisher job of MAIN RED at `base`: a function of the base, so two ticks, and the two accounts' lanes when
    each holds a record of one base, register one job (`register` is an ensure on its id)."""
    return f"{MAIN_PREFIX}{base[:12]}"


def main_branch(base: str) -> str:
    """The lane's branch of the fix of MAIN RED at `base`, made from `origin/main` at the base."""
    return f"{MAIN_BRANCH_PREFIX}{base[:12]}"


def job_age(job: Job, now: float) -> str:
    """A job's age against its deadline, as the lines print it."""
    age = f"{max(0.0, now - job.started) / 60:.0f} min old"
    return f"{age}, its deadline {job.deadline_min} min a start" if job.deadline_min else age


def main_red(rec: dict[str, Any], jobs: Iterable[Job], now: float, mine: str,
             stands: Callable[[Job], bool] = runner_stands, rows: Iterable[dict[str, Any]] | None = None) -> MainRed:
    """THE ONE RULE OF WHO HAS MAIN RED (DESIGN-landing-pipeline.md section 4.1), over the train lane's record (`rec`,
    `main-red.json`) and the job records, never a second record: the review lane's START, the train lane's planner and
    its waiting line, and lane_health read it. The red's job is the `main` job the record names (`job`: the train lane
    writes it once a job has the red, and keeps it while the base moves and the fix has not landed), else the job of the
    record's base (`main_id`), else a `main` job that started and has no result: never a second job beside a live one.
    Its state is its branch's newest finisher job's (a turn-back's, once the fix was turned back), and while the
    fix's report stands turned back, the turn-back rule's (`turn_back`, section 7.4), read from the fix's row of the
    landing lane's survey (`rows`, land_lane.row_dicts: `turned_back`, `report_head`, `turn_backs`): PARKED once that
    rule parks it, WAIT while the review lane has yet to start its finisher job. Rows that are not read, or hold no row
    of the fix, leave the job records alone to answer; they never change a START. `mine` is the reading account
    (owner.mine): another account's job is THEIRS, whatever its state."""
    base = str(rec.get("base") or "")
    if not rec.get("checks"):
        return MainRed("NONE", "", "", "the record names no check a probe can ask, so no finisher is told what to fix: "
                                       "the red is the account's (--fix-first)")
    jobs = list(jobs)
    by_id = {j.id: j for j in jobs}
    live = [j for j in jobs if j.role == MAIN and j.outcome is None and started(j)]
    job = by_id.get(str(rec.get("job") or "")) or by_id.get(main_id(base)) or (live[-1] if live else None)
    if job is None:
        return MainRed("START", main_id(base), main_branch(base),
                       "no job has it: the review lane starts the lane's finisher job for main")
    branch = job.branch or job.subject
    if job.outcome is None and not started(job):
        step, last, why = "START", job, f"job {job.id} is registered and not started: the review lane starts it"
    else:
        last = [j for j in jobs if j.subject == job.subject and j.role in FINISHER_ROLES][-1]
        row = next((r for r in rows or () if r.get("name") == branch), None)
        if row is not None and row.get("turned_back") and row.get("report_head"):
            tb = turn_back(branch, str(row["report_head"]), int(row.get("turn_backs") or 0), jobs, now, stands)
            last = next((j for j in jobs if j.id == tb.job_id), last)
            step = "WAIT" if tb.step == "START" else tb.step
            why = (f"{branch} was turned back under `{row['turned_back']}`: {tb.why}"
                   + (": the red is the account's again" if tb.step == "PARKED" else ""))
        elif last.outcome is None:
            step, why = "WAIT", (
                f"job {last.id} ({last.role}) is alive, {job_age(last, now)}" if alive(last, now, stands) else
                f"job {last.id} ({last.role}) is registered and not started: the review lane starts it"
                if not started(last) else
                f"job {last.id} ({last.role}) is dead with no result, {job_age(last, now)}: the jobs step resumes it "
                f"({last.resumes} of {RESUME_MAX} resumes so far)")
        elif last.outcome in SHORT:
            step, why = "PARKED", (f"job {last.id} ({last.role}) ended {last.outcome}"
                                   + (f" ({last.why})" if last.why else "") + ": the red is the account's again")
        elif not last.closed:
            step, why = "CLOSE", f"job {last.id} ({last.role}) returned DONE: the jobs step writes {branch} READY"
        else:
            step, why = "RIDES", (f"job {last.id} ({last.role}) is closed at {last.closed[:12]}: {branch} rides the "
                                  "train the lane plans for it alone")
    if job.account and job.account != mine:
        return MainRed("THEIRS", job.id, branch, f"account {job.account}'s job has it: {why}; this lane starts none",
                       last)
    return MainRed(step, job.id, branch, why, last)


class HeldByOperator(Exception):
    """An operator's hold on a job's worktree (`operator_hold`): no start of the job, whatever its role. Its text names
    the worktree and gives the hold's own words (`held_by_operator`)."""


def operator_hold(worktree: str | None) -> str | None:
    """AN OPERATOR'S HOLD ON A JOB'S WORKTREE (module doc): the hold's own words (the lock's whole reason), or None. The
    hold is read by the survey's one reader of it (prune_worktrees.hold_of) on the bottom of the worktree lock's stack
    (worktree_lease.layers): a hold is no lease and nests over nothing, so it is the bottom, on top of the lock or under
    the leases nested over it (a gate run over a hold), live or stale. No lock, no hold, and a path that is no linked
    worktree hold nothing."""
    if not worktree:
        return None
    try:
        stack = worktree_lease.layers(worktree_lease.read_reason(worktree))
    except worktree_lease.NotLinked:
        return None
    if not stack:
        return None
    import prune_worktrees  # noqa: PLC0415  (scripts/: THE reader of an operator's hold; it imports this module back)
    hold = prune_worktrees.hold_of(stack[-1])
    return hold.reason if hold is not None else None


def held_by_operator(worktree: str, hold: str) -> str:
    """The words of a start an operator's hold refused, the hold's own words in them (`refuse` says them once per
    hold)."""
    return f"its worktree {worktree} is held by the operator ({hold}): the lanes start nothing in it until it is lifted"


def take_lease(cdir: pathlib.Path, job: Job) -> worktree_lease.Lease | None:
    """THE JOB'S LEASE OF ITS WORKTREE (module doc; DESIGN-landing-pipeline.md section 9.1), taken by every start of a
    job whose role writes its worktree (WRITES): a `job` lease held by the job's id, its heartbeat a file beside the
    lock that the runner touches each poll, a take-over journaled in this coordination directory. The resume rule is the
    lease's own (`worktree_lease.own`): the job's live lease, wherever it stands in the lock (its runner died while it
    was fresh, or its starter made the worktree born leased to it, `born_leased`), is the one the start goes on under;
    a stale one is taken over (`lease-stolen`); another holder's live lease raises worktree_lease.LeaseHeld. None for a
    role that writes nothing, and for a path that is no linked worktree (the main checkout keeps no worktree lock)."""
    if not WRITES[job.role] or not job.worktree:
        return None
    try:
        return worktree_lease.own(job.worktree, "job", job.id, f"the {job.role} job of {job.subject}",
                                  worktree_lease.heartbeat_file(job.worktree, job.id), coord_dir=cdir)
    except worktree_lease.NotLinked:
        return None


def branch_worktree(repo: pathlib.Path, branch: str) -> pathlib.Path:
    """The worktree a starter makes for a branch no worktree holds (`born_leased`): `<repo>/.claude/worktrees/<branch>`,
    a `/` of the branch's name no directory (`coord_slug`)."""
    return repo / ".claude" / "worktrees" / coord_slug(branch)


def born_leased(cdir: pathlib.Path, job_id: str, role: str, branch: str, worktree: pathlib.Path,
                base: str | None = None) -> worktree_lease.Lease | None:
    """A WRITING JOB'S WORKTREE, BORN LEASED TO IT (module doc, THE WORKTREE'S LEASE; DESIGN-landing-pipeline.md section
    9.1). A job whose role writes its worktree (WRITES) never starts without one, so where none stands its starter makes
    it before it registers the job: the job's `job` lease minted (worktree_lease.mint, held by the job's id, its
    heartbeat a file beside the job's record, which stands before the worktree's git directory does) and given to git as
    the lock's reason (train.add_worktree, the lanes' one creator of a worktree), so no take but the job's own succeeds
    between the worktree's creation and the job's start. `branch` is made at `base` (`main`'s fix,
    review_lane.start_main), or with no `base` checked out where it stands (a parked branch's `decide` job,
    `start_decided`). Every start's take (`take_lease`: the resume rule, by kind and holder) goes on under that lease,
    and the runner beats it, presents it and gives it back. -> the lease minted, or None when the worktree stands (an
    earlier run of its starter made it, and the take is the runner's alone). ValueError for a role that writes no
    worktree; train.TrainError GIT when git refuses."""
    if not WRITES[role]:
        raise ValueError(f"a {role} job writes no worktree, so its starter makes none born leased to it")
    if (worktree / ".git").exists():
        return None
    import train  # noqa: PLC0415  (the lanes' one creator of a branch in a worktree)
    lease = worktree_lease.mint("job", job_id, f"the {role} job of {branch}",
                                worktree_lease.heartbeat_in(jobs_dir(cdir), job_id))
    train.add_worktree(branch, worktree, base, lock=lease.reason())
    return lease


def lease_line(worktree: str, lease: worktree_lease.Lease) -> str:
    """The line each start's prompt ends with when the start holds its worktree's lease: its id, which the agent's own
    Agent calls into the worktree carry (scripts/hooks/dispatch_guard.py refuses one that names a leased worktree
    without it), and the environment that presents it to its gate and its commits."""
    return (f"\n\nYOUR WORKTREE'S LEASE (DESIGN-landing-pipeline.md section 9.1): {worktree} is leased to this job as "
            f"{lease.id}. Your gate and your commits present it ({worktree_lease.PRESENT_ENV} in your environment); an "
            f"Agent call whose prompt names that worktree carries the id {lease.id}, or the dispatch guard refuses "
            "it.\n")


def refuse(cdir: pathlib.Path, job: Job, why: str, say: Callable[[str], None], what: str = "started") -> None:
    """A start of `job` that its worktree refused (`launch`, `recover`): an operator's hold, in the hold's own words, or
    another holder's live lease, naming the holder, in `why`. Nothing of the start was written; the refusal is recorded
    on the job (`refused`) and said once per cause: a refusal the job records already is not said again. The review
    lane's START asks again each tick (`due`), and the jobs step asks a dead job's resume again (`recover`)."""
    if job.refused == why:
        return
    say(f"jobs: {job.subject}: job {job.id} ({job.role}) is not {what}: {why}; it is asked again each tick")
    job.refused = why
    update(cdir, job.id, lambda j: setattr(j, "refused", why))


def launch(cdir: pathlib.Path, job: Job, prompt_text: str,
           spawn: Callable[[list[str], pathlib.Path], int] | None = None) -> int:
    """START A JOB'S AGENT (8.1, 8.2), the first start and every resume, under the start's claim (`claim`: `job` is the
    claimed job, its `resumes` the start's number): an operator's hold on the worktree read first (`operator_hold`:
    HeldByOperator, with nothing written and no lease taken, whatever the job's role); then the worktree's lease taken
    for it when its role writes the worktree (`take_lease`; worktree_lease.LeaseHeld, with nothing written, when another
    holder's live lease holds it) and its id written on the job before its runner reads it; the prompt written beside
    the job record, ending with the lease's line (`lease_line`); the claim's log for this start, and `jobs.py run <id>`
    started detached (scripts/detached.py, the one launch that outlives its caller); -> the runner's pid. A start that is
    refused or fails gives the lease back when it took it, and the claim (`unclaim`). The caller records the start with
    the pid (`start_recorded`)."""
    if job.claim is None:
        raise ValueError(f"job {job.id}: a start is launched only under its claim (jobs.claim)")
    lease = None
    try:
        if (hold := operator_hold(job.worktree)) is not None:
            raise HeldByOperator(held_by_operator(str(job.worktree), hold))
        lease = take_lease(cdir, job)
        if lease is not None or job.lease is not None or job.refused is not None:
            job.lease, job.refused = (lease.id if lease is not None else None), None

            def leased(j: Job) -> None:
                j.lease, j.refused = job.lease, None
            update(cdir, job.id, leased)
        prompt = jobs_dir(cdir) / f"{job.id}-{job.resumes}.md"
        prompt.parent.mkdir(parents=True, exist_ok=True)
        prompt.write_text(prompt_text + (lease_line(str(job.worktree), lease) if lease is not None else ""),
                          encoding="utf-8", newline="\n")
        log = pathlib.Path(job.claim["log"])
        log.parent.mkdir(parents=True, exist_ok=True)
        if spawn is None:
            from detached import spawn_detached as spawn  # noqa: PLC0415  (scripts/)
        return spawn([sys.executable, str(pathlib.Path(__file__).resolve()), "--coord", str(cdir), "run", job.id,
                      "--prompt", str(prompt)], log)
    except BaseException:
        if lease is not None:
            worktree_lease.surrender(str(job.worktree), lease.id)
            job.lease = None
            update(cdir, job.id, lambda j: setattr(j, "lease", None))
        unclaim(cdir, job)
        raise


def start_recorded(job: Job, pid: int, now: float) -> Callable[[Job], None]:
    """THE RECORD OF ONE START (`launch`, the first or a resume), applied through `update` by its starter with the pid
    the spawn answered: the start's claim (`job.claim`) completed (`start_completed`) while it is still the record's.
    A claim the runner completed first (`take_start`) is left as that runner wrote it."""
    def started_(j: Job) -> None:
        if j.claim is not None and j.claim == job.claim:
            start_completed(j, j.claim, pid, now)
    return started_


def start_completed(j: Job, claim_: dict[str, Any], pid: int, now: float) -> None:
    """A CLAIMED START COMPLETED on the record (`start_recorded`, `take_start`): the runner's pid and when its process
    started (`runner_started`), a heartbeat, the start's number and log from its claim, no end yet (`end_start` writes
    the start's end), no agent yet (the runner records it at the spawn), and no open claim."""
    j.pid, j.heartbeat, j.resumes = pid, now, int(claim_["start"])
    j.logs = [*j.logs, str(claim_["log"])]
    j.runner_started = str(worktree_lease.process_heartbeat(pid)["started_at"])
    j.rc = j.ended = j.end_head = j.verdict = j.end = None
    j.agent = j.claim = None
    j.facts.append([START, now])


def take_start(pid: int, now: float, refused: list[str]) -> Callable[[Job], None]:
    """THE RUNNER'S FIRST ACT (8.2), applied through `update` by `run_job` before it starts any agent: a job with an
    outcome runs nothing; an open or void claim is this runner's to complete (`start_completed` with its own pid: a
    runner whose claimer ended before recording it records itself, and of two runners of one claim the first takes it);
    a start recorded with this runner's pid is its own; any other start is another runner's, and runs nothing here. Why
    this runner runs nothing is appended to `refused`."""
    def take(j: Job) -> None:
        if j.outcome is not None:
            refused.append(f"it ended {j.outcome}")
        elif j.claim is not None:
            start_completed(j, j.claim, pid, now)
        elif j.pid != pid:
            refused.append(f"its start is another runner's (pid {j.pid})" if j.pid is not None
                           else "no start of it is claimed")
    return take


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
    #: the job (its id) whose DONE this close answers, '' when no job's DONE moved the tip: its prose, and no other job's,
    #: is the report's `## Finisher` section, and the lane closes it once (`close_job`)
    job: str = ""
    #: the lead of a `main` job's branch (`main_subjects`), '' for any other subject: its report is the lane's own, which
    #: the close creates (`main_report`) and writes READY at the tip, ungated, as a turned-back branch's
    main_lead: str = ""
    #: the survey reads the branch LANDED (`subjects`): its content is on main, so the job's DONE is closed as landed,
    #: with nothing published, gated or written
    landed: bool = False
    #: the job the close answers is a review-lane finisher that ENDED with the head moved (`exit_answer`): the subject
    #: is closed at its tip as a `decide` job's is, whether or not its report reads finished or names the tip, gated
    #: and written DONE (READY when a lane turned it back), once (`close_job`)
    exited: bool = False

    @property
    def at_tip(self) -> bool:
        """Closed at the tip whether or not the tip moved past the report's head: a turned-back subject, a `decide`
        job's, a `main` job's, and a review-lane finisher's that ENDED with the head moved."""
        return self.turned_back or bool(self.decided) or bool(self.main_lead) or self.exited


class CloseEffects(Protocol):
    def live(self, s: Subject) -> str | None: ...                 # a job with no result (`holder`), a gate, or a
                                                                  # live lease or lock (`lock_holder`): why, else None
    def clean(self, worktree: str) -> bool: ...
    def pushed(self, branch: str) -> str | None: ...              # origin's head of the branch, None when it has none
    def ancestor(self, older: str, newer: str) -> bool: ...
    def fast_forward(self, worktree: str, sha: str) -> str | None: ...   # None, or git's words
    def publish(self, worktree: str, branch: str, tip: str) -> str | None: ...
    def gate(self, worktree: str, tip: str) -> tuple[str, str]: ...      # (GREEN|RED|RUNNING|NONE, the gate's line)
    def launch_gate(self, worktree: str) -> int: ...
    def commits(self, worktree: str, since: str, tip: str) -> list[str]: ...
    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str, status: str) -> None: ...
    def finisher(self, s: Subject, tip: str, gate_line: str) -> str: ...  # what became of the reds, the close's words
    def prose(self, s: Subject) -> str: ...                        # the prose of the job the close answers (`Subject.job`)
    def landed(self, worktree: str, tip: str) -> str | None: ...   # None, or why the tip has nothing to land
                                                                  # (prune_worktrees.nothing_to_land)


@dataclasses.dataclass(frozen=True)
class Close:
    state: str     # NOTHING | WAIT | GATING | FINISHER | CLOSED
    why: str
    tip: str = ""


def same_commit(a: str | None, b: str | None) -> bool:
    return bool(a) and bool(b) and (a.startswith(b) or b.startswith(a))


#: The gate line of a turned-back branch the lane closes READY: no gate of its own runs (8.3 step 3).
TRAIN_GATES = "none of its own: the next train gates it"


def red_gate_id(branch: str, tip: str) -> str:
    """The finisher job of a tip whose gate at the lane's close is RED (8.3): one per tip, so a fix the gate finds red
    again at its new tip gets a new one."""
    return f"red-{coord_slug(branch)}-{tip[:12]}"


def red_since_close(branch: str, jobs: Iterable[Job]) -> list[Job]:
    """The branch's red-gate jobs since the lane last closed it (8.3), the ones RED_GATE_MAX bounds: those started after
    its newest finisher job the lane closed (`Job.closed`). A close answers one job (`close_job`), so a red-gate job
    whose DONE a later red gate took over is never closed itself; the close after it ends its count all the same. A job
    OVERTAKEN before it started asked nothing, and is not counted. `jobs` in start order (`load`)."""
    mine = [j for j in jobs if j.subject == branch and j.role in FINISHER_ROLES]
    last_close = max((i for i, j in enumerate(mine) if j.closed), default=-1)
    return [j for j in mine[last_close + 1:] if j.role == RED_GATE and j.outcome != OVERTAKEN]


def red_gate_record(gate_line: str, run: pathlib.Path | None) -> str:
    """THE LANE'S RECORD OF A RED GATE AT ITS CLOSE (8.3), its finisher's brief: the gate's line, its run directory and
    log, and the red cases its results hold (`test_population.red_cases` over the run's trx files), or why they cannot
    be read; a red audit or check is named by the log."""
    if run is None:
        return f"The gate's line: {gate_line}\nIts run directory is gone from the worktree's TestResults: gate the tip.\n"
    import gate_runs  # noqa: PLC0415  (scripts/: the run store's file names)
    import test_population  # noqa: PLC0415  (scripts/: the one reader of a trx's red cases)
    try:
        reds = sorted(test_population.red_cases(sorted(run.rglob("*.trx"))))
        cases = "\n".join(f"- {c}" for c in reds) or "- none in its test results: a red audit or check (the log names it)"
    except test_population.UnreadableTrx as exc:
        cases = f"- its test results cannot be read ({exc}): the log names the reds"
    return (f"The gate's line: {gate_line}\nIts run: {run}\nIts log: {run / gate_runs.LOG_FILE}\n"
            f"The red cases of its test results:\n{cases}\n")


def red_gate_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path, record: str) -> str:
    """THE BRIEF of a red gate's finisher job (8.3): the lane's own lines (who asks, the stops, the agent's scratch
    directory, the job it returns through) around the lane's record of the red gate (`red_gate_record`)."""
    import review_lane  # noqa: PLC0415  (the lane prompts' own lines: AUTH, stop_line, scratch_line)
    return (review_lane.AUTH + f"You are the FINISHER of branch {r['branch']}: the landing lane gated its tip {r['head']} "
            "to close it (DESIGN-landing-pipeline.md section 8.3) and the gate is RED. Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow "
            f"it, the RED GATE stop first. Branch {r['branch']}; worktree {r['worktree']}; its report {r['report']}; head "
            f"{r['head']}; your job {r['job']}. {review_lane.stop_line(cdir)}"
            "checkpoint-commit, push, and return BLOCKED through `jobs.py finish` saying where you stopped. "
            + review_lane.scratch_line(r) + "Fix each red at its root and push (`git push origin "
            f"{r['branch']}`, never main): when you return DONE the lane gates your pushed head and writes the report. "
            "Never write the report's status or HEAD: the lane writes them. Return through "
            f"`python scripts/orchestrator/jobs.py finish {r['job']} --outcome DONE|BLOCKED --prose <a file in your "
            "scratch directory>`; your LAST message is the line `FINISHER RESULT: <DONE|BLOCKED> <head>`. THE LANE'S "
            "RECORD OF THE RED GATE:\n\n" + record.strip() + "\n")


def close_tip(s: Subject, fx: CloseEffects) -> Close:
    """8.3 for one subject (module doc). An ENSURE: a tip the report's head already covers is NOTHING; each step reads
    the world before it acts, so a tick that dies anywhere is repeated by the next with nothing done twice. A
    turned-back subject (`Subject.turned_back`) is closed READY at its tip even when the tip did not move, and is not
    gated: the train it rides gates it. A decided one (`Subject.decided`) is closed at its tip even when the tip did not
    move and, unless a lane turned it back too, gated like any other: a stale branch the `decide` unit finished is the
    review lane's again. So is one a review-lane finisher ENDED at with the head moved (`Subject.exited`): its tip is
    new work whatever the report's status or head reads. A `main` job's (`Subject.main_lead`) is closed READY at its tip, ungated, in the report the
    write creates (section 4.1: the train of its branch alone is its gate). A LANDED one (`Subject.landed`) is closed
    as landed before any effect is read: its content is on main, so nothing is published, gated or written. So is a
    tip that has nothing to land (`fx.landed`, the survey's LANDED rule read at the tip the close found, which the
    survey's row, read at the tip before, cannot know): a finisher that found its branch's work already on main and
    merged main is answered there, never written READY for a train or gated and reviewed again."""
    if s.landed:
        return Close("CLOSED", "the branch is LANDED (its content is on main): the job's DONE is closed as landed, with "
                               "nothing published, gated or written", s.tip)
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
    elif not s.past_head and not s.at_tip:
        return Close("NOTHING", "the report covers the tip", tip)
    if same_commit(tip, s.report_head) and not s.at_tip:
        return Close("NOTHING", "the report's head is the tip", tip)
    if why := fx.live(s):
        return Close("WAIT", why, tip)
    if not fx.clean(s.worktree):
        return Close("WAIT", "the worktree is not clean", tip)
    if (how := fx.landed(s.worktree, tip)) is not None:
        return Close("CLOSED", f"the tip {tip[:12]} has nothing to land ({how or 'merging it into main changes nothing'}): "
                               "the job's DONE is closed as landed, with nothing published, gated or written; the survey "
                               "reads the branch LANDED", tip)
    if not same_commit(origin, tip) and (err := fx.publish(s.worktree, s.branch, tip)):
        return Close("WAIT", f"the tip {tip[:12]} is not published: {err}", tip)
    if s.turned_back or s.main_lead:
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
        return Close("FINISHER", f"the gate of {tip[:12]} is RED ({line}): {fx.finisher(s, tip, line)}", tip)
    fx.write(s, tip, line, fx.commits(s.worktree, s.report_head, tip), fx.prose(s), "DONE")
    return Close("CLOSED", f"the lane wrote the report's head {tip[:12]}, Status DONE and the gate's line", tip)


def lock_holder(worktree: str) -> str | None:
    """What holds the worktree's lock (DESIGN-landing-pipeline.md section 9.1) that the close waits for (8.3 step 1), or
    None: an operator's hold in its own words (`operator_hold`, wherever it stands in the lock), else the lock's live
    holder read through its stale layers (worktree_lease.live_holder): a live lease naming its holder (a job's, an
    implementer's, a train's, a hand's: `Lease.describe`), any other live lock its kind and reason (an agent harness's
    lock). A lock every layer of which is stale holds nothing: the gate the close starts takes it over. A path that is
    no linked worktree has no lock."""
    if (hold := operator_hold(worktree)) is not None:
        return f"the worktree is held by the operator ({hold})"
    try:
        held = worktree_lease.live_holder(worktree_lease.read_reason(worktree))
    except worktree_lease.NotLinked:
        return None
    if held.kind is None:
        return None
    return (f"the worktree is leased to another holder: {held.lease.describe()}" if held.lease is not None else
            f"the worktree is locked: a live {held.kind} lock ({held.reason or 'no reason'})")


class RealClose:
    """close_tip's effects on the real world: git in the worktree, the gate's run store, the job registry."""

    def __init__(self, cdir: pathlib.Path, repo: pathlib.Path, say: Callable[[str], None], now: float | None = None):
        self.cdir, self.repo, self.say = cdir, repo, say
        self.now = time.time() if now is None else now
        self._origin: dict[str, str] | None = None
        self._jobs: list[Job] | None = None

    def live(self, s: Subject) -> str | None:
        import enqueue  # noqa: PLC0415  (the gate lock's one reader)
        if busy := enqueue.gate_busy(pathlib.Path(s.worktree)):
            return f"a gate holds the worktree: {busy}"
        if job := self.holder(s):
            return f"job {job.id} ({job.role}) " + (
                "has it with no result: the lane starts or resumes it" if (stands := standing(job, self.now)) == "DEAD"
                else f"is {stands}")
        return lock_holder(s.worktree)

    def holder(self, s: Subject) -> Job | None:
        """The newest job with no result that holds the close (8.3), or None: of the subject's branch, of the branch its
        report names, or working in its worktree, alive or carrying the command the lane starts or resumes it by (a
        dead one's agent is resumed and may still commit in the worktree). The review lane's reviewer and finishers are
        jobs like any other. The jobs are read once per step."""
        if self._jobs is None:
            self._jobs = load(self.cdir)
        names = {s.branch, s.report_branch} - {""}
        here = os.path.normcase(os.path.abspath(s.worktree))
        return next((j for j in reversed(self._jobs) if j.outcome is None and (j.argv or alive(j, self.now)) and (
            j.subject in names or j.branch in names
            or (j.worktree and os.path.normcase(os.path.abspath(j.worktree)) == here))), None)

    def clean(self, worktree: str) -> bool:
        rc, out = git_said(git.run("status", "--porcelain", "--untracked-files=no", cwd=worktree, check=False))
        return rc == 0 and not out

    def pushed(self, branch: str) -> str | None:
        if self._origin is None:   # every origin ref read once per step: one git process, not one per subject
            rc, out = git_said(git.run("for-each-ref", "--format=%(refname:lstrip=3) %(objectname)",
                                       "refs/remotes/origin", cwd=self.repo, check=False))
            self._origin = dict(line.split(" ", 1) for line in out.splitlines() if " " in line) if rc == 0 else {}
        return self._origin.get(branch)

    def ancestor(self, older: str, newer: str) -> bool:
        return git_said(git.run("merge-base", "--is-ancestor", older, newer, cwd=self.repo, check=False))[0] == 0

    def fast_forward(self, worktree: str, sha: str) -> str | None:
        rc, out = git_said(git.run("merge", "--ff-only", "--quiet", sha, cwd=worktree, check=False))
        return None if rc == 0 else (out or f"git merge exit {rc}")

    def landed(self, worktree: str, tip: str) -> str | None:
        import prune_worktrees  # noqa: PLC0415  (scripts/: THE rule of a branch with nothing to land; it imports this module)
        return prune_worktrees.nothing_to_land(tip, self.repo)

    def publish(self, worktree: str, branch: str, tip: str) -> str | None:
        import review_lane  # noqa: PLC0415  (the one push rule: a fast-forward, never forced)
        return review_lane.push_tip(worktree, branch, tip)

    def gate(self, worktree: str, tip: str) -> tuple[str, str]:
        """The gate's evidence at `tip` (8.3 step 3): RUNNING while a gate holds the worktree's gate lock, GREEN when a
        GREEN record covers the tip (`enqueue.tested_locally`), RED when the newest run ended RED at the tip, else NONE,
        which the close answers by gating it. A run that ended BUSY (another holder's live lease refused the gate's
        take, section 9.1) ran nothing and is no verdict: it reads NONE, never RED and never a finisher, and the close
        gates again once `live` reads no holder."""
        import enqueue  # noqa: PLC0415  (THE evidence a landing reads: tested_locally)
        if busy := enqueue.gate_busy(pathlib.Path(worktree)):
            return "RUNNING", busy
        t = enqueue.tested_locally(pathlib.Path(worktree), tip)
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
        """The close's gate (8.3 step 3), started detached through the one launcher. It presents no lease: the close
        starts it only once `live` read no job, gate, live lease or lock holding the worktree (step 1), so the close
        holds none to hand it, and the gate takes its own `gate` lease (section 9.1). A holder that takes the worktree
        between the two meets the gate's take: the run ends BUSY, which `gate` reads as no verdict."""
        import train_lane  # noqa: PLC0415  (the one detached gate launcher)
        log = self.cdir / "logs" / f"close-tip-gate-{coord_slug(pathlib.Path(worktree).name)}.log"
        log.parent.mkdir(parents=True, exist_ok=True)
        return train_lane.launch_detached_gate(worktree, log, None)

    def commits(self, worktree: str, since: str, tip: str) -> list[str]:
        rc, out = git_said(git.run("log", "--format=%H %s", f"{since}..{tip}", cwd=worktree, check=False))
        return out.splitlines() if rc == 0 else []

    def write(self, s: Subject, tip: str, gate_line: str, commits: list[str], prose: str, status: str) -> None:
        import reports  # noqa: PLC0415
        if s.main_lead and not pathlib.Path(s.report).is_file() and (job := get(self.cdir, s.job)) is not None:
            # a `main` job's branch has no report before its close: the lane writes the first one (8.3)
            pathlib.Path(s.report).parent.mkdir(parents=True, exist_ok=True)
            pathlib.Path(s.report).write_text(main_report_text(s, job), encoding="utf-8", newline="\n")
        moved = s.report_branch and s.report_branch != s.branch
        reports.write_lane_head(pathlib.Path(s.report), tip, s.report_head, gate_line, commits, prose,
                                branch=s.branch if moved else None, worktree=s.worktree if moved else None, status=status)
        self.say(f"jobs: {s.branch}: the lane wrote the report's head {tip[:12]} ({status}, {gate_line[:80]})")

    def finisher(self, s: Subject, tip: str, gate_line: str) -> str:
        """A RED gate at the close (8.3) -> what became of the reds, the words of the close's FINISHER line. The
        finisher job of the tip, registered with the lane's own record as its brief (`red_gate_record`: the gate's line,
        its run directory and log, and the red cases of its results) and the finisher's command, for the review lane's
        START (`due`): an ENSURE on `red_gate_id`, so the tip's job with no result keeps the reds. The red-gate jobs
        that count are the branch's since the lane last closed it (`red_since_close`). No finisher is asked again where
        the tip's reds have been asked already or RED_GATE_MAX of them are counted: the DONE that left the gate RED is
        PARKED instead, the job this close answers (`Subject.job`: the tip's own job, a later red gate's, a `decide`
        job's) or, where it answers none, the tip's job or the newest counted one; the branch is then the `decide`
        unit's (`ended_short`: its newest finisher job ended short)."""
        jid, lane_jobs = red_gate_id(s.branch, tip), load(self.cdir)
        reds = red_since_close(s.branch, lane_jobs)
        old = next((j for j in lane_jobs if j.id == jid), None)
        if old is not None or len(reds) >= RED_GATE_MAX:
            asked = get(self.cdir, s.job) if s.job else None
            last = old if old is not None and old.outcome is None else asked or old or reds[-1]
            if last.outcome is None:
                return f"its finisher job {last.id} has no result yet: " + (
                    "its agent runs, or the jobs step resumes it" if started(last) else "the review lane starts it")
            if last.outcome != "DONE":
                return (f"its {last.role} job {last.id} ended {last.outcome}" + (f" ({last.why})" if last.why else "")
                        + ": no finisher is asked again at this tip")
            why = (f"the gate of {tip[:12]} is RED after it returned DONE" if old is None or old.id == last.id else
                   f"the gate of {tip[:12]} is RED after it returned DONE, and the tip's reds were asked of {old.id}")
            if old is None:
                why = f"{len(reds)} finisher jobs of red gates since the lane's last close, and {why}"

            def parked(j: Job) -> None:
                j.outcome, j.why = "PARKED", why
            last = update(self.cdir, last.id, parked) or last
            branch_parked = ended_short(s.branch, load(self.cdir)) is not None
            return (f"its {last.role} job {last.id} PARKED ({last.why}): no finisher is asked again"
                    + ("; the branch is parked, the `decide` unit's" if branch_parked else ""))
        import gate_runs  # noqa: PLC0415  (scripts/: the run store the gate wrote)
        import review_lane  # noqa: PLC0415  (the lane prompts' own lines, and the one headless command of an agent)
        runs = gate_runs.run_dirs(pathlib.Path(s.worktree) / gate_runs.RUN_ROOT)
        scratch = self.cdir / "scratch" / f"{RED_GATE}-{coord_slug(s.branch)}"
        scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
        brief = jobs_dir(self.cdir) / f"{jid}-brief.md"
        brief.parent.mkdir(parents=True, exist_ok=True)
        brief.write_text(red_gate_prompt({"branch": s.branch, "worktree": s.worktree, "report": s.report, "head": tip,
                                          "job": jid, "scratch": str(scratch)}, self.cdir, self.repo,
                                         red_gate_record(gate_line, runs[-1] if runs else None)),
                         encoding="utf-8", newline="\n")
        register(self.cdir, subject=s.branch, role=RED_GATE, now=self.now, worktree=s.worktree, branch=s.branch,
                 scratch=str(scratch), brief=str(brief), head=tip, job_id=jid,
                 why=f"the lane's gate of {tip[:12]} is RED: {gate_line}",
                 argv=review_lane.claude_argv(["claude"], "cobol-finisher", "bypassPermissions"), cwd=str(self.repo),
                 # one start runs at most a finisher's deadline, the one a turned-back branch's job runs to
                 deadline_min=STATES[TURNED_BACK].deadline_min)
        return f"finisher job {jid} registered with them: the review lane starts it once {DUE_GRACE_S} s have passed"

    def prose(self, s: Subject) -> str:
        job = get(self.cdir, s.job) if s.job else None
        return job.prose or "" if job is not None else ""


#: The finisher roles (8.3): a DONE of one of them is what a close answers (`answered`), and one that ended short of it
#: parks its subject (`ended_short`). The review lane's finishers end at their exit (ENDED, never DONE): one that ended
#: with its branch's head moved is answered as a DONE is (`exit_answer`), and one that ended at the head it was given is
#: the review lane's to start once more and then hold. One its recovery PARKED parks its subject like any other. An
#: implementer writes its own report, and a reviewer commits nothing.
FINISHER_ROLES = ("conflict", "findings", REFUSAL, "bounce", "main", STOP, DECIDE, TURN_BACK, RED_GATE)


def exit_answer(job: Job) -> bool:
    """A finisher job whose exit is its result (`ends_at_exit`: the review lane's) that ENDED with the worktree's head
    past the head it was given (8.3): the head moved while it ran, by its own commit or by anyone's, so the tip is new
    work no report describes and no review covers. Whatever its exit code or prose, the lane closes it at the tip as a
    DONE (gated, written DONE, then reviewed), whether or not the report reads finished or already names the tip; the
    review lane's findings, conflict, refusal and bounce arms read a branch only at the head their finisher was given,
    so no other step ever takes such a tip."""
    return (job.ends_at_exit and job.role in FINISHER_ROLES and job.outcome == ENDED and bool(job.head)
            and bool(job.end_head) and not same_commit(job.end_head, job.head))


def answered(subject: str, jobs: Iterable[Job]) -> Job | None:
    """THE JOB A CLOSE OF `subject` ANSWERS (8.3), or None: its newest finisher job (FINISHER_ROLES), when it returned
    DONE, or ENDED at its exit with the head moved (`exit_answer`), and the lane has not closed it yet (`close_job`).
    Its prose, and no older job's, is the report's `## Finisher` section; its worktree and branch are where the subject
    is read. `jobs` in start order (`load`)."""
    mine = [j for j in jobs if j.subject == subject and j.role in FINISHER_ROLES]
    job = mine[-1] if mine else None
    return job if job is not None and (job.outcome == "DONE" or exit_answer(job)) and not job.closed else None


def subjects(rows: list[dict[str, Any]], jobs: list[Job], tip_of: Callable[[str], str | None],
             now: float | None = None, say: Callable[[str], None] = print) -> list[Subject]:
    """The subjects `close_tip` considers, from the landing lane's survey rows: an own branch with a worktree and a
    finished report that names a head, a TURNED BACK branch whose finisher job returned DONE (`turn_back`: CLOSE), and a
    branch with a report naming a head whose newest job is a `decide` job that returned DONE in a worktree it names and
    that the lane has not closed (`Job.closed`): the `decide` unit's FINISH of a parked branch (section 7.5), which has
    the branch until then (`holding`: the survey reads it IN FLIGHT), and likewise a branch with a report naming a head
    whose newest finisher job is a review-lane finisher that ENDED with the head moved and that the lane has not closed
    (`exit_answer`, `Subject.exited`): whatever its report's status, since no other step takes that tip; one whose
    branch has no report naming a head is said, never skipped in silence. An abandoned branch is closed for nobody, and so is
    one whose newest job ended BLOCKED or PARKED (`ended_short`: the survey reads it parked). A LANDED branch is
    published, gated and written for nobody: the DONE of its job that worked on it in its own worktree is closed as
    landed (`Subject.landed`), once.
    The job a close answers (`answered`) that worked in another worktree or on another branch than the one it was given
    names the worktree and branch it actually ran in (8.3, `finish`): the subject is read there, and the lane's write
    names them in the report. A branch the survey reads HELD is none (`held`: no gate while a better-evidenced branch goes
    on), and nor is one it reads carried (`carried`, section 7.4: its carrier's, whoever the carrier is): no publish, no
    gate and no head line for a tip past the report's head, and the DONE of its job stays as it is until the carrier
    lands (the branch reads LANDED, and the DONE is closed as landed) or carries it no more (the close goes on as
    before); each such branch is said, with the row's own why, in the tick that reads it. A subject whose worktree or tip
    cannot be read is said, never closed: the survey parks it (no worktree to gate it in), or reads where the job's DONE
    says it worked."""
    t = time.time() if now is None else now
    out = []
    evidence_held, carriers = held(rows), carried(rows)
    for r in rows:
        name = str(r.get("name"))
        turned = r.get("state") == TURNED_BACK
        landed = r.get("state") == "LANDED"
        j = answered(name, jobs)
        decided = j.id if (j is not None and j.role == DECIDE and j.worktree and not landed) else ""
        exited = j is not None and exit_answer(j) and not landed
        if exited and not r.get("foreign") and not (r.get("report") and r.get("report_head")):
            say(f"jobs: {name}: the lane cannot close it: job {j.id} ENDED at {str(j.end_head)[:12]}, past the head "
                f"{str(j.head)[:12]} it was given, and the branch has no report naming a head to write")
            continue
        if r.get("foreign") or r.get("abandoned") or name in evidence_held \
                or not (r.get("finished") or turned or decided or exited or (landed and j is not None)) \
                or not r.get("report") \
                or not r.get("report_head") or ended_short(name, jobs) is not None:
            continue
        if name in carriers:
            if r.get("past_head") or j is not None:
                say(f"jobs: {name}: no close while its carrier carries it: {r.get('why') or ''}")
            continue
        if turned and turn_back(name, str(r["report_head"]), int(r.get("turn_backs") or 0), jobs, t).step != "CLOSE":
            continue
        branch, wt, tip = name, r.get("worktree"), str(r.get("tip") or "")
        past = bool(r.get("past_head"))
        if j is not None and j.worktree and (j.worktree != wt or (j.branch and j.branch != branch)):
            branch, wt, tip = j.branch or branch, j.worktree, tip_of(str(j.worktree)) or ""
            past = past or not same_commit(tip, str(r["report_head"]))
        elif j is not None and landed:
            out.append(Subject(name, str(wt or ""), str(r["report"]), str(r["report_head"]), tip or str(r["report_head"]),
                               name, job=j.id, landed=True))
            continue
        if not (wt and tip):
            if past or turned or decided or exited:
                say(f"jobs: {name}: the lane cannot close it: " + (f"no tip can be read in {wt}" if wt else "no worktree")
                    + (f" (job {j.id}'s DONE)" if j is not None else ""))
            continue
        out.append(Subject(branch, str(wt), str(r["report"]), str(r["report_head"]), tip, name, past,
                           turned or bool((decided or exited) and r.get("turned_back")), decided,
                           j.id if j is not None else "", exited=exited))
    return out


#: A path a `main` job's branch adds under kb/Work: a note (`kb/Work/PB<n>.md`) or a finding beside one
#: (`kb/Work/PB<n>/<file>`), the lead of the report the lane writes for it (`main_lead`).
MAIN_NOTE = re.compile(r"^kb/Work/PB(?P<n>\d+)(?:(?P<note>\.md)|/[^/]+\.md)$")


def main_lead(paths: Iterable[str]) -> str | None:
    """The lead of the report the lane writes for a `main` job's branch (8.3): the lowest kb/Work id whose note the
    branch adds, else the lowest whose note it adds a finding beside (MAIN_NOTE), over the paths it adds since the base;
    None when it adds neither."""
    notes: set[int] = set()
    findings: set[int] = set()
    for p in paths:
        if m := MAIN_NOTE.match(p.strip().replace("\\", "/")):
            (notes if m.group("note") else findings).add(int(m.group("n")))
    pick = notes or findings
    return f"PB{min(pick)}" if pick else None


def added_paths(worktree: str, base: str, tip: str) -> list[str] | None:
    """The kb/Work paths the branch in `worktree` adds from `base` to `tip` (`main_subjects`), None when git cannot
    read them."""
    rc, out = git_said(git.run("diff", "--name-only", "--diff-filter=A", f"{base}..{tip}", "--", "kb/Work",
                               cwd=worktree, check=False))
    return out.splitlines() if rc == 0 else None


def main_report(cdir: pathlib.Path, base: str, lead: str) -> pathlib.Path:
    """THE REPORT OF A `main` JOB'S BRANCH, which the lane's close creates (8.3): `w0main<base12>-<lead>-report.md` in
    the reports directory (wave 0, since no wave dispatched it; the base keeps two reds' reports apart)."""
    return coord.reports_dir(str(cdir)) / f"w0main{base[:12]}-{lead}-report.md"


def main_report_text(s: Subject, job: Job) -> str:
    """The header the lane writes for a `main` job's branch before its close writes the head (`write_lane_head`): the
    status, the branch, its worktree, the base, the job's account (the owner rule reads it, so the job's account
    trains the branch) and the lead."""
    return (f"READY\n# {s.main_lead}: the fix of MAIN RED at {s.report_head[:12]}\n"
            f"**Status:** READY · **branch:** `{s.branch}` · **worktree:** `{s.worktree}` · **base:** `{s.report_head}` · "
            f"**account:** `{job.account}` · **lead:** `{s.main_lead}`\n\n"
            f"## MAIN RED\n\nThe lane's finisher job {job.id} fixed the checks that failed at origin/main "
            f"{s.report_head[:12]} (DESIGN-landing-pipeline.md section 4.1). The lane wrote this report at its DONE "
            "(section 8.3), and the train of this branch alone is its gate.\n")


def main_subjects(cdir: pathlib.Path, jobs: list[Job], mine: str, tip_of: Callable[[str], str | None],
                  added: Callable[[str, str, str], list[str] | None], say: Callable[[str], None] = print) -> list[Subject]:
    """The `main` jobs' subjects `close_tip` closes (8.3, section 4.1): each `main` job of this account (`mine`) that
    returned DONE, that the lane has not closed and that is its branch's newest finisher job (`answered`), read in the
    worktree it names, at the base it started from (`Job.head`). Its report is the lane's own (`main_report`), whose lead
    is the note the finisher filed (`main_lead` over `added(worktree, base, tip)`, the paths the branch adds since the
    base). A DONE whose branch adds no note is PARKED (`ended_short`): nothing names its report, and the red is the
    account's again. A job whose tip or added paths cannot be read is said, and closed for nobody this tick."""
    out = []
    for job in jobs:
        if job.role != MAIN or job.account != mine or job.outcome != "DONE" or job.closed:
            continue
        if (j := answered(job.subject, jobs)) is None or j.id != job.id:
            continue
        branch, wt, base = job.branch or job.subject, job.worktree, job.head
        tip = tip_of(wt) if wt else None
        if not (wt and tip and base):
            say(f"jobs: {branch}: the lane cannot close main job {job.id}: "
                + (f"no tip can be read in {wt}" if wt else "it names no worktree" if base else "it names no base"))
            continue
        paths = added(wt, base, tip)
        if paths is None:
            say(f"jobs: {branch}: the paths it adds since {base[:12]} cannot be read: main job {job.id} is not closed")
            continue
        if (lead := main_lead(paths)) is None:
            why = (f"it returned DONE and {branch} adds no kb/Work note since {base[:12]}: nothing names its report "
                   "(DESIGN-landing-pipeline.md section 8.3)")

            def parked(j: Job, why: str = why) -> None:
                j.outcome, j.why = "PARKED", why
            update(cdir, job.id, parked)
            say(f"jobs: {branch}: main job {job.id} PARKED: {why}")
            continue
        out.append(Subject(branch, wt, str(main_report(cdir, base, lead)), base, tip, job=job.id, main_lead=lead))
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
    """THE RUNNER of every job a lane starts (`launch`): the agent's command (`agent_argv`) on the prompt in its own
    process (its own session on POSIX: `kill_tree`'s tree there is read from the process group the agent leads, and
    holds every process job the agent's tree starts), marked a loop
    session (`LANE_UNIT`), its output in the job's newest log, a heartbeat every POLL_S. The runner shares that log with
    its agent, so it opens the agent's handle with `detached.open_shared_log`. An agent still running `deadline_min`
    after this start is ended (its process tree: STALLED), and so is the agent of a job whose exit is its result on a
    loop stop addressed to the lane (land_lane.loop_stop: STOPPED); then the end of the start is recorded once
    (`end_start`). The agent's result is its exit when the job `ends_at_exit`, else its own `finish`. THE LEASE (module
    doc): the runner presents the start's lease (`Job.lease`) to its agent and to no other (worktree_lease.PRESENT_ENV,
    never one its own environment carried), touches its heartbeat each poll, and gives it back once the agent has
    exited, before the end is recorded, whatever the end: its result, STALLED, STOPPED, or an agent that crashed or
    never started. THE START'S PROCESSES (8.2): the runner's first act takes the start it was spawned for (`take_start`),
    and a runner refused it starts no agent; it records its agent's process on the job at the spawn (`Job.agent`); and
    a loop that ends otherwise (an exception, or the lease gone from the worktree's lock on LEASE_MISSES polls running)
    ends the agent's process tree and writes why in the job's `why`, recording no end: the job is dead with no result,
    for `recover`. A runner killed outright leaves its agent for `recover` to end (`end_agent`) and the lease to go
    stale, for the resume rule (`take_lease`)."""
    import subprocess  # noqa: PLC0415
    from detached import kill_tree, open_shared_log  # noqa: PLC0415  (scripts/: THE one opener of a log a process shares)
    job = get(cdir, job_id)
    if job is None or not job.argv:
        print(f"jobs: {job_id}: no job with a command to run")
        return 2
    refused: list[str] = []
    job = update(cdir, job_id, take_start(os.getpid(), time.time(), refused)) or job
    if refused:
        print(f"jobs: {job_id}: this runner starts no agent: {refused[0]}", flush=True)
        return 2
    log = pathlib.Path(job.logs[-1]) if job.logs else cdir / "logs" / f"job-{job_id}.log"
    log.parent.mkdir(parents=True, exist_ok=True)
    started = time.time()
    end = lost = None
    misses = 0
    env = {k: v for k, v in os.environ.items() if k != worktree_lease.PRESENT_ENV}
    env.update({"COBOL_COORD_DIR": str(cdir), coord.LOOP_UNIT_ENV: LANE_UNIT,
                **({worktree_lease.PRESENT_ENV: job.lease} if job.lease else {})})
    proc = None
    try:
        with open(prompt, "rb") as stdin, open_shared_log(log) as out:
            proc = subprocess.Popen(agent_argv(job), cwd=job.cwd or None, stdin=stdin, stdout=out,
                                    stderr=subprocess.STDOUT, env=env, start_new_session=os.name != "nt")
            agent = worktree_lease.process_heartbeat(proc.pid)
            update(cdir, job_id, lambda j: setattr(j, "agent", agent))
            while proc.poll() is None:
                if job.deadline_min and time.time() - started > job.deadline_min * 60:
                    end = STALLED
                elif job.ends_at_exit and loop_stopped(cdir):
                    end = STOPPED
                if end:
                    kill_tree(proc.pid)
                    break
                beat(cdir, job_id)
                misses = 0 if not job.lease or worktree_lease.beat(str(job.worktree), job.lease) else misses + 1
                if misses >= LEASE_MISSES:
                    lost = (f"its runner ended its agent: its lease {job.lease} of {job.worktree} was gone from the "
                            f"worktree's lock on {misses} polls running")
                    end_tree(proc)
                    break
                time.sleep(POLL_S)
            rc = proc.wait()
    except BaseException as exc:
        if proc is not None:
            end_tree(proc)
        runner_ended(cdir, job_id, f"its runner ended on {type(exc).__name__}: {exc}"
                     + ("; it ended its agent's process tree" if proc is not None else ""), proc)
        raise
    finally:
        if job.lease and (proc is None or proc.poll() is not None) \
                and not worktree_lease.surrender(str(job.worktree), job.lease):
            print(f"jobs: {job_id}: its lease {job.lease} lies under a live holder its agent started, which gives it "
                  "back when it ends", flush=True)
    if lost:
        runner_ended(cdir, job_id, lost, proc)
        print(f"jobs: {job_id}: {lost}; no end recorded: the job is dead with no result, for its recovery", flush=True)
        return rc
    verdict = None
    if job.findings:
        import review_lane  # noqa: PLC0415  (a reviewer's verdict: its findings file's one reading for its round)
        verdict = review_lane.verdict_of(job)
    at = get(cdir, job_id) or job   # its `finish` may have named the worktree and branch it worked in
    try:
        acts = worktree_acts(at.worktree, at.branch, at.head, started)
    except Exception as exc:  # noqa: BLE001  (a measurement: whatever it meets, the end below is still recorded)
        acts = []
        print(f"jobs: {job_id}: what the start did in its worktree was not read ({type(exc).__name__}: {exc})", flush=True)
    ended = end_start(cdir, job_id, rc=rc, end_head=head_of(job.worktree), verdict=verdict, end=end, acts=acts)
    print(f"jobs: {job_id} ended exit {rc}{' ' + end if end else ''}{': ' + verdict if verdict else ''} "
          f"(outcome {ended.outcome if ended else 'unrecorded: no job record'})", flush=True)
    return rc


def end_tree(proc: Any) -> None:
    """The runner ends its own agent's process tree (detached.kill_tree), waiting up to AGENT_END_WAIT_S for its exit;
    an agent that outlives it stays recorded on the job (`Job.agent`), for `end_agent`."""
    import subprocess  # noqa: PLC0415
    from detached import kill_tree  # noqa: PLC0415  (scripts/)
    if proc.poll() is not None:
        return
    kill_tree(proc.pid)
    try:
        proc.wait(timeout=AGENT_END_WAIT_S)
    except subprocess.TimeoutExpired:
        print(f"jobs: its agent (pid {proc.pid}) stands {AGENT_END_WAIT_S:.0f} s after its process tree was ended",
              flush=True)


def runner_ended(cdir: pathlib.Path, job_id: str, why: str, proc: Any) -> None:
    """Why a runner's loop ended with no end of the start recorded (`run_job`: an exception, or its lease gone), written
    in the job's `why`, and its agent cleared once it has exited. A record that cannot be written (its lock held past
    coord.LOCK_WAIT_S, the file unwritable) is said in the runner's log instead."""
    def ended(j: Job) -> None:
        j.why = why
        if proc is None or proc.poll() is not None:
            j.agent = None
    try:
        update(cdir, job_id, ended)
    except (OSError, SystemExit) as exc:
        print(f"jobs: {job_id}: {why}; the job record was not written ({type(exc).__name__}: {exc})", flush=True)


def loop_stopped(cdir: pathlib.Path) -> bool:
    """A stop addressed to this account's lane (land_lane.loop_stop: the owner's global stop, the loop's STOP or its
    fleet stop while they address the lane), which ends the runner's agent of a job whose exit is its result."""
    import land_lane  # noqa: PLC0415  (the one rule of a lane's stops; it imports this module back)
    return bool(land_lane.loop_stop(cdir, owner.mine(cdir)))


def head_of(worktree: str | None) -> str | None:
    """The worktree's HEAD commit at the end of a start, or None when there is none or git cannot read it."""
    if not worktree:
        return None
    rc, out = git_said(git.run("rev-parse", "HEAD", cwd=worktree, check=False))
    return out if rc == 0 and out else None


def start_registered(cdir: pathlib.Path, job_id: str, say: Callable[[str], None],
                     spawn: Callable[[list[str], pathlib.Path], int] | None = None, now: float | None = None) -> int:
    """`jobs.py start <id>`: the first start of a registered job that carries its agent's command, on its brief (the
    whole prompt), through `launch`, under its claim (`claim`). An ENSURE: a job already started, ended, or whose start
    another starter claimed is left alone. -> 0, EXIT_REFUSED when its worktree refused the start (an operator's hold,
    or another holder's live lease: the job stays registered and not started, the refusal said once per cause,
    `refuse`), or 2 when the job cannot be started."""
    job = get(cdir, job_id)
    if job is None or not job.argv or not job.brief or not pathlib.Path(job.brief).is_file():
        say(f"jobs: {job_id}: no registered job with an agent's command and a brief file to start")
        return 2
    if started(job) or job.outcome is not None:
        say(f"jobs: {job_id}: already started (pid {job.pid}, outcome {job.outcome or 'none'})")
        return 0
    claimed, why = claim(cdir, job)
    if claimed is None:
        say(f"jobs: {job_id}: not started: {why}")
        return 0
    try:
        pid = launch(cdir, claimed, pathlib.Path(job.brief).read_text(encoding="utf-8"), spawn)
    except (HeldByOperator, worktree_lease.LeaseHeld) as exc:
        refuse(cdir, job, str(exc), say)
        return EXIT_REFUSED
    job = update(cdir, job_id, start_recorded(claimed, pid, time.time() if now is None else now)) or claimed
    say(f"jobs: {job_id}: {job.role} of {job.subject} started (pid {job.pid}, {job.logs[-1] if job.logs else 'no log'})")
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
    return (review_lane.AUTH + f"You are the FINISHER of branch {r['branch']}, which the landing lane parked and the "
            "`decide` unit decided to finish (DESIGN-landing-pipeline.md section 7.5). Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow "
            f"it, the PARKED stop first. Branch {r['branch']}; worktree {r['worktree']}; its report {r['report']}; "
            f"head {r['head']}; your job {r['job']}. {review_lane.stop_line(cdir)}"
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
    `land_lane.fresh_rows`) reads the branch parked with a report naming its head (`decide_refusal`), and refused where
    a `decide` job at the same tip already ended; registered as `decide_id` (an ENSURE) with the finisher's command, the
    branch's worktree and tip and a scratch directory of its own, then started (`start_registered`, under the
    worktree's lease; a start that fails, or that its worktree refuses, leaves it `due`, for the review lane's START).
    A branch no worktree holds is checked out, before the job is registered, in a worktree born leased to it
    (`born_leased`, at `branch_worktree`), so the agent never starts without one. The job holds the subject from its
    registration (`holding`), the jobs step resumes it dead (8.2) and closes its DONE (`subjects`). -> 0 started (or
    already), 1 refused (nothing registered: the survey's refusal, or a worktree git would not make), 2 not started,
    EXIT_REFUSED registered and not started while an operator's hold or another holder's lease holds the worktree."""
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
    if (old := known(cdir, jid)) is not None and old.outcome is not None:
        say(f"jobs: no {DECIDE} job on {branch}: its {DECIDE} job {jid} at this tip ended {old.outcome}, and a FINISH at "
            "an unchanged tip repeats it: answer what its prose says, ABANDON it, or ask the owner")
        return 1
    worktree = str(row.get("worktree") or branch_worktree(repo, branch))
    if not row.get("worktree"):
        import train  # noqa: PLC0415  (git's refusal of a worktree: train.TrainError)
        try:
            born_leased(cdir, jid, DECIDE, branch, pathlib.Path(worktree))
        except train.TrainError as exc:
            say(f"jobs: no {DECIDE} job on {branch}: no worktree holds it, and git made none at {worktree} ({exc})")
            return 1
    scratch = cdir / "scratch" / f"{DECIDE}-{coord_slug(branch)}"
    scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
    brief = jobs_dir(cdir) / f"{jid}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    if known(cdir, jid) is None:
        brief.write_text(decide_prompt({"branch": branch, "worktree": worktree, "report": row["report"],
                                        "head": tip, "job": jid, "scratch": str(scratch),
                                        "turned_back": row.get("turned_back")}, cdir, repo, task),
                         encoding="utf-8", newline="\n")
    import review_lane  # noqa: PLC0415  (the one headless command of an agent: claude_argv)
    job = register(cdir, subject=branch, role=DECIDE, now=t, worktree=worktree, branch=branch,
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
        rc, out = git_said(git.run("log", "--format=%H %s", f"{since}..HEAD", cwd=worktree, check=False))
        return out.splitlines() if rc == 0 else []

    def clean(self, worktree: str) -> bool:
        rc, out = git_said(git.run("status", "--porcelain", "--untracked-files=no", cwd=worktree, check=False))
        return rc == 0 and not out

    def start(self, job: Job, preamble_text: str) -> int:
        brief = pathlib.Path(job.brief).read_text(encoding="utf-8") if job.brief and pathlib.Path(job.brief).is_file() else ""
        return launch(self.cdir, job, preamble_text + brief)

    def park(self, job: Job, why: str) -> None:
        import land_lane  # noqa: PLC0415  (the account's mailbox: notify_account)
        land_lane.notify_account(self.cdir, f"Job parked: {job.subject}", why, str(_path(self.cdir, job.id)), self.say,
                                owner_lane=job.account)


def real_step(cdir: pathlib.Path, repo: pathlib.Path, rows: list[dict[str, Any]], say: Callable[[str], None],
              now: float | None = None) -> None:
    """The landing lane's jobs step (land_lane.py step 5): the review lane's run records adopted as jobs first
    (review_lane.adopt_runs, so no agent of one is missed below), then every dead job of this account the lane can start
    again is resumed or parked (8.2), but one whose branch the survey reads HELD (`held`: it waits, untouched, for the
    hold's end) or carried (`carried`, section 7.4: it waits, untouched, for its carrier to land or to carry it no more)
    and one whose worktree an operator holds (`recover`: it waits for that hold's end), then the close (`close_step`)
    of the survey's subjects and of the branch of every `main` job that returned DONE (`main_subjects`), then the housekeeping
    (`retire_step`). No step raises into the tick: a failure is said and the next subject goes on. `now` is the
    step's clock, the wall clock's unless a replay hands it one."""
    now = time.time() if now is None else now
    import review_lane  # noqa: PLC0415  (its run records' one-time adoption; it imports this module back)
    try:
        review_lane.adopt_runs(cdir, rows, now, say)
    except OSError as exc:
        say(f"jobs: the review lane's run records were not adopted ({type(exc).__name__}: {exc})")
    rec = RealRecover(cdir, say)
    mine = owner.mine(cdir)
    untouched = {**held(rows), **carried(rows)}
    for job in load(cdir):
        if job.argv and job.outcome is None and job.account == mine and job.subject not in untouched:
            try:
                recover(cdir, job, rec, now, say)
            except (OSError, ValueError) as exc:
                say(f"jobs: {job.id}: not recovered ({type(exc).__name__}: {exc})")
    head_of = lambda wt: git_said(git.run("rev-parse", "HEAD", cwd=wt, check=False))[1] or None  # noqa: E731
    close_step(cdir, rows, RealClose(cdir, repo, say, now), head_of, now, say,
               also=main_subjects(cdir, load(cdir), mine, head_of, added_paths, say))
    try:
        retire_step(cdir, rows, now, say)
    except OSError as exc:
        say(f"jobs: the jobs the lanes read no more were not retired ({type(exc).__name__}: {exc})")


def last_fact(job: Job) -> float:
    """When the job last did anything or was told anything: its newest fact, its end, its heartbeat."""
    return max([job.started, job.heartbeat, job.ended or 0.0, *(float(f[1]) for f in job.facts)])


def retirable(job: Job, live: set[str], now: float) -> bool:
    """A JOB THE LANES READ NO MORE (module doc, THE RETIRED STORE): it has an outcome, nothing of `live` (the survey's
    rows and the standing MAIN RED records' subjects) names its subject or its branch, and its last fact is over
    RETAIN_DAYS old. Never a job with no outcome, whatever its age; never one of a subject the lanes still read, whose
    older jobs they count."""
    return (job.outcome is not None and job.subject not in live and (job.branch or job.subject) not in live
            and now - last_fact(job) > RETAIN_DAYS * 86400)


def red_subjects(cdir: pathlib.Path, every: Iterable[Job]) -> set[str]:
    """The subjects the standing MAIN RED records of the lanes name (`<coord>/train-lane/*/main-red.json`): the fix
    branch of each record's base, and the subject and branch of the job it names or its base's (`main_red` reads them
    from the record for as long as it stands, whatever the survey lists)."""
    import train_lane  # noqa: PLC0415  (the record's name; it imports this module back)
    import train_state  # noqa: PLC0415  (the lanes' directory)
    by_id = {j.id: j for j in every}
    out: set[str] = set()
    for path in sorted((cdir / train_state.LANES).glob(f"*/{train_lane.MAIN_RED}")):
        rec = coord.read_json(path, None)
        if not isinstance(rec, dict):
            continue
        base = str(rec.get("base") or "")
        out.add(main_branch(base))
        for job in filter(None, (by_id.get(str(rec.get("job") or "")), by_id.get(main_id(base)))):
            out |= {job.subject, job.branch or job.subject}
    return out


def job_file_names(cdir: pathlib.Path, job: Job) -> list[str]:
    """The names of the files of the jobs directory that are the job's, in the order of a move: its brief and each
    start's prompt, then its record, so a move cut short leaves the record where a reader still finds the job."""
    brief = [pathlib.Path(job.brief).name] if job.brief and pathlib.Path(job.brief).parent == jobs_dir(cdir) else []
    return [*brief, *(f"{job.id}-{n}.md" for n in range(job.resumes + 1)), f"{job.id}.json"]


def move_job(names: Iterable[str], src: pathlib.Path, dst: pathlib.Path) -> None:
    for name in names:
        if (src / name).is_file():
            os.replace(src / name, dst / name)


def retire(cdir: pathlib.Path, job: Job) -> pathlib.Path | None:
    """Move the job's files (`job_file_names`) to the retired store's directory of the month it was registered in,
    under the record's lock, where the record is read again: one another step retired since `job` was read is gone,
    and nothing is moved. -> the retired record, None when this call moved none."""
    to = retired_dir(cdir) / time.strftime("%Y-%m", time.gmtime(job.started))
    to.mkdir(parents=True, exist_ok=True)
    with coord.locked(jobs_dir(cdir), f"{job.id}.lock"):
        found = get(cdir, job.id)
        if found is None:
            return None
        move_job(job_file_names(cdir, found), jobs_dir(cdir), to)
    return to / f"{job.id}.json"


def revive(cdir: pathlib.Path, job_id: str) -> Job | None:
    """THE ONE DOOR BACK (module doc, THE RETIRED STORE): the retired job of that id, its files moved back beside the
    live ones, or None when the store has none. The caller holds the record's lock (`register`)."""
    record = retired_record(cdir, job_id)
    job = read(record) if record is not None else None
    if record is None or job is None:
        return None
    move_job(job_file_names(cdir, job), record.parent, jobs_dir(cdir))
    return get(cdir, job_id)


def retire_step(cdir: pathlib.Path, rows: list[dict[str, Any]], now: float, say: Callable[[str], None]) -> list[str]:
    """THE JOBS STEP'S HOUSEKEEPING (module doc, THE RETIRED STORE), after the close: every job of this account (and
    every job that names none) the lanes read no more (`retirable`) is moved to the retired store, and a step that
    retired any says so once and journals it once. A survey with no row is no evidence that a subject is closed: it
    retires nothing. A subject a standing MAIN RED record names is read too (`red_subjects`). -> the ids retired."""
    live = {str(r.get("name") or "").removeprefix("origin/") for r in rows} - {""}
    mine = owner.mine(cdir)
    retired: list[str] = []
    every = load(cdir) if live else []
    live |= red_subjects(cdir, every) if every else set()
    for job in every:
        if job.account in (None, mine) and retirable(job, live, now):
            try:
                moved = retire(cdir, job)
            except OSError as exc:
                say(f"jobs: {job.id}: not retired ({type(exc).__name__}: {exc})")
                continue
            retired += [job.id] if moved is not None else []
    if retired:
        import train_state  # noqa: PLC0415  (the account lane's journal of events that belong to no train)
        say(f"jobs: retired {len(retired)} job(s) the lanes read no more, each ended over {RETAIN_DAYS} days ago, to "
            f"{retired_dir(cdir)}")
        train_state.lane_event(cdir / train_state.LANES / mine, now, "jobs-retired", jobs=len(retired),
                               first=retired[0], last=retired[-1])
    return retired


def close_step(cdir: pathlib.Path, rows: list[dict[str, Any]], fx: CloseEffects, tip_of: Callable[[str], str | None],
               now: float, say: Callable[[str], None], also: Iterable[Subject] = ()) -> None:
    """THE JOBS STEP'S CLOSE (8.3) over the effects `fx`: every subject past its report's head, every turned-back one
    whose job returned DONE, every parked one whose `decide` job returned DONE and every LANDED one whose job returned
    DONE (`subjects`), then the subjects `also` (the branch of every `main` job that returned DONE, `main_subjects`), is
    closed (`close_tip`), each close that did something is said, and the job a CLOSED close answers is marked closed
    (`close_job`). A close that raises is said, and the next subject goes on."""
    for s in [*subjects(rows, load(cdir), tip_of, now, say), *also]:
        try:
            c = close_tip(s, fx)
        except (OSError, ValueError) as exc:
            say(f"jobs: {s.branch}: the tip was not closed ({type(exc).__name__}: {exc})")
            continue
        if c.state != "NOTHING":
            say(f"jobs: {s.branch}: close_tip {c.state}: {c.why}")
        if c.state == "CLOSED" and s.job:
            close_job(cdir, s.job, c.tip, now)


# ── the command ─────────────────────────────────────────────────────────────────────────────────────────────────────
def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help=f"coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb", required=True)
    r = sub.add_parser("register")
    r.add_argument("--subject", required=True)
    r.add_argument("--role", required=True, choices=[x for x in ROLES if x not in LANE_ROLES],
                   help=f"a `{DECIDE}` job starts through `decide`, which refuses a branch the survey does not read "
                        f"parked; `{TURN_BACK}`, `{RED_GATE}`, `{REFUSAL}` and `{MAIN}` jobs are the lanes' own")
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
    ls = sub.add_parser("list")
    ls.add_argument("--retired", action="store_true", help="the retired store's jobs, in place of the live ones")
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
            if WRITES[a.role] and not a.worktree:
                ap.error(f"a {a.role} job writes its worktree, and its agent never starts without one: name it "
                         "(--worktree; DESIGN-landing-pipeline.md section 9.1)")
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
    for j in load_retired(cdir) if a.retired else load(cdir):
        print(f"{j.id}: {j.role} of {j.subject}: {narration(j, now)}, resumes {j.resumes}, last act "
              f"{(now - last_act(j)) / 60:.0f} min ago{', worktree ' + j.worktree if j.worktree else ''}")
    return 0


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
