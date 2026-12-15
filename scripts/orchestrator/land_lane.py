#!/usr/bin/env python3
"""land_lane.py — THE LOOP'S LANDING LANE: every branch the survey lists WAITING TO LAND goes through `enqueue.py land`
the moment it is ready, while whatever unit runs keeps running (DESIGN-orchestrator-loop.md section
4.9; MANDATORY-PRACTICES O11). Deterministic, no model: it decides nothing a script cannot, and dispatches no agent.

    python scripts/orchestrator/land_lane.py tick [--repo DIR]      reap, survey, start every eligible landing
    python scripts/orchestrator/land_lane.py status [--json]        one line per branch: running, stopped, queued
    python scripts/orchestrator/land_lane.py collect <branch> ...   the enqueue unit has handled these attempts
    python scripts/orchestrator/land_lane.py rearm <branch> --why T the enqueue unit: land it again at its CURRENT tip
    python scripts/orchestrator/land_lane.py clear-halt             the operator: the merge queue is ACTIVE again
    python scripts/orchestrator/land_lane.py conflict-brief <branch> the brief its CONFLICT finisher starts from
    python scripts/orchestrator/land_lane.py abandon <branch> --why T --by WHO [--owner WORDS]
                                                                    the one writer of an abandon record (section 7.5)
    python scripts/orchestrator/land_lane.py run <attempt file>     (the detached runner `tick` starts; not by hand)

⛔ WHY: a reviewed branch must not land only when the loop's NEXT `enqueue` unit starts, after the whole wave ends:
branches stamped Review CLEAN would idle while other groups run, and while an enqueue unit gated and waited on
the merge queue, no implementer would run. The LANDING DRIVER (landing_driver.py) runs `tick` as its `land`
step for each account lane, as that lane's account, again within 30 s while a path to main is in flight, with or
without a supervisor or a session (DESIGN-landing-pipeline.md section 9.4), so a branch lands within its own gate and
CI time of being ready, and no step waits for a supervisor timer.

WHAT THIS LANE STILL OWNS: the state machine of a landing, one step per tick: the reaping, the survey (the
one every other reader takes its rows from), the queue watch, the train lane's step and the landings. Its cadence is the
driver's; an operator's or the enqueue unit's own `tick` still runs beside it, one at a time under `tick.lock`, which a
tick waits for (`take_tick_lock`).

STATE, all under `<coord>/land-lane/` (the coordination directory, never a worktree):
  attempts/<id>.json  one per `enqueue.py land` run, <id> = `<n>-<UTC stamp>-<branch>` (n: the attempt NUMBER, one
                      past every attempt, taken under the tick lock; the order of attempts, never the clock):
                      branch, head (its tip at launch), worktree, argv, `linux_first` (the attempt is the lane's
                      own landing: its runner makes the Linux run the landing will ask for, below), log
                      (`<coord>/logs/land-lane-<id>.log`), runner pid (the runner is ALIVE only while that pid's
                      process is a Python whose command line names this record: `runner_alive`, so a pid the OS
                      reused for another program never reads RUNNING), and once it ends rc, the log's
                      `=== ENQUEUE: ` verdict, end_head (the tip after it: the run merges main in and stamps the entry),
                      pr (the pull request it queued, from the log's `ENQUEUED pr=` line), `collected` (the enqueue
                      unit handled it) and, on an exit-0 attempt, `watch` (the queue watch's state and each stalled
                      read). Several processes write one record, each only ITS fields, through the ONE writer
                      `update` (it re-reads the record under the record's own lock and changes only the fields named):
                      the runner (rc, verdict, end_head, pr), the tick (`reap`'s DIED and halted, the queue watch's
                      `watch`), `launch` (the pid) and the enqueue unit's `collect` (`collected`). A whole-record write
                      from a copy read earlier undid a concurrent writer's field.
  survey-<lane>.json  the last tick's branch survey for the account lane that ticked(prune_worktrees' rows,
                      imported, never re-parsed from its text): what next_unit.py reads to decide whether the enqueue unit has AGENT work.
  rearm/<branch>.json the enqueue unit's re-arm of a branch at its tip (branch, head, why, at): a stop that was resolved
                      WITHOUT a new commit (a bounce or a red the finisher attributes to infrastructure, load timing or
                      main itself once main carries the fix; an UNREVIEWED exit 11 whose tip a reviewer has since stamped
                      CLEAN) is landed again at the SAME head, once; the launch consumes it, and a tip that moved makes
                      it stale (dropped, said). Without it a STOPPED, DONE or BOUNCED branch at an unchanged head would
                      wait forever: the lane never relaunches it there and the enqueue unit lands nothing itself.
  conflicts/<id>.md   the CONFLICT BRIEF of an attempt that stopped exit 4(the section doc above
                      `conflict_brief`), written by its runner after its outcome and named on the attempt (`brief`, or
                      `brief_error` when it could not be written): the conflicted files, the commits main gained on
                      them since the branch's merge base, the notes those commits and the branch name, each note's
                      newest report. `conflict-brief <branch>` prints it, or computes one now (a DIRTY bounce).
  unclosed-prs.json   {pull request: its branch, its train's shelved report, GitHub's answer, when} of each pull request
                      of a train that is over that the last tick to act could not close (`close_shelved_trains`; no
                      file when none), read by lane_health.py (`coord.LAND_UNCLOSED`, the record's one name).
  HALT                written when a run ends QUEUE NOT ACTIVE (exit 8): no attempt starts until the operator runs
                      `clear-halt`; the operator is named through the mailbox.
  linux-wait.json     THE LINUX WAIT's record (below; coord.LAND_LINUX_WAIT, read by lane_health.py and `status`), present
                      while the Linux tool's question answers no to a landing that waits on it: the tool's answer, since
                      when, the landings that wait, when each one's worktree was asked, and when the account was told.
  held/<branch>.json  this lane's record of a branch the survey read HELD (DESIGN-landing-pipeline.md section 7.5: the
                      branch that holds it, the note both carry, both evidence rows, the account): the survey keeps the
                      branch HELD while the record stands, whatever the order says later (prune_worktrees.hold_rows),
                      so the hold lasts until the winner's fate is read (`step_held`).
  abandoned/<branch>.md  an ABANDON RECORD, written only by `abandon` (the one writer, the lane's and the `decide`
                      unit's): the branch, who abandoned it and why, and the evidence rows the decision read.
                      land_lane.abandon_record_of reads it: the survey then reads the branch DECISION, the planner
                      plans nothing from it, and `prune_worktrees.py --apply --abandon` removes it.
  tick.lock           an OS lock: one tick at a time. THE TICK LOCK'S WAIT (DESIGN-landing-pipeline.md section 9.3,
                      `take_tick_lock`, every lane's tick): a tick that finds it held waits for it up to
                      TICK_LOCK_WAIT_S, then runs; only a wait that runs out ends `nothing done`, saying how long it
                      waited and who held the lock. A tick in which the driver does not act waits the same way.

THE TICK, in order (the queue watch, step 4, runs right after the survey, ahead of the stops):
  1. REAP: an attempt whose runner is gone without an rc is DIED. A run that ended QUEUE NOT ACTIVE writes HALT.
  2. SURVEY: `git fetch`, then `prune_worktrees.live_survey` and its landing order (the most harmful lead first),
     written to survey-<lane>.json. The survey reads these attempts back (`view`): a branch
     whose newest attempt at its tip STOPPED reads STOPPED, one whose attempt there was ENQUEUED reads ENQUEUED, and
     only a tip no attempt stopped at reads WAITING TO LAND. Then THE HELD BRANCHES (`step_held`, every mode): each
     HELD row is recorded, and a record whose branch reads HELD no more is dropped; in ACT, every branch whose winner
     landed is abandoned through `abandon`, both evidence rows in its record.
  3. LAUNCH, unless HALT exists or a stop addressed to the tick's lane does (`loop_stop`: the owner's global
     scratch\\STOP, or the loop's STOP or its fleet stop scratch\\STOP-loop for the loop's lane; never STOP-UNIT
     alone, the soft context cap's signal to the unit; a running `enqueue.py land` finishes either way: it is
     idempotent). The candidates are the WAITING TO LAND rows in
     survey order, then the branches whose last attempt a script may retry (below) and whose tip is still that
     attempt's end head (a run that committed makes the survey read the branch IN FLIGHT, so a retry is the lane's own
     record, never the survey's), then the branches the enqueue unit re-armed at their current tip (BOUNCED ones
     included). A branch another account owns, or whose owner cannot be read, is never a candidate: the survey reads
     it OTHER ACCOUNT or OWNER UNKNOWN (owner.py: each account lands its own branches), and the tick
     says each such row it passes over, once (`owner.passed_over`). Each candidate is decided by
     `decide`:
       a run in flight                                             wait
       re-armed by the enqueue unit at this head                   launch (once: the launch consumes the re-arm)
       no attempt, or a NEW HEAD (a finisher's commit, reviewed)  launch
       ENQUEUED or NOTHING TO LAND (exit 0) at this head           nothing to land: the QUEUE WATCH (below) follows its
                                                                   pull request into the merge queue
       exit 3 — the landing check's STOP: a never-carried path   STOPPED: the enqueue unit's finisher (only a new
                or a duplicate public-API symbol (an edit meeting  commit clears it); never retried as is
                another branch's only warns)
       exit 13 — another `land` of the branch runs (            retried at this head once no landing's lease
                nothing ran, nothing red)                  holds the worktree (`wait_free`); never the enqueue unit's
       exit 15 — PREDECESSOR QUEUED: the branch carries the stamped DEVLOG entry of a branch it merged, whose pull
                request is still open(nothing queued, nothing red)  retried at this head once no open
                                                                   pull request into main owns an entry the branch
                                                                   carries (`wait_free`); never the enqueue unit's
       exit 18 — TRAIN WAITING: READY branches wait for a train and the branch is no train (enqueue step 0b, kb/Work
                PB6357; nothing ran, nothing red)           retried at this head once none waits (`wait_free`); never
                                                            the enqueue unit's
       exit 12 — GATE BUSY: a gate of the worktree was running or retried at this head once the worktree's gate lock
                starting when the landing would write the worktree   is free (`wait_free`; a gate holds it until;
               nothing written,   its verdict is written); never the enqueue
                nothing red                                          unit's
       exit 19 — THE LINUX WAIT, the runner's own exit (below):     retried at this head once the Linux tool's question
                the Linux host cannot make the run the landing     answers READY (`wait_free`, asked at most once a
                will ask for (nothing ran, nothing red)            tick); never the enqueue unit's
       exit 2 (main moved under every catch-up, the branch could not be read, a clean merge of main could not be
                completed for a cause in the ENVIRONMENT, or the Linux run the landing asks for began and measured
                nothing: `linux_first`), exit 9 (GitHub refused the push, the PR or
                the queue), exit 16 (STORE NOT PUBLISHED: the passes could not reach origin's store ref, kb/Work
                PB5235), or a runner that DIED                   retried ONCE at this head (enqueue.md's own rule)
       exit 8 — QUEUE NOT ACTIVE                                   HALT (above); relaunched once the halt is cleared
       anything else — CONFLICT 4, MERGE NOT COMPLETED BRANCH-CARRIED 5, a landing check's refusal 6 (or
                NO ENTRY), UNREVIEWED 11, UNTESTED 14 (no recorded GREEN local gate covers the tip, kb/Work PB3612,
                or no GREEN Linux run does for a change that touches a script),
                an exit 2 or 9 retried once already               STOPPED: never relaunched at this head unless
                                                                   re-armed; a train's branch as any other (no stop
                                                                   dissolves a train). Exit 4 and exit 6 are the
                                                                   review lane's finishers; the enqueue unit
                                                                   dispatches every other stop's finisher or
                                                                   reviewer, and re-arms a stop resolved with no new
                                                                   commit (`rearm`)
     Before the candidates are decided, THE TRAIN LANE's step (`step_trains`, train_lane.py): it plans,
     builds, gates, releases, records and attributes the train the READY branches wait for, so an exit 18 waits on work the
     loop runs, and a branch a train took this tick is not waited on. Under a stop or OBSERVE the tick runs the train
     lane's observing half instead (`observe_trains`, train_lane.observe): the open train is HELD, and a gate or a probe
     of it that ended is read back and journaled; nothing starts.
     A launch writes the attempt and starts `land_lane.py run <attempt>` DETACHED through scripts/detached.py (the one
     launch that outlives its caller's tree kill), which runs `enqueue.py land <branch> --worktree <wt>` with its output in
     the log and records the outcome. (A permission refusal cannot happen here: a script has no permission layer.)
     THE LINUX RUN FIRST (`linux_first`, DESIGN-test-build-ci.md section 3.15): `enqueue.py land` refuses a change that
     touches a script until the worktree's Linux run is recorded GREEN at its tip, and it starts no run. So the runner
     of the lane's own landing asks what the landing will ask (enqueue.linux_tested) and, when the answer is a run not
     yet made, asks the tool's QUESTION first (linux_gate_record.ready: would the run start now? the tool's own
     refusals, no gate slot, no clone) and on READY makes the run before the landing (linux_gate_record.run: the tool at
     the committed tip, in a gate slot of the landing class, its output in the attempt's log). A question answered
     NOT RUN [arguments] predicts nothing of the run (its own argument, `--ready`, is the one the run is not given), so
     the run is made then too. It makes none while a gate of the worktree runs: the landing answers GATE BUSY, and the
     retry makes the run. A run that ends GREEN or RED leaves the answer to the landing, which reads the record; another
     run of the tree (BUSY) is waited for, up to LINUX_BUSY_TRIES tries. A question that answers no for a cause outside
     the branch (the tool's NOT RUN of an ENVIRONMENT cause, a tool that could not start or answered no line of its own
     within the bound, BUSY past the tries) ends the attempt in THE LINUX WAIT, exit 19, its verdict `LINUX WAIT` naming
     the tool's answer and the question that clears it, and no landing: no finisher fixes a host. A run that began and
     left neither a record nor a verdict of the branch's ends exit 2, `LINUX NOT RUN`, retried once.
     THE LINUX WAIT (`LinuxQuestion`, `step_linux_wait`): a branch whose last attempt ended exit 19 at its tip is landed
     again by the tick once the same question answers READY, with no re-arm. The tick asks it AT MOST ONCE, and only
     when such a branch is a candidate, in the worktree of the waiting branch asked longest ago, and every branch that
     waits reads that answer: READY starts them all at that tick (each runner asks again before its run). A NOT RUN the
     asked branch carries says nothing of the host: it starts that branch alone, whose runner reads it as its own, and
     clears no other branch's wait. An answer of no writes `linux-wait.json`, and its first writing tells the running
     account through the mailbox, once for the outage, in the tool's own words; READY, or no landing waiting, removes
     it, so a later outage is told again.
     lane_health.py prints one line from it (the cause and how many landings wait), and `status` one more line beside
     each waiting branch's own.
     A TRAIN THAT IS OVER CLOSES ITS PULL REQUEST (`close_shelved_trains`, DESIGN-landing-pipeline.md section 7.4),
     right after the queue watch (step 4), on the facts the survey read: each open pull request into main whose head
     branch is a train whose report is shelved and that no live train report names (`train.shelved_branches`) is closed
     (`gh pr close`) with a comment naming that report. While it is open it owns the DEVLOG entry it adds
     (`enqueue.open_predecessors`), so a later landing that carries that entry waits on it (exit 15), and no lane will
     land it. One in the merge queue is left and said; under HALT or a stop nothing is closed and each is said; a close
     that fails is said on every tick, tried again on the next and recorded (`unclosed-prs.json`, above).
  4. THE QUEUE WATCH, on the facts the survey read (queue_facts.read, the one reader of GitHub's
     facts), before the stops are read: `ENQUEUED` means only that the pull request was HANDED to the queue (auto-merge
     on); a ci-gate job can complete while its check-run stays in_progress for an hour, outside
     the queue, and nothing would look. Each branch's latest exit-0 attempt is watched until its pull request is in the
     merge queue (or merged, BOUNCED, or superseded by a new head). While ANY check on its head runs, required or not
     (ci-gate has no check-run until the jobs it needs end), nothing is late. Not in the queue
     QUEUE_GRACE_MIN after its checks' work ended (the newest check-run's end; a stuck one's JOB time) is a STALLED read:
     read 1 re-runs the stuck check's workflow run, read 2 (one grace after) closes, reopens and re-queues the pull
     request, refused while a run on its head is in progress (both enqueue.py's: the only file that queues), read 3
     sends the running account's lane a mailbox question (notify_account) and the watch acts no more; each read is recorded on the
     attempt (`watch`) and in landing_measure.py's record (`stalls`). A pull request the queue REMOVED (a merge-group
     red) is CLASSIFIED before anyone is blamed (the class section above `watch_step`): INFRA
     and RUNNER are re-queued once by the lane, no agent woken; GENUINE, MERGE, UNCLASSIFIED and a second red of the
     landing end the watch BOUNCED with the class on its line, a BOUNCE stop (`bounce_stop`) whose ONE finisher the
     review lane starts from that record, or, HELD for its cause's fix, the operator's alert; each red is recorded on the
     attempt (`watch.reds`) and in landing_measure.py's record (`reds`). Under a stop the watch reads but acts on nothing.
     A BOUNCE IS AN EVENT (DESIGN-landing-pipeline.md section 9.2): every removal GitHub reports, watched attempt or not,
     is appended once as `bounced` to the branch's landing journal (`<coord>/landing/<branch slug>.jsonl`,
     `journal_bounces`), under a stop and in OBSERVE too, and `cleared` when the pull request is queued again, pushed
     past or gone; lane_health.py prints each open one with its age.
  A branch the survey reads HELD starts nothing here: no landing, no retry, no re-arm (landing_states.held, the
     question every starter asks).
  5. CLOSE THE TIP (DESIGN-landing-pipeline.md section 8.3, jobs.close_tip), unless a stop or OBSERVE: a branch whose
     pushed tip is past its finished report's head is published, gated when no GREEN gate covers it, and its report's
     head, status and gate line written by the lane; a dead job with no outcome is resumed or parked (jobs.recover).
`--observe WHY` is the landing driver's OBSERVE mode for the tick's lane (sections 9.2 and 9.4): the tick reaps,
surveys, watches the queue, reads the open train's gate back (`observe_trains`) and writes its journals, and starts
nothing (no landing, no train step, no gate, no agent), as under a stop.
`status` prints each branch's latest attempt; the enqueue unit reads it (units/enqueue.md step 3), sends each STOPPED
attempt to a finisher or a reviewer, files the leads of each ENQUEUED one, and then `collect`s them. `agent_work` is
next_unit.py's one reader: the enqueue unit starts only for agent work (a BOUNCED branch no lane takes and the lane is
neither landing nor re-armed to land, a stopped attempt, an ENQUEUED one to collect), never merely because a handoff
lists DONE branches the lane is landing. THE REVIEWS ARE NOT HERE: a branch WAITING FOR REVIEW, the CONFLICT finisher of
an exit 4 or of a pull request bounced DIRTY, the REFUSAL finisher of an exit 6, and the BOUNCE finisher of a pull
request whose queue watch ended at a merge-group red (`bounce_stop`), are the REVIEW LANE's (review_lane.py), which the landing driver ticks right
after this tick (its `review` step), on the survey this tick wrote (`survey-<lane>.json`, whose rows carry the `report` and `conflicts` it reads).

Exit: 0 done (a tick already running included) · 1 the survey or a launch failed (printed; the supervisor never treats
it as fatal) · 2 usage.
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
from typing import IO, Any, Callable

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import coord  # noqa: E402
import landing_states  # noqa: E402  (the held loser and the rule of evidence: DESIGN-landing-pipeline.md section 7.5)
import owner  # noqa: E402  (THE owning account of a branch: the lane lands only its own)
import sharedfile  # noqa: E402  (scripts/: a text file written whole or not at all)
from enqueue import (EXIT_CONFLICT, EXIT_GATE_BUSY, EXIT_GITHUB, EXIT_LAND_BUSY,
                     EXIT_NOT_JUMPED, EXIT_PREDECESSOR_QUEUED, EXIT_QUEUE_NOT_ACTIVE, EXIT_STORE_UNPUBLISHED,
                     EXIT_TRAIN_WAITING, QUEUED_LINE, linux_tested,
                     one_line)  # noqa: E402  (the landing's contract)
from pipeline.capacity import CLASS_ENV, ExclusiveLock  # noqa: E402  (an OS lock: the tick lock frees itself when its holder dies)
from pipeline.capacity import LANDING as LANDING_CLASS  # noqa: E402  (the gate class of the Linux run a landing asks for)
from detached import open_shared_log, open_shared_text, spawn_detached  # noqa: E402  (THE one way a process outlives its caller, THE one opener of a file several processes append to)
import probe  # noqa: E402  (scripts/: THE one spelling of a check, `probe.check_of`)
import verdict_line  # noqa: E402  (scripts/: the one home of the `=== ENQUEUE: ` verdict line)
from standard_streams import ensure_utf8  # noqa: E402

ATTEMPTS = "attempts"
SURVEY_PREFIX = "survey-"
REARM = "rearm"
HELD = "held"            # this lane's records of the branches the survey reads HELD (step_held)
ABANDONED = "abandoned"  # the abandon records (`abandon`, the one writer)
TICK_LOCK = "tick.lock"
#: THE TICK LOCK'S WAIT (DESIGN-landing-pipeline.md section 9.3, `take_tick_lock`): how long a tick that finds a lane's
#: tick lock held waits for it before it ends `nothing done`. Both accounts' ticks take the one lock of each lane. Over
#: three days of the landing driver's step records its land step held the landing lane's lock 47.5 % of the time the
#: driver ran: median 34 s, 90th percentile 79 s, 99th 185 s, longest 407 s; its review step held the review lane's a
#: median 1 s, longest 72 s; and half the other account's ticks did nothing for the lock. A tick that meets a land step
#: finds it still running 90 s later 8 % of the time (the same records), so about 4 % of ticks end for the lock, each
#: at most 90 s after it began: inside the loop's 180 s period.
TICK_LOCK_WAIT_S = 90.0
#: How often a waiting tick tries the lock again.
TICK_LOCK_POLL_S = 1.0
EXIT_STATE = 2           # enqueue.py: usage or state, among them "main moved under every catch-up merge"
#: THE LINUX WAIT'S EXIT (module doc): the lane's runner's own, never an exit of `enqueue.py land` (a self-test holds it
#: apart from every one of enqueue.py's): the Linux host cannot make the run the landing will ask for, by the tool's own
#: answer to its question, and nothing of the branch's is wrong.
EXIT_LINUX_WAIT = 19
#: The exits the lane retries at the same head once what they wait on is free (wait_free asks): nothing is wrong with
#: the branch, so neither is ever the enqueue unit's(a held gate lock was read as a red).
WAITS = {EXIT_GATE_BUSY: "the worktree's gate lock (a running gate holds it until its verdict is written)",
         EXIT_LAND_BUSY: "the worktree's lease, while a landing holds it",
         EXIT_PREDECESSOR_QUEUED: "the open pull request of the predecessor whose DEVLOG entry it carries",
         EXIT_TRAIN_WAITING: "the READY branches waiting for a train (enqueue step 0b: none may wait, or the branch is a train)",
         EXIT_LINUX_WAIT: "the Linux host the landing's Linux run needs"}
# How old survey-<lane>.json may be before next_unit.py treats the lane as not ticking (the landing driver ticks every 30 s
# while a path is in flight and every 300 s otherwise, for as long as its supervisor lives, unit or no unit).
SURVEY_MAX_AGE_MIN = 30
# The classes of a finished attempt (classify). STOPPED and DONE-to-collect are the enqueue unit's; the rest the lane's.
DONE, FREE, ONCE, HALTED, STOPPED = "done", "retry-when-free", "retry-once", "halt", "stopped"
RETRYABLE = (FREE, ONCE, HALTED)
#: The survey states in which the queue owns the branch: its pull request is IN the merge queue (ENQUEUED, at whatever
#: head the queue took: a push would eject it), handed to the queue AT the branch's tip (NOT QUEUED), or its work is on
#: main (LANDED, by content). The queue watch follows the first two and the lane starts no landing in any of them, a
#: re-arm included (rearm_hold). prune_worktrees.lifecycle reads NOT QUEUED only for a pull request at the tip, so a
#: tip past an older pull-request head reads by its report and lands here.
QUEUE_OWNED = ("ENQUEUED", "NOT QUEUED", "LANDED")
#: The survey states this lane would act on for the branch's owner (a landing, a retry, a re-arm): a row another account:
# owns, or whose owner cannot be read, that reads one of these for its owner is passed over with a line.
LANDS = ("WAITING TO LAND", "STOPPED", "BOUNCED")

Say = Callable[[str], None]


class LaneError(RuntimeError):
    """The survey could not be taken (not a repository, git failed): the tick launches nothing and says why."""


# ── the state ──────────────────────────────────────────────────────────────────────────────────────────────────────
def lane_dir(cdir: pathlib.Path) -> pathlib.Path:
    return cdir / coord.LAND_LANE_DIR


def survey_path(cdir: pathlib.Path, lane: str | None = None) -> pathlib.Path:
    """THE survey file of an account lane: `survey-<lane>.json`. The rows carry the verdict of
    `prune_worktrees.live_survey` FOR the account that wrote them (a branch of the other account reads OTHER ACCOUNT),
    and the coordination directory is shared by both accounts, so each account's tick writes, and each account's
    review lane, status views and next_unit read, only its own file; a reader never acts on the other account's view.
    `lane`: the account lane (default owner.mine, the lane this process runs as)."""
    return lane_dir(cdir) / f"{SURVEY_PREFIX}{lane or owner.mine(cdir)}.json"


def now_utc() -> dt.datetime:
    return dt.datetime.now(dt.timezone.utc)


def slug(branch: str) -> str:
    return re.sub(r"[^A-Za-z0-9._-]+", "-", branch).strip("-") or "branch"


#: An attempt's file name starts with its NUMBER (`launch`); one named before the numbers starts with its UTC stamp.
ATTEMPT_NUMBER = re.compile(r"(\d{6,})-")


def attempt_order(path: pathlib.Path) -> tuple[int, str]:
    """The order of an attempt file: its number, then its name. The number, never the clock, is the order a branch's
    attempts were launched in: a stamp orders nothing finer than the clock's resolution (on a CI runner three runs of
    the gate driver started in one microsecond), and two launches of one branch in one clock tick took
    ONE file name, the second record overwriting the first. A file named before the numbers is number 0, older than
    every numbered one."""
    m = ATTEMPT_NUMBER.match(path.name)
    return (int(m[1]) if m else 0), path.name


def attempts(cdir: pathlib.Path, unreadable: list[str] | None = None) -> list[dict[str, Any]]:
    """Every attempt, oldest first (`attempt_order`). A file that is not an attempt record is left out and its path
    appended to `unreadable`, which the tick and `status` say (a lost record could relaunch its branch)."""
    d = lane_dir(cdir) / ATTEMPTS
    out = []
    for p in sorted(d.glob("*.json"), key=attempt_order) if d.is_dir() else []:
        try:
            rec = coord.read_json(p, None)
        except ValueError:
            rec = None
        if isinstance(rec, dict) and isinstance(rec.get("branch"), str) and rec.get("id"):
            rec["_path"] = str(p)
            out.append(rec)
        elif unreadable is not None:
            unreadable.append(str(p))
    return out


def by_branch(atts: list[dict[str, Any]]) -> dict[str, list[dict[str, Any]]]:
    out: dict[str, list[dict[str, Any]]] = {}
    for a in atts:
        out.setdefault(a["branch"], []).append(a)
    return out


def update(rec: dict[str, Any], fields: dict[str, Any] | Callable[[dict[str, Any]], dict[str, Any]]) -> dict[str, Any]:
    """THE ONE WRITER of an existing attempt record (module doc, STATE). Under the record's own lock it re-reads the
    record and changes only `fields` (or, given a function, the fields it returns from the FRESH record; {} writes
    nothing), so no writer undoes another's field: a tick that read the record before its slow survey does not write
    back over the `collected` the enqueue unit set meanwhile. `rec` is refreshed to what
    is on disk and returned."""
    path = pathlib.Path(rec["_path"])
    with coord.locked(path.parent, f"{path.stem}.lock"):
        fresh = coord.read_json(path, None)
        if not isinstance(fresh, dict):
            fresh = {k: v for k, v in rec.items() if k != "_path"}
        change = fields(fresh) if callable(fields) else fields
        if change:
            fresh.update(change)
            coord.write_json(path, fresh)
    rec.clear()
    rec.update(fresh, _path=str(path))
    return rec


def finished(a: dict[str, Any]) -> bool:
    return "rc" in a or a.get("outcome") == "DIED"


def classify(a: dict[str, Any]) -> str:
    """What a finished attempt asks for next (module doc's table)."""
    if a.get("outcome") == "DIED":
        return ONCE
    rc = a.get("rc")
    # Exit 17 (kb/Work PB5483): a fix-first jump GitHub refused. The pull request IS queued (at the back, with
    # auto-merge), so the landing is DONE and watched like any; `watch_holds` alerts the operator once that it did not jump.
    if rc in (0, EXIT_NOT_JUMPED):
        return DONE
    if rc in WAITS:
        return FREE
    if rc in (EXIT_STATE, EXIT_GITHUB, EXIT_STORE_UNPUBLISHED):
        return ONCE
    if rc == EXIT_QUEUE_NOT_ACTIVE:
        return HALTED
    return STOPPED


def trailing(atts: list[dict[str, Any]], cls: str) -> int:
    """How many of the branch's newest finished attempts, in a row, are of class `cls`."""
    n = 0
    for a in reversed(atts):
        if not finished(a) or classify(a) != cls:
            break
        n += 1
    return n


def effective(atts: list[dict[str, Any]]) -> str:
    """The class of a branch's LATEST attempt as the enqueue unit sees it: a retry-once outcome already retried is
    STOPPED (the second exit 2 or 9 at one head is named in the handoff, enqueue.md step 3)."""
    last = atts[-1]
    if not finished(last):
        return "running"
    cls = classify(last)
    return STOPPED if cls == ONCE and trailing(atts, ONCE) >= 2 else cls


def last_verdict(log: pathlib.Path) -> str | None:
    """The outcome of the log's last `=== ENQUEUE: <outcome> (<branch>) ===` line, or None."""
    try:
        text = log.read_bytes().decode("utf-8", errors="replace")
    except OSError:
        return None
    return (verdict_line.outcomes(text) or [None])[-1]


def queued_pr(log: pathlib.Path) -> int | None:
    """The pull request number on the log's last `ENQUEUED pr=<n> ...` line (enqueue.QUEUED_LINE), or None."""
    try:
        text = log.read_bytes().decode("utf-8", errors="replace")
    except OSError:
        return None
    found = None
    for line in text.splitlines():
        if m := QUEUED_LINE.match(line.strip()):
            found = int(m.group("pr"))
    return found


# ── the conflict brief ────────────────────────────────────────────────────────────────────────────
# No file-set partition removes every merge conflict (a declared set is a prediction: a site block can name
# land_lane.py and its change also rewrites prune_worktrees.lifecycle), so the cost to cut is the
# conflict FINISHER's: it would re-derive both sides from scratch. When an attempt stops CONFLICT (exit 4) its runner writes
# the brief the finisher starts from: the conflicted files, the commits main gained on each since the branch's merge
# base, the notes those commits and the branch name, and each note's newest report. `land_lane.py conflict-brief
# <branch>` prints it (or computes one for a pull request the queue BOUNCED as DIRTY, which no attempt recorded), the
# status line points to it, and units/enqueue.md step 4 hands it to the finisher verbatim.
CONFLICTS = "conflicts"
NOTE_ID = re.compile(r"\bPB\d+\b")
MAIN = "refs/remotes/origin/main"
#: At most this many notes are read for one brief (each one is a `git show`): a brief naming more is truncated, said.
BRIEF_NOTES = 24
Git = Callable[..., Any]   # prune_worktrees.git's shape: (*args, cwd=) -> CompletedProcess


def _note_line(nid: str, worktree: str, git: Git, reports: list[Any], ref: str = MAIN) -> str:
    """`- PBnnnn (status): title — newest report: <path> (<status>)`, the note read from `ref` (origin/main, where the
    notes of main's commits are, or the queued head a brief is against), else from the worktree's own copy (a note the
    branch filed)."""
    from clusters import note_of  # noqa: PLC0415  (the one note reader, on the one frontmatter reader)
    shown = git("show", f"{ref}:kb/Work/{nid}.md", cwd=worktree)
    text = shown.stdout if shown.returncode == 0 else None
    if text is None and (local := pathlib.Path(worktree) / "kb" / "Work" / f"{nid}.md").is_file():
        text = local.read_text(encoding="utf-8", errors="replace")
    note = note_of(text, nid, {}) if text else None
    head = f"- {nid} ({note.status}): {note.title[:200]}" if note else f"- {nid}: no kb/Work note on main or the branch"
    newest = [r for r in reports if nid in r.notes or r.lead == nid]
    return head + (f" — newest report: {newest[-1].path} ({newest[-1].status})" if newest else " — no report")


def conflict_brief(branch: str, worktree: str, files: list[str], *, git: Git, reports: list[Any],
                   now: dt.datetime | None = None, against: str = MAIN, label: str = "origin/main") -> str:
    """THE CONFLICT BRIEF (section doc) for `branch` in `worktree` against origin/main, as Markdown; `against` (a ref or
    a commit) and its `label` name another side instead: the head of a queued pull request ahead of this one that the
    queue's simulation finds conflicting. `reports` are the
    fix-lane reports, oldest first (reports.load_reports with the dispatch ledger, so each names the notes it
    answers). Git answers three questions: the merge base, the commits main gained on `files` since it (ONE `git log`
    over every file), and the branch's own commit subjects; a question git cannot answer is said in the brief, never
    dropped."""
    who = "main" if against == MAIN else label     # how the brief's prose names the other side
    mb = git("merge-base", against, "HEAD", cwd=worktree)
    base = mb.stdout.strip() if mb.returncode == 0 else ""
    main_sha = main_of(worktree, git) if against == MAIN else \
        git("rev-parse", "--verify", "--quiet", against, cwd=worktree).stdout.strip()
    tip = git("rev-parse", "HEAD", cwd=worktree).stdout.strip()
    out = [f"# Conflict brief: {branch}", "",
           f"Written {(now or now_utc()).isoformat(timespec='seconds')} by `land_lane.py` (kb/Work PB3640) for the "
           "CONFLICT finisher, who gets it verbatim (units/enqueue.md step 4).",
           f"Bringing {label} ({main_sha[:12] or 'unreadable'}) into {branch} ({tip[:12] or 'unreadable'}, merge "
           f"base {base[:12] or 'unreadable'}) leaves {len(files)} file(s) in conflict: {', '.join(files) or 'none'}.",
           f"Merge with `git merge {against if against == MAIN else main_sha or against}` and "
           f"resolve each file against BOTH sides' intent: this branch's notes and report, and what {who} gained on the "
           "file, with its notes and reports (finisher-brief.md, CONFLICT). Never take one side wholesale."
           + ("" if against == MAIN else
              f" {label} is a pull request QUEUED ahead of this one: the queue will remove this one for a merge conflict "
              "with it (kb/Work PB3723), and bringing its head in now keeps it from being removed; this branch then carries "
              "that pull request's stamped DEVLOG entry and lands after it (`enqueue.py land` exit 15 until it is on main)."),
           ""]
    mine = [r for r in reports if r.branch == branch]
    own_ids = list(dict.fromkeys(mine[-1].notes if mine else []))
    out.append("## This branch")
    out.append(f"report: {mine[-1].path} ({mine[-1].status}, HEAD {str(mine[-1].head or '-')[:12]})" if mine
               else "report: none in the reports directory names this branch")
    theirs: dict[str, None] = {}
    if base:
        subjects = git("log", "--format=%s", f"{base}..HEAD", cwd=worktree)
        own_ids = list(dict.fromkeys(own_ids + (NOTE_ID.findall(subjects.stdout) if subjects.returncode == 0 else [])))
        out += ["", f"## What {who} gained on each file since the merge base"]
        # ONE log of the range, filtered here to the conflicted files: a pathspec of every conflicted file made the
        # command line as long as the conflict (763 files overflowed Windows' limit, WinError 206).
        # `--no-renames`: without a pathspec git pairs a rename across the tree and names only the new path, so a
        # conflicted file main renamed away would lose its commits; each side is named instead.
        log = git("log", "--no-merges", "--no-renames", "--format=%x1e%H%x1f%s", "--name-only", f"{base}..{against}",
                  cwd=worktree) if files else None
        changes: dict[str, list[str]] = {f: [] for f in files}
        if log is not None and log.returncode != 0:
            out.append(f"git log failed ({log.stderr.strip()[:200]}): read `git log {base[:12]}..{label} -- <file>`")
        for chunk in (log.stdout.split(chr(30)) if log is not None and log.returncode == 0 else []):
            head, _, names = chunk.strip().partition(chr(10))
            sha, _, subject = head.partition(chr(31))
            touched = [f for f in (n.strip() for n in names.splitlines()) if f in changes]   # a blank line ends the header
            if not sha or not touched:
                continue
            for i in NOTE_ID.findall(subject):
                theirs.setdefault(i)
            for f in touched:
                changes[f].append(f"- {sha[:12]} {subject}")
        for f, lines in changes.items():
            out += [f"### {f}", *(lines or ["- nothing since the merge base (the conflict is the branch's edit against "
                                            "an older one)"])]
    else:
        out += ["", f"git could not read the merge base of HEAD and {label} ({mb.stderr.strip()[:200]}): the "
                    f"commits {who} gained are not listed"]
    out += ["", "## The branch's notes"]
    ids = own_ids[:BRIEF_NOTES]
    out += [_note_line(i, worktree, git, reports, against) for i in ids] or ["- none named by its report or its commits"]
    other = [i for i in theirs if i not in own_ids]
    out += ["", f"## The notes {who}'s commits name"]
    out += [_note_line(i, worktree, git, reports, against) for i in other[:max(0, BRIEF_NOTES - len(ids))]] or \
        ["- none (their subjects name no PB note)"]
    if len(own_ids) + len(other) > BRIEF_NOTES:
        out.append(f"- ... {len(own_ids) + len(other) - BRIEF_NOTES} more not read (BRIEF_NOTES = {BRIEF_NOTES})")
    return chr(10).join(out) + chr(10)


def brief_path(cdir: pathlib.Path, a: dict[str, Any]) -> pathlib.Path:
    return lane_dir(cdir) / CONFLICTS / f"{a['id']}.md"


def main_of(worktree: str, git: Git) -> str:
    """The origin/main commit the worktree reads ("" when git cannot read it): what a brief is computed against."""
    r = git("rev-parse", "--verify", "--quiet", MAIN, cwd=worktree)
    return r.stdout.strip() if r.returncode == 0 else ""


def write_conflict_brief(cdir: pathlib.Path, a: dict[str, Any], git: Git | None = None) -> dict[str, str]:
    """Write the brief of a CONFLICT attempt `a` beside the attempt records and return the fields that name it on the
    attempt: `brief` (its path) and `brief_main` (the origin/main it was computed against, so `conflict-brief` serves it
    only while main is still that commit). Its files are the ones the verdict names (verdict_line.outcome_files), or,
    when the verdict line is unreadable (a log not in UTF-8), the ones git's dry run leaves in conflict against
    origin/main (git_merge.merge_conflicts)."""
    import git_merge  # noqa: PLC0415  (scripts/: the one dry-run merge)
    from reports import load_reports  # noqa: PLC0415  (the one report order, with the dispatch ledger's notes)
    import prune_worktrees  # noqa: PLC0415
    git = git or prune_worktrees.git
    reports = load_reports(coord.reports_dir(str(cdir)), cdir)
    main_sha = main_of(a["worktree"], git)
    files = verdict_line.outcome_files(a.get("verdict")) or git_merge.merge_conflicts(a["worktree"], MAIN) or []
    text = conflict_brief(a["branch"], a["worktree"], files, git=git, reports=reports)
    path = brief_path(cdir, a)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")
    return {"brief": str(path), "brief_main": main_sha}


def conflict_target(row: dict[str, Any] | None) -> tuple[str, str, list[dict[str, Any]]]:
    """What a CONFLICT row conflicts with: (the ref or commit, its label, the queued entries ahead it conflicts with). A
    pull request the queue's simulation finds conflicting with an entry ahead of it (the survey's `foreseen`)
    conflicts with that entry's head, the first one; any other row with origin/main. The brief and the review
    lane's choice of the finisher's model (review_lane.conflict_files, kb/Work PB6970) both measure against it."""
    ahead = [f for f in (row or {}).get("foreseen") or [] if f.get("branch") != "origin/main"]
    return (ahead[0]["head"], ahead[0]["branch"], ahead) if ahead else (MAIN, "origin/main", [])


def show_conflict_brief(cdir: pathlib.Path, branch: str, git: Git | None = None, say: Say = print) -> int:
    """`conflict-brief <branch>`: the recorded brief of the branch's latest attempt when it stopped CONFLICT, the branch
    is still at that attempt's end head and origin/main is still the commit the brief was computed against
    (`brief_main`); otherwise a brief computed now against origin/main
    (git_merge.merge_conflicts: a pull request the queue BOUNCED as DIRTY, a branch that moved, or a main that
    moved), its worktree from the latest attempt or the last survey. Exit 0 with the brief, 1 when there is nothing to
    brief (no worktree, or nothing conflicts)."""
    import git_merge  # noqa: PLC0415  (scripts/: the one dry-run merge)
    from reports import load_reports  # noqa: PLC0415  (the one report order, with the dispatch ledger's notes)
    import prune_worktrees  # noqa: PLC0415
    git = git or prune_worktrees.git
    lane = view(cdir)
    last = next((at for at, _ in lane.latest if at["branch"] == branch), None)
    row = next((r for r in lane.rows if r.get("name") == branch), None)
    wt = (last or {}).get("worktree") or (row or {}).get("worktree")
    if not wt:
        say(f"land lane: {branch}: no attempt and no survey row names its worktree: nothing to brief")
        return 1
    # A queued pull request is briefed against the first entry ahead it conflicts with; the others follow once it is in.
    against, label, ahead = conflict_target(row)
    recorded = pathlib.Path(last["brief"]) if last and last.get("brief") and not ahead else None
    if (recorded and recorded.is_file() and tip_of(wt) == last.get("end_head")
            and last.get("brief_main") and last.get("brief_main") == main_of(wt, git)):
        say(recorded.read_text(encoding="utf-8").rstrip())
        return 0
    files = git_merge.merge_conflicts(wt, against)
    if not files:
        say(f"land lane: {branch}: " + (f"git could not merge-tree it against {label}" if files is None else
                                        f"merging {label} leaves nothing in conflict now: nothing to brief"))
        return 1
    text = conflict_brief(branch, wt, files, git=git, reports=load_reports(coord.reports_dir(str(cdir)), cdir),
                          against=against, label=label).rstrip()
    if len(ahead) > 1:
        text += (f"\n\nAlso queued ahead and conflicting: {', '.join(a['branch'] for a in ahead[1:])}. Run "
                 f"`land_lane.py conflict-brief {branch}` again once {label} is merged in.")
    say(text)
    return 0


# ── the decisions ──────────────────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass(frozen=True)
class Decision:
    launch: bool
    why: str


def waits_at(tip: str, atts: list[dict[str, Any]], rearmed: dict[str, Any] | None = None) -> int | None:
    """The retry-when-free exit (WAITS) a branch at `tip` waits on: its last attempt finished with one at this head (its
    head or its end head) and no re-arm at this head stands; else None. THE ONE STATEMENT of when `decide` asks what it
    waits on: decide asks `free_now` for exactly these, and the tick asks the Linux question (`LinuxQuestion`) for the
    branches whose wait is EXIT_LINUX_WAIT."""
    last = atts[-1] if atts else None
    if (last is None or not finished(last) or (rearmed is not None and rearmed.get("head") == tip)
            or tip not in (last.get("head"), last.get("end_head")) or classify(last) != FREE):
        return None
    return last.get("rc")


def decide(tip: str, atts: list[dict[str, Any]], free_now: Callable[[], tuple[bool, str]],
           rearmed: dict[str, Any] | None = None) -> Decision:
    """Whether to start `enqueue.py land` for a branch at `tip`, given its attempts (oldest first) and the enqueue
    unit's re-arm of it, if any. The global stops (HALT, STOP, the loop's fleet stop) are the caller's; `free_now` is
    asked only for a retry-when-free exit at this head (`waits_at`; WAITS names what it waits on; wait_free says if it
    is free)."""
    if (rc := waits_at(tip, atts, rearmed)) is not None:
        free, detail = free_now()
        return Decision(free, (f"{WAITS[rc]} is free now; retried at this head" if free else
                               f"exit {rc} at this head and it still waits on {WAITS[rc]} ({detail})"))
    last = atts[-1] if atts else None
    if last is not None and not finished(last):
        return Decision(False, f"being landed (attempt {last['id']}, pid {last.get('pid')})")
    if rearmed is not None and rearmed.get("head") == tip:
        return Decision(True, f"re-armed by the enqueue unit at this head ({rearmed.get('why') or 'no reason given'})")
    if last is None:
        return Decision(True, "first attempt")
    if tip not in (last.get("head"), last.get("end_head")):
        return Decision(True, f"new head {tip[:12]} (the last attempt ended at {str(last.get('end_head'))[:12]})")
    cls = classify(last)
    rc = last.get("rc")
    if cls == DONE:
        return Decision(False, f"{last.get('verdict') or 'exit 0'} at this head: the merge queue has it")
    if cls == HALTED:
        return Decision(True, "the queue halt was cleared since its exit 8")
    if cls == ONCE and trailing(atts, ONCE) < 2:
        return Decision(True, f"{'its runner DIED' if rc is None else f'exit {rc}'} at this head: retried once")
    return Decision(False, f"STOPPED at this head ({'exit ' + str(rc) if rc is not None else 'DIED'}: "
                           f"{last.get('verdict') or 'no verdict line'}): the enqueue unit's; a new head or its "
                           "`rearm` lands it again")


def tip_of(worktree: str | None) -> str | None:
    """The worktree's HEAD commit, or None when there is no worktree or git cannot read it."""
    if not worktree:
        return None
    tip = subprocess.run(["git", "-C", worktree, "rev-parse", "HEAD"], capture_output=True, text=True,
                         encoding="utf-8", errors="replace")
    return tip.stdout.strip() if tip.returncode == 0 else None


# ── the collaborators (the self-test replaces each) ────────────────────────────────────────────────────────────────
def runner_alive(a: dict[str, Any]) -> bool:
    """The attempt's runner is alive: the process with the recorded pid is a Python whose command line
    names this attempt's own record (`launch` starts `land_lane.py run <record>`). A pid the OS has reused for another
    program after the runner died, a Python one included, carries another command line, so it is not the runner: the
    lane does not read RUNNING until that stranger exits. The one rule is `coord.runs_python`."""
    pid = a.get("pid")
    return isinstance(pid, int) and bool(a.get("_path")) and coord.runs_python(pid, str(a["_path"]))


def survey_rows(repo: pathlib.Path, cdir: pathlib.Path) -> tuple[list[dict[str, Any]], list[str], dict | None]:
    """(every surveyed row as {name, state, content, tip, worktree, why, lead}, the WAITING TO LAND names in landing
    order, the open pull requests the survey read: queue_facts.read, None when GitHub was not observed) —
    prune_worktrees.live_survey, imported: one lifecycle rule (MANDATORY-PRACTICES O10). The reports and the dispatch
    ledger are the TICK's coordination directory's, never the environment's default. The survey's reader of the review
    findings files never raises (review_findings.last_verdict): a file it cannot
    read, or a torn one, holds only the branches that file concerns, so one findings file never stops the tick for
    every branch. The pull requests are read BEFORE the fetch, so one the queue merges in between reads open (or
    queued) and its branch then reads on main: never a merged pull request missing from both (the queue watch would
    take that for one closed by hand)."""
    import prune_worktrees  # noqa: PLC0415  (scripts/: it imports coord and the report reader back)
    import queue_facts  # noqa: PLC0415
    from pipeline import capacity  # noqa: PLC0415  (scripts/, on the path above)
    try:
        capacity.git_common_dir(pathlib.Path(repo))  # the one reader of the git common dir
    except (OSError, ValueError) as e:
        raise LaneError(f"{repo} is not a git repository ({str(e)[:120]})") from e
    prs = queue_facts.read()
    fetch = prune_worktrees.fetch_origin(repo)
    if fetch.returncode != 0:
        raise LaneError(f"git fetch origin failed in {repo}: {fetch.stderr.strip()[:200]}")
    rows = prune_worktrees.live_survey(repo, coord_dir=cdir, prs=prs)
    # the surveyed checkout's own register ranks its notes, as live_survey reads it
    order = [r.name for r in prune_worktrees.landing_order(rows, prune_worktrees.note_rank(repo / "kb" / "Work"))]
    return row_dicts(rows, prs, cdir), order, prs


def row_dicts(rows: list, prs: dict | None, cdir: pathlib.Path) -> list[dict[str, Any]]:
    """The surveyed rows (prune_worktrees.Row) as the tick and the review lane read them. Pure, so the self-test runs
    it on a planted Row: the tick's own survey is a fake there, and a field this mapping read that the survey's report
    lacks crashed every tick on main. `findings_file`: the findings file of a branch whose review
    FINDINGS stamp covers its tip (prune_worktrees.lane_findings_file over `cdir`'s holds), the review lane's to answer
   ."""
    import prune_worktrees  # noqa: PLC0415  (scripts/: the survey's own rule, as survey_rows imports it)
    return [{"name": r.name, "state": r.state, "content": r.content, "tip": r.tip, "worktree": r.worktree,
             "why": r.why, "lead": r.report.lead if r.report else None,
             # the owning account: OTHER ACCOUNT or OWNER UNKNOWN rows keep the state they read for
             # their owner here, which the lanes' passed-over lines name
             "owner": r.owner, "foreign": r.foreign, "own_state": r.own_state,
             # the branch it lands THROUGH (prune_worktrees.contained: contained in it or replayed by it), '' when it
             # lands by itself: its IN FLIGHT is its carrier's, so it is no partner a lone READY branch waits for
             # (train.possible_partners)
             "carrier": r.carrier,
             "report": str(r.report.path) if r.report else None,
             # a file that looks like a report and names the branch, that REPORT_NAME refuses (coord.refused_report_message):
             # the lanes cannot read it, and lane_health says so
             "refused": r.refused,
             # what the lane's close of a tip past the report's head reads (jobs.subjects, section 8.3)
             "report_head": r.report.head if r.report else None,
             # commits of the tip that no report describes, mechanical ones aside (prune_worktrees.report_since)
             "past_head": bool(r.report_since),
             "finished": bool(r.report and r.report.finished),
             # the turn-back a TURNED BACK row's finisher job answers, and how many the report carries: its job's id
             # (jobs.turn_back_id) and the brief the review lane writes read them
             "turned_back": r.report.turned_back if r.report else None,
             "turn_backs": r.report.turn_backs if r.report else 0,
             "findings_file": prune_worktrees.lane_findings_file(r, cdir),
             # the rule of evidence (section 7.5): the notes it carries, its evidence when another live branch carries
             # one of them, the hold that holds it (its winner, the note, both evidence rows, the lane's step) and the
             # abandon record that ended it; `abandon` and `step_held` read them
             "carries": list(prune_worktrees.notes_carried(r)),
             "evidence": dataclasses.asdict(r.evidence) if r.evidence else None,
             "hold": dataclasses.asdict(r.hold) if r.hold else None,
             "abandoned": r.abandoned,
             # this lane's abandon record of a hold whose note the branch carries no more: `step_held` withdraws it
             "abandon_unsupported": r.unsupported,
             # the job that has the branch now (jobs.holding), whatever its state: no hold weighs it, and a hold
             # recorded before stands while it has it (step_held)
             "job": r.job,
             # of a SHELVED train's branch: the members still taking its own commits, so housekeeping keeps it
             "takers": list(r.takers),
             # a DECISION row a finisher answers (the planner's or the review lane's): no `decide` unit for it
             "finisher": prune_worktrees.finisher_answers(r),
             # a subject the lane parked (DECISION's one meaning, section 7.4): the `decide` unit's and the operator's
             "parked": prune_worktrees.parked(r),
             # GitHub cannot create the pull request's merge commit (DIRTY), or the queue's simulation finds its head
             # conflicting with an entry ahead of it (foreseen): a CONFLICT finisher's, as an exit 4 is
             "conflicts": bool(prs and r.name in prs and prs[r.name].conflicts) or bool(r.foreseen),
             "foreseen": [{"branch": b, "head": h} for b, h in r.foreseen]} for r in rows]




def gate_lock_free(worktree: str) -> tuple[bool, str]:
    """Whether no gate runs in the worktree now (exit 12's wait): the worktree's gate lock (the gate driver's own:
    gate_host.Host.lock_path) is free, taken and released at once (an OS lock, freed when its holder dies, so a
    lock that reads held is a live gate). That lock is also `gate_runs.live_gate`'s reader, the one the landing
    answers exit 12 by (a gate holds it until its verdict file is written); a gate process id is
    never read (Windows reuses them). A run of linux-gate.sh holds no lock of the worktree and writes nothing a
    gate reads, so no landing waits on one: the lane's runner makes the run a landing asks for before the landing
    starts (`linux_first`)."""
    import gate_host  # noqa: PLC0415  (scripts/: the gate driver owns its lock's path)
    return lock_free(lambda: gate_host.Host(pathlib.Path(worktree)).lock_path(), f"the gate lock of {worktree}")


def land_lease_free(worktree: str) -> tuple[bool, str]:
    """Whether no landing holds the worktree now: no live `land` lease stands anywhere in its lock's stack
    (scripts/pipeline/worktree_lease.py, the lock read through its stale layers): no other `land` of its branch runs.
    A path that is no linked worktree has no lease and holds no landing."""
    from pipeline import worktree_lease  # noqa: PLC0415  (THE lease model)
    try:
        reason = worktree_lease.read_reason(worktree)
    except worktree_lease.NotLinked:
        return True, ""
    landing = next((le for le in worktree_lease.leases(reason) if le.kind == "land" and worktree_lease.alive(le)), None)
    return (True, "") if landing is None else (False, f"held by {landing.describe()}")


def lock_free(locate: Callable[[], pathlib.Path], what: str) -> tuple[bool, str]:
    """Whether the OS lock at `locate()` is free now: taken and released at once (an OS lock is freed when its holder
    dies, so a lock that reads held is a live holder)."""
    try:
        path = locate()
    except (OSError, subprocess.SubprocessError, ValueError) as exc:
        return False, f"{what} could not be located ({exc})"
    lock = ExclusiveLock.try_take(path, f"land_lane.py probe (pid {os.getpid()})")
    if lock is None:
        return False, f"held by {ExclusiveLock.holder(path) or '(no label)'}"
    lock.release()
    return True, ""


def predecessor_free(worktree: str, gh: Callable[[list[str]], tuple[int, str, str]]) -> tuple[bool, str]:
    """Whether exit 15's wait is over: no open pull request into main owns a DEVLOG entry the branch
    carries. enqueue.py's own reader (`open_predecessors`) answers, as it answered `land`, against the worktree's last
    fetched origin/main; GitHub or the range unreadable is NOT free (with why), never a launch into the same wait."""
    import enqueue  # noqa: PLC0415  (the one reader of which open pull requests own a carried entry)
    wt = pathlib.Path(worktree)
    here = enqueue.worktree_state(wt)
    if here is None or not here.branch:
        return False, f"{worktree} has no branch checked out"
    queued, problem = enqueue.open_predecessors(wt, "refs/remotes/origin/main", here.branch, gh=gh)
    if problem:
        return False, problem
    if queued:
        return False, "open: " + ", ".join(f"#{n}" for n in sorted(queued))
    return True, ""


def train_wait_free(worktree: str) -> tuple[bool, str]:
    """Whether exit 18's wait is over (kb/Work PB6357): no READY branch the worktree's branch does not contain
    waits for a train, or the branch is itself a train (`train.waiting_for`, the reader step 0b of `land` asked). An
    unreadable worktree is NOT free (with why)."""
    import enqueue  # noqa: PLC0415
    import train  # noqa: PLC0415
    try:
        here = enqueue.worktree_state(pathlib.Path(worktree))
    except (OSError, subprocess.SubprocessError) as exc:
        return False, f"{worktree} could not be read ({exc})"
    if here is None or not here.branch:
        return False, f"{worktree} has no branch checked out"
    ready, is_train = train.waiting_for(here.branch, pathlib.Path(worktree))
    if is_train or not ready:
        return True, ""
    return False, f"{len(ready)} READY branch(es) wait for a train: " + ", ".join(sorted(ready)[:5])


def linux_ready(worktree: str) -> tuple[bool, str]:
    """Whether the Linux wait (EXIT_LINUX_WAIT) is over: the tool's question answers READY in the worktree
    (linux_gate_record.ready, its one start). A host with no bash to ask it with is NOT free (with why)."""
    import linux_gate_record  # noqa: PLC0415  (scripts/: the question's one start)
    try:
        return linux_gate_record.ready(pathlib.Path(worktree))
    except OSError as exc:
        return False, f"the tool's question could not be started ({one_line(str(exc), 200)})"


def wait_free(rc: int | None, worktree: str, *,
              gh: Callable[[list[str]], tuple[int, str, str]] | None = None) -> tuple[bool, str]:
    """Whether what a retry-when-free exit (WAITS) waits on is free now: exit 12, the worktree's gate lock is free; exit 13, no landing's
    lease holds the worktree; exit 18, no READY branch waits for a train (or the branch is one); exit 15, no open pull request owns a DEVLOG entry the branch carries (`gh`: GitHub's reader, the real one
    unless a self-test plants it); exit 19, the Linux tool's question answers READY in the worktree (`linux_ready`)."""
    if rc == EXIT_PREDECESSOR_QUEUED:
        import ruleset  # noqa: PLC0415
        return predecessor_free(worktree, gh or ruleset.real_gh)
    if rc == EXIT_GATE_BUSY:
        return gate_lock_free(worktree)
    if rc == EXIT_LAND_BUSY:
        return land_lease_free(worktree)
    if rc == EXIT_TRAIN_WAITING:
        return train_wait_free(worktree)
    if rc == EXIT_LINUX_WAIT:
        return linux_ready(worktree)
    raise ValueError(f"exit {rc} is no retry-when-free exit (WAITS)")


def notify_account(cdir: pathlib.Path, subject: str, body: str, ref: str, say: Say, kind: str = "info", *,
                   owner_lane: str | None) -> bool:
    """One open mailbox message per subject (the supervisor's own pattern for an owed publish), to the account lane that
    OWNS what it is about (`owner_lane`, resolved by owner.alert_lane: a branch's owner, never "the account the loop runs
    under", since the landing driver ticks both accounts' lanes in one process); never fatal: True when the message is in
    that inbox (written now, or the same one still open there), False when it could not be written (said).
    `kind`: `info` for what that session should know, `question` for what it must decide (the queue watch's alert)."""
    try:
        import mailbox  # noqa: PLC0415
        mailbox.send(cdir, to=owner.alert_lane(cdir, owner_lane, say, subject), kind=kind, subject=subject,
                     body=body[:mailbox.BODY_MAX], refs=[ref],
                     sender="loop", session=f"land_lane.py pid {os.getpid()}", unless_pending=True)
        return True
    except Exception as exc:  # noqa: BLE001  (a mailbox that cannot be written must not stop the lane; it is said)
        say(f"land lane: the account's mailbox was not written ({exc}); {subject}")
        return False


# ── the enqueue unit's re-arm ──────────────────────────────────────────────────────────────────────────────────────
def rearm_path(cdir: pathlib.Path, branch: str) -> pathlib.Path:
    return lane_dir(cdir) / REARM / f"{slug(branch)}.json"


def rearms(cdir: pathlib.Path, unreadable: list[str] | None = None) -> dict[str, dict[str, Any]]:
    """Every pending re-arm by branch. A file that is not a re-arm record is left out and its path appended to
    `unreadable` (the tick and `status` say it: a lost re-arm leaves its branch waiting)."""
    d = lane_dir(cdir) / REARM
    out: dict[str, dict[str, Any]] = {}
    for p in sorted(d.glob("*.json")) if d.is_dir() else []:
        try:
            rec = coord.read_json(p, None)
        except ValueError:
            rec = None
        if isinstance(rec, dict) and isinstance(rec.get("branch"), str) and isinstance(rec.get("head"), str):
            out[rec["branch"]] = rec
        elif unreadable is not None:
            unreadable.append(str(p))
    return out


def drop_stale_rearms(cdir: pathlib.Path, rows: list[dict[str, Any]], say: Say) -> dict[str, dict[str, Any]]:
    """The pending re-arms still at their branch's surveyed tip. One whose branch moved (a new commit: the lane treats
    it as a new head anyway), left the survey, or reads LANDED (its work is on main: nothing is left to land, and the
    queue owns no pull request of it) is deleted and said; the rest are returned for `candidates`."""
    unreadable: list[str] = []
    pending = rearms(cdir, unreadable)
    for p in unreadable:
        say(f"land lane: {p} is not a re-arm record; left out (its branch waits for a new head): inspect it")
    tips = {r["name"]: r["tip"] for r in rows}
    landed = {r["name"] for r in rows if r["state"] == "LANDED"}
    for branch, rec in list(pending.items()):
        if branch in landed:
            rearm_path(cdir, branch).unlink(missing_ok=True)
            del pending[branch]
            say(f"land lane: {branch}: its work is on main (the survey reads it LANDED); the re-arm at "
                f"{rec['head'][:12]} is dropped")
        elif tips.get(branch) != rec["head"]:
            rearm_path(cdir, branch).unlink(missing_ok=True)
            del pending[branch]
            where = f"at {str(tips[branch])[:12]}" if branch in tips else "no longer surveyed"
            say(f"land lane: {branch}: the re-arm at {rec['head'][:12]} is stale (the branch is {where}); dropped")
    return pending


def rearm(cdir: pathlib.Path, branch: str, why: str, say: Say = print,
          tip_for: Callable[[str | None], str | None] = tip_of) -> int:
    """Re-arm `branch` at its worktree's CURRENT tip: the next tick lands it again there, once. The enqueue unit's call,
    for a stop resolved with no new commit (module doc, `rearm/`). Refused while an attempt is running."""
    atts = by_branch(attempts(cdir)).get(branch, [])
    if atts and not finished(atts[-1]):
        say(f"land lane: {branch}: attempt {atts[-1]['id']} is still running; nothing to re-arm")
        return 1
    worktree = atts[-1].get("worktree") if atts else None
    if not worktree:
        try:
            s = coord.read_json(survey_path(cdir), None)
        except ValueError:
            s = None
        rows = s.get("rows", []) if isinstance(s, dict) else []
        worktree = next((r.get("worktree") for r in rows if r.get("name") == branch), None)
    tip = tip_for(worktree)
    if not tip:
        say(f"land lane: {branch}: no worktree tip to re-arm at (worktree {worktree or 'unknown'}: no attempt and no "
            "survey row names one); nothing re-armed")
        return 1
    path = rearm_path(cdir, branch)
    path.parent.mkdir(parents=True, exist_ok=True)
    coord.write_json(path, {"branch": branch, "head": tip, "why": why, "at": now_utc().isoformat(timespec="seconds")})
    say(f"land lane: {branch}: re-armed at {tip[:12]} ({why}); the next tick lands it again")
    return 0


# ── the queue watch ───────────────────────────────────────────────────────────────────────────────
# A landing ends at `=== ENQUEUE: ENQUEUED ===`, which means only that the pull request was opened and handed to the
# merge queue (auto-merge on): GitHub queues it once its required checks pass. A `ci-gate` job can
# complete while its check-run on the head commit stays in_progress, the queue empty and
# the pull request BLOCKED, and nothing would look. So every tick WATCHES each pull request the lane queued until it
# merges, leaves or is alerted on (one IN the merge queue is read again: the queue can drop it), as a
# state machine over the facts the survey read on the same tick (queue_facts.read, the one reader): never a wait
# inside enqueue.py, never a second reader of GitHub.
QUEUE_GRACE_MIN = 10          # how long a pull request may stay out of the queue after its head's checks' work ended
WATCHING, IN_QUEUE, MERGED, LEFT, ALERTED = "watching", "queued", "merged", "left", "alerted"
#: The states in which the watch has ENDED. IN_QUEUE is not one: a pull request in the queue leaves it again without
#: merging and without a failed run (a ruleset toggle, a `merge_conflict` removal, a dequeue), and only a watch that
#: keeps reading it sees that (PR #593 sat out of the queue for an hour with auto-merge off).
WATCH_DONE = (MERGED, LEFT, ALERTED)
STUCK, NOT_QUEUED, CLOSED = "stuck-check-run", "not-queued", "closed"   # landing_measure.STALL_CAUSES
RERUN, REQUEUE, ALERT = "rerun", "requeue", "alert"                     # landing_measure.STALL_ACTS


@dataclasses.dataclass(frozen=True)
class WatchStep:
    """One read of the watch: its state after the read and, on a stalled read or a bounce, what to do about it."""
    state: str
    why: str
    act: str = ""          # "" (nothing), RERUN, REQUEUE or ALERT; on a bounce CLASSIFY, then REQUEUE_BOUNCE
    cause: str = ""        # on a stalled read: STUCK, NOT_QUEUED or CLOSED
    run: int = 0           # RERUN: the workflow run of the stuck required check
    red: str = ""          # on a classified bounce: its class (landing_measure.RED_CLASSES)


def _iso(t: str) -> dt.datetime | None:
    try:
        v = dt.datetime.fromisoformat(str(t).replace("Z", "+00:00"))
    except ValueError:
        return None
    return v if v.tzinfo else None


# ── THE CLASS OF A MERGE-QUEUE RED (the rule of CLAUDE.md Testing) ─────────────────────────────────────────────
# THE RULE: every case the merge group runs on Windows
# already ran green at the pushed head, on this host, under the same toolchain.env. The merge group is the FIRST run of
# the merged tree, of Linux, of Release with a cold compile cache, of the Windows tooling self-tests on a tooling change
# and of GitHub's runners, so a red there is one of those, a flake, or infrastructure, never an untested case. Before
# anyone is blamed the lane classifies it, comparing the failed run's red cases (its test results, downloaded by
# queue_facts.fetch_bounce_results into the worktree, where the finisher's gate reads them too) with the branch's GREEN
# gate record (enqueue.tested_locally: the run that covers the queued head, or the run a REUSED answer names).
# A CHECK THAT IS NOT A TRX CASE IS STILL A CASE: the red cases are the trx red cases AND the red checks, each self-test
# file that failed, each gate audit whose step failed and each other check step that failed, read from data
# (`red_checks`, the next block) and compared with the checks the record ran (`record_checks`) by one name (`probe.check_of`):
#   INFRA         no test failed and no check step failed in the run (a job died in machinery, before or outside its
#                 tests, or was stopped: the reason names the job and the step), or the run timed out, or every red
#                 case is the runner's host running out (scripts/host_resources.py, the gate's own table: a primary
#                 host-resource signature in the run); in a red with a test red beside them those cases are set apart
#                 and the rest classified. A red with a red check is never INFRA
#   RUNNER        every red case ran GREEN in that record, or the record is a lane's that runs no compiler test (the
#                 inert or the tooling lane, lane_classification.TEST_FREE_LANES: no compiler test reads the change),
#                 or the record is a suite-lane one and the red case is none of the rows it ran:
#                 a Linux, Release, host or runner difference, or a flake. A red check is RUNNER when the record ran it
#                 GREEN and the branch does not add or change the file it runs
#   GENUINE       a red case the record lists but did not run (skipped on Windows): the merge group ran it first; or,
#                 for a SUITE-lane record (lane_classification.suite_lane: it ran only the suite rows of the cases the
#                 change adds or extends), a red case among those rows: the branch's own case is red. A red check whose
#                 file the queued branch adds or changes (its diff from its merge base with main) is GENUINE whatever
#                 the record says: the branch's own check is red, the finisher's at once, the file named
#   MERGE         a red case not in the record at all: main brought it, or the merged tree made it (a check only CI
#                 runs, a step of no gate audit, is one)
#   UNCLASSIFIED  the run's results, its failed jobs or the record could not be read; or a red check's detail could
#                 not be (a failed self-test step whose verdict file is not in the run's results, a test step whose
#                 run names no red case), so it is never INFRA and the reason says why
# A red whose cases fall in several classes takes the first of GENUINE, MERGE, UNCLASSIFIED, RUNNER, INFRA that one of
# them has: any part that is not the pipeline's makes it the finisher's, and the reason names every part.
# INFRA and RUNNER are re-queued ONCE by the lane (enqueue.requeue, the only file that queues), no agent woken, and filed
# against the pipeline (landing_measure.record_red: the `infrastructure` cause, with the class). GENUINE, MERGE and
# UNCLASSIFIED end the watch BOUNCED, a BOUNCE stop (`bounce_stop`): the review lane's bounce finisher, started from the
# watch's record, the class and why on its line; so does the second red of a landing the lane already re-queued (a red
# twice in a row is never re-queued again: the lane stops there). There is no
# flake retry inside `dotnet test`: a flake is a kb/Work defect fixed at its root, and this record holds its rate.
# ONE RE-RUN PER CAUSE, NOT PER LANDING (kb/Work PB5483: rerunning things far too many times, often
# in CI, rather than chasing down and fixing the ultimate issue, is the failure). A cause's key is a red case, a red check
# included (the failing test is the same on every pull request it hits: landing_measure.red_causes). A PIPELINE_CLASSES red whose red case was ALREADY
# re-queued once, on any pull request, while no fix-first landing that names one of that cause's failed runs has merged
# (`landing_measure.requeued_unfixed`, read from the record by `WatchEffects.open_causes`, released as `watch_holds` and `open_causes_now` say), is HELD: not re-queued, the
# act `hold-for-fix` recorded with its cases, the watch ended BOUNCED with HELD on its line, and the operator alerted to
# land the root fix with `enqueue.py land <branch> --fix-first "<note> run <id>"`.
# Every queued landing could meet the same main-carried flake, so the first re-queue is the only one. An
# INFRA red has no red case and so no key: it is re-queued once per landing as before.
REQUEUE_BOUNCE = "requeue-bounce"   # the WatchStep act that re-queues a bounce of a PIPELINE_CLASSES class, once
HOLD_BOUNCE = "hold-for-fix"        # the WatchStep act that holds one whose cause was re-queued before (landing_measure.HOLD_FOR_FIX)
CLASSIFY = "classify"               # the WatchStep act that asks for a bounce's class before the watch decides
NAMED = 3                           # how many red cases a class's reason names
BOUNCE_FINISHER = "the review lane's bounce finisher"   # who answers a watch that ended at a red (`bounce_stop`)


# ── THE RED CHECKS OF A RUN: what failed beside its trx (the class section above) ───────────────────────────────────
# A failed run's jobs that did not pass and their steps that did not are GitHub's (queue_facts.bounce_jobs, kept beside
# the results). Each failed step is told apart by the workflow it ran under (the worktree's WORKFLOW, read by
# ci_workflow.py; a job is placed by its shown name, `shown`): it is MACHINERY when it sets the runner up or moves
# files, an action of MACHINERY_ACTIONS (checkout, cache, the toolchain's setup, the results' upload and download) or
# its `Post` step, GitHub's own GITHUB_STEPS, or a run step of MACHINERY_STEPS (a package install, a pinned download,
# and ci-gate's Verdict, red because a job it needs is); every other step is a CHECK: a self-test run (probe.SELFTEST), a gate
# audit (probe.AUDIT, named by scripts/gate_audits.py AUDITS), a `dotnet test` (TEST, whose red cases are the trx's) or a
# check only CI runs (probe.STEP). A step the workflow does not have, or a job it cannot place, is a check that names itself, never machinery.
# A job whose FIRST step that did not pass is machinery, or was STOPPED (queue_facts.STOPPED: its time ran out or it was
# cancelled while it ran; a verdict never comes from the clock), died there, and its later failures and stops are that
# death's; a stopped step after a failed check is no check either. A failed job with no such step died outside its
# steps. A failed self-test step's red files are its job's verdict file's (scripts/self_tests.py, THE VERDICT FILE),
# found under the artifact the job's own upload step names, its `runner.os` the one its runner label gives (RUNNER_OS:
# the Linux and the Windows self-test jobs upload the same name but for it). The drift test holds every MACHINERY_*
# entry and every self-test and audit step of the workflow to these rules.
#: The kinds of a failed step (`step_kind`) that are no check of their own. A red check's kind is its head:
#: probe.SELFTEST, probe.AUDIT or probe.STEP.
MACHINERY, TEST = "machinery", "test"
WORKFLOW = pathlib.Path(".github/workflows/build-and-test.yml")
SELF_TESTS_RUNNER = "scripts/self_tests.py"
UPLOAD_ACTION = "./.github/actions/upload-results"
MACHINERY_ACTIONS = ("actions/checkout", "actions/cache/restore", "actions/cache/save", "./.github/actions/setup-toolchain",
                     UPLOAD_ACTION, "./.github/actions/download-results")
GITHUB_STEPS = ("Set up job", "Complete job")
MACHINERY_STEPS = {
    "linux-self-tests": ("Python packages for the script self-tests (pyyaml, numpy, pinned)",),
    "windows-self-tests": ("Python packages for the script self-tests (tzdata, pyyaml, numpy, pinned)",),
    "linux-shard": ("Fetch GnuCOBOL testsuite (pinned 3.2, sha256-verified)",),
    "windows-shard": ("Fetch GnuCOBOL testsuite (pinned 3.2, sha256-verified)",),
    "ci-gate": ("Verdict",),
}
EXPRESSION = re.compile(r"\$\{\{\s*(.*?)\s*\}\}")
DOTNET_TEST = re.compile(r"\bdotnet\s+test\b")   # a step's code that runs the .NET tests (TEST)
#: `runner.os` on a GitHub-hosted runner, by the first word of its `runs-on` label (`ubuntu-26.04`, `windows-2025-vs2026`).
RUNNER_OS = {"ubuntu": "Linux", "windows": "Windows", "macos": "macOS"}


@dataclasses.dataclass(frozen=True)
class StepKind:
    """What a failed step is (`step_kind`): MACHINERY, or the kind of check it is; an audit's name and the script it runs."""
    kind: str
    audit: str = ""
    script: str = ""


def shown(template: str, name: str) -> dict[str, str] | None:
    """The value of each `${{ … }}` expression of `template` in `name`, when `name` is `template` as GitHub shows it
    (each expression some text); None when it is not."""
    pieces = EXPRESSION.split(template)
    m = re.fullmatch("".join(re.escape(p) if i % 2 == 0 else f"(?P<e{i // 2}>.+?)" for i, p in enumerate(pieces)),
                     name, re.S)
    if m is None:
        return None
    values: dict[str, str] = {}
    for i, expr in enumerate(pieces[1::2]):
        if values.setdefault(expr, m.group(f"e{i}")) != m.group(f"e{i}"):
            return None
    return values


def _unquoted(value: str) -> str:
    return value[1:-1] if len(value) >= 2 and value[0] == value[-1] and value[0] in "'\"" else value


def _job_shows(job: Any, name: str) -> dict[str, str] | None:
    """`shown` for a workflow job: its `name`, or its id (a matrix leg's values after it) when it has none."""
    if template := _unquoted(job.value("name") or ""):
        return shown(template, name)
    return {} if name == job.id or (name.startswith(f"{job.id} (") and name.endswith(")")) else None


def _step_shows(step: Any) -> str:
    """A workflow step's name as GitHub shows it (a template while it holds expressions): its `name`, else
    `Run <its action>` or `Run <its script's first line>`."""
    if name := _unquoted(step.value("name") or ""):
        return name
    if uses := _unquoted(step.value("uses") or ""):
        return f"Run {uses}"
    lines = [x.strip().removeprefix("- ") for x in step.code_lines]
    at = next((i for i, x in enumerate(lines) if x.startswith("run:")), None)
    if at is None:
        return step.label
    script = lines[at][4:].strip()
    return f"Run {next((x for x in lines[at + 1:] if x), '') if script.startswith(('|', '>')) else script}"


def _audit_of(code: str) -> tuple[str, str] | None:
    """The gate audit a step runs, (its AUDITS name, its script): the entry whose script the step runs with every one of
    its arguments, the longest when several fit (`verify_publishable.py --edition 1985` is SPEC CORRECTIONS 1985); None
    when the step runs none, or more than one."""
    import gate_audits  # noqa: PLC0415  (scripts/: the gate's one list of audits)
    found: set[tuple[str, str]] = set()
    for line in code.splitlines():
        for m in gate_audits.CI_PYTHON_RE.finditer(line):
            args = line[m.end():].split()
            fits = [(n, c) for n, c in gate_audits.AUDITS if c[0] == m.group(1) and all(a in args for a in c[1:])]
            if fits:
                name, cmd = max(fits, key=lambda f: len(f[1]))
                found.add((name, cmd[0]))
    return found.pop() if len(found) == 1 else None


def _kind_of(job_id: str, step: Any) -> StepKind:
    """What one step of the workflow's job `job_id` is (the block above)."""
    if uses := _unquoted(step.value("uses") or ""):
        return StepKind(MACHINERY if uses.split("@", 1)[0] in MACHINERY_ACTIONS else probe.STEP)
    if _step_shows(step) in MACHINERY_STEPS.get(job_id, ()):
        return StepKind(MACHINERY)
    code = step.code.replace("\\\n", " ")
    if SELF_TESTS_RUNNER in code:
        return StepKind(probe.SELFTEST)
    if DOTNET_TEST.search(code):
        return StepKind(TEST)
    if audit := _audit_of(code):
        return StepKind(probe.AUDIT, *audit)
    return StepKind(probe.STEP)


def _placed(workflow: list[Any], job_name: str) -> Any:
    """The one workflow job GitHub shows as `job_name`, or None (none does, or more than one)."""
    placed = [j for j in workflow if _job_shows(j, job_name) is not None]
    return placed[0] if len(placed) == 1 else None


def step_kind(workflow: list[Any], job_name: str, step_name: str) -> StepKind:
    """What the failed step `step_name` of the job GitHub shows as `job_name` is, by the `workflow`'s jobs
    (ci_workflow.jobs): a step or a job it cannot place is a check that names itself (probe.STEP), never machinery."""
    if step_name in GITHUB_STEPS:
        return StepKind(MACHINERY)
    job = _placed(workflow, job_name)
    if job is None:
        return StepKind(probe.STEP)
    if any(shown(f"Post {_step_shows(s)}", step_name) is not None for s in job.steps if s.value("uses")):
        return StepKind(MACHINERY)   # an action's own clean-up
    kinds = {_kind_of(job.id, s) for s in job.steps if shown(_step_shows(s), step_name) is not None}
    return kinds.pop() if len(kinds) == 1 else StepKind(probe.STEP)


def job_verdicts(workflow: list[Any], job_name: str, dest: pathlib.Path) -> list[tuple[pathlib.Path, dict | str]]:
    """The self-test verdict files the job GitHub shows as `job_name` uploaded into the run's results `dest`, each read
    (self_tests.read_verdict) or why it does not read: those under an artifact the job's own upload of the verdict
    directory names, the values of its `${{ … }}` expressions agreeing with the job's shown name (a matrix leg's
    artifact is that leg's) and `runner.os` with its runner label (RUNNER_OS: a Linux job's artifact is never the
    Windows job's of the same shard)."""
    import self_tests  # noqa: PLC0415  (scripts/: THE verdict file and its one reader)
    job = _placed(workflow, job_name)
    if job is None or not dest.is_dir():
        return []
    values = _job_shows(job, job_name) or {}
    if (os_name := RUNNER_OS.get(_unquoted(job.value("runs-on") or "").split("-", 1)[0])) is not None:
        values = {**values, "runner.os": os_name}
    names = [_unquoted(s.input("name") or "") for s in job.steps
             if _unquoted(s.value("uses") or "").split("@", 1)[0] == UPLOAD_ACTION
             and _unquoted(s.input("path") or "").rstrip("/") == self_tests.VERDICT_DIR.as_posix()]
    found: list[tuple[pathlib.Path, dict | str]] = []
    for artifact in sorted(p for p in dest.iterdir() if p.is_dir()):
        if any((got := shown(n, artifact.name)) is not None and all(values.get(e, v) == v for e, v in got.items())
               for n in names):
            for path in sorted(artifact.rglob(self_tests.VERDICT_GLOB)):
                try:
                    found.append((path, self_tests.read_verdict(path)))
                except ValueError as e:
                    found.append((path, str(e)))
    return found


@dataclasses.dataclass(frozen=True)
class RunChecks:
    """What a failed run's jobs say beside its trx (`red_checks`): its red checks, each with the file it runs ("": a
    step of CI's own, or a self-test job whose files are unread), those whose detail could not be read with why, and
    each job that died in machinery or was stopped, where."""
    files: tuple[tuple[str, str], ...] = ()
    unread: tuple[tuple[str, str], ...] = ()
    died: tuple[str, ...] = ()


def red_checks(jobs: tuple[Any, ...], workflow: str, dest: pathlib.Path, test_red: bool) -> RunChecks:
    """THE RED CHECKS of a failed run (the block above): its failed `jobs` (queue_facts.bounce_jobs) told apart by
    `workflow` (the text of the workflow they ran under), a failed self-test step read from its job's verdict files in
    the run's results `dest`. `test_red`: the run's trx name a red case, which a failed test step's are."""
    import ci_workflow  # noqa: PLC0415  (scripts/: THE one reader of a workflow's shape)
    import queue_facts  # noqa: PLC0415
    import self_tests  # noqa: PLC0415
    shape = ci_workflow.jobs(workflow) if jobs else []
    files: dict[str, str] = {}
    unread: dict[str, str] = {}
    died: list[str] = []
    for job in jobs:
        kinds = [(s, step_kind(shape, job.name, s.name)) for s in job.steps]
        if not kinds:
            died.append(f"{job.name} ({job.conclusion}, outside its steps)")
            continue
        first, kind0 = kinds[0]
        if kind0.kind == MACHINERY or first.conclusion in queue_facts.STOPPED:
            died.append(f"{job.name} at its step {first.name!r} ({first.conclusion})")
            continue
        for step, kind in kinds:
            if kind.kind == MACHINERY or step.conclusion in queue_facts.STOPPED or (kind.kind == TEST and test_red):
                continue
            if kind.kind == probe.AUDIT:
                files[probe.audit_check(kind.audit)] = kind.script
            elif kind.kind == probe.SELFTEST:
                found = job_verdicts(shape, job.name, dest)
                reds = sorted({p for _, v in found if isinstance(v, dict) for p, s in v["files"].items()
                               if s["state"] in (self_tests.RED, self_tests.HANG)})
                files |= {probe.check_of(probe.SELFTEST, p): p for p in reds}
                if not reds:
                    files[probe.check_of(probe.SELFTEST, job.name)] = ""
                    unread[probe.check_of(probe.SELFTEST, job.name)] = (
                        "; ".join(v if isinstance(v, str) else f"its verdict file names no red self-test ({v['line']})"
                                  for _, v in found)
                        or f"its step {step.name!r} failed and the run's results hold no verdict file of the job")
            else:
                files[probe.check_of(probe.STEP, f"{job.name}: {step.name}")] = ""
                if kind.kind == TEST:
                    unread[probe.check_of(probe.STEP, f"{job.name}: {step.name}")] = "it ran tests and the run's results name no red case"
    return RunChecks(tuple(sorted(files.items())), tuple(sorted(unread.items())), tuple(died))


def record_checks(wt: pathlib.Path, rec: dict[str, Any], runs: list[pathlib.Path]) -> tuple[frozenset[str], frozenset[str], str]:
    """The checks a GREEN gate record lists and the ones it ran and passed (`probe.check_of`), and why its self-tests cannot
    be compared ("" when they can): each self-test file its `runs`' verdict files name (GREEN or REUSED: passed; NOT
    RUN: listed), and each audit the gate runs at the record's tooling flag (gate_host.Host.audit_commands; a self-test
    audit's reds are spelled by file, gate_audits.TEST_RUNS), every one passed, as the record is GREEN."""
    import gate_audits  # noqa: PLC0415
    import gate_host  # noqa: PLC0415
    import self_tests  # noqa: PLC0415
    listed: set[str] = set()
    passed: set[str] = set()
    kept = False
    for run in runs:
        for path in sorted(run.glob(self_tests.VERDICT_GLOB)):
            try:
                v = self_tests.read_verdict(path)
            except ValueError as e:
                return frozenset(), frozenset(), f"a self-test verdict file of the gate run {run.name} does not read: {e}"
            kept = True
            listed |= {probe.check_of(probe.SELFTEST, p) for p in v["files"]}
            passed |= {probe.check_of(probe.SELFTEST, p) for p, s in v["files"].items() if s["state"] in (self_tests.GREEN, self_tests.REUSED)}
    audits = {probe.audit_check(n) for n, _ in gate_host.Host(wt).audit_commands(bool(rec.get("tooling")))
              if n not in gate_audits.TEST_RUNS}
    why = "" if kept or not rec.get("tooling") else \
        f"the gate run {runs[0].name if runs else '?'} ran the self-tests and keeps no verdict file of them"
    return frozenset(listed | audits), frozenset(passed | audits), why


def cause_text(case: str) -> str:
    """What a kb/Work note names a red case by (`cause_note` searches its title and Sites line for it): a test case's
    method name; a red check's file name (`selftest::scripts/x/test_y.py` is test_y.py), its audit's name, or its step."""
    kind, sep, what = case.partition(probe.SEP)
    if not sep:
        return case.split("(", 1)[0].rsplit(".", 1)[-1]
    return what.rsplit("/", 1)[-1] if kind == probe.SELFTEST else what.split(": ", 1)[-1] if kind == probe.STEP else what


def branch_change(wt: pathlib.Path, head: str) -> frozenset[str]:
    """The paths the queued branch adds or changes: its diff from its merge base with main (lane_classification.changed,
    the one reader of a change's paths). Raises CalledProcessError or OSError."""
    import lane_classification  # noqa: PLC0415
    base = subprocess.run(["git", "-C", str(wt), "merge-base", MAIN, head], capture_output=True, text=True,
                          encoding="utf-8", errors="replace", check=True).stdout.strip()
    return frozenset(lane_classification.changed(wt, base, head))


@dataclasses.dataclass(frozen=True)
class RedFacts:
    """What a merge-queue red is classified on (`red_facts` reads them; `classify_red` decides). Pure data, so the
    self-test plants each arm."""
    run: int = 0                          # the failed merge-group run its results came from (0: none read)
    conclusion: str = ""                  # that run's conclusion: failure or timed_out
    failed: frozenset[str] = frozenset()  # the red cases in its test results, by trx definition name
    unobserved: str = ""                  # why the run's results could not be read ("" when they were)
    record: str = ""                      # the GREEN gate run that measured the queued head ("" when there is none)
    no_record: str = ""                   # why there is none (the record's own reason, or that its results are gone)
    test_free: str = ""                   # that record's lane when it runs no compiler test (inert, tooling)
    suite: bool = False                   # that record is the suite lane's: `listed` is only the changed cases' rows
    passed: frozenset[str] = frozenset()  # the cases the record ran and passed
    listed: frozenset[str] = frozenset()  # every case the record lists, run or skipped
    exhausted: frozenset[str] = frozenset()  # the red cases that are the runner's host running out
    resources: str = ""                      # what ran out, spelled for the line (host_resources.Judgement.named)
    checks: frozenset[str] = frozenset()     # the red checks of the run, in the probe's spelling (`red_checks`)
    own: frozenset[str] = frozenset()        # those whose file the queued branch adds or changes (`branch_change`)
    unread: tuple[tuple[str, str], ...] = ()  # the red checks whose detail could not be read, each with why
    died: str = ""                           # the jobs that died in machinery or were stopped, and where ("" none)
    check_record: str = ""                   # the GREEN gate run whose checks are compared ("" none: `no_record` says why)
    check_listed: frozenset[str] = frozenset()  # every check that record lists, run or not (`record_checks`)
    check_passed: frozenset[str] = frozenset()  # the checks it ran and passed


def classify_red(f: RedFacts) -> tuple[str, str]:
    """(class, why) of a merge-queue red (the section above): the one decision, pure."""
    import landing_measure as lm  # noqa: PLC0415  (the record's vocabulary of classes)

    def some(cases: set[str] | frozenset[str]) -> str:
        names = sorted(cases)
        return ", ".join(names[:NAMED]) + (f" and {len(names) - NAMED} more" if len(names) > NAMED else "")
    if f.unobserved:
        return lm.UNCLASSIFIED, f"the red's results could not be read ({f.unobserved})"
    if f.checks:   # each part classified on its own (its trx cases by the arms below); the red takes the first class
        parts = [classify_red(dataclasses.replace(f, checks=frozenset()))] if f.failed else []
        unread = dict(f.unread)
        if own := f.checks & f.own:
            parts.append((lm.GENUINE, f"{len(own)} red check(s) the branch itself adds or changes ({some(own)}): the "
                                      "branch's own check is red"))
        rest = f.checks - own
        if gone := rest & unread.keys():
            parts.append((lm.UNCLASSIFIED, f"{len(gone)} red check(s) whose detail could not be read ("
                          + "; ".join(f"{c}: {unread[c]}" for c in sorted(gone)[:NAMED]) + ")"))
        rest -= gone
        if rest and not f.check_record:
            parts.append((lm.UNCLASSIFIED, f"{len(rest)} red check(s) ({some(rest)}), and no gate record to compare: "
                                           f"{f.no_record}"))
        elif rest:
            if skipped := (rest & f.check_listed) - f.check_passed:
                parts.append((lm.GENUINE, f"{len(skipped)} red check(s) the branch's gate {f.check_record} listed but "
                                          f"did not run ({some(skipped)}): the merge group ran them first"))
            if absent := rest - f.check_listed:
                parts.append((lm.MERGE, f"{len(absent)} red check(s) are not in the branch's gate {f.check_record} "
                                        f"({some(absent)}): main brought them, or the merged tree made them"))
            if green := rest & f.check_passed:
                parts.append((lm.RUNNER, f"{len(green)} red check(s) ran GREEN in the branch's gate {f.check_record} "
                                         f"({some(green)}): a Linux, Release, host or runner difference, or a flake"))
        order = (lm.GENUINE, lm.MERGE, lm.UNCLASSIFIED, lm.RUNNER, lm.INFRA)
        parts.sort(key=lambda p: order.index(p[0]))
        return parts[0][0], "; ".join(why for _, why in parts)
    if f.conclusion == "timed_out":
        return lm.INFRA, f"merge-group run {f.run} timed out"
    if not f.failed and f.died:
        return lm.INFRA, (f"no test or check failed in merge-group run {f.run}: a job died in machinery or was stopped "
                          f"({f.died})")
    if not f.failed:
        return lm.INFRA, f"no test failed in merge-group run {f.run}: a job died before or outside its tests"
    if f.exhausted and not f.failed - f.exhausted:
        return lm.INFRA, (f"every red case ({len(f.failed)}: {some(f.failed)}) of merge-group run {f.run} is its runner's "
                          f"host running out ({f.resources}; scripts/host_resources.py, kb/Work PB5697): no test red")
    if f.exhausted:   # the host's cases are unjudged; the class is the rest's
        cls, why = classify_red(dataclasses.replace(f, failed=f.failed - f.exhausted, exhausted=frozenset()))
        return cls, f"{why}; {len(f.exhausted)} more red case(s) are the host running out ({f.resources}), unjudged"
    if not f.record:
        return lm.UNCLASSIFIED, f"{len(f.failed)} case(s) failed ({some(f.failed)}), and no gate record to compare: {f.no_record}"
    if f.test_free:
        return lm.RUNNER, (f"{len(f.failed)} case(s) failed ({some(f.failed)}), and the branch's gate {f.record} is the "
                           f"{f.test_free} lane's: no compiler test reads its change")
    if f.suite:
        if own := f.failed & f.listed:
            return lm.GENUINE, (f"{len(own)} red case(s) are rows of the cases the branch adds, which its suite-lane gate "
                                f"{f.record} ran ({some(own)}): the branch's own case is red")
        return lm.RUNNER, (f"{len(f.failed)} case(s) failed ({some(f.failed)}), none of them a row of the branch's own "
                           f"cases, and the branch's gate {f.record} is the suite lane's: it ran only those rows")
    if skipped := (f.failed & f.listed) - f.passed:
        return lm.GENUINE, (f"{len(skipped)} red case(s) the branch's gate {f.record} listed but did not run "
                            f"({some(skipped)}): the merge group ran them first")
    if absent := f.failed - f.listed:
        return lm.MERGE, (f"{len(absent)} red case(s) are not in the branch's population at its gate {f.record} "
                          f"({some(absent)}): main brought them, or the merged tree made them")
    return lm.RUNNER, (f"every red case ({len(f.failed)}: {some(f.failed)}) ran GREEN in the branch's gate {f.record}: a "
                       "Linux, Release, host or runner difference, or a flake")


def red_facts(att: dict[str, Any], pr: Any, fetch: Callable[[str, pathlib.Path], queue_facts.BounceFetch] | None = None) -> RedFacts:
    """THE FACTS OF A BOUNCE, read (the queue watch's `red_facts` effect): the failed merge-group run's red cases, its
    trx red cases and its red checks (`red_checks`: its failed jobs, kept beside its results, told apart by the
    worktree's WORKFLOW; the branch's own among them by `branch_change`), and the branch's GREEN gate record of the
    queued head (`end_head`), its trx and its checks (`record_checks`), all in the attempt's worktree. `fetch(branch,
    dest)` downloads the run's results and keeps its failed jobs (queue_facts.fetch_bounce_results, GitHub's one reader;
    the self-test plants it). Never raises: what cannot be read is said (`unobserved`, `no_record`, `unread`) and
    classifies UNCLASSIFIED, the finisher's, as every bounce was before."""
    import enqueue  # noqa: PLC0415  (the one reader of a gate record that covers a head)
    import gate_host  # noqa: PLC0415  (scripts/: the record, the run root, where a bounce's results land)
    import gate_runs  # noqa: PLC0415
    import host_resources  # noqa: PLC0415  (scripts/: the gate's one table of host-resource signatures)
    import lane_classification  # noqa: PLC0415  (scripts/: the lanes whose record keeps no test result)
    import queue_facts  # noqa: PLC0415
    import test_population as tp  # noqa: PLC0415  (scripts/: THE trx reader)
    wt = pathlib.Path(str(att.get("worktree") or ""))
    if not att.get("worktree") or not wt.is_dir():
        return RedFacts(unobserved=f"the branch's worktree {att.get('worktree') or '(none recorded)'} is gone")
    dest = wt / gate_host.CI_BOUNCE_RESULTS
    got = (fetch or queue_facts.fetch_bounce_results)(str(att["branch"]), dest)
    src = queue_facts.bounce_source(dest)
    # The results are the newest failed run's only when the fetch says it holds them now: a download that failed, an
    # expired artifact or an unreachable GitHub leaves dest as it was, and it then holds an OLDER bounce's results of the
    # same pull request (a reused one keeps its number), which would classify this red on another run's cases.
    if not got.run or src is None or src.run != got.run or src.pr != pr.number:
        return RedFacts(unobserved=got.line)
    try:
        failed = frozenset(tp.red_cases(sorted(dest.rglob("*.trx"))))
    except tp.UnreadableTrx as e:
        return RedFacts(src.run, src.conclusion, unobserved=f"a trx of run {src.run} is unreadable: {e}")
    try:
        judged = host_resources.judge([host_resources.HostEvidence("merge-group", True, True, tp.failed_texts(
            sorted(dest.rglob("*.trx"))))])
    except tp.UnreadableTrx as e:
        return RedFacts(src.run, src.conclusion, unobserved=f"a trx of run {src.run} is unreadable: {e}")
    facts = RedFacts(src.run, src.conclusion, failed,
                     exhausted=frozenset(c for cs in judged.unjudged.values() for c in cs) & failed,
                     resources=judged.named() if judged.exhausted else "")
    jobs = queue_facts.bounce_jobs(dest)
    if jobs is None:   # whether a check failed is unknown: never INFRA on a guess
        return dataclasses.replace(facts, unobserved=f"the failed jobs of run {src.run} are not in {dest} ({got.line})")
    try:
        run = red_checks(jobs, (wt / WORKFLOW).read_text(encoding="utf-8") if jobs else "", dest, bool(failed))
    except (OSError, ValueError) as e:
        return dataclasses.replace(facts, unobserved=f"the workflow {WORKFLOW.as_posix()} of {wt} does not read ({e})")
    files, unread = dict(run.files), dict(run.unread)
    head = str(att.get("end_head") or att.get("head") or "")
    own: frozenset[str] = frozenset()
    if any(files.values()):
        try:
            change = branch_change(wt, head)
            own = frozenset(c for c, p in files.items() if p and p in change)
        except (OSError, subprocess.SubprocessError) as e:
            unread |= {c: f"the branch's change could not be read ({e})" for c, p in files.items() if p and c not in unread}
    facts = dataclasses.replace(facts, checks=frozenset(files), own=own, unread=tuple(sorted(unread.items())),
                                died="; ".join(run.died[:NAMED]))
    try:
        proof = enqueue.tested_locally(wt, head, MAIN)
    except (OSError, subprocess.SubprocessError, ValueError) as e:
        return dataclasses.replace(facts, no_record=f"the gate records of {wt} could not be read ({e})")
    if not proof.ok or proof.run is None:
        return dataclasses.replace(facts, no_record=proof.text)
    rec = gate_runs.read_record(proof.run) or {}
    # THE RUNS THAT HOLD THE EVIDENCE (kb/Work PB5099): the run that measured the head and, for a composed verdict, the
    # earlier runs of the same code state whose passes it counts (`gate_runs.measuring_runs`, the one resolution).
    measuring = gate_runs.measuring_runs(proof.run)
    measured = measuring[0] if measuring else proof.run
    listed_checks, passed_checks, unrecorded = record_checks(wt, rec, measuring or [proof.run])
    if unrecorded:   # a record that predates the verdict file: its self-tests cannot be compared, file by file
        unread |= {c: unrecorded for c in files
                   if c.startswith(probe.check_of(probe.SELFTEST, "")) and c not in own and c not in unread}
    facts = dataclasses.replace(facts, unread=tuple(sorted(unread.items())), check_record=measured.name,
                                check_listed=listed_checks, check_passed=passed_checks)
    if rec.get("lane") in lane_classification.TEST_FREE_LANES:
        return dataclasses.replace(facts, record=measured.name, test_free=str(rec["lane"]))
    suite = rec.get("lane") == "suite"
    trx = sorted(t for m in measuring for t in m.glob("*.trx"))
    if not trx:
        return dataclasses.replace(facts, no_record=f"the gate run {measured.name} that measured the head keeps no test "
                                                    "results (pruned, or a reused run's source is gone)"
                                                    + ("; a suite-lane run keeps the trx of its changed cases' rows"
                                                       if suite else ""))
    try:
        cases = [tp.read_trx(p) for p in trx]
    except tp.UnreadableTrx as e:
        return dataclasses.replace(facts, no_record=f"a trx of the gate run {measured.name} is unreadable: {e}")
    listed = frozenset(n for c in cases for n in c.definitions)
    passed = frozenset(n for c in cases for n, k in c.definitions.items() if k > c.skipped[n])
    return dataclasses.replace(facts, record=measured.name, listed=listed, passed=passed, suite=suite)


def bounce_step(w: dict[str, Any], pr: Any, cls: str, why: str, cases: frozenset[str] = frozenset(),
                held: frozenset[str] = frozenset()) -> WatchStep:
    """THE WATCH'S DECISION ON A CLASSIFIED BOUNCE (pure): re-queue a PIPELINE_CLASSES red once per landing and once per
    CAUSE, else end the watch BOUNCED: a BOUNCE stop (`bounce_stop`), the review lane's bounce finisher's, or, HELD for
    its cause's fix, the operator's alert. The removal GitHub reported is the bounce's
    identity: the same one read again after the lane re-queued it means the re-queue did not hold. `cases`: the red's
    cases, its trx red cases and its red checks; `held`: the cases already re-queued with no fix landed (`landing_measure.requeued_unfixed`): a red that
    meets one is HELD for its fix (kb/Work PB5483), never re-run again."""
    import landing_measure as lm  # noqa: PLC0415
    prior = [r for r in w.get("reds") or [] if isinstance(r, dict)]
    text = f"pull request #{pr.number} is BOUNCED ({pr.bounced}) — {cls}: {why}"
    if any(r.get("removed") == pr.removed for r in prior):
        return WatchStep(LEFT, f"{text}; the lane re-queued this bounce and it did not take: {BOUNCE_FINISHER}",
                         red=cls)
    requeued = any(r.get("act") == REQUEUE_BOUNCE for r in prior)
    if cls == lm.RUNNER and len(cases) > lm.FLAKE_CASES:
        # Review many cases that ran GREEN at the gate failing at once is no flake (a Linux, Release or runner
        # difference, or a broken runner): it is never re-run, opens no cause, and is the finisher's.
        return WatchStep(LEFT, f"{text}; {len(cases)} red cases at once is no flake (more than {lm.FLAKE_CASES}): never "
                               f"re-run (kb/Work PB5483): {BOUNCE_FINISHER}", red=cls)
    if cls in lm.PIPELINE_CLASSES and not requeued and (again := sorted(cases & held)):
        return WatchStep(LEFT, f"{text}; HELD for the root fix of its cause ({', '.join(again[:NAMED])}): already re-queued "
                               "once with no fix landed, so never re-run again (kb/Work PB5483); the operator is alerted",
                         HOLD_BOUNCE, red=cls)
    if cls in lm.PIPELINE_CLASSES and not requeued:
        return WatchStep(WATCHING, f"{text}; re-queued once by the landing lane, no agent woken", REQUEUE_BOUNCE, red=cls)
    return WatchStep(LEFT, f"{text}{'; the second red of a landing the lane already re-queued' if requeued else ''}: "
                           f"{BOUNCE_FINISHER}", red=cls)


def watch_step(att: dict[str, Any], row_state: str | None, pr: Any, now: dt.datetime) -> WatchStep:
    """THE QUEUE WATCH'S DECISION for the pull request a DONE attempt queued (pure: the self-test drives every arm).
    `row_state`: the branch's survey state (None: not surveyed); `pr`: its open pull request (queue_facts), None
    when none is open.
      the branch's work is on main                   the watch ends (MERGED)
      in the queue                                   IN_QUEUE, and read again on every tick: it can leave the queue
                                                       without merging and without a failed run (a ruleset toggle, a
                                                       dequeue), and then it is a stalled read like any pull request
                                                       out of the queue
      a required check FAILED before the queue, or   the watch ends: BOUNCED, a failed check the enqueue unit's
        it conflicts with main (DIRTY)                 finisher's, a conflict the review lane's conflict finisher's (a
                                                       conflict is the branch's: no re-run or reopen clears it)
      the queue removed it (a merge-group red)       CLASSIFY: watch_queue reads its class
                                                       (`red_facts`, `classify_red`) and decides by `bounce_step`: an
                                                       INFRA or RUNNER red is re-queued once, every other class, and a
                                                       second red of the landing, ends the watch BOUNCED
      the head moved past the attempt's              the watch ends: a new push is a new landing, watched afresh
      any check on the head still running (its job   watching: nothing is late yet. ANY check, not only a required
        too)                                           one: `ci-gate` `needs:` every other job and has no check-run
                                                       until they end, so a long `audits` read as no work running and
                                                       the requeue cancelled it
      not in the queue, the checks' work ended       a STALLED read once QUEUE_GRACE_MIN have passed since that work
        (or no check-run at all) or since the last     ended (the newest check-run's end on the head; a stuck one's JOB
        remedy or the last reading in the queue        time), or since the last remedy or the last reading IN the queue:
                                                       read 1 re-runs the workflow run of the stuck check, else of any
                                                       check (`gh run rerun`; a pull request with no check-run, or one
                                                       the watch saw IN the queue, whose checks passed, goes straight
                                                       to read 2's remedy), read 2 closes, reopens and re-queues the
                                                       pull request
                                                       (enqueue.requeue, which refuses while a run on the head is still
                                                       in progress), read 3 ALERTS the operator and acts no more
      no pull request open, the branch not on main   a stalled read (closed by hand?): it ALERTS at once"""
    w = att.get("watch") or {}
    reads = list(w.get("reads") or [])
    if row_state is None:
        return WatchStep(LEFT, "the branch is no longer surveyed (deleted after landing, or by hand)")
    if row_state == "LANDED":
        return WatchStep(MERGED, "the branch's work is on main")
    if pr is None:
        return WatchStep(ALERTED, f"no pull request is open for the branch and its work is not on main (closed by hand? "
                                  f"pull request #{w.get('pr') or att.get('pr') or '?'})", ALERT, CLOSED)
    end = str(att.get("end_head") or att.get("head") or "")
    if end and pr.head and not (pr.head.startswith(end) or end.startswith(pr.head)):
        return WatchStep(LEFT, f"pull request #{pr.number}'s head moved to {pr.head[:12]}: a new landing")
    if pr.in_queue:
        return WatchStep(IN_QUEUE, f"pull request #{pr.number} is in the merge queue")
    if pr.red or pr.conflicts:
        why = f"{pr.red.name} failed" if pr.red else "it conflicts with main: merge state DIRTY"
        owner = "the review lane's conflict finisher" if pr.conflicts else "the enqueue unit's finisher"
        return WatchStep(LEFT, f"pull request #{pr.number} is BOUNCED ({why}): {owner}")
    if pr.bounced:
        return WatchStep(LEFT, f"pull request #{pr.number} is BOUNCED ({pr.bounced}): its class is read first", CLASSIFY)
    # Running only while its job is SEEN running: a job the jobs API could not read (job_status '') is unknown, and an
    # unknown job must not hold the watch for ever, so its clock falls back to the enqueue, like no check-run at all.
    work = pr.head_runs
    running = [c for c in work if not c.resolved and c.job_status not in ("", "completed")]
    if running:
        return WatchStep(WATCHING, f"pull request #{pr.number}: {', '.join(c.name for c in running)} still running")
    ends = [t for t in (_iso(c.done_at) for c in work) if t]
    if not ends:
        ends += [t for t in (_iso(att.get("ended", "")),) if t]
    ends += [t for t in (_iso(r.get("at", "")) for r in reads) if t]
    # A pull request the watch SAW in the queue and now finds out of it (no failed run, no conflict: the cases above
    # ended) was dequeued: its checks passed, so a re-run of them is no remedy, and the clock starts at the last
    # reading in the queue, so the moment between its merge and the branch reading LANDED is no stall.
    queued = _iso(w.get("queued_at", ""))
    ends += [queued] if queued else []
    since = max(ends) if ends else now
    late = (now - since).total_seconds() / 60
    if late < QUEUE_GRACE_MIN:
        return WatchStep(WATCHING, f"pull request #{pr.number} not in the queue {late:.0f} min after its checks' work "
                                   f"ended (grace {QUEUE_GRACE_MIN} min)")
    stuck = next((c for c in work if c.stuck), None)
    cause = STUCK if stuck else NOT_QUEUED
    unknown = [c.name for c in work if not c.resolved and not c.stuck]
    what = (f"{stuck.name}'s check-run is {stuck.status.lower()} although its job completed at {stuck.job_completed_at}"
            if stuck else
            f"it left the merge queue (in it at {queued:%Y-%m-%dT%H:%M:%SZ}) without merging and without a failed run, "
            f"auto-merge {'on' if pr.auto_merge_at else 'OFF'} ({pr.merge_state or '?'})" if queued else
            f"{', '.join(unknown)} unresolved and its job could not be read, and it is not in the queue "
            f"({pr.merge_state or '?'})" if unknown else
            f"its required checks resolved but it is not in the queue ({pr.merge_state or '?'})")
    n = len(reads) + 1
    if n >= 3:
        return WatchStep(ALERTED, f"stalled read {n}: {what}, after a re-run and a requeue", ALERT, cause)
    run = 0 if queued else next((c.run for c in ([stuck] if stuck else list(work)) if c.run), 0)
    if n == 1 and run:
        return WatchStep(WATCHING, f"stalled read 1: {what}; re-running workflow run {run}", RERUN, cause, run)
    return WatchStep(WATCHING, f"stalled read {n}: {what}; closing, reopening and re-queueing it", REQUEUE, cause)


@dataclasses.dataclass(frozen=True)
class WatchEffects:
    """What a stalled read or a bounce does, and its record (the self-test plants recorders): rerun(repo, run) and
    requeue(repo, pr, head) answer (ok, detail); alert(subject, body, ref); measure(pr, branch, read, cause, act, ok);
    red_facts(attempt, pr) reads a bounce's facts (`red_facts`); measure_red(pr, branch, run, class, why, act, ok, cases)
    records its class, red cases and the cause's note (landing_measure.record_red); open_causes() reads the causes
    already re-queued or held with no fix landed, after releasing each whose note is landed (`open_causes_now`, kb/Work
    PB5483); cause_note(cases) names the open kb/Work note on origin/main that a hold of those cases names (`cause_note`);
    close(repo, pr, comment) closes the pull request of a train that is over with that comment and answers (ok, detail)
    (`close_shelved_trains`, `close_pull_request`)."""
    rerun: Callable[[str, int], tuple[bool, str]]
    requeue: Callable[[str, int, str], tuple[bool, str]]
    alert: Callable[[str, str, str], None]
    measure: Callable[[int, str, int, str, str, bool], None]
    red_facts: Callable[[dict[str, Any], Any], RedFacts]
    measure_red: Callable[[int, str, int, str, str, str, bool, tuple[str, ...], str], None]
    open_causes: Callable[[], dict[str, dict]]
    cause_note: Callable[[tuple[str, ...]], str]
    close: Callable[[str, int, str], tuple[bool, str]]


# ── THE RELEASES OF A HOLD (kb/Work PB5483): no hold outlives its cause's fix ──────────────────────────────
# A hold is released by (a) a merged fix-first landing naming a failed run of the cause (read from the landing records),
# (b) the kb/Work note the hold names reading `status: landed` (or retired) on origin/main, which the lane checks on every
# read of the open causes and records as a release, or (c) the operator: `land_lane.py release-hold <case> --reason ...`.
# So a hold NAMES a note: when the lane first holds a cause it finds the open note on origin/main whose text names the
# failing test (`cause_note`); with none, its alert asks the operator to file one. And a hold older than
# landing_measure.HOLD_ALARM_H hours is alerted again, every HOLD_ALARM_H (`hold_alarms`), so none sits unseen.
TERMINAL_NOTE = re.compile(r"^status:\s*(landed|retired)\s*$", re.M)
HOLD_ALARMS = "hold-alarms.json"     # {case: the last alarm's time}: the age alarm's own memory, in the lane directory


def note_landed(repo: pathlib.Path, note: str) -> bool:
    """Whether kb/Work/<note>.md reads `status: landed` or `retired` on origin/main (False when it cannot be read)."""
    shown = subprocess.run(["git", "show", f"{MAIN}:kb/Work/{note}.md"], cwd=repo, capture_output=True, text=True,
                           encoding="utf-8", errors="replace")
    return shown.returncode == 0 and bool(TERMINAL_NOTE.search(shown.stdout.split("\n---", 1)[0]))


#: Where a note names its defect: its frontmatter `title:` and its `**Sites:**` line, the register's own
#: places for what a note is about. A mention anywhere else (an example, a related note) is no claim on the test.
NOTE_CLAIM = re.compile(r"^(?:title:.*|\*\*Sites?:\*\*.*)$", re.M)


def cause_note(repo: pathlib.Path, cases: tuple[str, ...]) -> str:
    """THE note a hold of `cases` names: the ONE open kb/Work note on origin/main whose title or Sites line
    names one of the failing tests (by `cause_text`); "" when none does or more than one does (ambiguous: the hold
    alert then asks for one, and `name-hold` attaches it)."""
    found: set[str] = set()
    for case in cases:
        name = cause_text(case)
        if len(name) < 6:
            continue
        hits = subprocess.run(["git", "grep", "-l", "-F", name, MAIN, "--", "kb/Work/*.md"], cwd=repo,
                              capture_output=True, text=True, encoding="utf-8", errors="replace")
        for line in hits.stdout.splitlines():
            m = re.search(r"kb/Work/((?:PB|R|A)\d+)\.md$", line)
            if not m:
                continue
            shown = subprocess.run(["git", "show", f"{MAIN}:kb/Work/{m.group(1)}.md"], cwd=repo, capture_output=True,
                                   text=True, encoding="utf-8", errors="replace").stdout
            if any(name in claim for claim in NOTE_CLAIM.findall(shown)) and not note_landed(repo, m.group(1)):
                found.add(m.group(1))
    return next(iter(found)) if len(found) == 1 else ""


def open_causes_now(cdir: pathlib.Path, landed: Callable[[str], bool], say: Say,
                    find: Callable[[tuple[str, ...]], str] = lambda cases: "") -> dict[str, dict]:
    """The open causes (landing_measure.open_causes) after release (b). A HELD cause with no note is resolved again on
    every read (`find`, cause_note), so a note filed after the hold is attached (landing_measure.HOLD_NOTES);
    then a cause whose note `landed(note)` reads landed is released, the release recorded with its reason."""
    import landing_measure as lm  # noqa: PLC0415
    recs, rel_path, notes_path = lm.read_all(cdir / lm.FILE), cdir / lm.RELEASES, cdir / lm.HOLD_NOTES
    causes = lm.open_causes(recs, lm.read_all(rel_path), lm.read_all(notes_path))
    for case, c in list(causes.items()):
        if c["held_at"] and not c["notes"] and (note := find((case,))):
            lm.record_hold_note(notes_path, case, note)
            c["notes"].append(note)
            say(f"land lane: the hold on {case} now names {note}")
        if done := next((n for n in c["notes"] if landed(n)), ""):
            lm.record_release(rel_path, case, lm.NOTE_LANDED, f"{done} reads landed on origin/main")
            say(f"land lane: the hold on {case} is released: its note {done} is landed")
            del causes[case]
    return causes


def hold_alarms(causes: dict[str, dict], last: dict[str, str], now: dt.datetime, hours: int) -> list[str]:
    """The held causes to alert again (pure): held longer than `hours`, and not alerted in the last `hours`."""
    def older(at: str | None) -> bool:
        return at is None or (now - dt.datetime.fromisoformat(at.replace("Z", "+00:00"))).total_seconds() >= hours * 3600
    return sorted(case for case, c in causes.items() if c.get("held_at") and older(c["held_at"]) and older(last.get(case)))


def watch_holds(cdir: pathlib.Path, branches: dict[str, list[dict[str, Any]]], effects: WatchEffects, say: Say,
                now: dt.datetime | None = None) -> None:
    """Every tick (kb/Work PB5483): the age alarm on each hold (`hold_alarms`), and the one alert that a fix-first landing
    (exit 17, DONE) was NOT jumped."""
    import landing_measure as lm  # noqa: PLC0415
    now = now or now_utc()
    for branch, atts in branches.items():
        a = atts[-1] if atts else {}
        if finished(a) and a.get("rc") == EXIT_NOT_JUMPED and not a.get("jump_alerted"):
            effects.alert(f"Fix first NOT jumped: {branch}",
                          f"`enqueue.py land {branch} --fix-first` was refused the jump to the front of the merge queue "
                          "(its log names why); the pull request is queued at the BACK. Run the same command again once "
                          "its pull-request check has passed: it dequeues and jumps (kb/Work PB5483).", str(a.get("log")))
            update(a, {"jump_alerted": now.isoformat(timespec="seconds")})
    causes = effects.open_causes()
    path = lane_dir(cdir) / HOLD_ALARMS
    last = coord.read_json(path, {}) or {}
    due = hold_alarms(causes, last, now, lm.HOLD_ALARM_H)
    for case in due:
        c = causes[case]
        effects.alert(f"A hold older than {lm.HOLD_ALARM_H} h: {case}",
                      f"The landing lane has held {case} since {c['held_at']} (kb/Work PB5483): no fix has released it. "
                      + (f"Its note {', '.join(c['notes'])} is not landed on origin/main. " if c["notes"] else
                         "It names no kb/Work note: file one for the failing test. ")
                      + f"If its fix is on main, `python scripts/orchestrator/land_lane.py release-hold \"{case}\" "
                        "--reason \"<the fix>\"`.", str(path))
        last[case] = now.isoformat(timespec="seconds")
    if due:
        coord.write_json(path, last)


def release_hold(cdir: pathlib.Path, case: str, reason: str, say: Say = print) -> int:
    """The operator's release (c): refused (exit 2) for a cause that is not open, so a typo releases nothing."""
    import landing_measure as lm  # noqa: PLC0415
    causes = lm.open_causes(lm.read_all(cdir / lm.FILE), lm.read_all(cdir / lm.RELEASES), lm.read_all(cdir / lm.HOLD_NOTES))
    if case not in causes:
        say(f"land lane: {case!r} is not held or re-queued-and-open; open causes: {', '.join(sorted(causes)) or 'none'}")
        return 2
    lm.record_release(cdir / lm.RELEASES, case, lm.OPERATOR, reason)
    say(f"land lane: the hold on {case} is released ({reason})")
    return 0


def name_hold(cdir: pathlib.Path, case: str, note: str, say: Say = print) -> int:
    """The operator attaches the note of an open cause (a hold gains its note later, and that note's landing
    then releases it). Refused (exit 2) for a cause that is not open or a note id that is not one."""
    import landing_measure as lm  # noqa: PLC0415
    causes = lm.open_causes(lm.read_all(cdir / lm.FILE), lm.read_all(cdir / lm.RELEASES), lm.read_all(cdir / lm.HOLD_NOTES))
    if case not in causes:
        say(f"land lane: {case!r} is not an open cause; open causes: {', '.join(sorted(causes)) or 'none'}")
        return 2
    try:
        lm.record_hold_note(cdir / lm.HOLD_NOTES, case, note)
    except ValueError as exc:
        say(f"land lane: {exc}")
        return 2
    say(f"land lane: the hold on {case} now names {note}; it is released when {note} lands on main")
    return 0


def real_effects(cdir: pathlib.Path, say: Say, repo: pathlib.Path = coord.REPO) -> WatchEffects:
    import enqueue  # noqa: PLC0415  (the only file that queues a pull request: landing_rules.py)
    import landing_measure  # noqa: PLC0415
    import ruleset  # noqa: PLC0415

    def measure(pr: int, branch: str, read: int, cause: str, act: str, ok: bool) -> None:
        try:
            landing_measure.record_stall(cdir / landing_measure.FILE, pr, branch, read, cause, act, ok)
        except (OSError, ValueError) as exc:   # the record is the instrument's, never the watch's stop; it is said
            say(f"land lane: PR #{pr}: the stall was NOT recorded in {landing_measure.FILE} ({exc})")

    def measure_red(pr: int, branch: str, run: int, cls: str, why: str, act: str, ok: bool,
                    cases: tuple[str, ...], cause: str) -> None:
        try:
            landing_measure.record_red(cdir / landing_measure.FILE, pr, branch, run, cls, why, act, ok, cases=cases,
                                       cause=cause)
        except (OSError, ValueError) as exc:   # the record is the instrument's, never the watch's stop; it is said
            say(f"land lane: PR #{pr}: the red's class was NOT recorded in {landing_measure.FILE} ({exc})")
    return WatchEffects(
        rerun=lambda repo, run: enqueue.rerun_check(repo, run, gh=ruleset.real_gh),
        requeue=lambda repo, pr, head: enqueue.requeue(repo, pr, head, gh=ruleset.real_gh, state=enqueue.queue_state),
        alert=lambda subject, body, ref: notify_account(cdir, subject, body, ref, say, kind="question",
                                                       owner_lane=owner.mine(cdir)),
        measure=measure, red_facts=red_facts, measure_red=measure_red,
        open_causes=lambda: open_causes_now(cdir, lambda note: note_landed(repo, note), say,
                                            lambda cases: cause_note(repo, cases)),
        cause_note=lambda cases: cause_note(repo, cases),
        close=lambda name, number, comment: close_pull_request(name, number, comment, gh=ruleset.real_gh))


def watch_text(att: dict[str, Any]) -> str:
    """The queue watch on this attempt, in one clause (status, the survey's NOT QUEUED row)."""
    w = att.get("watch")
    if not w:
        return "the landing lane's queue watch has not read it yet (it reads on every tick)"
    reads = "; ".join(f"read {r['read']} {r['cause']}: {r['act']} {'done' if r.get('ok') else 'FAILED'} at {r['at']}"
                      for r in w.get("reads") or [])
    state = w.get("state", WATCHING)
    # Its reading is the watch's LAST one: a tick later it may differ, and an ENDED watch reads nothing again, so the
    # text says which, never presenting a stale reading as the current state.
    when = (f" — read at {w['at']}" if w.get("at") else "") + (", and the watch has ENDED: nothing reads it again"
                                                              if state in WATCH_DONE else "")
    return (f"queue watch {state.upper()}"
            + (f" ({w.get('why')})" if w.get("why") else "") + when + (f" [{reads}]" if reads else ""))


def watch_queue(cdir: pathlib.Path, branches: dict[str, list[dict[str, Any]]], rows: list[dict[str, Any]],
                prs: dict[str, Any] | None, effects: WatchEffects, held: str | None, say: Say,
                now: dt.datetime | None = None) -> None:
    """Read each branch's latest attempt that ended ENQUEUED (exit 0) and whose watch has not ended (WATCH_DONE; a
    pull request in the queue is read again on every tick), and act on a stalled read (watch_step).
    Unobserved facts (None) read nothing; a stop (`held`) lets it read but not act, and so does the rule of evidence
    for a branch the survey reads HELD (section 7.5: no rerun, re-queue or alert; a bounce of it is classified and
    recorded, never re-queued: `classify_bounce`)."""
    now = now or now_utc()
    if prs is None:
        if any(finished(a[-1]) and classify(a[-1]) == DONE and (a[-1].get("watch") or {}).get("state") not in WATCH_DONE
               for a in branches.values()):
            say("land lane: queue watch: GitHub's facts were not observed this tick; nothing read")
        return
    import prune_worktrees  # noqa: PLC0415  (scripts/: it imports this module back, lazily)
    # A branch whose work is on main reads LANDED here by its CONTENT, even where the survey's state is not LANDED (a
    # dirty worktree reads DECISION, a merged branch with no commit of its own IN FLIGHT while fresh: prune_worktrees.
    # lifecycle): its pull request is merged, not closed by hand.
    states = {r["name"]: "LANDED" if r.get("content") in prune_worktrees.LANDED_CONTENT else r.get("state")
              for r in rows}
    evidence_held = landing_states.held(rows)   # section 7.5: a held branch is re-queued by nobody
    for branch, atts in branches.items():
        att = atts[-1]
        if not finished(att) or classify(att) != DONE:
            continue
        w = dict(att.get("watch") or {})
        if w.get("state") in WATCH_DONE:
            continue
        pr = prs.get(branch)
        step = watch_step(att, states.get(branch), pr, now)
        if step.act and held:
            say(f"land lane: {branch}: queue watch: {step.why} — NOT acted on: {held}")
            continue
        if step.act == CLASSIFY:
            classify_bounce(att, w, pr, branch, effects, say, now, evidence_held.get(branch))
            continue
        if step.act and (hold := evidence_held.get(branch)):
            say(f"land lane: {branch}: queue watch: {step.why} — NOT acted on: the survey reads it HELD ({hold})")
            continue
        w.update(state=step.state, why=step.why, pr=pr.number if pr else (w.get("pr") or att.get("pr")),
                 at=now.isoformat(timespec="seconds"))
        if step.state == IN_QUEUE:
            w["queued_at"] = w["at"]    # the last reading IN the queue: watch_step's clock for one that then leaves it
        if step.act:
            number = int(w.get("pr") or 0)
            if step.act == RERUN:
                ok, detail = effects.rerun(pr.repo, step.run)
            elif step.act == REQUEUE:
                ok, detail = effects.requeue(pr.repo, pr.number, pr.head)
            else:
                import queue_facts  # noqa: PLC0415
                prior = "; ".join(f"read {r['read']}: {r['act']} {'done' if r.get('ok') else 'FAILED'} ({r.get('detail')})"
                                  for r in w.get("reads") or [])
                effects.alert(f"Landing stalled: PR #{number or '?'} ({branch}) is not in the merge queue",
                              f"{step.why}. {queue_facts.describe(pr) if pr else 'No pull request is open.'} The "
                              f"landing lane's queue watch acts no more (kb/Work PB3527){': ' + prior if prior else ''}. "
                              "Read it on GitHub ("
                              + (f"gh pr view {number} --json mergeStateStatus,statusCheckRollup" if number else
                                 f"gh pr list --head {branch} --state all") + ") and land it or record why not.",
                              att["log"])
                ok, detail = True, "the operator alerted (a mailbox question)"
            read = len(w.get("reads") or []) + 1
            w["reads"] = [*(w.get("reads") or []), {"read": read, "cause": step.cause, "act": step.act, "ok": ok,
                                                    "detail": detail[:240], "at": now.isoformat(timespec="seconds")}]
            if number:
                effects.measure(number, branch, read, step.cause, step.act, ok)
            say(f"land lane: {branch}: queue watch: {step.why} — {step.act} {'done' if ok else 'FAILED'}: {detail}")
        elif w.get("state") != (att.get("watch") or {}).get("state"):
            say(f"land lane: {branch}: queue watch: {step.why}")
        update(att, {"watch": w})


LANDING_JOURNALS = "landing"
BOUNCE_EVENTS = ("bounced", "cleared")


def landing_journal(cdir: pathlib.Path, branch: str) -> pathlib.Path:
    """A branch's landing journal (DESIGN-landing-pipeline.md section 9.2): `<coord>/landing/<branch slug>.jsonl`."""
    return cdir / LANDING_JOURNALS / f"{slug(branch)}.jsonl"


def landing_events(path: pathlib.Path) -> list[dict[str, Any]]:
    """The events of one landing journal; a line that does not parse (a torn last write) is left out."""
    out = []
    for line in path.read_text(encoding="utf-8").splitlines() if path.is_file() else []:
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        if isinstance(ev, dict) and ev.get("event") in BOUNCE_EVENTS:
            out.append(ev)
    return out


def journal_bounces(cdir: pathlib.Path, prs: dict[str, Any] | None, now: dt.datetime, say: Say) -> list[str]:
    """A BOUNCE IS AN EVENT (module doc, step 4): every pull request GitHub reports the merge queue REMOVED at its head
    (`queue_facts.PullRequest.bounced`) is appended once as `bounced` (the pull request, GitHub's removal, the class
    the facts already give: CONFLICT when GitHub cannot merge it, else UNCLASSIFIED until the watch classifies it) to
    its branch's landing journal, watched attempt or not; a branch whose last event is `bounced` and whose pull request
    reads bounced no more (queued again, pushed past, merged or closed) gets `cleared`. An ENSURE over the journal:
    a removal already journaled is never journaled again. Reads only GitHub's facts, so it runs under a stop and in
    OBSERVE. -> the branches newly journaled bounced. Unobserved facts (None) journal nothing."""
    if prs is None:
        return []
    out: list[str] = []
    at = now.isoformat(timespec="seconds")
    for branch, pr in sorted(prs.items()):
        if not pr.bounced:
            continue
        path = landing_journal(cdir, branch)
        evs = landing_events(path)
        if any(e.get("event") == "bounced" and e.get("pr") == pr.number and e.get("removed") == pr.removed for e in evs):
            continue
        cls = "CONFLICT" if pr.conflicts else "UNCLASSIFIED"
        _append(path, {"at": at, "t": now.timestamp(), "event": "bounced", "branch": branch, "pr": pr.number,
                       "head": pr.head, "removed": pr.removed, "class": cls})
        out.append(branch)
        say(f"land lane: {branch}: pull request #{pr.number} was removed from the merge queue ({pr.removed}; {cls}): "
            f"journaled as a bounce")
    jdir = cdir / LANDING_JOURNALS
    for path in sorted(jdir.glob("*.jsonl")) if jdir.is_dir() else []:
        evs = landing_events(path)
        if not evs or evs[-1].get("event") != "bounced":
            continue
        branch = str(evs[-1].get("branch") or "")
        pr = prs.get(branch)
        if pr is None or not pr.bounced:
            _append(path, {"at": at, "t": now.timestamp(), "event": "cleared", "branch": branch, "pr": evs[-1].get("pr"),
                           "why": "no open pull request" if pr is None else "queued again or pushed past its removal"})
    return out


def _append(path: pathlib.Path, ev: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open_shared_text(path) as fh:
        fh.write(json.dumps(ev) + "\n")


def classify_bounce(att: dict[str, Any], w: dict[str, Any], pr: Any, branch: str, effects: WatchEffects, say: Say,
                    now: dt.datetime, hold: str | None) -> None:
    """A merge-group red, classified and acted on (the class section above): its facts read
    (`effects.red_facts`), its class decided (`classify_red`), the watch's step taken (`bounce_step`): an INFRA or
    RUNNER red is re-queued once (`effects.requeue`, enqueue.requeue: a refused or failed re-queue ends the watch
    BOUNCED, the finisher's, never silence), every other ends it BOUNCED with its class. Each red is recorded on the
    watch (`reds`, which `bounce_step` reads to re-queue a landing once) and in landing_measure.py's record, its cases
    (its trx red cases and its red checks) the causes it opens or meets. A branch the survey reads HELD (`hold`: why,
    section 7.5) is never re-queued: its watch ends BOUNCED saying so, and the hold's end decides it."""
    import landing_measure as lm  # noqa: PLC0415  (the record's vocabulary of acts)
    facts = effects.red_facts(att, pr)
    cls, why = classify_red(facts)
    cases = facts.failed | facts.checks
    held = frozenset(effects.open_causes()) if cls in lm.PIPELINE_CLASSES and cases else frozenset()
    step = bounce_step(w, pr, cls, why, cases, held)
    act = {REQUEUE_BOUNCE: "requeue", HOLD_BOUNCE: lm.HOLD_FOR_FIX}.get(step.act, "finisher")   # landing_measure.RED_ACTS
    note = ""
    if step.act == HOLD_BOUNCE:   # a hold NAMES its cause's note, so that note's landing releases it
        note = effects.cause_note(tuple(sorted(cases & held)))
        effects.alert(f"Landing held for a root fix: PR #{pr.number} ({branch}) met a cause already re-run once",
                      f"{step.why}. Re-running it again would only meet it again. "
                      + (f"Its note is {note}: the hold ends when {note} lands on main, " if note else
                         "No open kb/Work note names the failing test in its title or Sites line: FILE ONE (the lane "
                         "attaches it on its next read, or `land_lane.py name-hold <case> <note>`), ")
                      + "or when a root fix lands with `python scripts/orchestrator/enqueue.py land <the fix's branch> "
                      f"--fix-first \"<kb/Work note> run {facts.run}\"`, or by `land_lane.py release-hold <case> --reason "
                      f"...`. Then land {branch} again (`land_lane.py rearm {branch} --why ...`).", att["log"])
    ok, detail = True, ""
    if step.act == REQUEUE_BOUNCE and hold:
        step = WatchStep(LEFT, f"pull request #{pr.number} is BOUNCED ({pr.bounced}) — {cls}: {why}; NOT re-queued: the "
                               f"survey reads it HELD ({hold})", red=cls)
        act = "finisher"
    if step.act == REQUEUE_BOUNCE:
        ok, detail = effects.requeue(pr.repo, pr.number, pr.head)
        if not ok:
            step = WatchStep(LEFT, f"pull request #{pr.number} is BOUNCED ({pr.bounced}) — {cls}: {why}; the lane's "
                                   f"re-queue FAILED ({detail}): {BOUNCE_FINISHER}", red=cls)
    at = now.isoformat(timespec="seconds")
    w.update(state=step.state, why=step.why, pr=pr.number, at=at,
             reds=[*(w.get("reds") or []), {"run": facts.run, "class": cls, "why": why,
                                             "act": {"requeue": REQUEUE_BOUNCE}.get(act, act), "ok": ok,
                                             "removed": pr.removed, "at": at}])
    effects.measure_red(pr.number, branch, facts.run, cls, why, act, ok, tuple(sorted(cases)), note)
    say(f"land lane: {branch}: queue watch: {step.why}" + (f" — requeue done: {detail}" if step.act else ""))
    update(att, {"watch": w})


# ── A TRAIN THAT IS OVER CLOSES ITS PULL REQUEST (DESIGN-landing-pipeline.md section 7.4) ──────────────────────────
# A train whose report is shelved is over: no lane gates, reviews or lands it, and its members ride later trains on
# their own branches. An open pull request into main owns the DEVLOG entry it adds: `enqueue.open_predecessors` reads
# every one as a predecessor that will land, so a branch that carries that entry (or a pending entry of its title beside
# another) ends `enqueue.py land` exit 15 and `predecessor_free` holds it while the pull request is open. A pull request
# that outlives its train therefore holds every later landing of its members' work, so the tick closes it. GitHub's own
# state is the record: a closed pull request is not among the open ones the survey reads, so the close is an ensure.
def close_pull_request(repo: str, number: int, comment: str, *,
                       gh: Callable[[list[str]], tuple[int, str, str]]) -> tuple[bool, str]:
    """Close pull request `number` of `repo` (owner/name) with `comment`: `gh pr close <n> --comment <text> -R <repo>`
    through the lane's gh runner. (ok, what GitHub said). An answer, never an exception, like the queue watch's remedies:
    GitHub that gives no answer (ruleset.Unobserved) or a gh that cannot be started is (False, why), so the tick goes on
    and the next one tries again. gh answers exit 0 for a pull request that is closed already."""
    import ruleset  # noqa: PLC0415  (the gh runner's non-observation)
    try:
        rc, out, err = gh(["pr", "close", str(number), "--comment", comment, "-R", repo])
    except (ruleset.Unobserved, OSError) as exc:
        return False, f"gh pr close #{number}: GitHub gave no answer ({exc})"
    return rc == 0, (out + err).strip() or f"gh pr close #{number}: exit {rc}"


def close_shelved_trains(cdir: pathlib.Path, prs: dict[str, Any] | None, effects: WatchEffects, held: str | None,
                         say: Say, now: dt.datetime | None = None) -> None:
    """THE CLOSE OF A TRAIN THAT IS OVER (the section above; module doc, step 3): each open pull request into main the
    survey read (`prs`) whose head branch is in `train.shelved_branches` is closed through `effects.close`, its comment
    naming the shelved report. One in the merge queue is left and said: the queue's outcome is read on a later tick.
    Unobserved facts (None) close nothing; a stop (`held`) closes nothing and says each one it would close. A close that
    fails is said on every tick and tried again on the next. The tick that acts writes the closes that failed to the
    lane's record (`coord.LAND_UNCLOSED`, removed when none failed), which lane_health.py prints with ⛔; a tick that
    does not act leaves the record as it is."""
    if prs is None:
        return
    import train  # noqa: PLC0415  (it imports the report reader: only the tick needs it)
    shelved = train.shelved_branches(coord.reports_dir(str(cdir)), cdir) if prs else {}
    due = [(branch, pr, shelved[branch]) for branch, pr in sorted(prs.items()) if branch in shelved]
    if held:
        for branch, pr, report in due:
            say(f"land lane: {branch}: pull request #{pr.number} of a train that is over ({report}) — NOT closed: {held}")
        return
    at = (now or now_utc()).isoformat(timespec="seconds")
    failed: dict[str, dict[str, str]] = {}
    for branch, pr, report in due:
        if pr.in_queue:
            say(f"land lane: {branch}: pull request #{pr.number} of a train that is over ({report}) is in the merge "
                "queue: left, and its outcome read on a later tick")
            continue
        ok, detail = effects.close(pr.repo, pr.number,
                                   f"The landing lane closes this pull request: its train is over. The train's report "
                                   f"is shelved ({report}), so no lane gates, reviews or lands `{branch}`, and its "
                                   "members ride later trains on their own branches. An open pull request owns the "
                                   "DEVLOG entry it adds, so it must not outlive its train (DESIGN-landing-pipeline.md "
                                   "section 7.4).")
        if ok:
            say(f"land lane: {branch}: pull request #{pr.number} closed: its train is over ({report})"
                + (f" — {detail}" if detail else ""))
            continue
        failed[str(pr.number)] = {"branch": branch, "report": report, "detail": detail[:240], "at": at}
        say(f"land lane: {branch}: pull request #{pr.number} of a train that is over ({report}) is NOT closed: {detail}; "
            "the next tick tries again")
    path = lane_dir(cdir) / coord.LAND_UNCLOSED
    try:
        if failed:
            coord.write_json(path, failed)
        else:
            path.unlink(missing_ok=True)
    except OSError as exc:   # the record is the health line's, never the tick's stop; it is said
        say(f"land lane: the record of the pull requests not closed ({path}) was NOT written ({exc})")


# ── the tick ───────────────────────────────────────────────────────────────────────────────────────────────────────
def stop_reason(cdir: pathlib.Path) -> str | None:
    """Why no attempt may start now: the loop's STOP, its fleet stop `scratch\\STOP-loop` (the hard context cap and
    STOP), the owner's global stop, or HALT. Never `STOP-UNIT` alone: that is the soft context cap's
    signal to the running UNIT, and a landing is its own process, which adds nothing to the unit's context, so the
    unit's size must not hold finished work."""
    halt = lane_dir(cdir) / coord.LAND_HALT
    return loop_stop(cdir, owner.mine(cdir)) or (f"HALT (a run ended QUEUE NOT ACTIVE; `land_lane.py clear-halt`) ({halt})"
                                                 if halt.exists() else None)


def loop_stop(cdir: pathlib.Path, lane: str) -> str | None:
    """Why no agent of the account lane `lane` may start: a stop ADDRESSED to it (DESIGN-landing-pipeline.md section
    9.4), naming who wrote it. The owner's global stop addresses every lane. The loop's STOP and its fleet stop
    `scratch/STOP-loop` address the lane of the supervisor that runs or last ran the loop (coord.loop_addresses), and
    every lane while no supervisor has recorded its lane. A STOP a person wrote (stop.ps1) stands until a person clears
    it; the fleet stop is the supervisor's own and ends with it (coord.loop_fleet_stop). `stop_reason` is this without
    HALT, which is the landing's alone. THE one reader of the three: the review lane (review_lane.py) starts no reviewer
    or finisher under any of them either, and the landing driver observes a lane under one."""
    if (g := coord.global_stop(str(cdir))).exists():
        return f"the owner's global STOP ({g}), a person's (stop.ps1 -Global): it stands until stop.ps1 -Clear -Global"
    if not coord.loop_addresses(cdir, lane):
        return None
    every = "" if coord.loop_lane(cdir) else "; no supervisor has recorded its lane, so it stops every lane"
    if (s := cdir / "STOP").exists():
        return f"the loop's STOP ({s}), a person's (stop.ps1): it stands until stop.ps1 -Clear{every}"
    if fleet := coord.loop_fleet_stop(cdir):
        return f"the loop's fleet stop {fleet}{every}"
    return None


def reap(cdir: pathlib.Path, atts: list[dict[str, Any]], alive: Callable[[dict[str, Any]], bool], say: Say) -> None:
    for a in atts:
        if finished(a):
            continue
        if alive(a):
            continue
        # Its tip now is its end head: a runner that died after `enqueue.py land` committed (main merged in, the stamp)
        # leaves the branch IN FLIGHT in the survey, and only this record lets the lane retry it. A runner that wrote
        # its rc and then exited is not DIED: the fresh record decides, under the record's lock.
        update(a, lambda fresh: {} if "rc" in fresh else {
            "outcome": "DIED", "ended": now_utc().isoformat(timespec="seconds"),
            "verdict": last_verdict(pathlib.Path(a["log"])), "end_head": tip_of(a.get("worktree"))})
        if a.get("outcome") == "DIED":
            say(f"land lane: {a['branch']}: the runner of attempt {a['id']} is gone with no exit code (DIED; {a['log']})")
    for a in atts:
        if finished(a) and a.get("rc") == EXIT_QUEUE_NOT_ACTIVE and not a.get("halted"):
            halt = lane_dir(cdir) / coord.LAND_HALT
            if not halt.exists():
                halt.write_text(f"{now_utc().isoformat(timespec='seconds')} {a['branch']} attempt {a['id']}: "
                                f"{a.get('verdict')}\n", encoding="utf-8", newline="\n")
                say(f"land lane: HALTED — {a['branch']} ended QUEUE NOT ACTIVE; no landing starts until the operator "
                    f"runs `land_lane.py clear-halt` once `ruleset.py check` reports ACTIVE")
                notify_account(cdir, "Landing lane halted: the merge queue is not ACTIVE",
                                f"enqueue.py land {a['branch']} ended QUEUE NOT ACTIVE (exit 8): "
                                f"{a.get('verdict')}. The landing lane starts no landing until the queue is ACTIVE "
                                "(`python scripts/orchestrator/ruleset.py check`) and the operator runs "
                                "`python scripts/orchestrator/land_lane.py clear-halt`.", a["log"], say, owner_lane=owner.mine(cdir))
            update(a, {"halted": True})


def candidates(rows: list[dict[str, Any]], order: list[str], branches: dict[str, list[dict[str, Any]]],
               rearmed: dict[str, dict[str, Any]] | None = None) -> list[dict[str, Any]]:
    """The WAITING TO LAND rows in landing order, then every branch whose last attempt the lane may retry and whose tip
    is still that attempt's end head, unless the queue holds it or it landed, then every branch the enqueue unit
    re-armed at its current tip (a BOUNCED one included: `enqueue.py land` reuses its open pull request and queues it
    again), unless the queue holds it or it landed."""
    named = {r["name"]: r for r in rows}
    out = [named[n] for n in order if n in named and named[n]["state"] == "WAITING TO LAND"]
    seen = {r["name"] for r in out}
    held = landing_states.held(rows)   # section 7.5: a held branch is retried by nobody
    for branch, atts in branches.items():
        r = named.get(branch)
        last = atts[-1]
        if branch in seen or branch in held or r is None or not finished(last) or classify(last) not in RETRYABLE:
            continue
        if r["state"] in ("STOPPED", "BOUNCED", *QUEUE_OWNED, *owner.FOREIGN_STATES) \
                or r["tip"] != last.get("end_head") or not r["worktree"]:
            continue
        out.append(r)
        seen.add(branch)
    for branch, rec in (rearmed or {}).items():
        if branch not in seen and not rearm_hold(rec, named.get(branch)):
            out.append(named[branch])
    return out


def launch(cdir: pathlib.Path, repo: pathlib.Path, row: dict[str, Any], why: str,
           start: Callable[[list[str], pathlib.Path], int], argv: list[str] | None = None) -> dict[str, Any]:
    """Start one attempt. Only `tick` calls it, under the tick lock, so the attempt's NUMBER (one past every attempt
    recorded; `attempt_order`) is taken by one process at a time and names one attempt."""
    now = now_utc()
    d = lane_dir(cdir) / ATTEMPTS
    d.mkdir(parents=True, exist_ok=True)
    n = max((attempt_order(p)[0] for p in d.glob("*.json")), default=0) + 1
    aid = f"{n:06d}-{now:%Y%m%dT%H%M%SZ}-{slug(row['name'])}"
    path = d / f"{aid}.json"
    log = cdir / "logs" / f"land-lane-{aid}.log"
    rec = {"id": aid, "branch": row["name"], "head": row["tip"], "worktree": row["worktree"], "why": why,
           "argv": argv or [sys.executable, str(HERE / "enqueue.py"), "land", row["name"], "--worktree", row["worktree"]],
           "linux_first": argv is None,   # the lane's own landing, never a planted command
           "cwd": str(repo), "log": str(log), "started": now.isoformat(timespec="seconds"), "pid": None,
           "collected": False}
    coord.write_json(path, rec)   # a new record: no other writer knows its path yet
    rec["_path"] = str(path)
    pid = start([sys.executable, str(pathlib.Path(__file__).resolve()), "run", str(path)], log)
    rearm_path(cdir, row["name"]).unlink(missing_ok=True)   # a re-arm buys ONE attempt: this one
    # The runner may already have finished (a fast refusal) and written its outcome: `update` keeps it, adding the pid.
    return update(rec, {"pid": pid})


# ── THE LINUX WAIT (module doc) ────────────────────────────────────────────────────────────────────────────────────
@dataclasses.dataclass
class LinuxQuestion:
    """THE LINUX WAIT'S QUESTION, asked at most once a tick and never when no landing waits on it (module doc, THE
    LINUX WAIT). `waiting` are the tick's candidates whose wait is EXIT_LINUX_WAIT (`waits_at`), `asked_before` the
    wait record's last asking in each one's worktree, `ask` the tick's wait_free. The first of them `decide` asks
    about asks it, in the worktree of the waiting branch asked longest ago (one never asked first, then landing order),
    so a refusal of one tree's own (another run of that tree, a toolchain.env of its own) holds no other branch for
    good; every other one this tick reads that answer (`answer`, asked in `asked`'s worktree). An answer that is a NOT
    RUN the BRANCH carries (gate_verdict.NOT_RUN_CAUSES: that tree's own tool refused) says nothing of the host: it
    frees the asked branch alone, whose runner reads that answer as it reads its own (`linux_first`: a NOT RUN
    [arguments] predicts nothing of the run, which it makes; any other is the landing's to refuse), and the others
    wait for the next tick's question (`carried`)."""
    waiting: list[dict[str, Any]]
    asked_before: dict[str, str]
    ask: Callable[[int | None, str], tuple[bool, str]]
    answer: tuple[bool, str] | None = None
    asked: str | None = None

    @property
    def carried(self) -> bool:
        """The answer is a NOT RUN the asked branch carries: no answer of the host's."""
        import linux_gate_record  # noqa: PLC0415  (scripts/: the tool's lines)
        said = linux_gate_record.verdict_of(self.answer[1]) if self.answer and not self.answer[0] else None
        return said is not None and said.branch_carried

    def __call__(self, row: dict[str, Any]) -> tuple[bool, str]:
        if self.answer is None:
            self.waiting = self.waiting or [row]
            order = {r["name"]: n for n, r in enumerate(self.waiting)}
            first = min(self.waiting, key=lambda r: (str(self.asked_before.get(r["name"], "")), order[r["name"]]))
            self.asked = first["name"]
            self.answer = self.ask(EXIT_LINUX_WAIT, first["worktree"])
        if not self.carried:
            return self.answer
        if row["name"] == self.asked:
            return True, f"the question's answer is the branch's own ({self.answer[1]}): its runner reads it (linux_first)"
        return False, (f"not asked this tick: the question asked in {self.asked}'s worktree answered with that branch's "
                       "own refusal")


def linux_wait_record(cdir: pathlib.Path) -> dict[str, Any]:
    """THE LINUX WAIT'S RECORD (module doc), {} when there is none, or none that can be read (the tick's next answer
    of no writes it whole again)."""
    try:
        rec = coord.read_json(lane_dir(cdir) / coord.LAND_LINUX_WAIT, {})
    except ValueError:
        return {}
    return rec if isinstance(rec, dict) else {}


def step_linux_wait(cdir: pathlib.Path, question: LinuxQuestion, now: dt.datetime, say: Say) -> None:
    """THE LINUX WAIT'S RECORD AND ITS ONE NOTICE (module doc), once the tick has decided every candidate. An answer of
    no writes the record (the tool's answer, since when the host has answered no, the landings that wait, and when each
    one's worktree was asked), and its first writing tells the account, once, through the mailbox (`told`; a mailbox
    that cannot be written is tried again at the next answer of no). READY, or no landing waiting, removes it: the next
    outage is told again. An answer the asked branch carries (`LinuxQuestion.carried`) leaves it as it is."""
    import linux_gate_record  # noqa: PLC0415  (scripts/: the question's own words)
    path = lane_dir(cdir) / coord.LAND_LINUX_WAIT
    if question.carried:
        return   # no answer of the host's: the record stands as the last one left it
    if question.answer is None or question.answer[0]:
        if path.exists():
            path.unlink(missing_ok=True)
            say("land lane: the Linux wait is over: " + (
                f"the tool's question answers READY in {question.asked}'s worktree, so the waiting landings start"
                if question.answer else "no landing waits for the Linux host"))
        return
    old = linux_wait_record(cdir)
    at = now.isoformat(timespec="seconds")
    cause = question.answer[1]
    rec = {"cause": cause, "since": old.get("since") or at, "at": at,
           "waiting": [r["name"] for r in question.waiting], "asked_last": question.asked,
           "asked": {**(old.get("asked") or {}), question.asked: at}, "told": old.get("told")}
    coord.write_json(path, rec)
    if rec["told"]:
        return
    told = linux_gate_record.words(cause)
    if notify_account(cdir, "Landing lane: landings wait for the Linux host",
                      f"{len(rec['waiting'])} landing(s) wait for the Linux host ({', '.join(rec['waiting'])}): the "
                      f"tool's question (`{linux_gate_record.QUESTION}`, asked in {question.asked}'s worktree) answers: "
                      f"{told}. Nothing landed and nothing is red. The landing lane asks again at most once a tick and "
                      "lands each one again by itself once it answers READY: no re-arm is needed. The host's tools: "
                      "`python scripts/toolchain.py linux-host`.", str(path), say, owner_lane=owner.mine(cdir)):
        coord.write_json(path, {**rec, "told": at})
        say(f"land lane: {len(rec['waiting'])} landing(s) wait for the Linux host ({told}); the account is told once")


def take_tick_lock(path: pathlib.Path, label: str, lane: str, say: Say, *, clock: Callable[[], float] = time.monotonic,
                   sleep: Callable[[float], None] = time.sleep) -> ExclusiveLock | None:
    """THE TICK LOCK'S WAIT (DESIGN-landing-pipeline.md section 9.3): the one take of every lane's tick lock, the landing
    lane's and the review lane's. The lock at once; or, held by another tick, the lock after waiting for its holder up
    to TICK_LOCK_WAIT_S, the wait said with the holder; None only when the wait runs out, said with how long it waited
    and who held the lock: that tick does nothing. `clock` and `sleep` time the wait (a self-test plants both)."""
    lock = ExclusiveLock.try_take(path, label)
    if lock is not None:
        return lock
    holder = ExclusiveLock.holder(path) or "(no label)"
    start = clock()
    lock = ExclusiveLock.take(path, label, TICK_LOCK_WAIT_S, poll_s=TICK_LOCK_POLL_S, clock=clock, sleep=sleep)
    waited = clock() - start
    if lock is None:
        say(f"{lane}: a tick is already running ({ExclusiveLock.holder(path) or holder}); waited {waited:.0f} s, past the "
            f"{TICK_LOCK_WAIT_S:.0f} s bound: nothing done")
        return None
    say(f"{lane}: waited {waited:.0f} s for the tick lock ({holder})")
    return lock


def tick(cdir: pathlib.Path, repo: pathlib.Path, *,
         survey: Callable[[pathlib.Path, pathlib.Path], tuple[list, list[str], dict | None]] = survey_rows,
         start: Callable[[list[str], pathlib.Path], int] = spawn_detached,
         alive: Callable[[dict[str, Any]], bool] = runner_alive,
         wait_free: Callable[[int | None, str], tuple[bool, str]] = wait_free,
         argv_for: Callable[[dict[str, Any]], list[str] | None] = lambda row: None,
         effects: WatchEffects | None = None, now: dt.datetime | None = None, say: Say = print,
         trains: Callable[[pathlib.Path, pathlib.Path, Say], None] | None = None,
         jobs_step: Callable[[pathlib.Path, pathlib.Path, list[dict[str, Any]], Say], None] | None = None,
         observe: str | None = None,
         observer: Callable[[pathlib.Path, pathlib.Path, str, Say], None] | None = None,
         clock: Callable[[], float] = time.monotonic, sleep: Callable[[float], None] = time.sleep) -> int:
    """THE TICK (module doc). `trains(cdir, repo, say)` is the train lane's step(`train_lane.real_step`
    unless a self-test plants one), run after the stops and before the landings are decided; `jobs_step(cdir, repo,
    rows, say)` the jobs step (`jobs.real_step`, step 5). `observe` is why the landing driver observes (section 9.2): the
    tick then starts nothing, as under a stop, and runs `observer(cdir, repo, why, say)`, the train lane's observing half
    (`train_lane.real_observe` unless a self-test plants one). `clock` and `sleep` time the tick lock's wait
    (`take_tick_lock`)."""
    d = lane_dir(cdir)
    d.mkdir(parents=True, exist_ok=True)
    lock = take_tick_lock(d / TICK_LOCK, f"land_lane.py tick (pid {os.getpid()}, {now_utc():%Y-%m-%d %H:%M:%S}Z)",
                          "land lane", say, clock=clock, sleep=sleep)
    if lock is None:
        return 0
    with lock:
        unreadable: list[str] = []
        atts = attempts(cdir, unreadable)
        for p in unreadable:
            say(f"land lane: {p} is not an attempt record; left out (its branch may be landed again): inspect it")
        reap(cdir, atts, alive, say)
        try:
            rows, order, prs = survey(repo, cdir)
        except (LaneError, OSError, subprocess.SubprocessError) as exc:
            say(f"land lane: no survey, nothing launched: {exc}")
            return 1
        coord.write_json(survey_path(cdir), {"at": now_utc().isoformat(timespec="seconds"), "rows": rows, "landing_order": order})
        branches = by_branch(atts)
        why = stop_reason(cdir) or (f"the landing driver observes ({observe})" if observe else None)
        journal_bounces(cdir, prs, now or now_utc(), say)   # a bounce is an event, whatever the mode (step 4)
        # THE QUEUE WATCH, on the facts this survey read: under a stop it reads, and acts on nothing.
        effects = effects or real_effects(cdir, say, repo)
        watch_queue(cdir, branches, rows, prs, effects, why, say, now)
        watch_holds(cdir, branches, effects, say, now)   # the hold's age alarm and a refused jump's alert (kb/Work PB5483)
        close_shelved_trains(cdir, prs, effects, why, say, now)   # a train that is over closes its pull request (7.4)
        step_held(cdir, rows, say, act=not why)   # recorded in every mode, so a hold outlasts its winner's row
        if why:
            observe_trains(cdir, repo, why, observer, say)
            say(f"land lane: {why}: no landing starts (a running one finishes)")
            return 0
        step_trains(cdir, repo, trains, say)
        step_jobs(cdir, repo, rows, jobs_step, say)
        for line in owner.passed_over(rows, LANDS, "land lane"):
            say(line)
        pending = drop_stale_rearms(cdir, rows, say)
        cands = candidates(rows, order, branches, pending)
        linux = LinuxQuestion([r for r in cands if r["worktree"] and waits_at(
            r["tip"], branches.get(r["name"], []), pending.get(r["name"])) == EXIT_LINUX_WAIT],
            linux_wait_record(cdir).get("asked") or {}, wait_free)

        def free_now(r: dict[str, Any]) -> tuple[bool, str]:
            if not r["worktree"]:
                return False, "no worktree"
            rc = waits_at(r["tip"], branches.get(r["name"], []), pending.get(r["name"]))
            return linux(r) if rc == EXIT_LINUX_WAIT else wait_free(rc, r["worktree"])

        failed = 0
        for row in cands:
            dec = decide(row["tip"], branches.get(row["name"], []), lambda r=row: free_now(r), pending.get(row["name"]))
            if not dec.launch:
                if branches.get(row["name"]) and classify(branches[row["name"]][-1]) == FREE \
                        and finished(branches[row["name"]][-1]):
                    say(f"land lane: {row['name']}: {dec.why}")   # why a retry-when-free exit still waits, every tick
                continue
            if not row["worktree"]:
                say(f"land lane: {row['name']}: WAITING TO LAND with no worktree; not launched (enqueue.py needs one)")
                continue
            try:
                rec = launch(cdir, repo, row, dec.why, start, argv_for(row))
            except OSError as exc:
                failed += 1
                say(f"land lane: {row['name']}: the runner did not start ({exc})")
                continue
            branches.setdefault(row["name"], []).append(rec)
            say(f"land lane: {row['name']} @{row['tip'][:12]}: enqueue.py land started ({dec.why}; pid {rec['pid']}, "
                f"{rec['log']})")
        step_linux_wait(cdir, linux, now or now_utc(), say)
        return 1 if failed else 0


def step_trains(cdir: pathlib.Path, repo: pathlib.Path, trains: Callable[[pathlib.Path, pathlib.Path, Say], None] | None,
                say: Say) -> None:
    """THE TRAIN LANE'S STEP(train_lane.py): every tick plans, builds, gates, releases, records and
    attributes the trains READY branches wait for, so a landing refused exit 18 (TRAIN WAITING) is waiting on work the loop
    runs. Before the landings: a branch a train took this tick is not waited on. Never fatal, like the tick: the train
    lane journals its own faults (train_lane.step's guard); anything that still escapes it but KeyboardInterrupt, a
    SystemExit included, is said with its cause and the landings go on (DESIGN-landing-pipeline.md section 7.3)."""
    if trains is None:
        import train_lane  # noqa: PLC0415  (it imports train, which imports enqueue: only the tick needs it)
        trains = train_lane.real_step
    try:
        trains(cdir, repo, say)
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (the lane's contract: a failed step is said, never the tick's end)
        say(f"train lane: the step failed ({type(exc).__name__}: {exc}); the landings go on")


def observe_trains(cdir: pathlib.Path, repo: pathlib.Path, why: str,
                   observer: Callable[[pathlib.Path, pathlib.Path, str, Say], None] | None, say: Say) -> None:
    """THE TRAIN LANE'S OBSERVING HALF (train_lane.observe, DESIGN-landing-pipeline.md section 9.2): a tick under a stop
    or OBSERVE holds the open train for `why` and reads its gate or probe back, so one that ended is journaled by this
    tick, not by the first acting one; it starts nothing. Never fatal, like `step_trains`."""
    if observer is None:
        import train_lane  # noqa: PLC0415  (it imports train, which imports enqueue: only the tick needs it)
        observer = train_lane.real_observe
    try:
        observer(cdir, repo, why, say)
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (the lane's contract: a failed read is said, never the tick's end)
        say(f"train lane: the observing read failed ({type(exc).__name__}: {exc}); nothing started")


def step_jobs(cdir: pathlib.Path, repo: pathlib.Path, rows: list[dict[str, Any]],
              jobs_step: Callable[[pathlib.Path, pathlib.Path, list[dict[str, Any]], Say], None] | None, say: Say) -> None:
    """THE JOBS STEP (step 5, DESIGN-landing-pipeline.md section 8): dead jobs resumed or parked, and every tip past its
    report's head closed by the lane (`jobs.real_step`). Never fatal, like the train step: a failure is said with its
    cause and the landings go on."""
    if jobs_step is None:
        import jobs  # noqa: PLC0415  (it imports enqueue and train_lane lazily: only the tick needs it)
        jobs_step = jobs.real_step
    try:
        jobs_step(cdir, repo, rows, say)
    except KeyboardInterrupt:
        raise
    except BaseException as exc:  # noqa: BLE001  (the lane's contract: a failed step is said, never the tick's end)
        say(f"jobs: the step failed ({type(exc).__name__}: {exc}); the landings go on")


# ── the held loser (DESIGN-landing-pipeline.md section 7.5) ──────────────────────────────────────────────────────────
def held_records(cdir: pathlib.Path, unreadable: list[str] | None = None) -> dict[str, dict[str, Any]]:
    """{branch: this lane's record of its hold, its file as `_path`} (`step_held` writes them, either account's): what
    prune_worktrees.hold_rows keeps HELD while it stands. A file that is no record is left out, and named in
    `unreadable`."""
    out: dict[str, dict[str, Any]] = {}
    for p in sorted((lane_dir(cdir) / HELD).glob("*.json")):
        try:
            rec = coord.read_json(p, None)
        except ValueError:
            rec = None
        if isinstance(rec, dict) and all(isinstance(rec.get(k), str) for k in ("branch", "winner", "note")):
            out[rec["branch"]] = {**rec, "_path": str(p)}
        elif unreadable is not None:
            unreadable.append(str(p))
    return out


def abandon_record_of(cdir: pathlib.Path, branch: str) -> pathlib.Path | None:
    """This lane's abandon record of `branch` (`abandon` writes it), or None: the file of the branch's slug, whose first
    line names that branch (landing_states.abandons), so two branches of one slug never read each other's record."""
    p = lane_dir(cdir) / ABANDONED / f"{slug(branch)}.md"
    try:
        text = p.read_text(encoding="utf-8", errors="replace")
    except FileNotFoundError:
        return None
    return p if landing_states.abandons(text, branch) else None


def hold_abandon_note(cdir: pathlib.Path, branch: str) -> str | None:
    """The hold's note of this lane's abandon record of `branch` when the lane wrote it for a hold whose winner landed
    (landing_states.hold_abandon_note), else None: the survey asks it whether the branch still carries that note
    (prune_worktrees.hold_rows)."""
    p = abandon_record_of(cdir, branch)
    return None if p is None else landing_states.hold_abandon_note(p.read_text(encoding="utf-8", errors="replace"),
                                                                   branch)


def evidence_of(row: dict[str, Any]) -> landing_states.Evidence | None:
    """The Evidence the survey recorded on a row (`row_dicts`), or None when no other live branch carries its notes."""
    ev = row.get("evidence")
    return landing_states.Evidence(**ev) if isinstance(ev, dict) else None


def abandon(cdir: pathlib.Path, branch: str, why: str, rows: list[dict[str, Any]], *, by: str,
            owner_words: str | None = None, together: frozenset[str] = frozenset(),
            evidence_rows: list[str] | None = None) -> str | None:
    """THE ONE WRITER OF AN ABANDON RECORD (DESIGN-landing-pipeline.md section 7.5), the lane's (`step_held`) and the
    `decide` unit's (`land_lane.py abandon`): `<coord>/land-lane/abandoned/<branch>.md`. It asks the rule of evidence
    first, over the survey's `rows`: a branch `prefer` ranks above a live branch carrying one of its notes (not LANDED,
    not abandoned, not one of `together`, the branches abandoned with it because the branch holding them landed) is
    refused, unless the owner's words are passed. Another account's branch is refused: each account abandons its own.
    `evidence_rows`: the rows the record carries (a hold's two; by default the branch's and each live carrier's).
    -> the refusal, or None once the record is written."""
    row = next((r for r in rows if r.get("name") == branch), None)
    if row is None:
        return f"{branch} is in no row of the landing lane's survey"
    if row.get("foreign"):
        return f"{branch} reads {row.get('state')} ({row.get('why')}): its own account abandons it"
    notes = set(row.get("carries") or ())
    live = [e for x in rows if x.get("name") != branch and x.get("name") not in together
            and notes & set(x.get("carries") or ()) and x.get("state") != "LANDED" and not x.get("abandoned")
            and (e := evidence_of(x)) is not None]
    mine = evidence_of(row)
    if mine is not None and (refusal := landing_states.abandon_refusal(mine, live, owner_words)):
        return refusal
    said = why + (f" (the owner's words: {owner_words})" if owner_words else "")
    shown = evidence_rows if evidence_rows is not None else [e.row() for e in ([mine] if mine else []) + live]
    (lane_dir(cdir) / ABANDONED).mkdir(parents=True, exist_ok=True)
    sharedfile.replace_text(lane_dir(cdir) / ABANDONED / f"{slug(branch)}.md",
                            landing_states.abandon_text(branch, by, said, shown))
    return None


def step_held(cdir: pathlib.Path, rows: list[dict[str, Any]], say: Say, act: bool) -> None:
    """THE HELD BRANCHES' STEP (section 7.5), this account's, never fatal: each row the survey reads HELD
    (prune_worktrees.hold_rows) is recorded under `held/`, so its hold stands until the fate of the branch holding it
    is read, whatever the order says later; a record whose branch reads HELD no more is dropped (its winner was parked,
    abandoned or is gone with the note open, or the branch carries the hold's note no more: it goes on), but one an
    agent or the queue has (UNHELD, or a job that has it: the row's `job`) is kept. With `act`
    (no stop, not OBSERVE) every branch whose winner landed (its hold's step ABANDON) is abandoned through `abandon`,
    together with the others that winner held, its record carrying both evidence rows as the hold recorded them and the
    branch's evidence read at the abandon; and every abandon record of this lane's for a hold whose note its branch
    carries no more (the row's `abandon_unsupported`, prune_worktrees.hold_rows) is withdrawn, said."""
    try:
        mine = owner.mine(cdir)
        d = lane_dir(cdir) / HELD
        d.mkdir(parents=True, exist_ok=True)
        recorded = {b: r for b, r in held_records(cdir).items() if r.get("account") == mine}

        def path_of(b: str) -> pathlib.Path:
            return pathlib.Path(recorded[b]["_path"]) if b in recorded else d / f"{slug(b)}.json"
        held = {r["name"]: r for r in rows if r.get("state") == landing_states.HELD and isinstance(r.get("hold"), dict)}
        for b, r in sorted(held.items()):
            h = r["hold"]
            if recorded.get(b, {}).get("winner") != h["winner"]:
                coord.write_json(path_of(b), {"branch": b, "winner": h["winner"], "note": h["note"],
                                              "rows": list(h["rows"]), "account": mine,
                                              "at": now_utc().isoformat(timespec="seconds")})
                say(f"land lane: {b}: HELD by {h['winner']}, which carries {h['note']} with better evidence (section "
                    f"7.5): {h['rows'][0]}; {h['rows'][1]}")
        state = {r.get("name"): r.get("state") for r in rows}
        working = {r.get("name") for r in rows if r.get("job")}
        for b, rec in sorted(recorded.items()):
            if b not in held and state.get(b) not in landing_states.UNHELD and b not in working:
                path_of(b).unlink(missing_ok=True)
                say(f"land lane: {b}: held by {rec['winner']} no more: it reads {state.get(b) or 'no survey row'}")
        landed = [r for r in held.values() if r["hold"]["step"] == landing_states.ABANDON]
        together = frozenset(r["name"] for r in landed)
        for r in landed if act else ():
            h = r["hold"]
            now = evidence_of(r)
            refusal = abandon(cdir, r["name"], landing_states.hold_abandon_why(h["winner"], h["note"]), rows,
                              by=landing_states.HOLD_ABANDONER, together=together,
                              evidence_rows=[*h["rows"], *([f"at the abandon: {now.row()}"] if now else [])])
            if refusal:
                say(f"land lane: {r['name']}: its winner {h['winner']} landed, but it is not abandoned: {refusal}")
                continue
            path_of(r['name']).unlink(missing_ok=True)
            say(f"land lane: {r['name']}: ABANDONED, {h['winner']} landed with {h['note']} "
                f"({ABANDONED}/{slug(r['name'])}.md); `prune_worktrees.py --apply --abandon` removes it")
        for r in rows if act else ():
            if not r.get("abandon_unsupported") or r.get("foreign"):
                continue
            p = abandon_record_of(cdir, r["name"])
            note = hold_abandon_note(cdir, r["name"])
            if p is None or note is None:
                continue
            p.unlink()
            lead = f"its report leads {r['lead']}" if r.get("lead") else "its own commits name it no more"
            say(f"land lane: {r['name']}: the abandon record {ABANDONED}/{p.name} is withdrawn: it ended the branch for "
                f"{note}, which the branch carries no more ({lead}; section 7.5), so the branch goes on")
    except (OSError, ValueError, KeyError) as exc:
        say(f"land lane: the held branches' step failed ({type(exc).__name__}: {exc}); the tick goes on")


def fresh_rows(cdir: pathlib.Path, now: dt.datetime | None = None) -> tuple[list[dict[str, Any]], str]:
    """This lane's survey rows when the survey is fresh (SURVEY_MAX_AGE_MIN), else ([], why): a command that acts on a
    branch as the survey reads it reads the branches as they are (`abandon_command`, `jobs.py decide`)."""
    lane = view(cdir)
    age = lane.survey_age_min(now)
    if age is None or age > SURVEY_MAX_AGE_MIN:
        return [], ("the landing lane's survey is " + ("missing" if age is None else f"{age:.0f} min old")
                    + f" (over {SURVEY_MAX_AGE_MIN}); run again after its tick")
    return lane.rows, ""


def abandon_command(cdir: pathlib.Path, branch: str, why: str, by: str, owner_words: str | None,
                    now: dt.datetime | None = None, say: Say = print) -> int:
    """`abandon <branch>`: the one writer over this lane's survey, which must be fresh (`fresh_rows`): the rule of
    evidence reads the branches as they are. -> 0 written, 1 refused."""
    rows, stale = fresh_rows(cdir, now)
    if stale:
        say(f"land lane: {branch} not abandoned: {stale}")
        return 1
    refusal = abandon(cdir, branch, why, rows, by=by, owner_words=owner_words)
    if refusal:
        say(f"land lane: {branch} not abandoned: {refusal}")
        return 1
    say(f"land lane: {branch} ABANDONED ({lane_dir(cdir) / ABANDONED / (slug(branch) + '.md')}); "
        "`prune_worktrees.py --apply --abandon` removes it")
    return 0


# ── the runner ─────────────────────────────────────────────────────────────────────────────────────────────────────
#: THE LINUX RUN BEFORE A LANDING (`linux_first`). While another Linux run of the tree holds it (the tool's BUSY) the
#: runner asks again every LINUX_BUSY_POLL_S seconds, LINUX_BUSY_TRIES times in all: 30 minutes, three times the
#: 9.5 minutes one run of the asked legs measured on this host.
LINUX_BUSY_POLL_S = 60.0
LINUX_BUSY_TRIES = 30
#: THE LINUX WAIT's outcome (module doc): the host cannot make the run, by the tool's own answer to its question. No
#: landing started; the tick lands the head again once the question answers READY.
LINUX_WAIT = ("LINUX WAIT — {why}: nothing landed and nothing is red; the lane lands this head again by itself once "
              "`{question}` answers READY")
#: The outcome of an attempt whose Linux run began (the question answered READY, or predicted nothing of it) and left
#: neither a record nor a verdict of the branch's: no landing started, and the lane retries it once, as any exit 2.
LINUX_NOT_RUN = ("LINUX NOT RUN — {why}: nothing landed and nothing is red; the lane retries it once at this head, and "
                 "a second is the operator's (the run's own lines stand in this log)")


def linux_first(rec: dict[str, Any], log: IO[bytes], *,
                needs: Callable[[pathlib.Path, str], Any] = linux_tested,
                gate_free: Callable[[str], tuple[bool, str]] = gate_lock_free,
                ask: Callable[[str], tuple[bool, str]] = linux_ready,
                run: Callable[[pathlib.Path, IO[bytes], dict[str, str]], int] | None = None,
                sleep: Callable[[float], None] = time.sleep,
                say: Say = lambda line: print(line, flush=True)) -> tuple[int, str] | None:
    """THE LINUX RUN A LANDING WILL ASK FOR, MADE FIRST (module doc; DESIGN-test-build-ci.md section 3.15) -> None: the
    landing starts, and reads the record itself; else (the exit, the outcome) the attempt ends on, with NO landing.
    `needs(worktree, tip)` is the landing's own question (enqueue.linux_tested). No run is made when the change owes
    none, when its run is recorded GREEN, when a run recorded AT this tip ended RED (a finisher's: the same run of the
    same commit proves nothing new) and while a gate of the worktree runs (`gate_free`: the landing answers GATE BUSY,
    and the lane's retry makes the run): the landing words each of those.
    Otherwise the tool's QUESTION is asked first (`ask(worktree)`, linux_ready): would the run start now? BUSY (another
    run of the tree) is waited for and the landing's question asked again, since that run's record may be the proof; a
    NOT RUN [arguments] predicts nothing of the run (linux_gate_record.no_prediction: the question's own argument is
    the one the run is not given), so the run is made as on READY; any other NOT RUN of a cause the BRANCH carries
    (gate_verdict.NOT_RUN_CAUSES: the tree's own tool) is the branch's, so the landing starts and refuses it, a
    finisher's; any other no (a NOT RUN of an ENVIRONMENT cause, a question that could not be started or answered no
    line of the tool's own, BUSY past LINUX_BUSY_TRIES tries) is the host's, which no finisher fixes: THE LINUX WAIT,
    EXIT_LINUX_WAIT with the tool's answer (LINUX_WAIT), which the tick lands again once the same question answers
    READY.
    Then `run(worktree, log, environment)` makes the run (linux_gate_record.run) in the landing class of the gate
    slots, and the RECORD says what it found, never its exit code: asked again, a GREEN or a RED record of the tip starts
    the landing. A run that left no such record measured nothing: BUSY is waited for as above; a RED the tool could not
    record and a branch-carried NOT RUN (its own NOT RUN [arguments] included) are the branch's (the landing starts); a
    run that could not be started waits as a question that could not; anything else began on a host the question did
    not refuse, so it ends exit 2 (LINUX_NOT_RUN), retried once: a wait that the question answers at once would start it
    again every tick."""
    import gate_verdict  # noqa: PLC0415  (scripts/: the one classification of a NOT RUN's cause)
    import linux_gate_record  # noqa: PLC0415  (scripts/: the record, the tool's lines, the one start of the run)
    run = run or linux_gate_record.run
    wt = pathlib.Path(rec["worktree"])

    def wait(why: str) -> tuple[int, str]:
        return EXIT_LINUX_WAIT, LINUX_WAIT.format(why=why, question=linux_gate_record.QUESTION)

    for _ in range(LINUX_BUSY_TRIES):
        tip = tip_of(rec["worktree"])
        need = needs(wt, tip) if tip else None
        if need is None or need.ok or need.red or not gate_free(rec["worktree"])[0]:
            return None
        ready, answer = ask(rec["worktree"])
        if not ready and linux_gate_record.no_prediction(answer):
            say(f"land lane: {rec['branch']}: the tool's question answered {linux_gate_record.words(answer)}, which "
                "predicts nothing of the run: it is made")
        elif not ready:
            said = linux_gate_record.verdict_of(answer)
            if said == gate_verdict.BUSY_READING:
                sleep(LINUX_BUSY_POLL_S)
                continue
            if said is not None and said.branch_carried:
                return None
            told = one_line(linux_gate_record.words(answer), 300)
            say(f"land lane: {rec['branch']}: the Linux host cannot make the run of {tip[:12]}: {told}")
            return wait(f"the Linux host cannot make the run of {tip[:12]}: {told}")
        say(f"land lane: {rec['branch']}: {need.text}: `{linux_gate_record.COMMAND}` runs before the landing")
        logged = pathlib.Path(rec["log"]).stat().st_size
        try:
            rc = run(wt, log, {**os.environ, CLASS_ENV: LANDING_CLASS})
        except OSError as exc:
            return wait(f"the tool could not be started ({one_line(str(exc), 200)})")
        after = needs(wt, tip)
        if after is None or after.ok or after.red:
            return None
        with open(rec["log"], "rb") as f:
            f.seek(logged)
            line = linux_gate_record.last_line(f.read().decode("utf-8", errors="replace"))
        said = linux_gate_record.verdict_of(line) if line else None
        if said == gate_verdict.BUSY_READING:
            sleep(LINUX_BUSY_POLL_S)
            continue
        if said is not None and (said == gate_verdict.RED_READING or said.branch_carried):
            return None
        told = one_line(linux_gate_record.words(line), 300) if line else "no verdict line"
        return EXIT_STATE, LINUX_NOT_RUN.format(why=f"the run of {tip[:12]} began and left no record (exit {rc}; the "
                                                    f"tool said: {told})")
    return wait(f"another Linux run of the tree was still running after {LINUX_BUSY_TRIES} tries "
                f"{LINUX_BUSY_POLL_S:.0f} s apart")


def run_attempt(path: pathlib.Path) -> int:
    """Run the attempt's argv to completion, its output appended to the attempt's log (handed over explicitly: a
    detached Windows process's own standard handles are not inherited by a child it starts without redirection), then
    record rc, the verdict and the branch's tip after it. The lane's own landing (`linux_first` on the record) is
    preceded by the Linux run it will ask for; when the host cannot make that run (THE LINUX WAIT, EXIT_LINUX_WAIT), or
    the run began and measured nothing (exit 2), the attempt ends there with its verdict line, and no landing starts."""
    rec = coord.read_json(path, None)
    if not isinstance(rec, dict):
        print(f"land lane: {path} is not an attempt record")
        return 2
    with open_shared_log(rec["log"]) as log:
        ended = linux_first(rec, log) if rec.get("linux_first") else None
        if ended is None:
            rc = subprocess.run(rec["argv"], cwd=rec.get("cwd") or None, stdin=subprocess.DEVNULL, stdout=log,
                                stderr=subprocess.STDOUT).returncode
        else:
            rc, outcome_line = ended
            log.write((verdict_line.render(outcome_line, rec["branch"]) + "\n").encode("utf-8"))
            log.flush()
    current = update({**rec, "_path": str(path)},
                     {"rc": rc, "ended": now_utc().isoformat(timespec="seconds"), "end_head": tip_of(rec.get("worktree")),
                      "verdict": last_verdict(pathlib.Path(rec["log"])), "pr": queued_pr(pathlib.Path(rec["log"]))})
    print(f"land lane: attempt {rec['id']} ended exit {rc}: {current['verdict'] or 'no verdict line'}", flush=True)
    if rc == EXIT_CONFLICT:
        # The finisher's brief, written after the outcome is recorded, so a brief that fails leaves the
        # stop as it is: the failure is recorded on the attempt (`brief_error`), and `conflict-brief` computes one.
        try:
            named = write_conflict_brief(path.resolve().parents[2], current)   # <coord>/land-lane/attempts/<id>.json
            update(current, named)
            print(f"land lane: conflict brief {named['brief']} (against origin/main {named['brief_main'][:12]})",
                  flush=True)
        except (OSError, ValueError, KeyError, subprocess.SubprocessError) as e:
            update(current, {"brief_error": f"{type(e).__name__}: {e}"[:300]})
            print(f"land lane: the conflict brief could not be written ({type(e).__name__}: {e})", flush=True)
    return rc


# ── what the enqueue unit and next_unit.py read ────────────────────────────────────────────────────────────────────
ACTION = {STOPPED: "the enqueue unit's: step 4 finisher (a CONFLICT or REFUSAL one, exit 4 or 6, is the review lane's: "
                   "started with the attempt's brief and collected; UNREVIEWED: step 2 reviewer; a repeated exit 2 or 9: "
                   "handoff)",
          DONE: "the lane's queue watch follows its pull request into the merge queue; the enqueue unit's: file its "
                "leads (step 5), complete its landing record (step 6b), then collect it",
          FREE: "the lane retries it at this head once what it waits on is free (exit 12: the worktree's gate lock is free; "
                "exit 13: no landing's lease holds the worktree; exit 15: no open pull request owns a DEVLOG entry the branch "
                "carries; exit 18: no READY branch waits for a train; exit 19, THE LINUX WAIT: the Linux tool's question "
                "answers READY, asked at most once a tick for every landing that waits on it)",
          ONCE: "the lane retries it once at this head",
          HALTED: "HALT: the operator clears it once the merge queue is ACTIVE",
          "running": "being landed"}


@dataclasses.dataclass
class Lane:
    survey_at: dt.datetime | None
    rows: list[dict[str, Any]]
    latest: list[tuple[dict[str, Any], str]]   # each branch's latest attempt and its effective class
    halt: str | None
    unreadable: list[str]                      # attempt and re-arm files that are not records
    rearms: dict[str, dict[str, Any]]          # the enqueue unit's pending re-arms, by branch
    held: dict[str, dict[str, Any]] = dataclasses.field(default_factory=dict)   # the held records (step_held), by branch
    linux_wait: dict[str, Any] = dataclasses.field(default_factory=dict)   # THE LINUX WAIT's record ({} when none)

    def survey_age_min(self, now: dt.datetime | None = None) -> float | None:
        return None if self.survey_at is None else ((now or now_utc()) - self.survey_at).total_seconds() / 60


def view(cdir: pathlib.Path, lane: str | None = None) -> Lane:
    """The landing lane as the account lane `lane` sees it (default owner.mine): its own survey file, and the attempts,
    HALT, re-arms and the Linux wait's record every lane shares."""
    d = lane_dir(cdir)
    try:
        s = coord.read_json(survey_path(cdir, lane), None)
    except ValueError:
        s = None
    at = dt.datetime.fromisoformat(s["at"]) if isinstance(s, dict) and s.get("at") else None
    unreadable: list[str] = []
    latest = [(atts[-1], effective(atts)) for atts in by_branch(attempts(cdir, unreadable)).values()]
    halt = (d / coord.LAND_HALT).read_text(encoding="utf-8").strip() if (d / coord.LAND_HALT).exists() else None
    pending = rearms(cdir, unreadable)
    return Lane(at, (s or {}).get("rows", []) if isinstance(s, dict) else [], latest, halt, unreadable, pending,
                held_records(cdir, unreadable), linux_wait_record(cdir))


@dataclasses.dataclass(frozen=True)
class BounceStop:
    """A BOUNCED row's stop (`bounce_stop`): the ENQUEUED attempt whose queue watch a merge-group red ended, and that red
    as the watch recorded it (`classify_bounce`: run, class, why, act, ok, removed, at)."""
    attempt: dict[str, Any]
    red: dict[str, Any]

    @property
    def held(self) -> bool:
        """The red was HELD for the fix of its cause (`bounce_step`'s HOLD_BOUNCE, recorded as the act
        `landing_measure.HOLD_FOR_FIX`): it waits for that fix on main, the operator's alert, and no finisher answers it."""
        import landing_measure as lm  # noqa: PLC0415  (the record's vocabulary of acts)
        return self.red.get("act") == lm.HOLD_FOR_FIX


def bounce_stop(row: dict[str, Any], atts: list[dict[str, Any]]) -> BounceStop | None:
    """THE BOUNCE STOP of a survey row (DESIGN-landing-pipeline.md section 7.4, the BOUNCED row), or None: the survey reads
    the branch BOUNCED, its pull request is not DIRTY and no conflict with a queued entry is foreseen (both the review
    lane's conflict finisher's), the branch's latest landing attempt ENQUEUED it (exit 0) at the head the branch still
    stands at, and that attempt's queue watch ENDED (`left`) at a merge-group red: the red `classify_bounce` recorded at
    the watch's last reading. That red is one `bounce_step` leaves to a finisher (a class the lane does not re-queue, a
    second red of a landing it re-queued, a removal its re-queue did not clear, too many red cases at once), a re-queue
    that failed, or one HELD for its cause's fix (`BounceStop.held`). The review lane starts the finisher of a stop that
    is not held (review_lane.bounce_cause); a held one is the operator's alert; neither is the enqueue unit's work
    (`agent_work`). A watch that ended at no red (merged, alerted, its head moved, a required check failed before the
    queue took the pull request) or that still reads (a red the lane re-queued) is no stop."""
    last = atts[-1] if atts else None
    if last is None or row.get("state") != "BOUNCED" or row.get("conflicts") or row.get("foreseen") \
            or not finished(last) or classify(last) != DONE or row.get("tip") != last.get("end_head"):
        return None
    w = last.get("watch") or {}
    reds = [r for r in w.get("reds") or [] if isinstance(r, dict)]
    if w.get("state") != LEFT or not reds or not w.get("at") or reds[-1].get("at") != w["at"]:
        return None
    return BounceStop(last, reds[-1])


@dataclasses.dataclass(frozen=True)
class AgentWork:
    reasons: list[str]
    survey_age_min: float | None   # None: the lane has never surveyed


def agent_work(cdir: pathlib.Path, now: dt.datetime | None = None) -> AgentWork:
    """What only the enqueue unit's agents (or its clerk and its records) can do: rows BOUNCED in a survey younger than
    SURVEY_MAX_AGE_MIN that no lane takes (the lane is neither landing it nor re-armed to: its finisher already resolved
    it; not one GitHub bounced as DIRTY or whose conflict with a queued entry the survey foresees, which the REVIEW
    LANE's conflict finisher takes; and no BOUNCE stop, `bounce_stop`: the review lane's bounce finisher takes it, or,
    held for its cause's fix, the operator), STOPPED attempts not yet collected (an exit 4 or 6 the review lane started a
    finisher for is collected by it), and ENQUEUED attempts not yet collected (their leads and landing records: a
    bounce finisher's start collects none). The BOUNCED rows left to the unit are those whose watch ended at no red: a
    required check that FAILED on the head before the queue took it, or a pull request the lane did not queue at that
    head. A row WAITING FOR REVIEW is the review lane's (review_lane.agent_work reports what it could not do). A row the
    survey reads STOPPED is counted through its attempt, never by its state: uncollected, it is the unit's work;
    collected, the unit has already dispatched its owner."""
    lane = view(cdir)
    age = lane.survey_age_min(now)
    reasons = []
    # A BOUNCED row whose red the lane RE-QUEUED is still the lane's while its watch runs: the survey this tick wrote read
    # the bounce before the watch re-queued it. A red the lane leaves to a finisher ends the watch.
    requeued = {a["branch"] for a, c in lane.latest if c == DONE and (a.get("watch") or {}).get("reds")
                and (a.get("watch") or {}).get("state") not in WATCH_DONE}
    landing = {a["branch"] for a, c in lane.latest if c == "running"} | set(lane.rearms) | requeued
    last = {a["branch"]: [a] for a, _ in lane.latest}
    if age is not None and age <= SURVEY_MAX_AGE_MIN:
        names = [r["name"] for r in lane.rows if r.get("state") == "BOUNCED" and r["name"] not in landing
                 and not r.get("conflicts") and not r.get("foreseen") and bounce_stop(r, last.get(r["name"], [])) is None]
        if names:
            reasons.append(f"bounced: {', '.join(names)}")
    stopped = [f"{a['branch']} ({outcome(a)})" for a, c in lane.latest if c == STOPPED and not a.get("collected")]
    queued = [a["branch"] for a, c in lane.latest if c == DONE and not a.get("collected")]
    if stopped:
        reasons.append(f"stopped landings: {', '.join(stopped)}")
    if queued:
        reasons.append(f"landed by the lane, leads and records to complete: {', '.join(queued)}")
    return AgentWork(reasons, age)


def outcome(a: dict[str, Any]) -> str:
    """`exit N`, `DIED` or the running runner's pid: how an attempt stands, in one word."""
    if "rc" in a:
        return f"exit {a['rc']}"
    return "DIED" if a.get("outcome") == "DIED" else f"pid {a.get('pid')}"


def rearm_hold(rec: dict[str, Any], row: dict[str, Any] | None) -> str:
    """Why the next tick does NOT land a pending re-arm, read from the survey's row for the branch, or '' when it does:
    THE re-arm predicate, which `candidates` and the status line (`rearm_effect`) both ask, so the status line cannot
    promise a landing the lane never starts (and its review lead a hand-kept copy dropped the
    worktree arm)."""
    if row is None:
        return "the branch is not in the last survey; the next tick drops the re-arm"
    if why := landing_states.held([row]).get(row["name"]):
        return f"the survey reads it HELD, so the next tick does NOT land it: {why}"
    if row.get("state") in owner.FOREIGN_STATES:
        return (f"the survey reads it {row['state']} (kb/Work PB6759): this account's lane never lands it, so the next "
                f"tick does NOT land it: {row.get('why')}")
    if row.get("tip") != rec.get("head"):
        return (f"the branch moved to {str(row.get('tip'))[:12]}; the next tick drops the re-arm (a new head goes "
                "through review)")
    if not row.get("worktree"):
        return "the survey names no worktree for it, so the next tick does NOT land it (the re-arm waits for one)"
    if row.get("state") == "LANDED":
        return "its work is on main (the survey reads it LANDED): the next tick drops the re-arm, there is nothing to land"
    if row.get("state") == "ENQUEUED":
        return ("the survey reads it ENQUEUED: the merge queue holds its pull request, so the next tick does NOT land "
                "it (the queue watch keeps reading it until it merges, and acts if it leaves the queue unmerged)")
    if row.get("state") == "NOT QUEUED":
        return ("the survey reads it NOT QUEUED: its pull request was handed to the queue, so the next tick does NOT "
                "land it. The queue watch acts on it (a re-run, a requeue, then an alert to the running account); once it "
                "has ALERTED, only the operator does (the branch's status line says the watch's state)")
    return ""


def rearm_effect(rec: dict[str, Any], row: dict[str, Any] | None) -> str:
    """What the next tick does with a pending re-arm (rearm_hold, the one predicate)."""
    return rearm_hold(rec, row) or "the next tick lands it again at this head"


def brief_text(a: dict[str, Any]) -> str:
    """The status line's pointer to a CONFLICT attempt's brief: the command that prints it, and why
    the runner recorded none when it could not write one."""
    cmd = f"conflict brief: `land_lane.py conflict-brief {a['branch']}`"
    return cmd + (f" (the runner wrote none: {a['brief_error']}; the command computes one)" if a.get("brief_error")
                  else "" if a.get("brief") else " (none recorded; the command computes one)")


def status_lines(cdir: pathlib.Path, now: dt.datetime | None = None) -> list[str]:
    lane = view(cdir)
    age = lane.survey_age_min(now)
    n = {c: sum(1 for _, k in lane.latest if k == c) for c in ("running", STOPPED, DONE, FREE, ONCE, HALTED)}
    survey = ("no survey yet: the lane has not ticked" if age is None else
              f"survey {age:.0f} min old" + (f" — STALE (over {SURVEY_MAX_AGE_MIN} min): the lane is not ticking; run "
                                              "`land_lane.py tick`" if age > SURVEY_MAX_AGE_MIN else ""))
    watches = [(a.get("watch") or {}).get("state") for a, k in lane.latest if k == DONE]
    stalled = sum(1 for a, k in lane.latest if k == DONE and (a.get("watch") or {}).get("state") == WATCHING
                  and (a.get("watch") or {}).get("reads"))
    out = [f"=== LAND LANE: {n['running']} running · {n[STOPPED]} stopped · {n[DONE]} enqueued "
           f"({watches.count(IN_QUEUE) + watches.count(MERGED)} in the queue or merged, {stalled} stalled, "
           f"{watches.count(ALERTED)} alerted) · {n[FREE] + n[ONCE]} to retry · {survey}"
           f"{' · HALTED: ' + lane.halt if lane.halt else ''} ==="]
    out += [f"UNREADABLE       {p}: not a lane record (inspect it; its branch may be landed again, or wait)"
            for p in lane.unreadable]
    if w := lane.linux_wait:
        import linux_gate_record  # noqa: PLC0415  (scripts/: the question's own words)
        out.append(f"{'LINUX WAIT':16} {len(w.get('waiting') or [])} landing(s) wait for the Linux host since "
                   f"{w.get('since')}: {linux_gate_record.words(str(w.get('cause')))} (the tool's question, asked in "
                   f"{w.get('asked_last')}'s worktree at {w.get('at')}; each lands again by itself once it answers "
                   f"READY: {', '.join(w.get('waiting') or [])})")
    rows = {r.get("name"): r for r in lane.rows}
    out += [f"{'REARMED':16} {b} @{str(r.get('head'))[:12]}: {r.get('why') or '-'} — {rearm_effect(r, rows.get(b))} "
            f"(re-armed {r.get('at')})" for b, r in sorted(lane.rearms.items())]
    order = {"running": 0, STOPPED: 1, HALTED: 2, FREE: 3, ONCE: 3, DONE: 4}
    for a, cls in sorted(lane.latest, key=lambda t: (order.get(t[1], 9), t[0]["branch"])):
        mark = " [collected]" if a.get("collected") else ""
        watch = f" [{watch_text(a)}]" if cls == DONE else ""
        brief = f" — {brief_text(a)}" if a.get("rc") == EXIT_CONFLICT else ""
        out.append(f"{cls.upper():16} {a['branch']} @{str(a.get('head'))[:12]} {outcome(a)}: {a.get('verdict') or '-'} — "
                   f"{ACTION.get(cls, '')}{mark}{watch}{brief} (attempt {a['id']}; {a['log']})")
    return out


def collect(cdir: pathlib.Path, branches: list[str], say: Say = print) -> int:
    """Mark each named branch's finished attempts handled by the enqueue unit; a running one is never collected."""
    by = by_branch(attempts(cdir))
    missing = 0
    for b in branches:
        done = [a for a in by.get(b, []) if finished(a) and not a.get("collected")]
        if not done:
            say(f"land lane: {b}: no finished, uncollected attempt")
            missing += 1
            continue
        for a in done:
            update(a, {"collected": True})
        say(f"land lane: {b}: {len(done)} attempt(s) collected")
    return 1 if missing else 0


def queued_ids(cdir: pathlib.Path) -> list[str]:
    """The attempts `agent_work` reports as "landed by the lane, leads and records to complete": each branch's latest
    attempt that queued its pull request (DONE) and that no enqueue unit has collected, by attempt id."""
    return [a["id"] for a, c in view(cdir).latest if c == DONE and not a.get("collected")]


def snapshot(cdir: pathlib.Path, out: pathlib.Path) -> int:
    """Write `queued_ids` to `out` (next_unit.py, as it chooses an enqueue unit) and return how many it names."""
    ids = queued_ids(cdir)
    coord.write_json(out, {"queued": ids})
    return len(ids)


def collect_snapshot(cdir: pathlib.Path, snap: pathlib.Path, say: Say = print) -> int:
    """Collect the attempts a snapshot names: next_unit.py runs it when the enqueue unit that started with that
    snapshot ended `done`, because that unit read every one of them (its step 5 files their leads). An attempt the
    snapshot does not name (one queued while the unit ran) stays for the next unit, and one already collected is left
    as it is. Without it a unit that finds nothing to file and so collects nothing leaves the same attempts as agent
    work, and the next choice of unit is that unit again, with nothing for it to do."""
    ids = set(json.loads(snap.read_text(encoding="utf-8")).get("queued", []))
    n = 0
    for a in attempts(cdir):
        if a["id"] in ids and not a.get("collected"):
            update(a, {"collected": True})
            n += 1
    say(f"land lane: {n} of the {len(ids)} attempt(s) the enqueue unit started with collected")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(chr(10))[0])
    ap.add_argument("--coord", help=f"the coordination directory (default ${coord.ENV} or {coord.DEFAULT})")
    sub = ap.add_subparsers(dest="verb")
    t = sub.add_parser("tick", help="reap, survey, start every eligible landing")
    t.add_argument("--repo", type=pathlib.Path, default=coord.REPO, help="the repository (default: this checkout)")
    t.add_argument("--observe", metavar="WHY", help="the landing driver's OBSERVE mode: read and journal, start nothing")
    st = sub.add_parser("status", help="each branch's latest attempt, one line each")
    st.add_argument("--json", action="store_true")
    co = sub.add_parser("collect", help="the enqueue unit handled these branches' finished attempts")
    co.add_argument("branches", nargs="+")
    rr = sub.add_parser("rearm", help="the enqueue unit: land the branch again at its current tip (a stop resolved "
                                      "with no new commit)")
    rr.add_argument("branch")
    rr.add_argument("--why", required=True, help="what resolved the stop (the finisher's or reviewer's finding)")
    sub.add_parser("clear-halt", help="the operator: the merge queue is ACTIVE again; the lane may start landings")
    rh = sub.add_parser("release-hold", help="the operator: release the hold on a cause (a red test case) whose fix is on "
                                             "main (kb/Work PB5483), recorded with the reason")
    rh.add_argument("case")
    rh.add_argument("--reason", required=True, help="what fixed it (the pull request, the note)")
    nh = sub.add_parser("name-hold", help="the operator: attach the kb/Work note of a held cause, so that note's landing "
                                          "releases the hold (kb/Work PB5483)")
    nh.add_argument("case")
    nh.add_argument("note")
    cb = sub.add_parser("conflict-brief", help="the brief a CONFLICT finisher starts from (kb/Work PB3640): the "
                                               "conflicted files, main's commits on them, their notes and reports")
    cb.add_argument("branch")
    ab = sub.add_parser("abandon", help="the one writer of an abandon record (DESIGN-landing-pipeline.md section 7.5), "
                                        "over this lane's survey; refused for a branch the rule of evidence ranks above "
                                        "a live branch carrying its note, unless --owner")
    ab.add_argument("branch")
    ab.add_argument("--why", required=True, help="why it is abandoned (what reached main, what is not worth finishing)")
    ab.add_argument("--by", required=True, help="who abandons it (the `decide` unit, the operator)")
    ab.add_argument("--owner", metavar="WORDS", help="the owner's words, which abandon a branch the rule ranks first")
    ru = sub.add_parser("run", help=argparse.SUPPRESS)
    ru.add_argument("attempt", type=pathlib.Path)
    a = ap.parse_args(argv)
    cdir = coord.coord_dir(a.coord)
    if a.verb == "tick":
        return tick(cdir, a.repo.resolve(), observe=a.observe)
    if a.verb == "status":
        if a.json:
            lane = view(cdir)
            print(json.dumps({"survey_at": lane.survey_at.isoformat() if lane.survey_at else None, "halt": lane.halt,
                              "attempts": [{**{k: v for k, v in at.items() if k != "_path"}, "class": cls}
                                           for at, cls in lane.latest],
                              "rearms": list(lane.rearms.values()), "agent_work": agent_work(cdir).reasons}, indent=1))
        else:
            print("\n".join(status_lines(cdir)))
        return 0
    if a.verb == "collect":
        return collect(cdir, a.branches)
    if a.verb in ("rearm", "clear-halt", "abandon"):
        import lane_health  # noqa: PLC0415  (a lane verb run by hand is journaled: DESIGN-landing-pipeline.md 10)
        lane_health.hand_event(cdir, f"land_lane.py {a.verb}" + (f" {a.branch}" if a.verb != "clear-halt" else ""))
    if a.verb == "abandon":
        return abandon_command(cdir, a.branch, a.why, a.by, a.owner)
    if a.verb == "rearm":
        return rearm(cdir, a.branch, a.why)
    if a.verb == "clear-halt":
        halt = lane_dir(cdir) / coord.LAND_HALT
        if not halt.exists():
            print("land lane: not halted")
            return 0
        print(f"land lane: halt cleared ({halt.read_text(encoding='utf-8').strip()}); the next tick starts landings")
        halt.unlink()
        return 0
    if a.verb == "release-hold":
        return release_hold(cdir, a.case, a.reason)
    if a.verb == "name-hold":
        return name_hold(cdir, a.case, a.note)
    if a.verb == "conflict-brief":
        return show_conflict_brief(cdir, a.branch)
    if a.verb == "run":
        return run_attempt(a.attempt)
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
