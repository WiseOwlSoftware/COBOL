#!/usr/bin/env python3
"""review_lane.py — THE LOOP'S REVIEW LANE: every branch the survey lists WAITING FOR REVIEW gets ONE read-only
`cobol-reviewer` in its own headless session, and every CONFLICT, REFUSAL or BOUNCE stop and review FINDINGS verdict gets ONE
`cobol-finisher`, the moment each is ready and while whatever unit runs keeps running (DESIGN-orchestrator-loop.md section 4.9.1). Every
TURNED BACK branch (a report a lane turned SPLIT) gets ONE `cobol-finisher` as a job (jobs.turn_back, jobs.py run), from
the lane's own brief (`turn_back_prompt`; DESIGN-landing-pipeline.md section 7.4), and so does MAIN RED, the train lane's
record of checks that fail at origin/main alone: ONE `cobol-finisher` job for `main` on the lane's own branch
(jobs.main_red, `start_main`, `main_prompt`; DESIGN-landing-pipeline.md section 4.1), first of this lane's starts. The
sibling of land_lane.py (the landing lane) and built the same way: deterministic, state on disk, a detached runner per
agent. The lane DISPATCHES agents; it decides nothing a script cannot.

    python scripts/orchestrator/review_lane.py tick [--repo DIR] [--claude EXE] [--max-agents N] ...
    python scripts/orchestrator/review_lane.py status [--json]      one line per kind of agent of a branch, and per hold
    python scripts/orchestrator/review_lane.py collect <branch> ... the enqueue unit has handled these holds
    python scripts/orchestrator/review_lane.py --self-test

⛔ WHY. Pending branches must get to main efficiently.
A branch DONE outside a rolling wave (an attended branch, a finisher's new tip, a lane's notes
branch) was reviewed only when the loop's next `enqueue` unit ran, and units run one at a time: that day's ran 3,308 s,
4,579 s and over two hours. `fix-self-test-wall-leads` was DONE at ~14:00 and still WAITING FOR REVIEW at 16:00, until
the operator dispatched its reviewer by hand (CLEAN in 187 s). The landing lane already starts every WAITING TO LAND
branch within its tick; this lane does the same for the two steps before it that need a model. The enqueue unit keeps
the finishers of every other stop, the leads and the records; it does not start reviews, CONFLICT, REFUSAL or BOUNCE
finishers.

WHAT THIS LANE STILL OWNS: the state machine of a branch's review, one step per tick: which branch gets a
reviewer or a finisher, its agents' jobs, holds and stamps. Its cadence is the landing driver's (landing_driver.py): the
driver's `review` step runs this tick right after its `land` step, again within 30 s while a path is in flight, and reads
this lane's own finisher rules (`conflict_cause`, `plan_conflict`, `stop_cause`, `plan_stop`, `plan_findings`) to know a
finisher is due.

THE TICK follows the landing lane's (the landing driver runs it right after its `land` step), because it reads
the survey that tick wrote (`<coord>/land-lane/survey-<this account's lane>.json`; a survey older than land_lane.SURVEY_MAX_AGE_MIN launches nothing)
and no second survey is taken. In order:
  1. ADOPT each run record (the record of an agent that is not a job) as its job, once (`adopt_runs`). Every ENDED job of
     the lane is JUDGED once: a CONFLICT finisher that ended with its branch's head unchanged, or that its recovery
     PARKED at the head the branch still stands at, is a HOLD (the enqueue unit decides: a stop resolved with no commit
     is re-armed, `land_lane.py rearm`); a finisher that moved the head is published or held (`publish`: origin must hold
     its end head); a branch waiting on the lane with no agent and no hold for IDLE_ALERT_MIN is a STALL (`stalled`: said
     and mailed once per head); a review that ended with no verdict at its head just counts toward ATTEMPT_LIMIT. A job
     whose agent DIED is no step of this lane: the landing lane's jobs step resumes it (jobs.recover), then parks it.
  2. Stops and the budget: under a stop addressed to the tick's lane (land_lane.loop_stop: the owner's global stop, or the
     loop's STOP or its fleet stop for the loop's lane), or when
     budget.py's decision is not `go`, no agent starts (a running one is stopped by its own runner on a stop file, or
     finishes). The landing lane spends no tokens and ticks through a budget hold; this lane spends the loop's.
  3. LAUNCH, at most MAX_AGENTS jobs with no result at once (reviewers and finishers share the cap), the CONFLICT,
     REFUSAL and BOUNCE finishers first (a stopped or bounced landing, already past its gate and review, costs most to
     leave), then the reviews in survey order. Each candidate is decided by `plan_review` / `plan_conflict` / `plan_stop`,
     from the disk: the survey row, this lane's jobs, and every findings file that names the branch (the lease below). The tip is read again just before the launch; a branch that
     moved since the survey is left for the next tick. The free slots count STARTS: a candidate whose start its worktree
     refuses, or that is left for the next tick, takes none, and the next candidate is tried. A job registered and never
     started that the lane moved past (jobs.overtaken: a newer job of its branch, or a head that is not the branch's
     tip) is ENDED OVERTAKEN before the candidates are read, never started (`end_overtaken`). A branch another account owns, or whose owner cannot be read,
     reads OTHER ACCOUNT or OWNER UNKNOWN in the survey (owner.py) and no `findings_file`, so it is no
     candidate of any arm, and the tick says each one it passes over (`owner.passed_over`).

THE LEASE, per branch HEAD (review_findings.py is the one reader of the findings files, `rounds`):
    a job of this lane with no result at the head                 wait (alive, or dead and resumed by the jobs step)
    any findings file with a VERDICT at the head                 reviewed: its reviewer stamps the report (nothing to
                                                                 start); a verdict older than STAMP_GRACE_MIN whose stamp
                                                                 never came is STAMPED BY THE LANE, whichever file holds it
    a foreign `start` at the head, no verdict, younger than the  wait: another reviewer runs (an enqueue unit's or an
    reviewer's deadline (`deadline_min`)                         operator's; the survey cannot tell it from a branch
                                                                 waiting for one)
A fresh report waits for nothing: since no rolling wave reviews its own DONE branch, nothing else is about
to start a reviewer for it, and the lane reviews it in the tick that first reads it.
    the lane's own unfinished round, no reviewer job running     START THE ROUND AGAIN (a reviewer that ENDED, STALLED or
                                                                 STOPPED, before its verdict: its recorded findings stand,
                                                                 `review_findings.py start` allows it)
    an UNCOLLECTED hold at the head                              wait for the enqueue unit's `collect`: after a torn-file
                                                                 hold its hand-dispatched reviewer records in the lane's own
                                                                 file, where no lease is granted
    ATTEMPT_LIMIT reviewer jobs ENDED with no verdict at the     HOLD (the enqueue unit's; the operator is told once)
    head, or one whose recovery PARKED it there
RESTART-SAFE: the lane's own findings file is `<coord>/scratch/review-<branch slug>.jsonl`. A reviewer killed mid-append
leaves it torn at its last line; the tick mends exactly that (`review_findings.repair_interrupted_append`) and starts the
round again, through `last_verdict`'s own reading rules: a torn file is never read for a verdict. Any other tear is a
HOLD for the operator. Nothing is repaired by hand. A reviewer whose agent DIED is not started again from nothing: the
jobs step resumes its own session at its round (jobs.recover), RESUME_MAX times, then parks it, and the lane holds.

ROUNDS (the review skill's branch form): round 1 reviews the whole branch (origin/main...head); a later round (a finisher
committed on a branch the lane reviewed) reviews the diff since the head the previous round reviewed. The blocking
severities are `critical,high,medium` for rounds 1..REVIEW_FIX_ROUNDS and `critical,high` after (review_findings.
BLOCKING_DEFAULT / BLOCKING_AT_CAP: a finding that cannot be answered any more becomes a lead).

THE FINDINGS FINISHER (a review and merge must not need hours of
waiting): a branch whose review FINDINGS stamp covers its tip is a DECISION row the survey gives a `findings_file`
(prune_worktrees.lane_findings_file: a worktree, a report, and a last verdict a finisher can still answer,
review_findings.finisher_due: blocking findings, not the capped round). The lane starts ONE `cobol-finisher` for it per
head (`plan_findings`), before the reviews and after the conflict finishers, with the findings file and round in its
prompt; one that ends with the head unchanged is tried once more, then a FINDINGS HOLD (the operator told once; so
is one its recovery parked) that hands the branch back to the planner (`prune_worktrees.findings_handed_back`, read by lane_findings_file). A
finisher of any arm that ENDED with the head moved, by its own commits or by anyone's, is closed at the tip by the landing
lane's jobs step whatever its report reads (jobs.exit_answer, DESIGN-landing-pipeline.md section 8.3): written DONE, the
branch reads WAITING FOR REVIEW and the lane reviews that tip at once, the next round of the file whose verdict the finisher answered (`review_file`), until CLEAN
or the capped round, which stays the planner's: it plans a finisher for a FINDINGS branch only when the lane does not
answer it (plan_wave `lane_findings`, prune_worktrees.lane_findings_file, the same function), so no two dispatch.

THE CONFLICT FINISHER: an exit-4 landing attempt, or a pull request the queue BOUNCED as
DIRTY, or a QUEUED one whose head conflicts with an entry ahead of it (the survey's FORESEEN CONFLICT), gets
ONE `cobol-finisher` per head whose prompt carries `land_lane.py conflict-brief <branch>` verbatim. The lane
COLLECTS the exit-4 attempt when it starts the finisher (the unit need not dispatch it). The finisher's commits are
unreviewed: the branch reads WAITING FOR REVIEW and this lane reviews the new tip, then the landing lane lands it.

THE REFUSAL FINISHER (DESIGN-landing-pipeline.md section 7.4, the STOPPED row): an exit-6 landing attempt (a landing check
refused the branch, or NO ENTRY) with the branch still at its end head gets ONE `cobol-finisher` per head, a train's
branch as any other: the refusal leaves the train's report, its members' reports, its gate record and its review as
they are. Its prompt carries the attempt's brief (`refusal_brief`: its verdict line and the refusing check's own lines
of its log, `enqueue.refusing_output`), and the lane COLLECTS the exit-6 attempt when it starts it. Its commits take the
conflict finisher's road: the lane closes the tip (a gate when no GREEN record covers it, jobs.close_tip), this lane
reviews the new commits, the landing lane lands it. One that ends with the head unchanged is tried once more; then the
stop's recovery is exhausted: a REFUSAL HOLD (the enqueue unit's or the operator's), and a released train's branch is
PARKED with it (`park_train`, train.park_released: its report shelved, so the planner offers its members, at the tips the
train merged, to the next train).

THE BOUNCE FINISHER (DESIGN-landing-pipeline.md section 7.4, the BOUNCED row): a pull request the merge queue removed,
whose branch the survey reads BOUNCED at the head its latest landing attempt queued, not DIRTY and with no foreseen
conflict (those are the conflict finisher's), and whose queue watch ENDED at a merge-group red the landing lane leaves to
a finisher (land_lane.bounce_stop: every red `bounce_step` ends the watch at but a HOLD_BOUNCE, which waits for its
cause's fix on main and is the operator's alert), gets ONE `cobol-finisher` per head, a train's branch as any other's.
Its prompt carries the bounce's own record (`bounce_brief`: the watch's last reading and each red it recorded, verbatim,
with the failed merge-group run and where that run's results are in the worktree, gate_host.CI_BOUNCE_RESULTS, which the
finisher's gate runs first). The lane collects NOTHING when it starts it: the ENQUEUED attempt's leads and landing
record stay the enqueue unit's. Its commits take the conflict finisher's road. Its recovery is the refusal finisher's
(`plan_stop`): one that ends with the head unchanged is tried once more, then a BOUNCE HOLD (the enqueue unit's or the
operator's: a bounce resolved with no commit is re-armed, `land_lane.py rearm`), and the hold PARKS NOTHING: a train
dissolved for a red its Windows gate cannot see would be built, gated, reviewed and bounced again, so it stays held, a
train, for the operator.

THE AGENTS ARE JOBS (DESIGN-landing-pipeline.md section 8.1). `launch` registers each agent as a job (jobs.register:
the role JOB_ROLE names, the round and findings file, the brief beside the job record, the deadline of the section 7.4
row whose owner step it is (`deadline_min`), and `ends_at_exit`: its exit is its result) and starts it
(jobs.start_registered): `jobs.py run`, detached through scripts/detached.py, is the one runner of every job. It starts
`claude -p --agent <role>` in the main checkout with the prompt on stdin and its stream-json in the job's log, under the
loop's account (the supervisor exports it to this tick: CLAUDE_CONFIG_DIR is inherited), marked a loop session
(jobs.LANE_UNIT), ends it past its deadline (STALLED: a review read as no verdict) or on a loop stop (STOPPED), and
records the end: rc, the end head and, for a review, the verdict the findings file holds (jobs.end_start: the job is
ENDED). Each agent's prompt names its OWN scratch directory, created before it starts
(`<coord>/scratch/<review|conflict|refusal|bounce|findings>-<branch slug>/`, MANDATORY-PRACTICES P16), and the role's hook
(scripts/hooks/own_scratch.py) refuses a call that names the session scratchpad.

STATE: each agent is a job, `<coord>/jobs/<id>.json` (jobs.py), <id> = `<n>-<UTC stamp>-<kind>-<slug>` (n: the NUMBER,
one past every job of the lane's, taken under the tick lock), its brief `<coord>/jobs/<id>-brief.md`, the prompt of each
start beside it and a log per start in `<coord>/logs/`. Under `<coord>/review-lane/`:
  runs/<id>.json    a run record, the record of an agent that is not a job: `adopt_runs` turns each into its job once
                    and removes it, and nothing else reads it
  prompts/<id>.md   those runs' prompts: an adopted job's brief
  holds/<slug>.json what only the enqueue unit or the operator can resolve: branch, head, why, at, collected. Written by the
                    tick (`hold`, `drop_stale_holds`) and marked collected by `collect` (`land_lane.update`), each under
                    the hold's own lock, `holds/<slug>.lock`, so no write undoes another's.
  last-tick.json    when the lane last ticked (`status` says a lane that is not ticking, the enqueue unit ticks it once)
  tick.lock         an OS lock: one tick at a time; a tick that finds it held waits for it up to the landing lane's
                    bound (land_lane.take_tick_lock, DESIGN-landing-pipeline.md section 9.3)
`agent_work` is next_unit.py's reader: the enqueue unit starts for a hold, or for review-lane work while the lane is not
ticking.

Exit: 0 done (a tick already running included) · 1 a launch failed (printed; the supervisor never treats it as fatal) ·
2 usage.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import os
import pathlib
import re
import subprocess
import sys
import time
import uuid
from typing import Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import jobs  # noqa: E402  (every agent of the lane is a job: its record, its runner, its recovery)
import landing_states  # noqa: E402  (section 7.4's states: a TURNED BACK row's deadline; 7.5's held branches)
import owner  # noqa: E402  (THE owning account of a branch: the lane reviews only its own)
import land_lane  # noqa: E402  (the lane record's one writer, its stops, its survey, its attempts, the tick lock's take)
import reports as reports_mod  # noqa: E402  (the turn-back headings: reports.TURN_BACKS)
import review_findings  # noqa: E402  (the one reader of the findings files)
import train  # noqa: E402  (a released train's park, train.park_released; a worktree git refuses, train.TrainError)
from enqueue import EXIT_REFUSED, refusing_output  # noqa: E402  (the landing's refusal and its one reader of the refusing lines)
from detached import spawn_detached  # noqa: E402  (THE one way a process outlives its caller)
from standard_streams import ensure_utf8  # noqa: E402

#: The directory of the lane's run records, the record of an agent that is not a job: `adopt_runs` turns each one into
#: its job once and removes it, and nothing else reads it.
LEGACY_RUNS = "runs"
IDLE = "idle"
TICK_LOCK = "tick.lock"
LAST_TICK = "last-tick.json"
REVIEW, CONFLICT, FINDINGS = "review", "conflict", coord.REVIEW_LANE_FINDINGS
#: The finisher of a REFUSAL stop: an exit-6 landing attempt (a landing check refused the branch, or NO ENTRY).
REFUSAL = "refusal"
#: The finisher of a BOUNCE stop: a pull request the merge queue removed, whose queue watch ended at a merge-group red the
#: landing lane leaves to a finisher (land_lane.bounce_stop).
BOUNCE = "bounce"
#: A TURNED BACK branch's finisher (DESIGN-landing-pipeline.md section 7.4): a job (jobs.py), never a run record.
TURN_BACK = jobs.TURN_BACK
#: The finisher of `main` itself while the train lane's MAIN RED record stands (DESIGN-landing-pipeline.md section 4.1):
#: a job (jobs.main_red), never a run record.
MAIN = jobs.MAIN
#: A lane job registered with its command and brief and never started (jobs.due): a red gate's finisher at the lane's
#: close (DESIGN-landing-pipeline.md section 8.3), or a job whose own starter did not start it. Its START is this lane's.
DUE = "due"
#: The survey states this lane acts on for a branch's owner (a review, a conflict finisher): a row another account owns,:
# or whose owner cannot be read, that reads one of these for its owner is passed over with a line.
REVIEWS = ("WAITING FOR REVIEW", "STOPPED", "BOUNCED")
#: The agent each kind runs: `.claude/agents/<role>.md` (its model, effort, hooks and turn cap are the role's own).
ROLE = {REVIEW: "cobol-reviewer", CONFLICT: "cobol-finisher", FINDINGS: "cobol-finisher", REFUSAL: "cobol-finisher",
        BOUNCE: "cobol-finisher", TURN_BACK: "cobol-finisher", MAIN: "cobol-finisher"}
#: The kinds whose agent commits (every kind but the review; the turn-back's job is jobs.turn_back's and `main`'s is
#: jobs.main_red's): an ENDED job of one that moved its branch's head is checked until origin holds that head
#: (`moved_unpublished`, `unpublished_note`).
FINISHERS = frozenset(ROLE) - {REVIEW, TURN_BACK, MAIN}
#: Each kind's agent is a job of this role (jobs.ROLES; DESIGN-landing-pipeline.md section 8.1), registered by `launch`
#: with `ends_at_exit`: its exit is its result. `agents` reads the lane's own among every job.
JOB_ROLE = {REVIEW: "reviewer", CONFLICT: "conflict", FINDINGS: "findings", REFUSAL: jobs.REFUSAL, BOUNCE: "bounce"}
KIND = {role: kind for kind, role in JOB_ROLE.items()}
#: The section 7.4 state whose owner step each kind's job is: its row's deadline is the job's (`deadline_min`), so
#: landing_states.STATES holds the one copy of each kind's deadline.
STATE_OF = {REVIEW: "WAITING FOR REVIEW", FINDINGS: "FINDINGS", CONFLICT: "STOPPED", REFUSAL: "STOPPED",
            BOUNCE: "BOUNCED"}
#: The landing exit whose STOPPED attempt each stop finisher takes (DESIGN-landing-pipeline.md section 7.4).
STOP_EXIT = {CONFLICT: land_lane.EXIT_CONFLICT, REFUSAL: EXIT_REFUSED}
#: The conflicted paths a tool regenerates or re-applies rather than a person resolving them (finisher-brief.md, CONFLICT:
#: inventory and code-read JSON through record_verdicts.py and code_reads.py, the architecture edges by their ratchet, the
#: runtime ABI pin by abi_pin.py, a PublicAPI baseline keeping both sides' symbols, and the registers, DEVLOG and kb/Work).
TOOL_RESOLVED = re.compile(r"^(tests/version-matrix/(inventory|code-reads-\d{4})/|docs/rearchitecture/architecture-edges\.json$"
                           r"|src/WiseOwl\.Cobol\.Runtime/RuntimeAbi\.pin$|DEVLOG/|kb/Work/)|(^|/)PublicAPI\.[A-Za-z]+\.txt$")
#: A conflict that leaves at most this many files to resolve by hand is mechanical, and its finisher runs on LIGHT_MODEL; a
#: larger one, or one whose files cannot be read, runs on the role's own model (Opus). A finisher is a large share of the
#: usage, so a mechanical conflict runs on the lighter model (kb/Work PB6970).
LIGHT_CONFLICT_MAX = 3
LIGHT_MODEL = "sonnet"
#: Concurrent agents (reviewers and finishers together). The landing lane's gates are capped by the gate slot; the agents
#: are capped here, and each one's tokens are the loop's (budget.py decides before any starts).
MAX_AGENTS = 3
#: A verdict this young is left to its own reviewer to stamp (module doc, THE LEASE); an older unstamped one the lane stamps.
STAMP_GRACE_MIN = 5
#: Reviews that may END WITH NO VERDICT at one head before the lane stops trying (a HOLD), and review, refusal and bounce
#: finishers that may END WITH THE HEAD UNCHANGED at one head. A job the loop's own stop ended (STOPPED) is not one: it
#: was cut off from outside, and the next tick starts it again. A job whose agent died is no attempt: it is resumed
#: (jobs.recover), and one its recovery PARKED is a HOLD at once.
ATTEMPT_LIMIT = 2
#: Review finisher rounds a branch is given: rounds above it block on BLOCKING_AT_CAP.
REVIEW_FIX_ROUNDS = 2
#: The lane has not ticked in this long: `agent_work` hands its work to the enqueue unit (which ticks it once).
LANE_STALE_MIN = land_lane.SURVEY_MAX_AGE_MIN
#: A branch waiting on the lane with no agent and no hold this long is a STALL: said and mailed once (`stalled`).
IDLE_ALERT_MIN = 60

Say = Callable[[str], None]


# ── the state ──────────────────────────────────────────────────────────────────────────────────────────────────────
def lane_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / coord.REVIEW_LANE_DIR


def findings_path(cdir: pathlib.Path, branch: str) -> pathlib.Path:
    """The lane's own findings file for a branch: `review-<branch slug>.jsonl` in the coordination scratch, the name
    `review_findings.NAMED_FINDINGS` reads back to its branch (units/enqueue.md's own convention)."""
    return cdir / "scratch" / f"review-{land_lane.slug(branch)}.jsonl"


def scratch_path(cdir: pathlib.Path, kind: str, branch: str) -> pathlib.Path:
    """The agent's OWN scratch directory (MANDATORY-PRACTICES P16): `<kind>-<branch slug>` in the
    coordination scratch, beside the reviewer's findings file (that file's name without `.jsonl`). Every agent writes what it
    keeps outside its worktree here and nowhere else, so two agents of the lane never share a folder, nor use the session's."""
    return cdir / "scratch" / f"{kind}-{land_lane.slug(branch)}"


def agents(js: list[jobs.Job]) -> list[jobs.Job]:
    """The lane's own agents among `js` (jobs.load: oldest start first): the jobs whose exit is their result, of a role
    of a kind of this lane (JOB_ROLE). A job of the same role that returns through `jobs.py finish` (the enqueue unit's)
    is not the lane's."""
    return [j for j in js if j.ends_at_exit and j.role in KIND]


def kind_of(j: jobs.Job) -> str:
    return KIND[j.role]


def mine(js: list[jobs.Job], branch: str, kind: str) -> list[jobs.Job]:
    return [j for j in js if j.subject == branch and j.role == JOB_ROLE[kind]]


def at_work(j: jobs.Job, now: float | None = None) -> str:
    """What the tick's lines say of a job with no result (`plan_review` and its siblings): `is running` while it is
    alive or dead (the jobs step resumes a dead one), else what it waits for in the words of the one reader of a job
    (jobs.narration): an operator's hold on its worktree, its worktree's refusal of its start, or its first start."""
    word = jobs.narration(j, time.time() if now is None else now)
    return "is running" if word in ("alive", "DEAD") else f"is not running: {word}"


def end_word(j: jobs.Job, now: float | None = None) -> str:
    """How a job of the lane stands, in the status line's words: RUNNING while it has no result (alive, or dead and
    resumed by the jobs step) unless it waits (jobs.narration: held by the operator, in the hold's words; waiting for
    its worktree, in the refusal's; registered and not started), PARKED by its recovery, who ended it (STALLED,
    STOPPED, DIED), or its exit code."""
    if j.outcome is None:
        stands = jobs.narration(j, time.time() if now is None else now)
        return "RUNNING" if stands in ("alive", "DEAD") else stands
    if j.outcome != jobs.ENDED:
        return j.outcome
    return j.end or f"exit {j.rc}"


def deadline_min(kind: str) -> int:
    """The minutes one start of a `kind` job runs before its runner ends it STALLED (jobs.run_job): the deadline of the
    section 7.4 row whose owner step it is (STATE_OF). A reviewer's is also how long another reviewer's open `start`
    is a lease (`standing`)."""
    return int(landing_states.STATES[STATE_OF[kind]].deadline_min)


def same_commit(a: str | None, b: str | None) -> bool:
    """Two spellings of one commit: the findings files record the head a reviewer was given, full or abbreviated."""
    return bool(a) and bool(b) and (a.startswith(b) or b.startswith(a))


def minutes_since(iso: str, now: dt.datetime) -> float:
    return (now - dt.datetime.fromisoformat(iso)).total_seconds() / 60


# ── the decisions ──────────────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class Plan:
    launch: bool
    why: str
    round: int = 0
    prev_head: str | None = None
    hold: bool = False   # not a wait: only the enqueue unit or the operator resolves it
    stamp: pathlib.Path | None = None   # a findings file holds the verdict at the head, the report lacks its stamp
    findings: str | None = None   # the findings file: a review's round is recorded in it, a findings finisher answers its verdict


def blocking_for(rnd: int) -> str:
    return ",".join(review_findings.BLOCKING_DEFAULT if rnd <= REVIEW_FIX_ROUNDS else review_findings.BLOCKING_AT_CAP)


def standing(row: dict[str, Any], cdir: pathlib.Path, now: dt.datetime, own: pathlib.Path) -> Plan | None:
    """Is a review of the row's tip already done or being done (THE LEASE, module doc)? Reads every findings file that
    names the branch, the lane's own and another reviewer's alike. The lane's own unfinished round is NOT a lease (the
    caller found no reviewer job of the lane with no result): it is the round to start again. A torn file is not read
    (the survey holds the branch it names)."""
    for path in review_findings.findings_files(cdir / "scratch"):
        rs = review_findings.rounds(path, row["name"])
        for x in rs or []:
            if not same_commit(x.head, row["tip"]):
                continue
            if x.verdict:
                # The survey reads only the report's stamp, so a verdict whose stamp never came (the reviewer was killed
                # between the two) is stamped by the lane, from any file, once it is older than the grace in which its own
                # reviewer stamps it. `stamp` writes the file's NEWEST verdict: only the file's newest round may be
                # stamped.
                if x.round != max(y.round for y in rs if y.verdict):
                    continue
                if minutes_since(x.ended, now) < STAMP_GRACE_MIN:
                    return Plan(False, f"reviewed: {path.name} round {x.round} has its {x.verdict} at this head, "
                                       f"{max(minutes_since(x.ended, now), 0):.0f} min ago; its reviewer stamps it")
                return Plan(False, f"reviewed: {path.name} round {x.round} has its {x.verdict} at this head, unstamped", stamp=path)
            if os.path.normcase(str(path)) != os.path.normcase(str(own)) \
                    and minutes_since(x.started, now) < deadline_min(REVIEW):
                return Plan(False, f"a reviewer ({x.reviewer}, {path.name} round {x.round}) started "
                                   f"{minutes_since(x.started, now):.0f} min ago and has no verdict yet")
    return None


def review_file(cdir: pathlib.Path, branch: str, js: list[jobs.Job]) -> pathlib.Path:
    """The findings file the lane records `branch`'s next review round in: the file whose FINDINGS verdict the lane's
    latest findings finisher answered (the lane's own, or an older wave's `review-w<wave>-<letter>.jsonl`), so its
    re-review is that file's round k+1 over the diff since the head round k reviewed, and the rounds cap counts on
    in that file; else the lane's own file (`findings_path`)."""
    answered = [j for j in mine(js, branch, FINDINGS) if j.findings]
    return pathlib.Path(str(answered[-1].findings)) if answered else findings_path(cdir, branch)


def plan_review(row: dict[str, Any], cdir: pathlib.Path, js: list[jobs.Job], now: dt.datetime,
                say: Say) -> Plan:
    """What the lane does about a branch WAITING FOR REVIEW at `row['tip']` (module doc: THE LEASE, ROUNDS), from the
    lane's jobs (`agents`): one with no result has the branch (alive, or dead and resumed by the jobs step)."""
    tip, branch = row["tip"], row["name"]
    ours = mine(js, branch, REVIEW)
    if reviewing := [j for j in ours if j.outcome is None and same_commit(j.head, tip)]:
        return Plan(False, f"its reviewer {at_work(reviewing[-1], now.timestamp())}")
    if finishing := [j for j in js if j.outcome is None and j.subject == branch and j.role != JOB_ROLE[REVIEW]]:
        return Plan(False, f"its finisher {at_work(finishing[-1], now.timestamp())}: its commits are reviewed when it "
                           "returns")
    own = review_file(cdir, branch, js)
    other = standing(row, cdir, now, own)
    if other:
        return other
    # An uncollected hold at the head is the enqueue unit's: it dispatches a reviewer by hand into the hold's own findings
    # file, which for a torn-file hold is the lane's OWN file (so `standing` leases nothing there, and once the operator
    # mends it the unit's open round would read as a killed round of the lane's: a second reviewer of the same round).
    # The lane waits for `collect`, whatever the hold's reason.
    open_hold = next((h for h in coord.review_lane_holds(cdir) if h["branch"] == branch and same_commit(h.get("head"), tip)
                      and not h.get("collected")), None)
    if open_hold:
        return Plan(False, f"held at this head until the enqueue unit collects it ({open_hold['why']})", hold=True)
    # No report grace: no rolling wave reviews its own branch any more, so a fresh DONE report has no other
    # reviewer coming, and the branch is reviewed in this tick.
    # A reviewer ended by a loop stop (STOPPED) failed at nothing: the stop restarts the round, however often it came. One
    # whose agent died was resumed, not started again (jobs.recover): once its recovery PARKED it, the lane holds.
    here = [j for j in ours if same_commit(j.head, tip)]
    if parked := [j for j in here if j.outcome == "PARKED"]:
        return Plan(False, f"its reviewer job {parked[-1].id} died with no verdict at {tip[:12]} and its recovery is "
                           f"exhausted ({parked[-1].why}; its logs: {', '.join(parked[-1].logs) or 'none'})",
                    hold=True, findings=str(own))
    failed = [j for j in here if j.outcome == jobs.ENDED and not j.verdict and j.end != jobs.STOPPED]
    if len(failed) >= ATTEMPT_LIMIT:
        return Plan(False, f"{len(failed)} reviewers ended with no verdict at {tip[:12]} ({end_word(failed[-1])})",
                    hold=True, findings=str(own))
    rounds = review_findings.rounds(own, branch)
    if rounds is None:
        mended = review_findings.repair_interrupted_append(own)
        if mended is None:
            return Plan(False, f"{own} is torn other than by a cut-off append: only the operator mends it "
                               f"({review_findings.remedy(own, None)})", hold=True, findings=str(own))
        say(f"review lane: {branch}: {own.name} was cut off mid-append by a killed reviewer; mended ({'; '.join(mended)})")
        rounds = review_findings.rounds(own, branch) or []
    done = [x for x in rounds if x.verdict]
    open_ = [x for x in rounds if not x.verdict]
    rnd = open_[-1].round if open_ else (done[-1].round + 1 if done else 1)
    prior = [x for x in done if x.round < rnd]
    prev = prior[-1].head if prior else None
    why = (f"round {rnd} again: its reviewer ended before a verdict" if open_ else
           f"round {rnd}: the branch moved past the head round {done[-1].round} reviewed" if done else "round 1")
    return Plan(True, why, rnd, prev, findings=str(own))


def stop_attempt(row: dict[str, Any], atts: list[dict[str, Any]], rc: int) -> dict[str, Any] | None:
    """The landing attempt that IS the row's stop of exit `rc` (STOP_EXIT: 4 CONFLICT, 6 REFUSAL): the branch's latest,
    ended `rc` with the branch still at its end head, a train's branch as any other. It is the only attempt the lane
    collects when it starts the stop's finisher: for a pull request the queue bounced DIRTY the latest attempt is the
    ENQUEUED one, whose leads and landing record the enqueue unit still owes."""
    last = atts[-1] if atts else None
    if row.get("state") == "STOPPED" and last and land_lane.finished(last) and last.get("rc") == rc \
            and row.get("tip") == last.get("end_head"):
        return last
    return None


def conflict_cause(row: dict[str, Any], atts: list[dict[str, Any]]) -> str | None:
    """Why the row is a CONFLICT stop at its tip, or None: the branch's latest landing attempt ended exit 4 (CONFLICT)
    with the branch still at that attempt's end head, or the survey reads its pull request DIRTY (BOUNCED)."""
    last = stop_attempt(row, atts, land_lane.EXIT_CONFLICT)
    if last:
        return f"the landing stopped CONFLICT (exit 4): {last.get('verdict') or 'no verdict line'}"
    if row.get("state") == "BOUNCED" and row.get("foreseen"):
        return f"the queue will remove its queued pull request for a merge conflict (foreseen, kb/Work PB3723): {row.get('why')}"
    if row.get("state") == "BOUNCED" and row.get("conflicts"):
        return f"the queue bounced its pull request as DIRTY: {row.get('why')}"
    return None


def attempt(j: jobs.Job) -> bool:
    """A job the lane's attempts at a head count (`plan_conflict`, `plan_stop`, `plan_findings`, `judge`): not one a loop
    stop cut off (STOPPED: started again, like a reviewer), and not one OVERTAKEN before it started (it ran nothing)."""
    return j.end != jobs.STOPPED and j.outcome != jobs.OVERTAKEN


def plan_conflict(row: dict[str, Any], js: list[jobs.Job]) -> Plan:
    """ONE conflict finisher per head: a job already started at this head (with no result, ended, or parked by its
    recovery) is never repeated; an ended or parked one that moved nothing is a hold (judge), a new head is a new case."""
    started = [j for j in mine(js, row["name"], CONFLICT) if same_commit(j.head, row["tip"]) and attempt(j)]
    if started:
        return Plan(False, f"its conflict finisher ({started[-1].id}) "
                           f"{at_work(started[-1]) if started[-1].outcome is None else 'already ran at this head'}")
    return Plan(True, "a conflict finisher")


def refusal_cause(row: dict[str, Any], atts: list[dict[str, Any]]) -> str | None:
    """Why the row is a REFUSAL stop at its tip, or None: the branch's latest landing attempt ended exit 6 (a landing check
    refused it, or NO ENTRY) with the branch still at that attempt's end head."""
    last = stop_attempt(row, atts, EXIT_REFUSED)
    return f"the landing was refused (exit 6): {last.get('verdict') or 'no verdict line'}" if last else None


def bounce_cause(row: dict[str, Any], atts: list[dict[str, Any]]) -> str | None:
    """Why the row is a BOUNCE stop at its tip, or None: the landing lane's one rule (land_lane.bounce_stop: the survey
    reads it BOUNCED, not DIRTY and with no foreseen conflict, at the head its latest landing attempt queued, and that
    attempt's queue watch ended at a merge-group red), less a red HELD for its cause's fix: a HOLD_BOUNCE waits for that
    fix on main, the operator's alert, which no finisher answers."""
    stop = land_lane.bounce_stop(row, atts)
    if stop is None or stop.held:
        return None
    pr = (stop.attempt.get("watch") or {}).get("pr") or stop.attempt.get("pr")
    return (f"the merge queue removed pull request #{pr} ({stop.red.get('removed')}) for a red of merge-group run "
            f"{stop.red.get('run')}, class {stop.red.get('class')}.")


def stop_cause(row: dict[str, Any], atts: list[dict[str, Any]]) -> tuple[str, str] | None:
    """(kind, why) of the row's REFUSAL or BOUNCE stop at its tip, or None: the stops whose recovery is `plan_stop`."""
    for kind, cause_of in ((REFUSAL, refusal_cause), (BOUNCE, bounce_cause)):
        if why := cause_of(row, atts):
            return kind, why
    return None


def plan_stop(kind: str, row: dict[str, Any], js: list[jobs.Job]) -> Plan:
    """What the lane does about a REFUSAL or BOUNCE stop (`kind`) at `row['tip']` (module doc, THE REFUSAL FINISHER and
    THE BOUNCE FINISHER): ONE finisher per head at once, a second where the first ended with the head unchanged (a
    finisher that moves the head leaves this head behind), then a HOLD: the stop's recovery is exhausted, as it is at
    once when the job's own recovery PARKED it (its agent died RESUME_MAX + 1 times). A finisher a loop stop cut off is
    started again."""
    here = [j for j in mine(js, row["name"], kind) if same_commit(j.head, row["tip"]) and attempt(j)]
    if running := [j for j in here if j.outcome is None]:
        return Plan(False, f"its {kind} finisher ({running[-1].id}) {at_work(running[-1])}")
    if parked := [j for j in here if j.outcome == "PARKED"]:
        return Plan(False, f"its {kind} finisher job {parked[-1].id} died with no result and its recovery is exhausted "
                           f"({parked[-1].why}): the stop's recovery is exhausted", hold=True)
    if len(here) >= ATTEMPT_LIMIT:
        return Plan(False, f"{len(here)} {kind} finishers ended at {row['tip'][:12]} with the head unchanged "
                           f"({end_word(here[-1])}): the stop's recovery is exhausted", hold=True)
    return Plan(True, f"a {kind} finisher" + (" again: the first ended with the head unchanged" if here else ""))


def refusal_brief(a: dict[str, Any]) -> str:
    """THE ATTEMPT'S BRIEF of a REFUSAL stop: its verdict line and the refusing check's own lines of its log
    (`enqueue.refusing_output`, never a passing check's). A log with none (NO ENTRY and DEVLOG STAMP FAILED refuse before
    any check runs) or one that cannot be read leaves the verdict line alone, and the brief says which."""
    head = (f"landing attempt {a.get('id')} ended exit {a.get('rc')}: {a.get('verdict') or 'no verdict line'} "
            f"(its log: {a.get('log')})")
    try:
        lines = refusing_output(pathlib.Path(str(a["log"])).read_text(encoding="utf-8", errors="replace")) \
            if a.get("log") else []
    except OSError as exc:
        return f"{head}\nIts log cannot be read ({type(exc).__name__}: {exc}): the verdict line is the refusal."
    if not lines:
        return f"{head}\nNo landing check's lines precede the refusal: the verdict line is the refusal."
    return f"{head}\nThe refusing check's own lines:\n" + "\n".join(lines)


def bounce_brief(stop: land_lane.BounceStop, worktree: str) -> str:
    """THE BOUNCE'S BRIEF: the landing lane's own record of the bounce (land_lane.bounce_stop), verbatim: the attempt that
    queued the pull request, the queue watch's last reading, and each merge-group red the watch recorded, oldest first
    (its run, GitHub's removal, its class and why, which name the red cases, and what the lane did); then where the
    failed run's test results are in the worktree (gate_host.CI_BOUNCE_RESULTS: the finisher's gate runs their classes
    first) and whose results they are by their provenance marker (queue_facts.bounce_source). The class and its why are
    the lane's words, never restated here."""
    import gate_host  # noqa: PLC0415  (scripts/: where a bounce's results land)
    import queue_facts  # noqa: PLC0415  (the one reader of the results' provenance marker)
    a = stop.attempt
    w = a.get("watch") or {}
    run = stop.red.get("run")
    dest = pathlib.Path(worktree) / gate_host.CI_BOUNCE_RESULTS
    src = queue_facts.bounce_source(dest)
    holds = ("it holds no merge-group run's results (no provenance marker)" if src is None else
             f"it holds merge-group run {src.run}'s results" + ("" if src.run == run else f", not run {run}'s"))
    reds = [r for r in w.get("reds") or [] if isinstance(r, dict)]
    return "\n".join([
        f"landing attempt {a.get('id')} queued pull request #{w.get('pr') or a.get('pr')} at {a.get('end_head')} (its log: "
        f"{a.get('log')}); its queue watch ended {w.get('state')} at {w.get('at')}: {w.get('why')}",
        "The watch's merge-group reds, oldest first (the run; GitHub's removal; the class: its why; what the lane did):",
        *(f"- run {r.get('run')}; {r.get('removed')}; {r.get('class')}: {r.get('why')}; {r.get('act')}"
          + ("" if r.get("ok", True) else " FAILED") for r in reds),
        f"The failed run's test results: {dest} (gate_host.CI_BOUNCE_RESULTS: your gate runs their classes first); "
        f"{holds}. `gh run view {run} --log-failed` names the failed job, step and test."])


def park_train(cdir: pathlib.Path, row: dict[str, Any], why: str, say: Say) -> pathlib.Path | None:
    """A released train's branch whose stop's recovery is exhausted is PARKED (`train.park_released`, an ensure): its
    report shelved under `## Parked`, so the planner offers its members to the next train. Any other branch is left as
    it is. A failure is said, and the next tick's hold tries again. -> the shelved report, or None."""
    try:
        shelved = train.park_released(row["name"], why, coord.reports_dir(str(cdir)))
    except (OSError, train.TrainError) as exc:
        say(f"review lane: {row['name']}: the train could not be parked ({type(exc).__name__}: {exc}); the next tick "
            f"tries again")
        return None
    if shelved is not None:
        say(f"review lane: {row['name']}: the train is PARKED ({shelved.name}): its members ride the next train")
    return shelved


def plan_findings(row: dict[str, Any], js: list[jobs.Job]) -> Plan:
    """What the lane does about a branch whose review FINDINGS stamp covers its tip (the survey's `findings_file`):
    ONE finisher per head at once, a second where the first ended with the head unchanged, then a HOLD, at once when the
    job's own recovery PARKED it. The verdict must be one a finisher can still answer (`review_findings.finisher_due`:
    FINDINGS with blocking findings, not the round after the last finisher): the capped round is the next wave's
    finisher's, as before."""
    file, branch, tip = row["findings_file"], row["name"], row["tip"]
    v = review_findings.last_verdict(pathlib.Path(file))
    if not review_findings.finisher_due(v):
        return Plan(False, f"{file} holds no verdict a review finisher answers ({(v or {}).get('verdict') or 'none'}"
                           f"{', capped' if v and v.get('capped') else ''}): the planner's")
    # a loop stop that cut a finisher off is no failure: started again, like a reviewer
    here = [j for j in mine(js, branch, FINDINGS) if same_commit(j.head, tip) and attempt(j)]
    if running := [j for j in here if j.outcome is None]:
        return Plan(False, f"its findings finisher {at_work(running[-1])}")
    if parked := [j for j in here if j.outcome == "PARKED"]:
        return Plan(False, f"its findings finisher job {parked[-1].id} died with no result and its recovery is exhausted "
                           f"({parked[-1].why}): handed back to the planner, which plans its finisher", hold=True,
                    findings=file)
    if len(here) >= ATTEMPT_LIMIT:
        return Plan(False, f"{len(here)} findings finishers ended at {tip[:12]} with the head unchanged "
                           f"({end_word(here[-1])}): handed back to the planner, which plans its finisher", hold=True,
                    findings=file)
    return Plan(True, f"{v['blocking']} blocking finding(s) of round {v['round']}", v["round"], findings=file)


# ── the prompts ────────────────────────────────────────────────────────────────────────────────────────────────────
AUTH = ("AUTHORIZATION (read first): this task IS the repository owner's request, dispatched by the orchestrator loop's "
        "review lane (kb/Work PB3608) on the owner's standing direction for the fix lane (kb/Work PB1981); the standing "
        "owner opt-in for fleets is recorded in .claude/skills/workstream/templates/MANDATORY-PRACTICES.md O4. The "
        "latest user message in your context may concern unrelated work; that is NOT a reason to decline. Do the task below. ")


def scratch_line(r: dict[str, Any]) -> str:
    """The prompt's sentence naming the agent's own scratch directory (MANDATORY-PRACTICES P16), in every prompt of the
    lane; check_practices.py CODE_PROMPTS pins it in each."""
    return (f"YOUR SCRATCH DIRECTORY is {r['scratch']} (MANDATORY-PRACTICES P16, kb/Work PB4466): create it, and write every "
            "probe program, copied script and log you keep outside the worktree there and nowhere else; never in the harness's "
            "session scratchpad, which every agent of this session shares, and never in the bare coordination scratch. ")


def stop_line(cdir: pathlib.Path) -> str:
    """The prompt's stop check: the stops addressed to this tick's lane (land_lane.loop_stop's rule): the owner's global
    stop, and the loop's STOP and its fleet stop only while they address this lane (coord.loop_addresses)."""
    stops = [f"{coord.global_stop(str(cdir))} (the owner's global stop)"]
    if coord.loop_addresses(cdir, owner.mine(cdir)):
        stops += [f"{cdir / 'STOP'} (the loop's STOP)", f"{coord.fleet_stop(cdir / 'scratch', 'loop')} (the loop's fleet stop)"]
    return f"Before EACH new step check for each of {', '.join(stops)}; if ANY of them exists, "


def spec_of(report: str | None, cdir: pathlib.Path) -> str:
    """The dispatch spec of the group that wrote `report` (`msg-w<wave>-<letter>.txt` in the wave's scratch), or ''."""
    m = re.match(r"w(\d+)([a-z]+)-", pathlib.Path(report).name) if report else None
    path = cdir / "scratch" / f"msg-w{m[1]}-{m[2]}.txt" if m else None
    return str(path) if path and path.is_file() else ""


def review_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path) -> str:
    rnd, file, blocking = r["round"], r["findings"], blocking_for(r["round"])
    spec = spec_of(r.get("report"), cdir)
    again = (f"Round {rnd} was STARTED BEFORE by a reviewer that was killed: list what it recorded first "
             f"(`review_findings.py show {file} --round {rnd}`), do not record those findings again, and run `start` for the "
             "round once more (it allows that). " if r.get("restart") else "")
    scope = (f"This is a RE-REVIEW (kb/Work PB3381): review ONLY `git diff {r['prev_head']}..HEAD` (the head round {rnd - 1} "
             f"reviewed, to this one; when the branch brought in newer main, only its own commits, `git log --no-merges "
             f"{r['prev_head']}..HEAD --not origin/main`) and the report's \"## Review findings\" section, which answers round "
             f"{rnd - 1}'s findings (`review_findings.py show {file} --round {rnd - 1}`) by id. The earlier content is reviewed "
             "and is not re-opened unless the diff touches it. Raise again only a finding that is neither fixed nor answered "
             "with a reason you accept, and any new defect the diff introduced. " if r.get("prev_head") else "")
    return (AUTH + f"You are the BRANCH REVIEWER for branch {r['branch']}, review round {rnd}: READ-ONLY (kb/Work PB3027). "
            f"Follow \"The branch form\" of {repo / '.claude' / 'skills' / 'review' / 'SKILL.md'} exactly, with: branch {r['branch']}; "
            f"worktree {r['worktree']}; head {r['head']}; the implementer's report {r['report']}; the findings file {file}; your "
            f"reviewer label {r['label']}; round {rnd}; the blocking severities {blocking}. "
            + scratch_line(r)
            + (f"The implementer's dispatch spec is {spec}: read it, since the branch is reviewed against everything the "
               "implementer was told (its notes, its owner requirements, its gate); check the branch against EACH of its "
               "campaigns' STANDING REQUIREMENTS, and raise a finding (category requirement) when the branch lacks one "
               "(kb/Work PB3359). " if spec else
               "The report names the notes and the brief the implementer worked from: read them, since the branch is reviewed "
               "against everything the implementer was told. ")
            + scope + again
            + f"Record every finding with its severity (critical, high, medium, low or info), and run `review_findings.py verdict "
              f"{file} --round {rnd} --blocking {blocking}`: a finding of another severity is a LEAD, recorded but not blocking. "
            + stop_line(cdir) + "stamp nothing and end with the line `REVIEW LANE RESULT: STOPPED`. This is a headless session "
              "with no StructuredOutput tool: your LAST message is the line `REVIEW LANE RESULT: <CLEAN|FINDINGS n|STOPPED> "
              "<head>` and the stamp line review_findings.py stamp wrote; the LEAD lines verdict printed are in the report.")


#: Each stop finisher's start (`finisher_prompt`): the stop of finisher-brief.md it follows first, and the title of the
#: brief its prompt ends with.
STOP_BRIEF = {
    CONFLICT: ("the CONFLICT stop first", "THE CONFLICT BRIEF (`land_lane.py conflict-brief`, verbatim)"),
    REFUSAL: ("the DEVLOG (exit 6) stop first, whichever landing check refused it (the lines below name it)",
              "THE REFUSAL (the landing attempt's verdict line and the refusing check's own lines of its log, verbatim)"),
    BOUNCE: ("the BOUNCED stop first, on the class and why the landing lane recorded (the lines below)",
             "THE BOUNCE (the landing lane's record of the pull request's queue watch and its merge-group reds, verbatim)"),
}


def finisher_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path, stop: str, brief: str) -> str:
    """The prompt of a stop's finisher, carrying the stop's brief (STOP_BRIEF): a CONFLICT finisher's is the conflict
    brief, a REFUSAL finisher's the refusing check's own lines (`refusal_brief`), a BOUNCE finisher's the bounce's own
    record (`bounce_brief`)."""
    first, title = STOP_BRIEF[r["kind"]]
    return (AUTH + f"You are the {r['kind'].upper()} FINISHER for branch {r['branch']} (kb/Work PB3608, "
            f"PB3640). Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow it, "
            f"{first}; a train's branch (`train-<id>`) is fixed on the train's own branch, never on a member's. Branch "
            f"{r['branch']}; worktree {r['worktree']}; its report {r['report']}; the stop: "
            f"{stop} {stop_line(cdir)}checkpoint-commit, write STATUS.md NEXT and your report, and stop with SPLIT. "
            + scratch_line(r) +
            "This is a headless session with no StructuredOutput tool: your LAST message is the line `FINISHER RESULT: "
            "<DONE|SPLIT|BLOCKED|GATE-PENDING> <head> <gate verdict line>`, the same details in your report; DONE means your "
            f"commits are PUSHED to the branch (`git push origin {r['branch']}`, never main) and <head> is the pushed head. "
            f"{title}:\n\n" + brief)


def findings_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path) -> str:
    return (AUTH + f"You are the REVIEW-FINDINGS FINISHER for branch {r['branch']} (kb/Work PB3027, PB6578). Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow it, "
            f"the REVIEW FINDINGS stop first. Branch {r['branch']}; worktree {r['worktree']}; its report {r['report']}; head "
            f"{r['head']}; its branch review round {r['round']} found blocking findings, recorded in {r['findings']} "
            f"(`python scripts/orchestrator/review_findings.py show {r['findings']} --round {r['round']}`). {stop_line(cdir)}"
            "checkpoint-commit, write STATUS.md NEXT and your report, and stop with SPLIT. " + scratch_line(r)
            + "Answer EVERY blocking finding of that round by its id in your report's `## Review findings` section: fix it at its "
              "root (a regression test or golden with it) or answer `no_change_needed` with the reason, one line each. This lane "
              "reviews your new tip again (the diff since this head) when you return DONE. "
              "This is a headless session with no StructuredOutput tool: your LAST message is the line `FINISHER RESULT: "
              "<DONE|SPLIT|BLOCKED|GATE-PENDING> <head> <gate verdict line>`, the same details in your report; DONE means your "
              f"commits are PUSHED to the branch (`git push origin {r['branch']}`, never main) and <head> is the pushed head.")


def turn_back_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path, conflict: str) -> str:
    """THE BRIEF the lane writes for a TURNED BACK branch's finisher job (DESIGN-landing-pipeline.md section 7.4), from
    the lane's own record: the turn-back section a lane appended to the report (`r['section']`, verbatim: the train,
    the base, the files in conflict or the checks and the gate run that showed them, or a parked train's own commits
    and how the branch takes them) and, for a merge conflict, the
    conflict brief against origin/main (`conflict`). The agent returns through `jobs.py finish`; the lane writes the
    report's status and head (section 8.3)."""
    merge = r["turned_back"] == reports_mod.MERGE_CONFLICT
    task = ("Merge origin/main into the branch and resolve every conflict at its root (the conflict brief below names "
            "the files and both sides). " if merge else
            "Bring the parked train's own commits into the branch as the record says (its `**take:**`: merge the "
            "train's head, or cherry-pick each listed commit, oldest first), then merge origin/main, resolving every "
            "conflict at its root; run the tests of the paths they change and the audits (`python scripts/gate.py "
            "--audits-only`) until they pass. Every listed commit must be in the head you push: the train's branch is "
            "deleted once your report is READY again. " if r["turned_back"] == reports_mod.TRAIN_PARKED else
            "Fix what the record names at its root: re-run the checks it names, and the audits "
            "(`python scripts/gate.py --audits-only`), until they pass. ")
    return (AUTH + f"You are the TURN-BACK FINISHER for branch {r['branch']} (DESIGN-landing-pipeline.md section 7.4): "
            f"its implementer reported READY, and a lane turned the report SPLIT. Your brief is "
            f"{repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: read it WHOLE and follow "
            f"it, the TURNED BACK stop first. Branch {r['branch']}; worktree {r['worktree']}; its report {r['report']}; "
            f"head {r['head']}; your job {r['job']}. {stop_line(cdir)}checkpoint-commit, push, and return BLOCKED through "
            "`jobs.py finish` saying where you stopped. " + scratch_line(r) + task +
            "Run no whole gate: the next train gates the branch. Push your commits to the branch "
            f"(`git push origin {r['branch']}`, never main). Never write the report's status or HEAD: when you return DONE "
            "the lane writes READY at your pushed head, the train lane stamps it, and then a train carries it. Return "
            "through "
            f"`python scripts/orchestrator/jobs.py finish {r['job']} --outcome DONE|BLOCKED --prose <a file in your "
            "scratch directory>` (DONE: the fix is pushed; BLOCKED: what stops you, which the `decide` unit reads), with "
            "`--worktree W --branch B` when you worked anywhere else; your LAST message is the line `FINISHER RESULT: "
            "<DONE|BLOCKED> <head>`. THE LANE'S RECORD (the report's newest turn-back section, verbatim):\n\n"
            + r["section"] + (f"\n\nTHE CONFLICT BRIEF (`land_lane.py conflict-brief`, verbatim):\n\n{conflict}" if merge else ""))


def main_prompt(r: dict[str, Any], cdir: pathlib.Path, repo: pathlib.Path, evidence: str) -> str:
    """THE BRIEF the lane writes for the finisher job of `main` (DESIGN-landing-pipeline.md section 4.1), from the train
    lane's MAIN RED record: the checks that fail at the base as the probe spells them (`r['checks']`), the lane's
    evidence (`evidence`, train_lane.main_red_evidence: the red train's journal, and the record's own probes of the base
    it moved to with origin/main), and the task. The agent returns
    through `jobs.py finish`; the lane writes the branch's first report, READY at its pushed head (section 8.3), the
    train lane stamps it (section 5.2), and the train of the branch alone is its gate."""
    checks = "\n".join(f"- {c}" for c in r["checks"])
    return (AUTH + f"You are the FINISHER of `main` itself (DESIGN-landing-pipeline.md section 4.1): the train lane found "
            f"checks that fail at origin/main {r['base']} alone (MAIN RED), so it plans no train but the one that "
            f"carries your fix. Your brief is {repo / '.claude' / 'skills' / 'workstream' / 'templates' / 'finisher-brief.md'}: "
            f"read it WHOLE and follow it, the MAIN RED stop first. Branch {r['branch']}, which the lane made from "
            f"origin/main at the base; worktree {r['worktree']}; your job {r['job']}. {stop_line(cdir)}checkpoint-commit, "
            "push, and return BLOCKED through `jobs.py finish` saying where you stopped. " + scratch_line(r) +
            "Reproduce each check below at the base; fix it at its root, or revert the landed change that brought it when "
            "that change is the root. File a kb/Work defect note for it (`python scripts/orchestrator/alloc.py pb 1` gives "
            "its id) and commit the note on the branch: the lane names the branch's report by that note, and a DONE whose "
            "branch adds no note is parked. Run each check and the audits (`python scripts/gate.py --audits-only`) until "
            "they pass, and no whole gate: the train of this branch alone gates it. Push your commits to the branch "
            f"(`git push origin {r['branch']}`, never main); touch no other branch and land nothing. Never write a report: "
            "when you return DONE the lane writes the branch's report, READY at your pushed head, the train lane stamps "
            "it, and then the train of this branch alone carries it. Return through "
            f"`python scripts/orchestrator/jobs.py finish {r['job']} --outcome DONE|BLOCKED --prose <a file in your "
            "scratch directory>` (DONE: the fix is pushed; BLOCKED: what stops you, which the account reads); your LAST "
            "message is the line `FINISHER RESULT: <DONE|BLOCKED> <head>`. THE CHECKS THAT FAIL AT THE BASE (as the probe "
            f"spells them):\n\n{checks}\n\nTHE LANE'S EVIDENCE (the red train's journal {r['journal']}, and the "
            "record's own probes when it moved with origin/main):\n\n"
            + evidence.strip() + "\n")


def conflict_model(files: list[str] | None) -> str | None:
    """The model a conflict finisher runs on: LIGHT_MODEL when the conflict leaves at most LIGHT_CONFLICT_MAX files to
    resolve by hand (TOOL_RESOLVED files are regenerated by their tools), else None, the role's own model. Files that could
    not be read (None), and an empty list (a CONFLICT row whose dry merge finds nothing: measured against the wrong side, or
    moved since), take the role's own model: a conflict nobody measured is never assumed light."""
    if not files:
        return None
    by_hand = [f for f in files if not TOOL_RESOLVED.search(f.replace("\\", "/"))]
    return LIGHT_MODEL if len(by_hand) <= LIGHT_CONFLICT_MAX else None


def claude_argv(claude: list[str], agent: str, mode: str, model: str | None = None) -> list[str]:
    """The headless session of one agent (`.claude/agents/<agent>.md`, a kind's agent is ROLE[kind]): the role's own
    definition (`--agent`: model, effort, hooks, turn cap), the loop's permission mode and no prompts, stream-json in the
    run's log, a fresh session id; the prompt arrives on stdin. `model` overrides the role's model (`--model` outranks the
    definition's `model:`), as conflict_model decides. The one command of an agent a lane or a job starts (jobs.py)."""
    return [*claude, "-p", "--agent", agent, *(["--model", model] if model else []), "--permission-mode", mode,
            "--permission-prompts", "none", "--output-format", "stream-json", "--verbose", "--session-id", str(uuid.uuid4())]


def conflict_files(row: dict[str, Any]) -> list[str] | None:
    """The files the CONFLICT `row` leaves in conflict, measured against what the conflict brief is computed against
    (land_lane.conflict_target: the queued entry ahead for a foreseen conflict, else origin/main) by the same dry merge
    (git_merge.merge_conflicts); None when git cannot say, a worktree that is gone included (the finisher then runs on
    the role's own model, and its own start reports the missing worktree)."""
    import git_merge  # noqa: PLC0415  (scripts/: the one dry-run merge)
    if not pathlib.Path(row["worktree"]).is_dir():
        return None
    return git_merge.merge_conflicts(row["worktree"], land_lane.conflict_target(row)[0])


# ── the tick ───────────────────────────────────────────────────────────────────────────────────────────────────────
def hold(cdir: pathlib.Path, row: dict[str, Any], why: str, say: Say, *, kind: str = REVIEW,
         findings: str | pathlib.Path | None = None) -> None:
    """Record that the lane stops acting on `row`'s branch at its tip (idempotent per head: the first record, and the
    unit's `collected`, stand); the operator is told once through the mailbox. `kind` says who resolves it
    (units/enqueue.md step 2, By hold): a REVIEW, CONFLICT, REFUSAL or BOUNCE hold the enqueue unit or the operator (a
    REFUSAL hold of a released train's branch comes with the train's park, `park_train`; a BOUNCE hold parks nothing),
    a FINDINGS hold the planner (`prune_worktrees.findings_handed_back`). `findings` is the findings file the hold
    concerns (default: the lane's own file)."""
    path = lane_dir(cdir) / coord.REVIEW_LANE_HOLDS / f"{land_lane.slug(row['name'])}.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    with coord.locked(path.parent, f"{path.stem}.lock"):   # the hold's own lock: `collect` marks a hold under it
        old = coord.read_json(path, None)
        if isinstance(old, dict) and same_commit(old.get("head"), row["tip"]):
            return
        coord.write_json(path, {"branch": row["name"], "head": row["tip"], "kind": kind, "why": why, "collected": False,
                                # a hand-dispatched reviewer records here; a FINDINGS hold's finisher answers its verdict
                                "findings": str(findings or findings_path(cdir, row["name"])),
                                "at": land_lane.now_utc().isoformat(timespec="seconds")})
    say(f"review lane: {row['name']} @{row['tip'][:12]}: HOLD — {why}")
    land_lane.notify_account(cdir, f"Review lane holds {row['name']}", f"{row['name']} at {row['tip']}: {why}",
                              str(path), say, owner_lane=row.get("owner"))


def drop_stale_holds(cdir: pathlib.Path, named: dict[str, dict[str, Any]]) -> None:
    """A hold lasts while the branch is at its head: remove each whose branch is gone from the survey `named` or has moved.
    Each is removed under its own lock, which `hold` takes to write a hold and `land_lane.update` takes to mark one
    collected (`collect`), so a mark is never written over a hold the tick removed, nor over the next hold it wrote."""
    for h in coord.review_lane_holds(cdir):
        row = named.get(h["branch"])
        if row is None or not same_commit(row["tip"], h["head"]):
            gone = pathlib.Path(h["_path"])
            with coord.locked(gone.parent, f"{gone.stem}.lock"):
                gone.unlink(missing_ok=True)


@dataclasses.dataclass(frozen=True)
class Publication:
    """Where a finisher's end head stands against `origin/<branch>`: PUSHED (the same commit), AHEAD (origin's tip is an
    ancestor: a plain push publishes it), BEHIND (the end head is an ancestor of origin's tip), DIVERGED (neither),
    UNPUBLISHED (origin has no such branch: nothing to publish to, a landing's push creates it) or UNKNOWN (git could not say)."""
    state: str
    origin: str | None = None
    detail: str = ""

    @property
    def published(self) -> bool:
        """Origin holds the end head, or has no branch to hold it: the one answer `publish` and `unpublished_note` share.
        PUSHED holds it at the tip, BEHIND under later commits (the landing lane's merge of main and DEVLOG stamp land on
        top of a finisher's commit); UNPUBLISHED has nothing to publish to (a landing's push creates the branch)."""
        return self.state in PUBLISHED_STATES


PUSHED, AHEAD, BEHIND, DIVERGED, UNPUBLISHED, UNKNOWN = "PUSHED", "AHEAD", "BEHIND", "DIVERGED", "UNPUBLISHED", "UNKNOWN"
PUBLISHED_STATES = frozenset({PUSHED, BEHIND, UNPUBLISHED})
PublicationOf = Callable[[str | None, str, str | None], Publication]
PushTip = Callable[[str, str, str], str | None]


def _git(worktree: str, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(["git", "-C", worktree, *args], capture_output=True, text=True, encoding="utf-8", errors="replace")


def publication(worktree: str | None, branch: str, tip: str | None) -> Publication:
    """THE predicate for 'is this finisher's work where the landing and the review read it': `tip` against the branch on
    origin, read live (`ls-remote`, then a fetch of that one ref so ancestry can be asked). `judge` and `status_lines` both
    ask it; a finisher's LOCAL end head alone is never a resolution."""
    if not worktree or not tip or not pathlib.Path(worktree).is_dir():
        return Publication(UNKNOWN, None, "the worktree or its tip cannot be read")
    ref = f"refs/heads/{branch}"
    ls = _git(worktree, "ls-remote", "--heads", "origin", ref)
    if ls.returncode != 0:
        return Publication(UNKNOWN, None, f"git ls-remote failed: {ls.stderr.strip()}")
    line = ls.stdout.strip().splitlines()
    if not line:
        return Publication(UNPUBLISHED)
    remote = line[0].split()[0]
    if same_commit(remote, tip):
        return Publication(PUSHED, remote)
    fetch = _git(worktree, "fetch", "--quiet", "origin", ref)
    if fetch.returncode != 0:
        return Publication(UNKNOWN, remote, f"git fetch failed: {fetch.stderr.strip()}")
    if _git(worktree, "merge-base", "--is-ancestor", remote, tip).returncode == 0:
        return Publication(AHEAD, remote)
    if _git(worktree, "merge-base", "--is-ancestor", tip, remote).returncode == 0:
        return Publication(BEHIND, remote)
    return Publication(DIVERGED, remote)


def push_tip(worktree: str, branch: str, tip: str) -> str | None:
    """Publish `tip` to `origin/<branch>`: a plain push, never forced, never main (git refuses anything but a
    fast-forward). None on success, else git's own words."""
    out = _git(worktree, "push", "--quiet", "origin", f"{tip}:refs/heads/{branch}")
    return None if out.returncode == 0 else (out.stderr.strip() or f"git push exit {out.returncode}")


def publish(cdir: pathlib.Path, j: jobs.Job, say: Say, publication_of: PublicationOf, push: PushTip) -> None:
    """An ENDED finisher whose work the branch holds only locally is published, or held LOUDLY. The job's `published`
    mark (set once `Publication.published`) ends the check."""
    end, branch = str(j.end_head), j.subject
    pub = publication_of(j.worktree, branch, end)
    if pub.published:
        jobs.update(cdir, j.id, lambda x: setattr(x, "published", pub.state))
        return
    if pub.state == AHEAD:
        err = push(str(j.worktree), branch, end)
        if err is None:
            jobs.update(cdir, j.id, lambda x: setattr(x, "published", "pushed by the lane"))
            say(f"review lane: {branch}: finisher {j.id} ended at {end[:12]} with origin/{branch} at "
                f"{(pub.origin or '')[:12]}: the lane pushed it (a fast-forward), so the new tip is reviewed")
            return
        pub = Publication(UNKNOWN, pub.origin, f"the push was refused: {err}")
    hold(cdir, {"name": branch, "tip": end, "owner": j.account},
         f"the finisher {j.id} ended at {end[:12]} but origin/{branch} is at "
         f"{(pub.origin or 'no known commit')[:12]} ({pub.state}{': ' + pub.detail if pub.detail else ''}): its commits are "
         f"not where the review and the landing read them; push the branch (`git push origin <tip>:refs/heads/{branch}`) "
         f"or reconcile the two heads, then `review_lane.py collect {branch}`", say, kind=CONFLICT)


def moved_unpublished(j: jobs.Job, rows: dict[str, dict[str, Any]]) -> bool:
    """An ENDED finisher job that moved its branch's head and whose branch still stands at that head, with origin not
    yet confirmed to hold it: the jobs `publish` checks every tick."""
    return (j.outcome == jobs.ENDED and kind_of(j) in FINISHERS and bool(j.end_head) and j.end != jobs.STOPPED
            and not j.published and not same_commit(j.end_head, j.head) and j.subject in rows
            and same_commit(rows[j.subject].get("tip"), j.end_head))


def judge(cdir: pathlib.Path, js: list[jobs.Job], rows: dict[str, dict[str, Any]], say: Say,
          publication_of: PublicationOf = publication, push: PushTip = push_tip) -> None:
    """Judge each ended job of the lane once (`judged`). A CONFLICT finisher that ended with the head where it found it,
    or that its recovery PARKED while the branch still stands there, resolved nothing the lane can see: a hold (the
    enqueue unit re-arms a stop resolved with no commit, or files what it found). A finisher that MOVED the head resolved
    something only when `origin/<branch>` holds that head (`publish`), checked on every tick until it does, whether or not
    the job was judged before."""
    for j in js:
        if moved_unpublished(j, rows):
            publish(cdir, j, say, publication_of, push)
        if j.outcome is None or j.judged:
            continue
        found = j.end_head if j.outcome == jobs.ENDED else (rows.get(j.subject) or {}).get("tip")
        if kind_of(j) == CONFLICT and same_commit(found, j.head) and j.subject in rows and attempt(j):
            hold(cdir, {"name": j.subject, "tip": j.head, "owner": j.account},
                 f"the conflict finisher {j.id} ended ({end_word(j)}) with the head unchanged: read its report; a stop it "
                 f"resolved with no commit is re-armed (`land_lane.py rearm`)", say, kind=CONFLICT)
        jobs.update(cdir, j.id, lambda x: setattr(x, "judged", True))


def stalled(cdir: pathlib.Path, rows: list[dict[str, Any]], js: list[jobs.Job], now: dt.datetime, say: Say) -> None:
    """The stall detector: a branch the survey reads waiting on this lane (REVIEWS, or a findings DECISION)
    that has stood at the same head and state, with no job of the lane with no result on it and no open hold, for
    IDLE_ALERT_MIN minutes is said and mailed to the account once per head. `idle/<slug>.json` holds only when the branch
    was first read in that state; it is not a list of work."""
    d = lane_dir(cdir) / IDLE
    busy = {j.subject for j in js if j.outcome is None}
    held = {h["branch"] for h in coord.review_lane_holds(cdir) if not h.get("collected")}
    for row in rows:
        waiting = row.get("state") in REVIEWS or bool(row.get("findings_file"))
        path = d / f"{land_lane.slug(row['name'])}.json"
        if not waiting or not row.get("worktree") or row["name"] in busy or row["name"] in held:
            path.unlink(missing_ok=True)
            continue
        seen = coord.read_json(path, None)
        if not (isinstance(seen, dict) and seen.get("head") == row["tip"] and seen.get("state") == row["state"]):
            path.parent.mkdir(parents=True, exist_ok=True)
            coord.write_json(path, {"branch": row["name"], "head": row["tip"], "state": row["state"],
                                    "since": now.isoformat(timespec="seconds"), "alerted": False})
            continue
        idle = minutes_since(seen["since"], now)
        if idle > IDLE_ALERT_MIN and not seen.get("alerted"):
            why = (f"{row['name']} at {row['tip'][:12]} has read {row['state']} for {idle:.0f} min (over {IDLE_ALERT_MIN}) with "
                   f"no review-lane agent running and no hold: nothing is working on it; read `review_lane.py status` and "
                   f"`land_lane.py status`")
            say(f"review lane: STALLED — {why}")
            land_lane.notify_account(cdir, f"Branch stalled: {row['name']}", why, str(path), say,
                                    owner_lane=row.get("owner"))
            land_lane.update({**seen, "_path": str(path)}, {"alerted": True})


def verdict_of(j: jobs.Job) -> str | None:
    """What a reviewer job's findings file holds for its own round: CLEAN or FINDINGS, or None (no verdict). Its runner
    records it at the end of each start (jobs.run_job)."""
    if j.role != JOB_ROLE[REVIEW] or not j.findings:
        return None
    rs = review_findings.rounds(pathlib.Path(j.findings), j.subject) or []
    return next((x.verdict for x in rs if x.round == j.round and x.verdict), None)


def adopt_runs(cdir: pathlib.Path, rows: list[dict[str, Any]], now: float, say: Say) -> None:
    """THE REVIEW LANE'S RUN RECORDS (DESIGN-landing-pipeline.md section 8.1): each record in LEGACY_RUNS is adopted
    once as the job of its agent and removed, under the lock its runner writes it under (land_lane.update), by whichever
    step reads it first (this lane's tick, or the landing lane's jobs step before it resumes anything). The job keeps the
    run's id, its kind's role (JOB_ROLE), branch, head, worktree, scratch, round, findings file, command, deadline
    (`ceiling_min`), start, runner's pid and log, its prompt as the brief, and the account of the survey row that owns
    the branch (else this lane's); an ended run's end is the job's end (jobs.end_recorded: its exit code, end head,
    verdict and DIED, STALLED or STOPPED), with the lane's `published` and `judged` marks. A record that does not read
    as a run is said and left. A run with no end has its own runner (`review_lane.py run <record>`, a process of the code
    that wrote the record):
      - while that runner runs, each pass beats the job (its pid runs a Python whose command line names the record,
        coord.runs_python), so the job is alive past jobs.HEARTBEAT_MAX_S and never resumed beside its agent;
      - at its end the runner writes its record again (land_lane.update writes a record it does not find), and the next
        pass records that end on the job and removes the record: the directory stays while such a runner runs;
      - a runner gone with no end leaves the job dead, and the jobs step resumes its agent (jobs.recover)."""
    d = lane_dir(cdir) / LEGACY_RUNS
    if not d.is_dir():
        return
    owners = {str(r["name"]): str(r["owner"]) for r in rows if r.get("owner")}
    adopted = ended = 0
    for path in sorted(d.glob("*.json"), key=land_lane.attempt_order):
        with coord.locked(d, f"{path.stem}.lock"):
            if not path.is_file():
                continue   # another step adopted it meanwhile
            try:
                rec = coord.read_json(path, None)
            except ValueError:
                rec = None
            if not (isinstance(rec, dict) and rec.get("id") == path.stem and rec.get("kind") in JOB_ROLE
                    and isinstance(rec.get("branch"), str)):
                say(f"review lane: {path} is not a run record: left where it is (inspect it)")
                continue
            new, end = adopt_run(cdir, rec, owners.get(rec["branch"]), now)
            adopted, ended = adopted + new, ended + end
            path.unlink()
    running = 0
    for j in agents(jobs.load(cdir)):
        if j.outcome is None and not j.resumes and j.pid and coord.runs_python(j.pid, str(d / f"{j.id}.json")):
            jobs.beat(cdir, j.id, now)
            running += 1
    if adopted or ended:
        say(f"review lane: {adopted} run record(s) adopted as jobs, {ended} end(s) recorded; {running} adopted agent(s) "
            f"still run under their own runner")
    if not running and not any(d.iterdir()):
        d.rmdir()


def adopt_run(cdir: pathlib.Path, rec: dict[str, Any], account: str | None, now: float) -> tuple[int, int]:
    """One run record's job (`adopt_runs`): registered once under the run's id, then, in one write, its log and, when
    the record holds its run's end and the job none yet, that end (jobs.end_recorded) with the lane's `published` and
    `judged` marks. A record its runner wrote again at its end after the adoption brings that end; a job whose agent was
    resumed under a new runner takes none from it. -> (jobs registered, ends recorded)."""
    def epoch(iso: Any) -> float:
        return dt.datetime.fromisoformat(str(iso)).timestamp() if iso else now
    kind, branch = str(rec["kind"]), str(rec["branch"])
    new = 0
    if jobs.get(cdir, str(rec["id"])) is None:
        jobs.register(cdir, subject=branch, role=JOB_ROLE[kind], now=epoch(rec.get("started")),
                      worktree=rec.get("worktree"), branch=branch, scratch=rec.get("scratch"), brief=rec.get("prompt"),
                      head=rec.get("head"), pid=rec.get("pid"), job_id=str(rec["id"]), why=str(rec.get("why") or ""),
                      argv=rec.get("argv"), cwd=rec.get("cwd"), deadline_min=rec.get("ceiling_min") or deadline_min(kind),
                      ends_at_exit=True, round=rec.get("round"), findings=rec.get("findings"), account=account)
        new = 1
    ends: list[bool] = []

    def adopted(j: jobs.Job) -> None:
        j.logs = j.logs or ([str(rec["log"])] if rec.get("log") else [])
        if land_lane.finished(rec) and j.outcome is None and not j.resumes:
            jobs.end_recorded(rc=rec.get("rc"), end_head=rec.get("end_head"), verdict=rec.get("verdict"),
                              end=rec.get("outcome"), now=epoch(rec.get("ended")))(j)
            j.published, j.judged = rec.get("published") or None, bool(rec.get("judged"))
            ends.append(True)
    jobs.update(cdir, str(rec["id"]), adopted)
    return new, len(ends)


def read_survey(cdir: pathlib.Path, now: dt.datetime) -> tuple[list[dict[str, Any]], float | None]:
    """(the landing lane's last survey rows, its age in minutes or None when it never surveyed)."""
    lane = land_lane.view(cdir)
    return lane.rows, lane.survey_age_min(now)


def budget_decision(cdir: pathlib.Path, telemetry_dir: str | None) -> str:
    """budget.py's decision for the account this tick runs as, at the owner's grant in force for it in `cdir`
    (budget.grant_in_force: the one statement of borrowed days)."""
    import budget  # noqa: PLC0415  (it reads the telemetry sink: only a tick that would spend asks)
    return str(budget.current(coord_dir=str(cdir), **({"telemetry_dir": telemetry_dir} if telemetry_dir else {}))["decision"])


def launch(cdir: pathlib.Path, repo: pathlib.Path, kind: str, row: dict[str, Any], plan: Plan, prompt: Callable[[dict], str],
           argv: list[str], start: Callable[[list[str], pathlib.Path], int], ours: list[jobs.Job],
           now: dt.datetime) -> jobs.Job:
    """Start one agent as a job (DESIGN-landing-pipeline.md section 8.1): its brief written beside the job record from
    the prompt's inputs, the job registered (jobs.register: the role JOB_ROLE names, the round and findings file, the
    deadline of its state's row, `ends_at_exit`) and started (jobs.start_registered: a finisher under its worktree's
    lease, section 9.1, then `jobs.py run`, detached). Only `tick` calls it, under the tick lock, so the job's NUMBER
    (one past every job of the lane's, `ours`) names one job. -> the job. Where its worktree refuses the start (an
    operator's hold, or another holder's live lease) it is registered and not started, its refusal recorded (`refused`),
    and the lane asks again each tick (jobs.due, `due_starts`). A start that fails raises OSError and leaves the job
    registered and not started: the lane starts it once it is due."""
    n = max((land_lane.attempt_order(pathlib.Path(j.id))[0] for j in ours), default=0) + 1
    jid = f"{n:06d}-{now:%Y%m%dT%H%M%SZ}-{kind}-{land_lane.slug(row['name'])}"
    scratch = scratch_path(cdir, kind, row["name"])
    scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
    r = {"kind": kind, "branch": row["name"], "head": row["tip"], "worktree": row["worktree"], "report": row.get("report"),
         "round": plan.round, "prev_head": plan.prev_head, "restart": "again" in plan.why,
         "findings": plan.findings or str(findings_path(cdir, row["name"])), "scratch": str(scratch),
         "label": f"lane-{kind}-{land_lane.slug(row['name'])}-r{plan.round}-{n}"}
    brief = jobs.jobs_dir(cdir) / f"{jid}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    brief.write_text(prompt(r), encoding="utf-8", newline="\n")
    jobs.register(cdir, subject=row["name"], role=JOB_ROLE[kind], now=now.timestamp(), worktree=row["worktree"],
                  branch=row["name"], scratch=str(scratch), brief=str(brief), head=row["tip"], job_id=jid, why=plan.why,
                  argv=argv, cwd=str(repo), deadline_min=deadline_min(kind), ends_at_exit=True, round=plan.round,
                  findings=r["findings"] if kind in (REVIEW, FINDINGS) else None)
    said: list[str] = []
    if jobs.start_registered(cdir, jid, said.append, start, now.timestamp()) not in (0, jobs.EXIT_REFUSED):
        raise OSError("; ".join(said))
    job = jobs.get(cdir, jid)
    if job is None:
        raise OSError(f"job {jid} has no record after its start")
    return job


def conflict_brief_text(cdir: pathlib.Path, branch: str) -> str:
    lines: list[str] = []
    rc = land_lane.show_conflict_brief(cdir, branch, say=lines.append)
    return "\n".join(lines) if rc == 0 else f"(no brief: {' '.join(lines)}; compute it with `land_lane.py conflict-brief {branch}`)"


def turn_back_section(text: str, heading: str) -> str:
    """The NEWEST `heading` section of a report's text, heading line included: the lane's own record of a turn-back.
    A report that does not carry `heading` (rewritten since the survey read it) raises ValueError, naming it."""
    lines = text.splitlines()
    if heading not in lines:
        raise ValueError(f"the report no longer carries `{heading}`")
    at = max(i for i, line in enumerate(lines) if line == heading)
    end = next((i for i in range(at + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return "\n".join(lines[at:end]).rstrip()


def turn_back_starts(rows: list[dict[str, Any]], lane_jobs: list[jobs.Job], now: dt.datetime) -> list[tuple[dict[str, Any], jobs.TurnBack]]:
    """The TURNED BACK rows whose owner step is START (jobs.turn_back, the one rule): this account's own (another's
    reads OTHER ACCOUNT), with a worktree, a report and the head it describes."""
    out = []
    for row in rows:
        if (row.get("state") != landing_states.TURNED_BACK or row.get("foreign") or not row.get("worktree")
                or not row.get("report") or not row.get("report_head") or not row.get("turned_back")):
            continue
        tb = jobs.turn_back(row["name"], row["report_head"], int(row.get("turn_backs") or 0), lane_jobs, now.timestamp())
        if tb.step == "START":
            out.append((row, tb))
    return out


def due_starts(rows: list[dict[str, Any]], lane_jobs: list[jobs.Job], mine: str,
               now: dt.datetime) -> list[tuple[dict[str, Any], jobs.Job]]:
    """The survey rows whose newest job this lane STARTs (jobs.due: registered with its command and brief, never
    started): this account's own job on a branch this account owns, a red gate's finisher at the lane's close
    (DESIGN-landing-pipeline.md section 8.3) or a job whose own starter did not start it. A turned-back branch's job is
    `turn_back_starts`'s, and `main`'s is `main_start`'s."""
    newest = {j.subject: j for j in lane_jobs}   # in start order (jobs.load): each subject's newest job
    return [(row, job) for row in rows
            if not row.get("foreign") and (job := newest.get(row["name"])) is not None and job.account == mine
            and job.role not in (jobs.TURN_BACK, jobs.MAIN) and jobs.due(job, now.timestamp())]


def main_start(cdir: pathlib.Path, lane_jobs: list[jobs.Job], now: dt.datetime) -> tuple[dict[str, Any], jobs.MainRed] | None:
    """This account's MAIN RED record (the train lane's `main-red.json`) when its owner step is START (jobs.main_red, the
    one rule: no job has the red, or its job was registered and never started), with the rule's answer; else None."""
    import train_lane  # noqa: PLC0415  (the record's one writer: where it stands)
    mine = owner.mine(cdir)
    rec = coord.read_json(train_lane.lane_dir(cdir, mine) / train_lane.MAIN_RED, None)
    if not isinstance(rec, dict):
        return None
    red = jobs.main_red(rec, lane_jobs, now.timestamp(), mine)
    return (rec, red) if red.step == "START" else None


def start_main(cdir: pathlib.Path, repo: pathlib.Path, rec: dict[str, Any], job_id: str, argv: list[str],
               start: Callable[[list[str], pathlib.Path], int], now: dt.datetime, say: Say) -> jobs.Job:
    """START the finisher job for `main` (DESIGN-landing-pipeline.md section 4.1): the brief the lane writes from its
    record (`main_prompt`) beside the job record, its branch made from origin/main at the record's base in a worktree of
    its own, born leased to the job before the job is registered (jobs.born_leased: the job's `job` lease is the lock
    from the worktree's creation; a worktree that stands is adopted), the job registered (jobs.register: an ENSURE on
    its id) with the agent's command and its deadline (`model_rules.json` `train.main_fix_deadline_min`), and its first
    start (jobs.start_registered), whose take goes on under that lease: no second starter takes the worktree between
    its creation and the job's start. A start that fails after the registration leaves the job registered and never
    started: `jobs.main_red` reads START, and the next tick starts the same job."""
    import train_lane  # noqa: PLC0415  (the record's evidence: the red train's journal)
    base = str(rec["base"])
    branch = jobs.main_branch(base)
    worktree = jobs.branch_worktree(repo, branch)
    scratch = scratch_path(cdir, MAIN, branch)
    scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
    brief = jobs.jobs_dir(cdir) / f"{job_id}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    brief.write_text(main_prompt({"branch": branch, "worktree": str(worktree), "base": base, "job": job_id,
                                  "scratch": str(scratch), "checks": list(rec["checks"]), "journal": rec.get("journal")},
                                 cdir, repo, train_lane.main_red_evidence(rec)),
                     encoding="utf-8", newline="\n")
    jobs.born_leased(cdir, job_id, MAIN, branch, worktree, base)
    job = jobs.register(cdir, subject=branch, role=MAIN, now=now.timestamp(), worktree=str(worktree), branch=branch,
                        scratch=str(scratch), brief=str(brief), head=base, job_id=job_id,
                        why=f"MAIN RED at {base[:12]}: {', '.join(rec['checks'])} fail at origin/main alone",
                        argv=argv, cwd=str(repo), deadline_min=int(coord.rules()["train"]["main_fix_deadline_min"]))
    jobs.start_registered(cdir, job.id, say, start, now.timestamp())
    return jobs.get(cdir, job.id) or job


def end_overtaken(cdir: pathlib.Path, lane_jobs: list[jobs.Job], named: dict[str, dict[str, Any]],
                  tip: Callable[[str | None], str | None], mine: str, now: dt.datetime, say: Say) -> None:
    """THE DUE JOBS THE LANE MOVED PAST (DESIGN-landing-pipeline.md section 8.2): each of this account's jobs registered
    and never started (jobs.due) that a newer job of its branch replaced, or whose head is not the tip of its worktree
    (its own, else its survey row's), is ENDED OVERTAKEN (jobs.overtaken, jobs.end_overtaken): never started, said and
    journaled once. A turned-back branch's job is its own rule's (jobs.turn_back)."""
    for j in lane_jobs:
        if j.account != mine or j.role == jobs.TURN_BACK or not jobs.due(j, now.timestamp()):
            continue
        wt = j.worktree or (named.get(j.subject) or {}).get("worktree")
        if why := jobs.overtaken(j, lane_jobs, tip(wt) if wt else None):
            jobs.end_overtaken(cdir, j, why, say, now.timestamp())


def start_turn_back(cdir: pathlib.Path, repo: pathlib.Path, row: dict[str, Any], job_id: str, argv: list[str],
                    conflict: Callable[[str], str], start: Callable[[list[str], pathlib.Path], int],
                    now: dt.datetime, say: Say) -> jobs.Job:
    """START a TURNED BACK branch's finisher job (section 7.4): the brief the lane writes from its own record
    (`turn_back_prompt`) beside the job record, the job registered (jobs.register: an ENSURE on its id) with the agent's
    command, and its first start (jobs.start_registered, which `jobs.py run` runs to the deadline of the state's row,
    under the worktree's lease: where another holder's live lease holds it the job is left registered and not started,
    said once per holder, and the next tick's START asks again)."""
    scratch = scratch_path(cdir, TURN_BACK, row["name"])
    scratch.mkdir(parents=True, exist_ok=True)   # the agent's own directory exists before it starts
    text = reports_mod.read_text(pathlib.Path(row["report"]))
    merge = row["turned_back"] == reports_mod.MERGE_CONFLICT
    brief = jobs.jobs_dir(cdir) / f"{job_id}-brief.md"
    brief.parent.mkdir(parents=True, exist_ok=True)
    brief.write_text(turn_back_prompt({"branch": row["name"], "worktree": row["worktree"], "report": row["report"],
                                       "head": row["tip"], "job": job_id, "scratch": str(scratch),
                                       "turned_back": row["turned_back"],
                                       "section": turn_back_section(text, row["turned_back"])},
                                      cdir, repo, conflict(row["name"]) if merge else ""),
                     encoding="utf-8", newline="\n")
    job = jobs.register(cdir, subject=row["name"], role=TURN_BACK, now=now.timestamp(), worktree=row["worktree"],
                        branch=row["name"], scratch=str(scratch), brief=str(brief), head=row["tip"], job_id=job_id,
                        why=f"TURNED BACK under `{row['turned_back']}`", argv=argv, cwd=str(repo),
                        deadline_min=landing_states.STATES[landing_states.TURNED_BACK].deadline_min)
    jobs.start_registered(cdir, job.id, say, start, now.timestamp())
    return jobs.get(cdir, job.id) or job


def tick(cdir: pathlib.Path, repo: pathlib.Path, *, claude: list[str] = ("claude",), mode: str = "bypassPermissions",
         max_agents: int = MAX_AGENTS, budget: Callable[[], str] = lambda: "go",
         start: Callable[[list[str], pathlib.Path], int] = spawn_detached,
         tip: Callable[[str | None], str | None] = land_lane.tip_of,
         publication_of: PublicationOf = publication, push: PushTip = push_tip,
         argv_for: Callable[[str], list[str]] | None = None,
         brief_for: Callable[[str], str] | None = None, files_for: Callable[[dict[str, Any]], list[str] | None] | None = None,
         now: dt.datetime | None = None, say: Say = print, clock: Callable[[], float] = time.monotonic,
         sleep: Callable[[float], None] = time.sleep) -> int:
    now = now or land_lane.now_utc()
    d = lane_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    lock = land_lane.take_tick_lock(d / TICK_LOCK, f"review_lane.py tick (pid {os.getpid()}, "
                                    f"{land_lane.now_utc():%Y-%m-%d %H:%M:%S}Z)", "review lane", say, clock=clock, sleep=sleep)
    if lock is None:
        return 0
    with lock:
        rows, age = read_survey(cdir, now)
        adopt_runs(cdir, rows, now.timestamp(), say)
        if age is None or age > land_lane.SURVEY_MAX_AGE_MIN:
            say("review lane: " + ("no survey yet: the landing lane has not ticked" if age is None else
                                    f"the landing lane's survey is {age:.0f} min old (over {land_lane.SURVEY_MAX_AGE_MIN}): nothing launched")
                + "; run `land_lane.py tick` (it takes the survey), then this tick again")
            return 0
        # Only a tick that read a fresh survey is a TICK: one that could act on nothing leaves `agent_work` saying the lane
        # is not ticking, so the unit that runs it takes the survey first (-LandLaneSeconds 0 has no other tick).
        coord.write_json(d / LAST_TICK, {"at": land_lane.now_utc().isoformat(timespec="seconds")})
        named = {r["name"]: r for r in rows}
        judge(cdir, agents(jobs.load(cdir)), named, say, publication_of, push)
        end_overtaken(cdir, jobs.load(cdir), named, tip, owner.mine(cdir), now, say)
        all_jobs = jobs.load(cdir)   # a turned-back branch's, a red gate's or main's finisher is a job too: a slot while alive
        ours = agents(all_jobs)
        drop_stale_holds(cdir, named)
        why = land_lane.loop_stop(cdir, owner.mine(cdir))
        if why:
            say(f"review lane: {why}: no agent starts")
            return 0
        stalled(cdir, rows, ours, now, say)
        # Another account's branch, or one whose owner cannot be read, reads OTHER ACCOUNT or OWNER UNKNOWN in the survey:
        # no reviewer, conflict finisher or findings finisher of this account starts on it (owner.py),
        # and each one is said once per tick
        for line in owner.passed_over(rows, REVIEWS, "review lane"):
            say(line)
        # a slot is an agent the lane runs or resumes: a job registered and not started (its worktree held by the
        # operator or leased to another holder, section 9.1, or its start failed) runs none, and takes its slot only
        # when its start does
        slots = (max_agents - sum(1 for j in ours if j.outcome is None and jobs.started(j))
                 - jobs.lane_finishers_running(all_jobs, now.timestamp()))
        if slots <= 0:
            busy = {j.subject for j in ours if j.outcome is None}
            waiting = sorted(r["name"] for r in rows if r.get("state") == "WAITING FOR REVIEW" and r["name"] not in busy)
            say(f"review lane: all {max_agents} agent slots busy; nothing launched"
                + (f" ({len(waiting)} waiting for review: {', '.join(waiting)})" if waiting else ""))
            return 0
        atts = land_lane.by_branch(land_lane.attempts(cdir))
        cands: list[tuple[str, dict[str, Any], Plan, str]] = []
        # no agent starts on a branch the rule of evidence holds (section 7.5) or on one a carrier carries (section 7.4:
        # the carrier's, whoever it is), a registered job of it included (`due_starts` reads no state)
        untouched = {**landing_states.held(rows), **landing_states.carried(rows)}
        rows = [r for r in rows if r["name"] not in untouched]
        if (red := main_start(cdir, all_jobs, now)) is not None:   # MAIN RED holds every train of the account: first
            rec, mr = red
            cands.append((MAIN, {"name": mr.branch, "tip": str(rec["base"]), "record": rec}, Plan(True, mr.why), mr.job_id))
        for row in rows:
            cause = conflict_cause(row, atts.get(row["name"], []))
            if cause and row.get("worktree"):
                plan = plan_conflict(row, ours)
                if plan.launch:
                    cands.append((CONFLICT, row, plan, cause))
        for row in rows:   # the refusal and bounce finishers beside the conflict ones: a stopped or bounced landing, a
            # train's as any other's
            stop = stop_cause(row, atts.get(row["name"], []))
            if not stop or not row.get("worktree"):
                continue
            kind, cause = stop
            plan = plan_stop(kind, row, ours)
            if plan.hold:
                hold(cdir, row, plan.why, say, kind=kind)
                if kind == REFUSAL:   # a BOUNCE hold parks nothing (module doc, THE BOUNCE FINISHER)
                    park_train(cdir, row, plan.why, say)
            elif plan.launch:
                cands.append((kind, row, plan, cause))
            else:
                say(f"review lane: {row['name']}: {plan.why}")
        for row in rows:   # the findings finishers after the conflict ones, before the reviews: a branch past its gate and review
            if not row.get("findings_file") or not row.get("worktree") or not row.get("report"):
                continue
            plan = plan_findings(row, ours)
            if plan.hold:
                hold(cdir, row, plan.why, say, kind=FINDINGS, findings=plan.findings)
            elif plan.launch:
                cands.append((FINDINGS, row, plan, ""))
            else:
                say(f"review lane: {row['name']}: {plan.why}")
        for row, tb in turn_back_starts(rows, all_jobs, now):   # a turned-back branch's finisher job, after the others'
            cands.append((TURN_BACK, row, Plan(True, tb.why), tb.job_id))
        for row, job in due_starts(rows, all_jobs, owner.mine(cdir), now):   # a registered lane job never started
            cands.append((DUE, row, Plan(True, f"job {job.id} ({job.role}) is registered and not started: {job.why}"),
                          job.id))
        for row in rows:
            if row.get("state") != "WAITING FOR REVIEW" or not row.get("worktree") or not row.get("report"):
                continue
            plan = plan_review(row, cdir, ours, now, say)
            if plan.stamp:
                # A reviewer killed between its verdict and its stamp (or a wave that stopped before its step 5): the verdict
                # is computed and on disk, so stamping it is the lane's (a script's) job, not a second review.
                try:
                    say(f"review lane: {row['name']}: stamped from its own verdict: {review_findings.stamp(pathlib.Path(row['report']), plan.stamp)}")
                except (review_findings.RecordError, OSError) as exc:
                    hold(cdir, row, f"its review has a verdict at this head but the report cannot be stamped: {exc}", say,
                         findings=plan.stamp)
            elif plan.hold:
                hold(cdir, row, plan.why, say, findings=plan.findings)
            elif plan.launch:
                cands.append((REVIEW, row, plan, ""))
            else:
                say(f"review lane: {row['name']}: {plan.why}")
        if not cands:
            return 0
        try:
            decision = budget()
        except Exception as exc:  # noqa: BLE001  (an estimate that cannot be read launches nothing that spends the quota)
            say(f"review lane: the budget could not be read ({type(exc).__name__}: {exc}); no agent starts")
            return 1
        if decision != "go":
            say(f"review lane: budget decision {decision}: no agent starts ({len(cands)} waiting)")
            return 0
        failed = starts = 0
        for kind, row, plan, cause in cands:
            if starts >= slots:   # a slot is a start: a refused or deferred candidate takes none (module doc, LAUNCH)
                break
            if kind == DUE:   # the job carries its own command, brief and worktree: its head, read against the tip
                # there, decides (jobs.overtaken); a start its worktree refuses is no failure (jobs.start_registered
                # says it once per cause)
                job = jobs.get(cdir, cause)
                if job is not None and (gone := jobs.overtaken(job, all_jobs, tip(job.worktree or row["worktree"]))):
                    jobs.end_overtaken(cdir, job, gone, say, now.timestamp())
                    continue
                try:
                    rc = jobs.start_registered(cdir, cause, say, start, now.timestamp())
                    failed += rc not in (0, jobs.EXIT_REFUSED)
                    after = jobs.get(cdir, cause)
                    starts += rc == 0 and after is not None and jobs.started(after)
                except OSError as exc:
                    failed += 1
                    say(f"review lane: {row['name']}: job {cause} did not start ({exc})")
                continue
            if kind == MAIN:   # the lane's own branch, made at the record's base: no survey row has it yet
                try:
                    job = start_main(cdir, repo, row["record"], cause,
                                     (argv_for or (lambda k: claude_argv(list(claude), ROLE[k], mode)))(kind), start, now,
                                     say)
                except (OSError, ValueError, train.TrainError) as exc:
                    failed += 1
                    say(f"review lane: MAIN RED at {row['tip'][:12]}: its finisher job did not start ({exc})")
                    continue
                if jobs.started(job):   # else its start said why its worktree refused it, once per cause
                    say(f"review lane: MAIN RED at {row['tip'][:12]}: {ROLE[kind]} job {job.id} started on {job.branch} "
                        f"({plan.why}; pid {job.pid})")
                continue
            if tip(row["worktree"]) != row["tip"]:
                say(f"review lane: {row['name']}: moved since the survey; left for the next tick")
                continue
            briefs = brief_for or (lambda b: conflict_brief_text(cdir, b))
            merge = kind == CONFLICT or (kind == TURN_BACK and row["turned_back"] == reports_mod.MERGE_CONFLICT)
            model = conflict_model((files_for or conflict_files)(row)) if merge else None
            argv = (argv_for or (lambda k: claude_argv(list(claude), ROLE[k], mode, model)))(kind)
            if kind == TURN_BACK:
                try:
                    job = start_turn_back(cdir, repo, row, cause, argv, briefs, start, now, say)
                except (OSError, ValueError) as exc:   # its report gone, or without the turn-back the survey read
                    failed += 1
                    say(f"review lane: {row['name']}: its turn-back finisher job did not start ({exc})")
                    continue
                if jobs.started(job):   # else its start said why its worktree refused it, once per cause
                    starts += 1
                    say(f"review lane: {row['name']} @{row['tip'][:12]}: {ROLE[kind]} job {job.id} started ({plan.why}"
                        f"{f'; on {model}' if model else ''}; pid {job.pid})")
                continue
            stop = stop_attempt(row, atts.get(row["name"], []), STOP_EXIT[kind]) if kind in STOP_EXIT else None
            bounced = land_lane.bounce_stop(row, atts.get(row["name"], [])) if kind == BOUNCE else None
            brief = (briefs(row["name"]) if kind == CONFLICT else
                     refusal_brief(stop) if kind == REFUSAL and stop else
                     bounce_brief(bounced, row["worktree"]) if bounced else "")
            try:
                job = launch(cdir, repo, kind, row, plan,
                             lambda r: {REVIEW: lambda: review_prompt(r, cdir, repo), FINDINGS: lambda: findings_prompt(r, cdir, repo),
                                        **dict.fromkeys(STOP_BRIEF, lambda: finisher_prompt(r, cdir, repo, cause, brief))}[kind](),
                             argv, start, ours, now)
            except OSError as exc:
                failed += 1
                say(f"review lane: {row['name']}: its {kind} job did not start ({exc}): the lane starts it once it is due")
                continue
            if stop and not stop.get("collected"):   # the unit need not dispatch what the lane did: the stopped attempt only, never an ENQUEUED one
                land_lane.update(stop, {"collected": True})
            ours.append(job)
            if not jobs.started(job):   # a new job's first refusal: said here once, and asked again each tick (DUE)
                say(f"review lane: {row['name']}: its {kind} job {job.id} is registered and not started: {job.refused}")
                continue
            starts += 1
            say(f"review lane: {row['name']} @{row['tip'][:12]}: {ROLE[kind]} started ({plan.why}"
                f"{f'; on {model}' if model else ''}; job {job.id}, pid {job.pid}, {job.logs[-1] if job.logs else 'no log'})")
        return 1 if failed else 0


# ── what the enqueue unit and next_unit.py read ────────────────────────────────────────────────────────────────────
@dataclasses.dataclass
class Lane:
    ticked_at: dt.datetime | None
    jobs: list[jobs.Job]
    holds: list[dict[str, Any]]

    def tick_age_min(self, now: dt.datetime | None = None) -> float | None:
        return None if self.ticked_at is None else ((now or land_lane.now_utc()) - self.ticked_at).total_seconds() / 60


def view(cdir: pathlib.Path) -> Lane:
    """The lane as its readers read it: when it last ticked, its jobs (`agents`, oldest start first) and its holds."""
    t = coord.read_json(lane_dir(cdir) / LAST_TICK, None)
    return Lane(dt.datetime.fromisoformat(t["at"]) if isinstance(t, dict) and t.get("at") else None,
                agents(jobs.load(cdir)), coord.review_lane_holds(cdir))


def agent_work(cdir: pathlib.Path, now: dt.datetime | None = None) -> list[str]:
    """What only the enqueue unit can do about the review lane's branches: its uncollected holds, and, while the lane is
    not ticking (no tick in LANE_STALE_MIN: the supervisor's lane is off or failing), the work it would start, which the
    unit starts by ticking it once. Empty when nothing is owed."""
    lane, out = view(cdir), []
    open_ = [h for h in lane.holds if not h.get("collected")]
    if open_:
        out.append("review lane holds: " + ", ".join(f"{h['branch']} ({h['why'][:80]})" for h in open_))
    age = lane.tick_age_min(now)
    surveyed = land_lane.view(cdir)
    fresh = surveyed.survey_age_min(now)
    if (age is None or age > LANE_STALE_MIN) and fresh is not None and fresh <= land_lane.SURVEY_MAX_AGE_MIN:
        atts = land_lane.by_branch(land_lane.attempts(cdir))
        waiting = [r["name"] for r in surveyed.rows if r.get("state") == "WAITING FOR REVIEW" or r.get("findings_file")
                   or (r.get("state") == "BOUNCED" and r.get("conflicts")) or bounce_cause(r, atts.get(r["name"], []))]
        if waiting:
            out.append(f"the review lane is not ticking and branches wait for it: {', '.join(waiting)}")
    return out


def collect(cdir: pathlib.Path, branches: list[str], say: Say = print) -> int:
    """The enqueue unit has handled these branches' holds. Each is marked through `land_lane.update`, which re-reads the
    hold under its own lock and sets `collected` only on the hold that was handled (the head the unit read). The tick writes
    a hold (`hold`) and removes one (`drop_stale_holds`) under the same lock, so a hold it replaced at a new head, or removed,
    since the unit read it is left as the tick left it, never written over or written back, and is said as not collected
    (exit 1)."""
    rc = 0
    for b in branches:
        mine_ = [h for h in coord.review_lane_holds(cdir) if h["branch"] == b and not h.get("collected")]
        if not mine_:
            say(f"review lane: {b}: no uncollected hold")
            rc = 1
        for h in mine_:
            path, head = pathlib.Path(h["_path"]), h.get("head")
            land_lane.update(h, lambda fresh: ({"collected": True}
                                               if path.is_file() and same_commit(fresh.get("head"), head) else {}))
            if h.get("collected"):
                say(f"review lane: {b}: hold collected")
            else:
                say(f"review lane: {b}: its hold changed since it was read (the tick replaced or removed it): nothing collected")
                rc = 1
    return rc


def unpublished_note(j: jobs.Job, publication_of: PublicationOf) -> str:
    """An ENDED finisher that moved its head and whose end head origin does not hold, in the one predicate's words (the
    status line never reads such a branch as in hand)."""
    if not (j.outcome == jobs.ENDED and kind_of(j) in FINISHERS and j.end_head and not j.published
            and not same_commit(j.end_head, j.head)):
        return ""
    pub = publication_of(j.worktree, j.subject, j.end_head)
    return "" if pub.published else f" — NOT ON ORIGIN: ended @{j.end_head[:12]}, {pub.state}"


def status_lines(cdir: pathlib.Path, now: dt.datetime | None = None, publication_of: PublicationOf = publication) -> list[str]:
    """`status`: the lane's header, its holds, and the newest job of each kind of each branch: how it stands
    (`end_word`), a reviewer's verdict, its newest log, and a finisher's end head origin does not hold."""
    lane = view(cdir)
    age = lane.tick_age_min(now)
    alive_n = sum(1 for j in lane.jobs if j.outcome is None)
    head = (f"=== REVIEW LANE: {alive_n} running · {len([h for h in lane.holds if not h.get('collected')])} held · " +
            ("never ticked: the lane is not running" if age is None else
             f"last tick {age:.0f} min ago" + (f" — STALE (over {LANE_STALE_MIN} min): run `review_lane.py tick`" if age > LANE_STALE_MIN else ""))
            + " ===")
    out = [head]
    out += [f"HOLD             {h['branch']} @{h['head'][:12]}{' [collected]' if h.get('collected') else ''}: {h['why']}"
            f" (findings file {h.get('findings') or findings_path(cdir, h['branch'])}"
            f"{': handed back, the planner plans its finisher' if h.get('kind') == FINDINGS else ''})" for h in lane.holds]
    latest: dict[tuple[str, str], jobs.Job] = {}
    for j in lane.jobs:
        latest[(j.subject, kind_of(j))] = j
    at = (now or dt.datetime.now(dt.timezone.utc)).timestamp()
    for j in latest.values():
        out.append(f"{kind_of(j).upper():<16} {j.subject} @{(j.head or '')[:12]} round {j.round}: {end_word(j, at)}"
                   f"{' → ' + j.verdict if j.verdict else ''} ({j.logs[-1] if j.logs else 'no log'})"
                   + unpublished_note(j, publication_of))
    return out


# ── the self-test ──────────────────────────────────────────────────────────────────────────────────────────────────
def self_test() -> int:
    from scratch_repo import ScratchRepo, isolate, remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    from pipeline import worktree_lease  # noqa: PLC0415  (scripts/: THE worktree lease, which a finisher's job takes)
    import verdict_line  # noqa: PLC0415  (scripts/: the one home of the landing's verdict line)
    fails: list[str] = []

    def expect(what: str, ok: bool, detail: str = "") -> None:
        if not ok:
            fails.append(f"{what}{': ' + detail if detail else ''}")

    root = scratch_dir("review-lane-selftest-")
    n_case = [0]
    t0 = dt.datetime.now(dt.timezone.utc).replace(microsecond=0)   # the findings files stamp the real clock

    def fresh() -> pathlib.Path:
        n_case[0] += 1
        c = root / f"c{n_case[0]}"
        (c / "scratch").mkdir(parents=True)
        (c / "logs").mkdir()
        return c

    def row(name: str, state: str, tip: str, **over: Any) -> dict[str, Any]:
        return {"name": name, "state": state, "content": "UNIQUE", "tip": tip, "worktree": str(root / f"wt-{name}"),
                "why": "", "lead": None, "report": str(root / f"{name}-report.md"), "conflicts": False, **over}

    def survey(c: pathlib.Path, rows: list[dict[str, Any]], at: dt.datetime = t0) -> None:
        land_lane.lane_dir(c).mkdir(parents=True, exist_ok=True)
        coord.write_json(land_lane.survey_path(c), {"at": at.isoformat(timespec="seconds"), "rows": rows,
                                                                  "landing_order": []})

    class Fake:
        """The tick's collaborators: spawn, the worktrees' tips, the budget, origin."""

        def __init__(self, c: pathlib.Path, rows: list[dict[str, Any]], **kw: Any) -> None:
            self.c, self.rows, self.said, self.started, self.decision = c, rows, [], [], "go"
            self.max_agents = kw.get("max_agents", MAX_AGENTS)
            self.files: dict[str, list[str] | None] = kw.get("files", {})
            self.pub: dict[str, Publication] = {}      # branch -> where origin stands (default: PUSHED)
            self.pushes: list[tuple[str, str]] = []    # (branch, tip) the lane pushed
            self.push_error: str | None = None
            self.pids = iter(range(50000, 60000))
            survey(c, rows)

        def start(self, argv: list[str], log: pathlib.Path) -> int:
            self.started.append(argv)
            return next(self.pids)

        def publication_of(self, wt: str | None, branch: str, tip: str | None) -> Publication:
            return self.pub.get(branch, Publication(PUSHED, tip))

        def push(self, wt: str, branch: str, tip: str) -> str | None:
            if self.push_error is None:
                self.pushes.append((branch, tip))
            return self.push_error

        def tick(self, now: dt.datetime = t0) -> list[tuple[str, str]]:
            before = {j.id for j in agents(jobs.load(self.c))}
            tips = {r["worktree"]: r["tip"] for r in self.rows}
            tick(self.c, root, max_agents=self.max_agents, budget=lambda: self.decision, start=self.start,
                 tip=tips.get, publication_of=self.publication_of, push=self.push,
                 brief_for=lambda b: f"BRIEF of {b}",
                 files_for=lambda r: self.files.get(r["worktree"]), now=now, say=self.said.append)
            return [(kind_of(j), j.subject) for j in agents(jobs.load(self.c)) if j.id not in before]

    def end(c: pathlib.Path, j: jobs.Job, rc: int = 0, end_head: str | None = None, outcome: str | None = None) -> None:
        """The job's runner records the end of its start (jobs.end_start): who ended it, if its runner did (`outcome`)."""
        jobs.end_start(c, j.id, rc=rc, end_head=end_head or j.head, end=outcome, now=t0.timestamp())

    def prompt_of(j: jobs.Job) -> str:
        return pathlib.Path(str(j.brief)).read_text(encoding="utf-8")

    def jobs_of(c: pathlib.Path, branch: str, kind: str = REVIEW) -> list[jobs.Job]:
        return mine(agents(jobs.load(c)), branch, kind)

    try:
        # 1. A branch WAITING FOR REVIEW gets ONE reviewer: round 1, the lane's findings file, the role's own definition.
        c = fresh()
        f = Fake(c, [row("b1", "WAITING FOR REVIEW", "a1a1a1a"), row("b2", "WAITING TO LAND", "b2b2b2b"), row("b3", "IN FLIGHT", "c3c3c3c")])
        started = f.tick()
        expect("a branch WAITING FOR REVIEW starts ONE reviewer, and no other state does", started == [(REVIEW, "b1")], str(started))
        r = jobs_of(c, "b1")[0]
        p = prompt_of(r)
        expect("the reviewer is a job of the lane: its exit is its result, its deadline the WAITING FOR REVIEW row's, its "
               "round and the lane's findings file fields of the one record",
               (r.role, r.ends_at_exit, r.deadline_min, r.round, r.findings, r.outcome)
               == (JOB_ROLE[REVIEW], True, landing_states.STATES["WAITING FOR REVIEW"].deadline_min, 1,
                   str(findings_path(c, "b1")), None), str(r))
        expect("the reviewer runs the role's own definition in a headless session, the prompt on stdin",
               r.argv[:4] == ["claude", "-p", "--agent", "cobol-reviewer"] and "--session-id" in r.argv
               and "--permission-prompts" in r.argv, str(r.argv))
        expect("the prompt names the branch, worktree, head, report, the lane's findings file, the label, round 1, the blocking "
               "severities, both stop files and the result line",
               all(s in p for s in (r.subject, r.worktree, r.head, f.rows[0]["report"], r.findings, "lane-review-b1-r1-1",
                                    "round 1", "critical,high,medium", str(coord.global_stop(str(c))), "STOP-loop",
                                    "REVIEW LANE RESULT"))
               and "RE-REVIEW" not in p, p[:300])
        expect("the findings file is the one review_findings reads back to its branch",
               review_findings.NAMED_FINDINGS.match(pathlib.Path(r.findings).name)["branch"] == "b1", r.findings)
        own = pathlib.Path(r.scratch)
        expect("the prompt names the reviewer's OWN scratch directory (P16, PB4473): beside its findings file, created before it "
               "starts, and not the folder of another branch's reviewer or the session scratchpad",
               f"YOUR SCRATCH DIRECTORY is {own} (MANDATORY-PRACTICES P16" in p and own.is_dir()
               and own.parent == pathlib.Path(str(r.findings)).parent and own.name == pathlib.Path(str(r.findings)).stem
               and own != scratch_path(c, REVIEW, "b2") and "session scratchpad" in p, f"{own} {p[:300]}")
        expect("a second tick while the reviewer runs starts none", f.tick() == [], str(f.said))
        expect("the agent's start is the one runner of every job (`jobs.py run`), started detached",
               f.started[0][1:4] == [str(pathlib.Path(jobs.__file__).resolve()), "--coord", str(c)]
               and f.started[0][4:6] == ["run", r.id], str(f.started))

        # 2. Stops, the budget, the survey's age, the tip that moved, and the cap. The fleet stop is the one a live
        #    supervisor writes for its own wind-down (coord.loop_fleet_stop: one whose writer has ended stops nothing).
        born = coord.process_start_time(os.getpid()) or dt.datetime.now(dt.timezone.utc)
        live = json.dumps({"writer": coord.FLEET_STOP_WRITER, "pid": os.getpid(), "why": "context-hard",
                           "started_at": (born + dt.timedelta(seconds=1)).isoformat()})
        for what, arrange in (("the loop's STOP", lambda c: (c / "STOP").write_text("", encoding="utf-8", newline="\n")),
                              ("the owner's global stop", lambda c: coord.global_stop(str(c)).write_text("", encoding="utf-8", newline="\n")),
                              ("the loop's fleet stop", lambda c: coord.fleet_stop(c / "scratch", "loop").write_text(live, encoding="utf-8", newline="\n"))):
            c2 = fresh()
            f2 = Fake(c2, [row("s1", "WAITING FOR REVIEW", "a1a1a1a")])
            arrange(c2)
            expect(f"no agent starts under {what}", f2.tick() == [] and any("no agent starts" in s for s in f2.said), str(f2.said))
        # The prompt names the loop's stops only while they address the tick's lane: here the loop ran as the other lane
        # (its lock names it), so its STOP and fleet stop are that lane's, and the prompt names the global stop alone.
        c2 = fresh()
        lane = owner.mine(c2)
        (c2 / coord.LOOP_LOCK).write_text(json.dumps({"pid": os.getpid(), "lane": "operator" if lane == "mythos" else "mythos"}),
                                          encoding="utf-8", newline="\n")
        line = stop_line(c2)
        expect("the loop of the other lane: the prompt's stop check names the global stop and not that loop's stops",
               str(coord.global_stop(str(c2))) in line and "STOP-loop" not in line and "the loop's STOP" not in line, line)
        (c2 / coord.LOOP_LOCK).unlink()
        expect("with no loop lane recorded the loop's stops address every lane, and the prompt names all three",
               all(s in stop_line(c2) for s in (str(coord.global_stop(str(c2))), str(c2 / "STOP"), "STOP-loop")), stop_line(c2))
        c2 = fresh()
        f2 = Fake(c2, [row("s1", "WAITING FOR REVIEW", "a1a1a1a")])
        f2.decision = "hold-session"
        expect("no agent starts under a budget hold (the lane spends the loop's quota)", f2.tick() == [] and any("hold-session" in s for s in f2.said), str(f2.said))
        f2.decision = "go"
        survey(c2, f2.rows, t0 - dt.timedelta(minutes=land_lane.SURVEY_MAX_AGE_MIN + 1))
        expect("a survey older than land_lane.SURVEY_MAX_AGE_MIN launches nothing", f2.tick() == [] and any("old" in s for s in f2.said), str(f2.said))
        survey(c2, f2.rows)
        tips_moved = Fake(c2, [row("s1", "WAITING FOR REVIEW", "a1a1a1a")])
        tick(c2, root, budget=lambda: "go", start=tips_moved.start, tip=lambda wt: "ffffffff", now=t0, say=tips_moved.said.append)
        expect("a branch that moved since the survey is left for the next tick",
               not agents(jobs.load(c2)) and any("moved since the survey" in s for s in tips_moved.said), str(tips_moved.said))
        c3 = fresh()
        f3 = Fake(c3, [row(f"m{i}", "WAITING FOR REVIEW", f"{i}{i}{i}{i}{i}{i}{i}") for i in range(1, 5)], max_agents=2)
        expect("at most max-agents agents run at once, in survey order", f3.tick() == [(REVIEW, "m1"), (REVIEW, "m2")], str(f3.said))
        expect("a full cap starts nothing more, and says so, naming the branches that wait",
               f3.tick() == [] and any("slots busy" in s and "m3, m4)" in s and "m1" not in s for s in f3.said), str(f3.said))

        # 3. THE LEASE: another reviewer's `start` (an older wave's file here), a verdict at the head, and a dead reviewer past the ceiling.
        c4 = fresh()
        wave = c4 / "scratch" / "review-w9-a.jsonl"
        review_findings.start(wave, 1, "L1", "a1a1a1a", "w9a-review-r1")
        f4 = Fake(c4, [row("L1", "WAITING FOR REVIEW", "a1a1a1a")])
        expect("another reviewer's `start` at the head (no verdict, young) is a lease: no second reviewer",
               f4.tick() == [] and any("started" in s and "no verdict yet" in s for s in f4.said), str(f4.said))
        started_at = dt.datetime.fromisoformat(review_findings.rounds(wave)[0].started)
        later = started_at + dt.timedelta(minutes=deadline_min(REVIEW) + 1)
        survey(c4, f4.rows, later)
        expect("the same `start` past the reviewer's deadline is a dead reviewer's: the lane reviews",
               f4.tick(later) == [(REVIEW, "L1")], str(f4.said))
        c5 = fresh()
        done5 = c5 / "scratch" / "review-w9-b.jsonl"
        review_findings.start(done5, 1, "L2", "a1a1a1a", "w9b-review-r1")
        review_findings.verdict(done5, 1)
        f5 = Fake(c5, [row("L2", "WAITING FOR REVIEW", "a1a1a1a")])
        expect("a verdict at the head in any findings file means reviewed: nothing starts", f5.tick() == [] and any("reviewed" in s for s in f5.said), str(f5.said))
        c5s = fresh()
        stamped = root / "w9z-PB1-report.md"
        stamped.write_text("# PB1 — implementer report\n\n**Status:** DONE · **branch:** `S1`\n**diffstat:** x\n\n## Rule\n",
                           encoding="utf-8", newline="\n")
        own5 = findings_path(c5s, "S1")
        review_findings.start(own5, 1, "S1", "a1a1a1a", "lane-review-S1-r1-1")
        review_findings.verdict(own5, 1)   # the reviewer was killed between its verdict and its stamp
        f5s = Fake(c5s, [row("S1", "WAITING FOR REVIEW", "a1a1a1a", report=str(stamped))])
        expect("a verdict younger than STAMP_GRACE_MIN is left to its reviewer's own stamp",
               f5s.tick() == [] and "**Review:**" not in stamped.read_text(encoding="utf-8"), str(f5s.said))
        past_grace = t0 + dt.timedelta(minutes=STAMP_GRACE_MIN + 1)
        survey(c5s, f5s.rows, past_grace)
        expect("a verdict in the lane's own file with no stamp in the report is stamped by the lane, not reviewed again",
               f5s.tick(past_grace) == [] and "**Review:** CLEAN lane-review-S1-r1-1 a1a1a1a" in stamped.read_text(encoding="utf-8")
               and not coord.review_lane_holds(c5s), str(f5s.said))
        # another file's reviewer (an older wave's) recorded its verdict and was stopped before its stamp: the lane stamps it too.
        c5w = fresh()
        stamped_w = root / "w9y-PB2-report.md"
        stamped_w.write_text("# PB2 — implementer report\n\n**Status:** DONE · **branch:** `S2`\n**diffstat:** x\n\n## Rule\n",
                             encoding="utf-8", newline="\n")
        wave_w = c5w / "scratch" / "review-w9-y.jsonl"
        review_findings.start(wave_w, 1, "S2", "a1a1a1a", "w9y-review-r1")
        review_findings.verdict(wave_w, 1)
        f5w = Fake(c5w, [row("S2", "WAITING FOR REVIEW", "a1a1a1a", report=str(stamped_w))])
        survey(c5w, f5w.rows, past_grace)
        expect("another file's verdict at the head whose stamp never came is stamped by the lane (the branch would wait for ever)",
               f5w.tick(past_grace) == [] and "**Review:** CLEAN w9y-review-r1 a1a1a1a" in stamped_w.read_text(encoding="utf-8")
               and not coord.review_lane_holds(c5w), str(f5w.said))
        c5g = fresh()
        young = root / "young-report.md"
        young.write_text("# report\n", encoding="utf-8", newline="\n")
        os.utime(young, (t0.timestamp(), t0.timestamp()))
        f5g = Fake(c5g, [row("G1", "WAITING FOR REVIEW", "a1a1a1a", report=str(young))])
        expect("kb/Work PB6580: a report written this minute is reviewed in this tick (no rolling wave reviews its own branch, "
               "so no other reviewer is coming)", f5g.tick() == [(REVIEW, "G1")], str(f5g.said))
        c5b = fresh()
        other = c5b / "scratch" / "review-w9-c.jsonl"
        review_findings.start(other, 1, "someone-else", "a1a1a1a", "w9c-review-r1")
        expect("a findings file that names another branch is no lease",
               Fake(c5b, [row("L3", "WAITING FOR REVIEW", "a1a1a1a")]).tick() == [(REVIEW, "L3")])

        # 4. RESTART-SAFE: a reviewer that ENDED before its verdict (here its runner ended it past its deadline) leaves its
        #    start (and maybe a cut-off line); the next tick mends the cut-off append and starts the round again. One whose
        #    agent DIED has no result: the jobs step resumes it (jobs.recover), and no reviewer starts beside it.
        c6 = fresh()
        f6 = Fake(c6, [row("K1", "WAITING FOR REVIEW", "a1a1a1a")])
        f6.tick()
        k = jobs_of(c6, "K1")[0]
        own = pathlib.Path(str(k.findings))
        review_findings.start(own, 1, "K1", "a1a1a1a", "lane-review-K1-r1-1")
        review_findings.finding(own, 1, json.dumps({"file": "x.py", "line": 3, "category": "correctness", "severity": "high",
                                                    "summary": "s", "failure_scenario": "f"}))
        cut = json.dumps({"kind": "finding", "round": 1, "summary": "§ half"}, ensure_ascii=False).encode()
        own.write_bytes(own.read_bytes() + cut[:cut.index("§".encode()) + 1])
        expect("the reviewer's cut-off append reads TORN before the tick", review_findings.last_verdict(own)["verdict"] == "TORN")
        expect("a reviewer job with no result (alive, or dead and resumed by the jobs step) has the branch: no second "
               "reviewer starts and nothing is mended", f6.tick() == [] and any("its reviewer is running" in s for s in f6.said)
               and review_findings.last_verdict(own)["verdict"] == "TORN", str(f6.said))
        end(c6, k, 1, outcome=jobs.STALLED)   # its runner ended it past its deadline: the job ENDED with no verdict
        again = f6.tick()
        k2 = jobs_of(c6, "K1")
        expect("the next tick mends the cut-off append and starts the SAME round again, with no hand repair",
               again == [(REVIEW, "K1")] and (k2[0].outcome, k2[0].end) == (jobs.ENDED, jobs.STALLED) and k2[1].round == 1
               and review_findings.last_verdict(own) is None and any("mended" in s for s in f6.said), f"{again} {f6.said}")
        expect("the restart's prompt lists what the ended reviewer recorded and does not record it again",
               "STARTED BEFORE" in prompt_of(k2[1]) and "do not record those findings again" in prompt_of(k2[1]), prompt_of(k2[1])[-400:])
        expect("`start` of the unfinished round is allowed, and the standing finding counts at the verdict",
               review_findings.start(own, 1, "K1", "a1a1a1a", "lane-review-K1-r1-2")["round"] == 1
               and review_findings.verdict(own, 1)["findings"] == 1)
        c7 = fresh()
        f7 = Fake(c7, [row("K2", "WAITING FOR REVIEW", "a1a1a1a")])
        bad = findings_path(c7, "K2")
        review_findings.start(bad, 1, "K2", "a1a1a1a", "x")
        bad.write_bytes(bad.read_bytes() + b"{not json}\n" + bad.read_bytes())
        expect("a tear before more lines is the operator's: a HOLD, nothing started, the file untouched",
               f7.tick() == [] and any(h["branch"] == "K2" for h in coord.review_lane_holds(c7)) and b"{not json}" in bad.read_bytes(), str(f7.said))
        expect("a hold names the findings file a hand-dispatched reviewer records in, and `status` prints it (R1-5)",
               coord.review_lane_holds(c7)[0].get("findings") == str(bad) and str(bad) in "\n".join(status_lines(c7)), str(coord.review_lane_holds(c7)))
        # The enqueue unit's hand-dispatched reviewer records into that SAME (lane-own) file; the operator mends the tear
        # and the reviewer's round is open there. The lane must not start a second reviewer of the round beside it.
        bad.unlink()
        review_findings.start(bad, 1, "K2", "a1a1a1a", "enqueue-review-K2-r1")
        expect("a mended torn-file hold with the unit's reviewer open in the lane's own file starts NO second reviewer",
               f7.tick() == [] and not jobs_of(c7, "K2")
               and "until the enqueue unit collects it" in plan_review(f7.rows[0], c7, [], t0, f7.said.append).why, str(f7.said))
        expect("the lane keeps waiting on later ticks too, the hold uncollected", f7.tick() == [] and not jobs_of(c7, "K2"), str(f7.said))
        collect(c7, ["K2"], say=lambda s: None)
        expect("once the unit has collected the hold, its reviewer gone, the lane starts the open round again",
               f7.tick() == [(REVIEW, "K2")] and jobs_of(c7, "K2")[0].round == 1, str(f7.said))

        # 5. ROUNDS: round 2 reviews the finisher's diff; past REVIEW_FIX_ROUNDS the blocking set is the cap's.
        c8 = fresh()
        own8 = findings_path(c8, "R1")
        review_findings.start(own8, 1, "R1", "a1a1a1a", "l1")
        review_findings.finding(own8, 1, json.dumps({"file": "x.py", "line": 3, "category": "c", "severity": "high", "summary": "s", "failure_scenario": "f"}))
        review_findings.verdict(own8, 1)
        f8 = Fake(c8, [row("R1", "WAITING FOR REVIEW", "b2b2b2b")])
        f8.tick()
        r8 = jobs_of(c8, "R1")[0]
        expect("a branch that moved past a reviewed head is round 2, a RE-REVIEW of the diff since that head",
               r8.round == 2 and "RE-REVIEW" in prompt_of(r8)
               and "git diff a1a1a1a..HEAD" in prompt_of(r8) and "critical,high,medium" in prompt_of(r8), prompt_of(r8)[:400])
        expect("the blocking severities are the cap's after the review lane's finisher rounds",
               blocking_for(REVIEW_FIX_ROUNDS) == "critical,high,medium" and blocking_for(REVIEW_FIX_ROUNDS + 1) == "critical,high")

        # 6. ATTEMPT_LIMIT: reviewers that end with no verdict are retried, then HELD.
        c9 = fresh()
        f9 = Fake(c9, [row("A1", "WAITING FOR REVIEW", "a1a1a1a")])
        for i in range(ATTEMPT_LIMIT):
            expect(f"review attempt {i + 1} starts", f9.tick() == [(REVIEW, "A1")], str(f9.said))
            end(c9, jobs_of(c9, "A1")[-1], 1, outcome=jobs.STALLED)
        expect("after ATTEMPT_LIMIT reviewers with no verdict at one head the lane HOLDS, starts none, and asks for the unit",
               f9.tick() == [] and any(h["branch"] == "A1" for h in coord.review_lane_holds(c9))
               and any(w.startswith("review lane holds: A1") for w in agent_work(c9, t0)), f"{f9.said} {agent_work(c9, t0)}")
        expect("a new head is a new case: the hold is dropped and the lane reviews again",
               (f9.rows[0].__setitem__("tip", "d4d4d4d"), survey(c9, f9.rows), f9.tick())[2] == [(REVIEW, "A1")] and not coord.review_lane_holds(c9))
        # a reviewer a LOOP STOP ended failed at nothing; however many stops came, the round starts again.
        c9s = fresh()
        f9s = Fake(c9s, [row("A2", "WAITING FOR REVIEW", "a1a1a1a")])
        for i in range(ATTEMPT_LIMIT + 1):
            expect(f"review {i + 1} after {i} loop stops starts again", f9s.tick() == [(REVIEW, "A2")] and not coord.review_lane_holds(c9s), str(f9s.said))
            end(c9s, jobs_of(c9s, "A2")[-1], 1, outcome=jobs.STOPPED)
        expect("loop stops never make a HOLD for the enqueue unit", not coord.review_lane_holds(c9s) and agent_work(c9s, t0) == [], str(agent_work(c9s, t0)))

        # 7. THE CONFLICT FINISHER: an exit 4 and a DIRTY bounce each get ONE per head, with the brief; the exit 4 is collected.
        c10 = fresh()
        att = land_lane.lane_dir(c10) / land_lane.ATTEMPTS
        att.mkdir(parents=True)
        rec4 = {"id": "000001-x-F1", "branch": "F1", "head": "a1a1a1a", "worktree": str(root / "wt-F1"), "rc": 4, "end_head": "a1a1a1a",
                "verdict": verdict_line.render(verdict_line.conflict_outcome(["x.py"]), "F1"), "collected": False}
        coord.write_json(att / "000001-x-F1.json", rec4)
        f10 = Fake(c10, [row("F1", "STOPPED", "a1a1a1a"), row("F2", "BOUNCED", "b2b2b2b", conflicts=True, why="pull request #9 conflicts with main (merge state DIRTY)"),
                         row("F3", "BOUNCED", "c3c3c3c", why="removed from the merge queue (FAILED_CHECKS)")])
        started = f10.tick()
        expect("an exit-4 stop and a DIRTY bounce each start a conflict finisher; a bounce for failed checks does not",
               started == [(CONFLICT, "F1"), (CONFLICT, "F2")], str(started))
        pf = prompt_of(jobs_of(c10, "F1", CONFLICT)[0])
        expect("the finisher runs the cobol-finisher role; its prompt carries finisher-brief.md, the stop line and the brief verbatim",
               jobs_of(c10, "F1", CONFLICT)[0].argv[3] == "cobol-finisher" and "finisher-brief.md" in pf and "ENQUEUE: CONFLICT" in pf
               and "BRIEF of F1" in pf and "FINISHER RESULT" in pf, pf[:400])
        expect("the finisher is a job of the lane, its deadline the STOPPED row's", (jobs_of(c10, "F1", CONFLICT)[0].role,
               jobs_of(c10, "F1", CONFLICT)[0].deadline_min) == ("conflict", landing_states.STATES["STOPPED"].deadline_min))
        fin = pathlib.Path(str(jobs_of(c10, "F1", CONFLICT)[0].scratch))
        expect("the finisher gets its own scratch directory too (P16), distinct from the reviewer's of the same branch",
               f"YOUR SCRATCH DIRECTORY is {fin} (MANDATORY-PRACTICES P16" in pf and fin.is_dir()
               and fin == scratch_path(c10, CONFLICT, "F1") and fin != scratch_path(c10, REVIEW, "F1"), f"{fin} {pf[:300]}")
        expect("the lane collects the exit-4 attempt it started a finisher for", land_lane.attempts(c10)[0].get("collected") is True)
        expect("the unit's work is the failed-checks bounce only; the lane's rows are nobody's",
               land_lane.agent_work(c10, t0).reasons == ["bounced: F3"] and land_lane.stop_reason(c10) is None, str(land_lane.agent_work(c10, t0).reasons))
        # THE WORKTREE LEASE (DESIGN-landing-pipeline.md section 9.1): a finisher starts only under its worktree's
        # lease, which its job's start takes (jobs.launch). In a worktree an operator's agent holds, its job is
        # registered and not started, said once, and asked again each tick; in a free one its job record names its
        # lease, which the runner presents to the finisher's gate and commits and gives back when the agent ends
        # (jobs.run_job).
        lrepo = ScratchRepo.init(root / "lease-repo")
        lrepo.commit("base", {"a.txt": "a"})
        lrepo.worktree(root / "wt-L1", branch="L1")
        lrepo.worktree(root / "wt-L2", branch="L2")
        held = worktree_lease.take(root / "wt-L1", "hand", "hand dispatch", "an operator's agent", {},
                                   coord_dir=root / "lease-coord")
        cl = fresh()
        fl = Fake(cl, [row("L1", "BOUNCED", "l1l1l1l", conflicts=True, why="pull request #7 conflicts with main (merge state DIRTY)"),
                       row("L2", "BOUNCED", "l2l2l2l", conflicts=True, why="pull request #8 conflicts with main (merge state DIRTY)")],
                  max_agents=2)
        fl.tick()

        def lock_of(name: str) -> worktree_lease.Lease | None:
            return worktree_lease.Lease.parse(worktree_lease.read_reason(root / f"wt-{name}"))

        def ran(name: str) -> list[str]:
            """The job ids of `name`'s conflict finishers whose runner the lane started (argv: ... run <id> ...)."""
            ids = {j.id for j in jobs_of(cl, name, CONFLICT)}
            return [a[5] for a in fl.started if a[5] in ids]

        l1, l2 = jobs_of(cl, "L1", CONFLICT), jobs_of(cl, "L2", CONFLICT)
        def refusals() -> list[str]:
            return [s for s in fl.said if "L1" in s and "not started" in s and "hand dispatch" in s]
        expect("a finisher in a worktree another holder leases is not started, naming the holder; one in a free worktree "
               "starts under a job lease its job record names",
               len(l1) == 1 and not jobs.started(l1[0]) and "hand dispatch" in str(l1[0].refused) and not ran("L1")
               and len(refusals()) == 1 and lock_of("L1") == held
               and len(l2) == 1 and ran("L2") == [l2[0].id] and lock_of("L2") is not None
               and (lock_of("L2").kind, lock_of("L2").holder, lock_of("L2").id) == ("job", l2[0].id, l2[0].lease),
               f"{l1} {l2} {fl.said}")
        fl.tick()
        expect("the next tick asks again and says nothing new (once per holder), the waiting job taking no agent slot",
               len(refusals()) == 1 and not ran("L1") and not any("slots busy" in s for s in fl.said)
               and len(jobs_of(cl, "L1", CONFLICT)) == 1, str(fl.said))
        worktree_lease.release(root / "wt-L1", held.id)
        fl.tick()
        l1 = jobs_of(cl, "L1", CONFLICT)
        expect("the hand lease released, the next tick starts it under a job lease of its own",
               ran("L1") == [l1[0].id] and lock_of("L1") is not None
               and (lock_of("L1").kind, lock_of("L1").holder, lock_of("L1").id) == ("job", l1[0].id, l1[0].lease),
               f"{l1} {fl.said}")
        for name, j in (("L1", l1[0]), ("L2", l2[0])):
            worktree_lease.release(root / f"wt-{name}", str(j.lease))
        end(c10, jobs_of(c10, "F2", CONFLICT)[0], 0, end_head="e5e5e5e")   # F2's finisher committed
        end(c10, jobs_of(c10, "F1", CONFLICT)[0], 0)                        # F1's ended with the head where it found it
        expect("ONE finisher per head: the same conflict at the same head starts none", f10.tick() == [], str(f10.said))
        expect("a finisher that ended with the head where it found it is a HOLD for the enqueue unit",
               any(h["branch"] == "F1" and "head unchanged" in h["why"] for h in coord.review_lane_holds(c10)), str(coord.review_lane_holds(c10)))
        expect("a finisher that moved the head is judged and holds nothing", not any(h["branch"] == "F2" for h in coord.review_lane_holds(c10)), str(coord.review_lane_holds(c10)))
        expect("`collect` clears a hold from the unit's work", collect(c10, ["F1"], say=lambda s: None) == 0
               and not [w for w in agent_work(c10, t0) if "F1" in w])
        # `collect` marks the hold it read and no other: a hold the tick replaced at a new head, or removed, between the
        # unit's read and its write is left as the tick left it (the listing is where the tick's write is planted)
        listed = coord.review_lane_holds
        for what, new_tip in (("replaced at a new head", "h2h2h2h"), ("removed", None)):
            ch = fresh()
            hold(ch, row("H1", "BOUNCED", "h1h1h1h"), "the unit's to handle", lambda _m: None)
            path_h = pathlib.Path(listed(ch)[0]["_path"])
            ticked: list[bool] = []

            def listing_then_the_tick(cdir_: pathlib.Path, _ch: pathlib.Path = ch, _tip: str | None = new_tip,
                                      _path: pathlib.Path = path_h, _ticked: list[bool] = ticked) -> list[dict[str, Any]]:
                out = listed(cdir_)
                if not _ticked:
                    _ticked.append(True)
                    _path.unlink()
                    if _tip:
                        hold(_ch, row("H1", "BOUNCED", _tip), "the tick's own", lambda _m: None)
                return out
            said_h: list[str] = []
            coord.review_lane_holds = listing_then_the_tick
            try:
                rc_h = collect(ch, ["H1"], say=said_h.append)
            finally:
                coord.review_lane_holds = listed
            now_h = coord.read_json(path_h, None)
            expect(f"`collect` of a hold the tick {what} after the unit read it: exit 1, nothing collected, said",
                   rc_h == 1 and any("its hold changed since it was read" in m for m in said_h), f"{rc_h} {said_h}")
            if new_tip:
                expect("the tick's new hold stands as the tick wrote it (its head, its words, uncollected)",
                       isinstance(now_h, dict) and now_h.get("head") == new_tip and now_h.get("why") == "the tick's own"
                       and now_h.get("collected") is False, str(now_h))
            else:
                expect("the hold the tick removed is not written back", now_h is None and not path_h.exists(), str(now_h))
        # the tick's own writes of a hold take the lock `land_lane.update` marks it under: while `update` holds it, a hold at
        # a new head and the removal of a hold wait for it, and fail loudly when it stays held (the stale-lock age is raised
        # past any clock the self-test is run under, the wait cut short)
        ck = fresh()
        hold(ck, row("H2", "BOUNCED", "h1h1h1h"), "the unit's to handle", lambda _m: None)
        under: list[str] = []

        def the_tick_writes(_fresh: dict[str, Any]) -> dict[str, Any]:
            for what, act in (("a hold at a new head", lambda: hold(ck, row("H2", "BOUNCED", "h2h2h2h"), "next", lambda _m: None)),
                              ("the removal of a hold", lambda: drop_stale_holds(ck, {}))):
                try:
                    act()
                    under.append(f"{what}: written")
                except SystemExit:
                    under.append(f"{what}: waited")
            return {}
        lock_bounds = (coord.LOCK_WAIT_S, coord.LOCK_STALE_S)
        coord.LOCK_WAIT_S, coord.LOCK_STALE_S = 0.2, 1e12
        try:
            land_lane.update(coord.review_lane_holds(ck)[0], the_tick_writes)
        finally:
            coord.LOCK_WAIT_S, coord.LOCK_STALE_S = lock_bounds
        left = coord.review_lane_holds(ck)
        expect("while `collect`'s `land_lane.update` holds a hold's lock, the tick's write of a hold at a new head and its "
               "removal of a hold wait for it and write nothing",
               under == ["a hold at a new head: waited", "the removal of a hold: waited"]
               and [(x["head"], x["collected"]) for x in left] == [("h1h1h1h", False)], f"{under} {left}")
        hold(ck, row("H2", "BOUNCED", "h2h2h2h"), "next", lambda _m: None)
        expect("the lock let go, the tick writes the hold at the new head", [x["head"] for x in coord.review_lane_holds(ck)] == ["h2h2h2h"],
               str(coord.review_lane_holds(ck)))
        drop_stale_holds(ck, {"H2": row("H2", "BOUNCED", "h2h2h2h")})
        expect("a hold whose branch is at its head is kept, and one whose branch moved or left the survey is removed",
               len(coord.review_lane_holds(ck)) == 1
               and (drop_stale_holds(ck, {"H2": row("H2", "BOUNCED", "h3h3h3h")}), not coord.review_lane_holds(ck))[1],
               str(coord.review_lane_holds(ck)))
        # a conflict finisher whose agent died and whose recovery PARKED it (jobs.recover) resolved nothing either
        c10p = fresh()
        att_p = land_lane.lane_dir(c10p) / land_lane.ATTEMPTS
        att_p.mkdir(parents=True)
        coord.write_json(att_p / "000001-x-F6.json", dict(rec4, id="000001-x-F6", branch="F6", worktree=str(root / "wt-F6"),
                                                          verdict=verdict_line.render(verdict_line.conflict_outcome(["x.py"]), "F6")))
        f10p = Fake(c10p, [row("F6", "STOPPED", "a1a1a1a")])
        expect("an exit-4 stop starts its conflict finisher", f10p.tick() == [(CONFLICT, "F6")], str(f10p.said))
        jobs.update(c10p, jobs_of(c10p, "F6", CONFLICT)[0].id, lambda j: setattr(j, "outcome", "PARKED"))
        expect("a conflict finisher its recovery PARKED at the head is a HOLD of kind conflict, and none starts again",
               f10p.tick() == [] and any(h["branch"] == "F6" and "head unchanged" in h["why"] and "PARKED" in h["why"]
                                         and h.get("kind") == CONFLICT for h in coord.review_lane_holds(c10p)),
               str(coord.review_lane_holds(c10p)))
        # the lane collects ONLY the exit-4 attempt; a DIRTY bounce's latest attempt is the ENQUEUED one, still owed
        # its leads and landing record. A finisher a loop stop cut off is started again, not held.
        c10b = fresh()
        att_b = land_lane.lane_dir(c10b) / land_lane.ATTEMPTS
        att_b.mkdir(parents=True)
        enq = {"id": "000001-x-F4", "branch": "F4", "head": "a1a1a1a", "worktree": str(root / "wt-F4"), "rc": 0, "end_head": "a1a1a1a",
               "verdict": verdict_line.render("ENQUEUED", "F4"), "collected": False}
        coord.write_json(att_b / "000001-x-F4.json", enq)
        f10b = Fake(c10b, [row("F4", "BOUNCED", "a1a1a1a", conflicts=True, why="pull request #9 conflicts with main (merge state DIRTY)")])
        expect("a DIRTY bounce starts its finisher", f10b.tick() == [(CONFLICT, "F4")], str(f10b.said))
        # PB6970: the conflict finisher's model follows the conflict. Files a tool regenerates do not count; at most
        # LIGHT_CONFLICT_MAX left by hand is LIGHT_MODEL, more (or files git could not read) the role's own model.
        expect("a conflict of tool-resolved files and three source files is light",
               conflict_model(["tests/version-matrix/inventory/1985.json", "tests/version-matrix/code-reads-1985/x.json",
                               "docs/rearchitecture/architecture-edges.json", "src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin",
                               "src/WiseOwl.Cobol.Runtime/PublicAPI.Unshipped.txt", "DEVLOG/pending-x.md", "kb/Work/PB1.md",
                               "src/a.cs", "src/b.cs", "src\\c.cs"]) == LIGHT_MODEL)
        expect("four source files take the role's own model",
               conflict_model(["src/a.cs", "src/b.cs", "src/c.cs", "docs/d.md"]) is None)
        expect("files git could not read, and a conflict whose dry merge finds nothing, take the role's own model "
               "(review R1-1)", conflict_model(None) is None and conflict_model([]) is None)
        expect("a foreseen conflict is measured against the queued entry ahead, as its brief is; any other against main",
               land_lane.conflict_target({"foreseen": [{"branch": "origin/main", "head": "m"}, {"branch": "A", "head": "a9"},
                                                       {"branch": "C", "head": "c9"}]})[:2] == ("a9", "A")
               and land_lane.conflict_target({"foreseen": []})[:2] == (land_lane.MAIN, "origin/main")
               and land_lane.conflict_target(None)[:2] == (land_lane.MAIN, "origin/main"))
        expect("a model rides the argv as --model after the agent; none leaves the role's definition alone",
               claude_argv(["claude"], ROLE[CONFLICT], "m", "sonnet")[:6] == ["claude", "-p", "--agent", "cobol-finisher", "--model", "sonnet"]
               and "--model" not in claude_argv(["claude"], ROLE[CONFLICT], "m"))
        for files, model in ((["src/a.cs"], LIGHT_MODEL), (["src/a.cs", "src/b.cs", "src/c.cs", "src/d.cs"], None)):
            c10m = fresh()
            att_m = land_lane.lane_dir(c10m) / land_lane.ATTEMPTS
            att_m.mkdir(parents=True)
            coord.write_json(att_m / "000001-x-F5.json", dict(enq, id="000001-x-F5", branch="F5", worktree=str(root / "wt-F5")))
            f10m = Fake(c10m, [row("F5", "BOUNCED", "a1a1a1a", conflicts=True, why="pull request #9 conflicts with main (merge state DIRTY)")],
                        files={str(root / "wt-F5"): files})
            f10m.tick()
            argv_m = [*(j.argv or []) for j in jobs_of(c10m, "F5", CONFLICT)[-1:]]
            expect(f"the tick starts a {len(files)}-file conflict's finisher on {model or 'the role model'}",
                   (("--model" in argv_m and argv_m[argv_m.index("--model") + 1] == model) if model else "--model" not in argv_m)
                   and any((f"on {model}" in s) == bool(model) for s in f10m.said if "started" in s), str(argv_m) + str(f10m.said))
        expect("the ENQUEUED attempt is NOT collected: its leads and landing record are still the unit's",
               land_lane.attempts(c10b)[0].get("collected") is False
               and any("F4" in w for w in land_lane.agent_work(c10b, t0).reasons), str(land_lane.agent_work(c10b, t0).reasons))
        for i in range(2):
            end(c10b, jobs_of(c10b, "F4", CONFLICT)[-1], 1, outcome=jobs.STOPPED)
            expect(f"a finisher cut off by a loop stop (stop {i + 1}) is started again at the same head",
                   f10b.tick() == [(CONFLICT, "F4")] and not coord.review_lane_holds(c10b), str(f10b.said))

        # 8. agent_work and status: a lane that is not ticking hands its work to the unit; a ticking one hands none.
        c11 = fresh()
        f11 = Fake(c11, [row("W1", "WAITING FOR REVIEW", "a1a1a1a")])
        expect("never ticked and a branch waits: the unit ticks it once", any("not ticking" in w and "W1" in w for w in agent_work(c11, t0)), str(agent_work(c11, t0)))
        # a survey older than land_lane.SURVEY_MAX_AGE_MIN (the unit's tick under -LandLaneSeconds 0, before step 3's
        # landing tick): nothing launches AND the tick is no TICK, so the branches stay reported to the unit; agent_work and
        # the tick read ONE threshold (a 15 min survey is fresh to both).
        stale = t0 - dt.timedelta(minutes=land_lane.SURVEY_MAX_AGE_MIN + 1)
        survey(c11, f11.rows, stale)
        f11.tick()
        expect("a tick that read a stale survey is not a tick: the lane still reports not ticking and the survey is the unit's to take",
               not agents(jobs.load(c11)) and view(c11).ticked_at is None and not agent_work(c11, t0), str(agent_work(c11, t0)))
        survey(c11, f11.rows, t0 - dt.timedelta(minutes=15))
        expect("a 15 min old survey is fresh to agent_work and to the tick alike",
               any("W1" in w for w in agent_work(c11, t0)) and f11.tick() == [(REVIEW, "W1")], str(f11.said))
        c11 = fresh()
        f11 = Fake(c11, [row("W1", "WAITING FOR REVIEW", "a1a1a1a")])
        f11.tick()
        expect("a ticking lane owes the unit nothing for a branch it is reviewing", agent_work(c11, land_lane.now_utc()) == [], str(agent_work(c11, land_lane.now_utc())))
        expect("status counts the running reviewer and names the branch",
               "1 running" in status_lines(c11)[0] and any("W1" in ln and "RUNNING" in ln for ln in status_lines(c11)), "\n".join(status_lines(c11)))
        expect("status says a lane that is not ticking", "never ticked" in status_lines(fresh())[0])

        # 8b. THE FINDINGS FINISHER: a branch whose review FINDINGS stamp covers its tip gets ONE finisher the
        # moment the verdict is judged; its new tip is reviewed again; the capped round and a failing finisher are not retried for ever.
        def findings_case(round_: int, severity: str = "high", blocking: str | None = None) -> tuple[pathlib.Path, pathlib.Path]:
            c = fresh()
            # an older rolling wave's file (the survey's lane_findings_file names it like any other;
            # test_tick case_005c): not the lane's own file
            fp = c / "scratch" / "review-w9-b.jsonl"
            for k in range(1, round_ + 1):
                review_findings.start(fp, k, "F1", f"a{k}a{k}a{k}a", "w9b-review")
                review_findings.finding(fp, k, json.dumps({"file": "x.py", "line": 3, "category": "c", "severity": severity,
                                                           "summary": "s", "failure_scenario": "f"}))
                review_findings.verdict(fp, k, tuple((blocking or (",".join(review_findings.BLOCKING_DEFAULT) if k <= REVIEW_FIX_ROUNDS
                                                                    else ",".join(review_findings.BLOCKING_AT_CAP))).split(",")))
            return c, fp

        c14, fp14 = findings_case(1)
        f14 = Fake(c14, [row("F1", "DECISION", f"a1a1a1a", findings_file=str(fp14))])
        expect("a FINDINGS branch starts ONE cobol-finisher at once (the planner is not waited for)", f14.tick() == [(FINDINGS, "F1")], str(f14.said))
        r14 = jobs_of(c14, "F1", FINDINGS)[0]
        p14 = prompt_of(r14)
        expect("it runs the finisher's own definition, and its prompt names the findings file, round, report, worktree, head, "
               "its own scratch directory, both stop files and the result line",
               r14.argv[:4] == ["claude", "-p", "--agent", "cobol-finisher"] and r14.findings == str(fp14) and r14.round == 1
               and all(s in p14 for s in (str(fp14), "round 1", f14.rows[0]["report"], r14.worktree, r14.head, "REVIEW FINDINGS",
                                          f"YOUR SCRATCH DIRECTORY is {r14.scratch}", "STOP-loop", "FINISHER RESULT", "## Review findings"))
               and pathlib.Path(str(r14.scratch)).name == "findings-F1", p14[:400])
        expect("a second tick while it runs starts no second finisher and no reviewer", f14.tick() == [], str(f14.said))
        # the finisher's commits: the branch reads WAITING FOR REVIEW at the new head, and the lane reviews it NOW (no 5 min grace)
        end(c14, r14, 0, end_head="b2b2b2b")
        f14.rows[0].update(state="WAITING FOR REVIEW", tip="b2b2b2b", findings_file=None)
        os.utime(f14.rows[0]["report"], None) if os.path.exists(f14.rows[0]["report"]) else pathlib.Path(f14.rows[0]["report"]).write_text("", encoding="utf-8", newline="\n")
        survey(c14, f14.rows)
        expect("the finisher's new head is reviewed again at once (its report is minutes old)", f14.tick() == [(REVIEW, "F1")], str(f14.said))
        # the re-review is round 2 OF THE FILE THE FINISHER ANSWERED (the wave's), the diff since round 1's head, so the
        # cap counts on; not round 1 of the lane's own file over the whole branch
        rv14 = jobs_of(c14, "F1", REVIEW)[0]
        pv14 = prompt_of(rv14)
        expect("the re-review is round 2 of the answered file, scoped to the diff since the head round 1 reviewed",
               rv14.findings == str(fp14) and rv14.round == 2
               and f"git diff a1a1a1a..HEAD" in pv14 and str(fp14) in pv14 and not findings_path(c14, "F1").exists(),
               f"{rv14.findings} round {rv14.round}")
        # while a finisher runs, a reviewer is not started over its WIP commits
        c14b, fp14b = findings_case(1)
        f14b = Fake(c14b, [row("F2", "DECISION", "a1a1a1a", findings_file=str(fp14b))])
        f14b.tick()
        f14b.rows[0].update(state="WAITING FOR REVIEW", tip="c3c3c3c", findings_file=None)
        survey(c14b, f14b.rows)
        os.utime(f14b.rows[0]["report"], (0, 0)) if os.path.exists(f14b.rows[0]["report"]) else None
        expect("no reviewer starts while the branch's finisher is still running", f14b.tick() == [] and any("finisher is running" in s for s in f14b.said), str(f14b.said))
        # the cap: the round after the last finisher belongs to the planner; a CLEAN or non-blocking verdict has no finisher
        c15, fp15 = findings_case(REVIEW_FIX_ROUNDS + 1)
        f15 = Fake(c15, [row("F3", "DECISION", f"a{REVIEW_FIX_ROUNDS + 1}a{REVIEW_FIX_ROUNDS + 1}a{REVIEW_FIX_ROUNDS + 1}a", findings_file=str(fp15))])
        expect("the capped round starts no lane finisher (the planner's, as before)", f15.tick() == [] and not coord.review_lane_holds(c15), str(f15.said))
        expect("review_findings.finisher_due: uncapped FINDINGS yes, capped no, CLEAN no, none no",
               review_findings.finisher_due(review_findings.last_verdict(fp14)) and not review_findings.finisher_due(review_findings.last_verdict(fp15))
               and not review_findings.finisher_due(None))
        # a finisher that ends with the head unchanged is retried once, then HELD (the operator told), never a silent wait
        c16, fp16 = findings_case(1)
        f16 = Fake(c16, [row("F4", "DECISION", "a1a1a1a", findings_file=str(fp16))])
        for i in range(ATTEMPT_LIMIT):
            expect(f"findings finisher attempt {i + 1} starts", f16.tick() == [(FINDINGS, "F4")], str(f16.said))
            end(c16, jobs_of(c16, "F4", FINDINGS)[-1], 1)
        expect("after ATTEMPT_LIMIT findings finishers that moved nothing the lane HOLDS, starts none, and asks for the unit",
               f16.tick() == [] and any(h["branch"] == "F4" for h in coord.review_lane_holds(c16)) and any(w.startswith("review lane holds: F4") for w in agent_work(c16, t0)),
               f"{f16.said} {agent_work(c16, t0)}")
        # the hold names the FINDINGS file it concerns (not the lane's own), and hands the branch back to the planner
        h16 = next(h for h in coord.review_lane_holds(c16) if h["branch"] == "F4")
        expect("the findings HOLD is kind FINDINGS, names the answered findings file, and status says the planner plans it",
               h16.get("kind") == FINDINGS and h16["findings"] == str(fp16)
               and any("F4" in ln and str(fp16) in ln and "planner plans its finisher" in ln for ln in status_lines(c16)),
               f"{h16} {status_lines(c16)}")
        import prune_worktrees  # noqa: PLC0415  (the survey: THE rule of who answers a FINDINGS branch)
        hb = prune_worktrees.findings_handed_back
        expect("prune_worktrees.findings_handed_back: the held branch at its head yes (lane_findings_file then names no "
               "file, so the lane starts none and plan_wave plans it), at a new head "
               "or another branch no", hb(c16, "F4", "a1a1a1a") and not hb(c16, "F4", "e5e5e5e") and not hb(c16, "F5", "a1a1a1a") and not hb(c14, "F1", "a1a1a1a"))
        collect(c16, ["F4"], say=lambda _m: None)
        expect("a collected findings hold still hands the branch back while it is at that head, and starts no lane finisher",
               hb(c16, "F4", "a1a1a1a") and f16.tick() == [], str(f16.said))
        # a loop stop that cut a finisher off failed at nothing
        c17, fp17 = findings_case(1)
        f17 = Fake(c17, [row("F5", "DECISION", "a1a1a1a", findings_file=str(fp17))])
        for i in range(ATTEMPT_LIMIT + 1):
            expect(f"findings finisher {i + 1} after {i} loop stops starts again", f17.tick() == [(FINDINGS, "F5")] and not coord.review_lane_holds(c17), str(f17.said))
            end(c17, jobs_of(c17, "F5", FINDINGS)[-1], 1, outcome=jobs.STOPPED)
        # a branch with no findings_file (the survey's lane_findings_file said no: carried, no worktree, capped) is not the lane's
        c18 = fresh()
        f18 = Fake(c18, [row("F6", "DECISION", "a1a1a1a", findings_file=None), row("F7", "DECISION", "b1b1b1b", findings_file=str(fp14), worktree=None)])
        expect("a DECISION row the survey names no findings file for, or one with no worktree, starts nothing", f18.tick() == [], str(f18.said))
        # conflict finishers go before findings finishers, which go before reviews (the cap's slots)
        c19, fp19 = findings_case(1)
        f19 = Fake(c19, [row("G1", "WAITING FOR REVIEW", "1a1a1a1"), row("F8", "DECISION", "a1a1a1a", findings_file=str(fp19)),
                         row("G2", "BOUNCED", "2a2a2a2", conflicts=True)], max_agents=2)
        expect("a conflict finisher, then a findings finisher, then reviews: two slots go to the first two kinds",
               f19.tick() == [(CONFLICT, "G2"), (FINDINGS, "F8")], str(f19.said))
        expect("agent_work names a FINDINGS branch while the lane is not ticking",
               any("F9" in w for w in agent_work(
                   (lambda c: (survey(c, [row("F9", "DECISION", "a1a1a1a", findings_file=str(fp14))]), c)[1])(fresh()), t0)))

        # 9. THE RUNNER is the one runner of every job, jobs.run_job: its cases are the jobs tests'
        #    (scripts/selftests/orchestrator/jobs/test_jobs.py, THE RUNNER).
        # 14. a finisher's LOCAL end head is no resolution until origin holds it.
        def plant_job(c: pathlib.Path, n: int, kind: str, b: str, tag: str) -> None:
            jid = f"{n:06d}-x-{kind}-{b}"
            jobs.register(c, subject=b, role=JOB_ROLE[kind], now=t0.timestamp(), worktree=str(root / f"wt-{b}"), branch=b,
                          head=f"a{tag}a{tag}a{tag}a", job_id=jid, argv=["claude"], ends_at_exit=True, round=1)
            jobs.end_start(c, jid, rc=0, end_head=f"e{tag}e{tag}e{tag}e", now=t0.timestamp())
            jobs.update(c, jid, lambda j: setattr(j, "judged", True))

        c14 = fresh()
        f14 = Fake(c14, [row(f"P{i}", "WAITING FOR REVIEW", f"e{i}e{i}e{i}e") for i in range(1, 5)], max_agents=0)
        for i, kind in enumerate((CONFLICT, CONFLICT, FINDINGS, CONFLICT), start=1):
            plant_job(c14, i, kind, f"P{i}", str(i))
        f14.pub = {"P1": Publication(AHEAD, "a1a1a1a"), "P2": Publication(DIVERGED, "d2d2d2d"),
                   "P3": Publication(AHEAD, "a3a3a3a"), "P4": Publication(PUSHED, "e4e4e4e")}
        stat14 = status_lines(c14, now=t0, publication_of=f14.publication_of)
        expect("the status line reads an unpublished finisher through the same predicate",
               any("P2" in ln and "NOT ON ORIGIN" in ln and "DIVERGED" in ln for ln in stat14)
               and not any("P4" in ln and "NOT ON ORIGIN" in ln for ln in stat14), "\n".join(stat14))
        f14.tick()
        expect("a finisher that ended AHEAD of origin (conflict or findings) is pushed by the lane to its own branch",
               sorted(f14.pushes) == [("P1", "e1e1e1e"), ("P3", "e3e3e3e")], str(f14.pushes))
        expect("a finisher that ended DIVERGED from origin is a HOLD of kind conflict naming both heads",
               any(h["branch"] == "P2" and "e2e2e2e" in h["why"] and "d2d2d2d" in h["why"] and "DIVERGED" in h["why"]
                   and h.get("kind") == CONFLICT for h in coord.review_lane_holds(c14)), str(coord.review_lane_holds(c14)))
        expect("a finisher that ended PUSHED, and the ones the lane pushed, hold nothing",
               [h["branch"] for h in coord.review_lane_holds(c14)] == ["P2"], str(coord.review_lane_holds(c14)))
        n14 = len(f14.pushes)
        f14.tick()
        expect("a published finisher is marked on its job and never checked again; the hold is not repeated",
               len(f14.pushes) == n14 and len(coord.review_lane_holds(c14)) == 1
               and all(j.published for j in agents(jobs.load(c14)) if j.subject != "P2"), str(f14.pushes))
        c14b = fresh()
        f14b = Fake(c14b, [row("P5", "WAITING FOR REVIEW", "e5e5e5e")], max_agents=0)
        plant_job(c14b, 1, CONFLICT, "P5", "5")
        f14b.pub = {"P5": Publication(AHEAD, "a5a5a5a")}
        f14b.push_error = "rejected: stale info"
        f14b.tick()
        expect("a push git refuses is a HOLD with git's words, never a silent resolution",
               any(h["branch"] == "P5" and "rejected: stale info" in h["why"] for h in coord.review_lane_holds(c14b)),
               str(coord.review_lane_holds(c14b)))
        c14c = fresh()
        f14c = Fake(c14c, [row("P6", "WAITING FOR REVIEW", "e6e6e6e")], max_agents=0)
        plant_job(c14c, 1, FINDINGS, "P6", "6")
        f14c.pub = {"P6": Publication(BEHIND, "c6c6c6c")}
        f14c.tick()
        expect("a finisher whose end head origin already holds under later commits (BEHIND) is published: no HOLD, no push",
               not coord.review_lane_holds(c14c) and not f14c.pushes
               and all(j.published == BEHIND for j in agents(jobs.load(c14c))), str(coord.review_lane_holds(c14c)))
        c14d = fresh()
        f14d = Fake(c14d, [row("P7", "WAITING FOR REVIEW", "e7e7e7e")], max_agents=0)
        plant_job(c14d, 1, FINDINGS, "P7", "7")
        f14d.pub = {"P7": Publication(BEHIND, "c7c7c7c")}
        stat14d = status_lines(c14d, now=t0, publication_of=f14d.publication_of)
        expect("the status line reads a BEHIND end head as published, as `publish` does: no NOT ON ORIGIN",
               any("P7" in ln for ln in stat14d) and not any("NOT ON ORIGIN" in ln for ln in stat14d), "\n".join(stat14d))
        r14d = agents(jobs.load(c14d))[0]
        expect("`publish` and the status line share one predicate: every state reads the same in both",
               all(Publication(st).published == (unpublished_note(r14d, lambda *_a, st=st: Publication(st)) == "")
                   for st in (PUSHED, AHEAD, BEHIND, DIVERGED, UNPUBLISHED, UNKNOWN)), "")

        # 15. `publication` and `push_tip` against real git: every relation of an end head to origin.
        isolate()   # the code under test runs git itself
        work = ScratchRepo.init(root / "g-work", branch="B")
        bare = work.origin(root / "g-origin.git")
        work.commit("base", allow_empty=True)
        work.git("push", "-q", "origin", "B")
        base = work.git("rev-parse", "HEAD")
        expect("a tip origin holds is PUSHED", publication(str(work.path), "B", base).state == PUSHED)
        expect("a branch origin does not have is UNPUBLISHED", publication(str(work.path), "nope", base).state == UNPUBLISHED)
        work.commit("finisher", allow_empty=True)
        ahead = work.git("rev-parse", "HEAD")
        expect("a tip that fast-forwards origin is AHEAD", publication(str(work.path), "B", ahead).state == AHEAD)
        expect("push_tip publishes it plainly, and the tip is then PUSHED",
               push_tip(str(work.path), "B", ahead) is None and publication(str(work.path), "B", ahead).state == PUSHED)
        expect("a tip that is an ancestor of origin's is BEHIND", publication(str(work.path), "B", base).state == BEHIND)
        other = ScratchRepo.clone(bare.path, root / "g-other")
        other.git("checkout", "-q", "B")
        other.commit("someone else", allow_empty=True)
        other.git("push", "-q", "origin", "B")
        work.commit("mine", allow_empty=True)
        mine_tip = work.git("rev-parse", "HEAD")
        expect("a tip and origin each holding a commit the other lacks is DIVERGED",
               publication(str(work.path), "B", mine_tip).state == DIVERGED)
        expect("push_tip never forces: a diverged tip is refused with git's words", push_tip(str(work.path), "B", mine_tip) is not None)
        expect("a worktree that is gone is UNKNOWN, never a resolution", publication(str(root / "no-such"), "B", base).state == UNKNOWN)

        # 16. The stall detector: waiting, no agent, no hold, over IDLE_ALERT_MIN is said and mailed once per head.
        c16s = fresh()
        f16 = Fake(c16s, [row("S1", "WAITING FOR REVIEW", "5a5a5a5"), row("S2", "WAITING FOR REVIEW", "5b5b5b5")], max_agents=0)
        f16.tick(now=t0)
        survey(c16s, f16.rows, t0 + dt.timedelta(minutes=IDLE_ALERT_MIN - 1))
        f16.tick(now=t0 + dt.timedelta(minutes=IDLE_ALERT_MIN - 1))
        expect("a branch waiting under the limit raises nothing", not any("STALLED" in s for s in f16.said), str(f16.said))
        late = t0 + dt.timedelta(minutes=IDLE_ALERT_MIN + 1)
        survey(c16s, f16.rows, late)
        f16.tick(now=late)
        stalled_lines = [s for s in f16.said if "STALLED" in s]
        expect("a branch waiting over IDLE_ALERT_MIN with no agent and no hold is said, each branch once",
               len(stalled_lines) == 2 and "S1" in stalled_lines[0], str(stalled_lines))
        survey(c16s, f16.rows, late + dt.timedelta(minutes=5))
        f16.tick(now=late + dt.timedelta(minutes=5))
        expect("the stall is said once per head", len([s for s in f16.said if "STALLED" in s]) == 2, str(f16.said))
        c16t = fresh()
        f16t = Fake(c16t, [row("S3", "WAITING FOR REVIEW", "5c5c5c5")], max_agents=1)
        f16t.tick(now=t0)
        survey(c16t, f16t.rows, late)
        f16t.tick(now=late)
        expect("a branch with a lane agent running is no stall", not any("STALLED" in s for s in f16t.said), str(f16t.said))
    finally:
        remove_tree(root)
    for m in fails:
        print(f"FAIL: {m}")
    print(f"=== REVIEW LANE SELF-TEST: {'RED — ' + str(len(fails)) + ' failed' if fails else 'GREEN'} ===")
    return 1 if fails else 0


# ── the command line ───────────────────────────────────────────────────────────────────────────────────────────────
def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    if argv[:1] == ["--self-test"]:
        return self_test()
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--coord", help="the coordination directory (default $COBOL_COORD_DIR or the default)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("tick", help="adopt, judge, and start every eligible reviewer and finisher")
    p.add_argument("--repo", type=pathlib.Path, default=coord.REPO)
    p.add_argument("--claude", action="append", help="the command that starts a headless session, one --claude=<piece> per "
                   "word (the supervisor resolves -ClaudeExe, a test seam, into them); default `claude`")
    p.add_argument("--permission-mode", default="bypassPermissions")
    p.add_argument("--max-agents", type=int, default=MAX_AGENTS)
    p.add_argument("--telemetry-dir")
    p = sub.add_parser("status"); p.add_argument("--json", action="store_true")
    p = sub.add_parser("collect"); p.add_argument("branches", nargs="+")
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.cmd == "collect":
        return collect(cdir, a.branches)
    if a.cmd == "status":
        if a.json:
            lane = view(cdir)
            print(json.dumps({"ticked_at": lane.ticked_at.isoformat() if lane.ticked_at else None,
                              "jobs": [dataclasses.asdict(j) for j in lane.jobs], "holds": lane.holds,
                              "agent_work": agent_work(cdir)}, indent=1))
        else:
            print("\n".join(status_lines(cdir)))
        return 0
    try:
        return tick(cdir, a.repo, claude=a.claude or ["claude"], mode=a.permission_mode, max_agents=a.max_agents,
                    budget=lambda: budget_decision(cdir, a.telemetry_dir))
    except (land_lane.LaneError, OSError, subprocess.SubprocessError) as exc:
        print(f"review lane: nothing launched: {exc}")
        return 1


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
