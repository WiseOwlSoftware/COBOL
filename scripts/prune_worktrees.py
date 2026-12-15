#!/usr/bin/env python3
# SELF-TEST-CLOCK: real — its arms commit scratch repositories at real time and compare their ages with the clock (idle hours, --min-age)
"""Every local branch, every branch of origin and every worktree, by CONTENT against origin/main and by LIFECYCLE (who
acts on it next); with --apply, remove the ones whose work is on main, and the ones abandoned by a recorded decision.

    python scripts/prune_worktrees.py                      # dry run: the lifecycle table, nothing touched
    python scripts/prune_worktrees.py --brief              # the verdict line and only the rows someone must act on
    python scripts/prune_worktrees.py --json               # the same survey as JSON (the operator tick reads it)
    python scripts/prune_worktrees.py --apply [--abandon <branch> ...]
    python scripts/prune_worktrees.py --self-test          # a scratch repository with one branch in every state

⛔ THE RULE: "We should never have unused branches left around. We use a
branch to test a change. If the change is accepted, we eventually merge the branch to main and delete the branch. If the
change is not accepted, we either fix it, then merge, or decide it's not the right solution and typically delete the
branch if we decide to abandon that approach." So every branch is in exactly one LIFECYCLE state, and each state names
who acts next:

  IN FLIGHT        a live dispatch owns it: its worktree's lock has a live holder, read through the stale layers
                   nested over it (worktree_lease.live_holder: a live lease, an operator's hold, an agent whose process
                   is alive, as the harness writes `claude agent <id> (pid N)`, or a lock with no pid, placed by hand
                   and counted as live; a gate killed over an implementer's lease leaves the implementer's), a
                   dispatch-ledger wave group still in flight names it (`<coord>/inflight-groups.json`, the planner's
                   ledger, read through inflight.inflight_file_sets; the branch name starts with the group's slug
                   `w<wave><letter>`), or it was touched in the last --min-age minutes (its HEAD reflog or STATUS.md) and its work is not on
                   main (a branch whose work landed reads LANDED whatever its age, below).
                   Nobody touches it.
                   A PARKED branch a job has (`job_rows`: its newest job, with no outcome, alive or resumable,
                   jobs.holding: the `decide` unit's FINISH, `jobs.py decide`) is IN FLIGHT too, the job's until it
                   returns: DESIGN-landing-pipeline.md section 7.5.
                   A branch with NO clean stamp at its tip (no report, a FINDINGS stamp, or a finished report WAITING
                   FOR REVIEW) whose tip is contained in a fix-lane branch that is IN FLIGHT, waiting or STOPPED, or whose
                   own review ended FINDINGS (finisher_due: the planner plans its finisher) (a
                   branch a review finisher merged, an unfinished or unreviewed predecessor; contained()), or in a HAND
                   INTEGRATION (a branch named `integration-<slug>`, in whatever state, until it lands or is abandoned)
                   is IN FLIGHT too: an unreviewed checkpoint never lands alone, it lands through that branch (its row
                   names it, `carrier`), and reads LANDED once it has. A branch reviewed CLEAN at its tip keeps its own
                   lifecycle, contained or not, EXCEPT a link of a one-file chain (chain_links(), kb/Work
                   PB4396: "One step per file"): a WAITING TO LAND branch that a dispatch still in the
                   ledger CONTINUES (its `continues`), or whose own dispatch left an OVERFLOW no later dispatch has
                   taken yet (its `overflow`, open notes), is IN FLIGHT (`chain`: that dispatch's slug), and the chain
                   lands once, with its last link. A WAITING TO LAND branch that carries ANOTHER note's unanswered FINDINGS is
                   IN FLIGHT, waiting on that branch (`waits_on`, carrying_findings(): read from the findings file's
                   last verdict, review_findings.last_verdict, never from a report's stamp; a verdict that is not the round
                   after the last review finisher is the successor's own review's, which releases the branch once it is
                   CLEAN over that head: review_answers), and so is every WAITING TO
                   LAND branch a TORN findings file names or that contains a head it names. Only the first kind has a live
                   owner of its own (owned(): what the planner's FINDINGS arm waits on; locked(): its lock-only half, a
                   live agent holding the worktree, which the planner's finisher units wait on).
                   A branch is landed ONCE (carrying_landing_branch()): a WAITING TO LAND branch whose
                   predecessor is itself WAITING TO LAND or ENQUEUED is IN FLIGHT waiting on it (`waits_on`) until that
                   pull request is on main, and a WAITING TO LAND branch inside an ENQUEUED one lands through it
                   (`carrier`).
                   An UNFINISHED (SPLIT, NOT STARTED) branch another branch carries is IN FLIGHT too, not a decision:
                  contained in a branch above, or REPLAYED by one (every commit of it is held, by
                   cherry-pick or identity, by an outranking branch nobody carries; replay_view, the planner's own
                   rule, so the survey and the planner never disagree on WHO carries whom).
  A FINISHED BRANCH is decided by ONE rule of three coverages, never by a report's age:
    1. its newest fix-lane report (`w<wave><letter>-PB<lead>-report.md`, coord.py REPORT_NAME, under
       coord.reports_dir()) is FINISHED (reports.Report.finished: `Status: DONE`, or DISCHARGED with a HEAD past its
       base) and COVERS the tip: its HEAD is the tip, or every commit after it is mechanical (main merged in cleanly,
       the DEVLOG stamp, a notes-only commit: `unreviewed_since`, the one coverage rule the review stamp and `enqueue.py land` read). The
       report's HEAD is its header's HEAD field, else the head its review stamp names (reports.parse_report: the
       reviewer stamps the head it reviewed). A report naming neither, or followed by a commit no
       report describes (an agent resumed after writing it), covers nothing: DECISION, with the count;
    2. its header's review stamp COVERS the tip (`stamp_covers`, the one rule the planner's FINDINGS arm reads too):
       the stamp names the tip, or an older head the same coverage reaches; for a FINDINGS stamp a
       register-only commit is mechanical only when it is the landing's DEVLOG number stamp (`stamp_only`): a note
       commit after FINDINGS answers them, so it is reviewed;
    3. the landing lane's newest attempt AT THE TIP (land_lane.view: its head, or the end head its run left).
  WAITING FOR REVIEW  coverage 1 holds, but no review stamp covers the tip (none, or one at an older head followed by
                   commits that are not mechanical; reports.REVIEW, written by review_findings.py stamp): ONE
                   read-only cobol-reviewer reviews it (the `review` skill's branch form, kb/Work PB3027; a diff-only
                   re-review of the commits since an older stamp). The landing step never reviews and never
                   fixes a finding. A FINDINGS stamp at an older head is unreviewed work too, never a finisher's: the
                   planner reads the same coverage.
  WAITING TO LAND  coverages 1 and 2 hold and no attempt stopped at this tip (none ran here, one is running, or its exit
                   is one the lane retries by itself: 12, 13, 15, 18 or 19 once what it waits on is free, 2, 9 or 16 once, 8
                   after the halt; or
                   the enqueue unit re-armed it): the loop's landing lane runs `enqueue.py land <branch>` on it
                   (land_lane.py, PB3023), one branch at a time, the most harmful lead first (`--brief`
                   lists them in that order's ranking). (A stamp that says FINDINGS and covers the tip is
                   a DECISION row: the next wave's finisher answers them, plan_wave.py.)
  STOPPED          coverages 1 and 2 hold and the lane's attempt at this tip STOPPED (land_lane's class: a conflict 4, a
                   red gate 5, a landing check's refusal 6, UNREVIEWED 11, UNTESTED 14, the landing check's STOP 3, a
                   repeated exit 2 or 9, a runner that DIED twice), a train's branch as any other's: the
                   lane never relaunches it at this head; the review lane starts the finisher of a conflict 4 or a
                   refusal 6 and the enqueue unit sends every other stop to its finisher (or reviewer), whose new tip is
                   reviewed and landed, or re-arms a stop resolved with no commit. The evidence names the
                   attempt and land_lane.ACTION's owner. A branch it contains with no clean stamp at its tip lands
                   through it (IN FLIGHT).
  ENQUEUED         its pull request is IN GitHub's merge queue (the queue's own entries name it): the queue tests it in a
                   merge group and lands it (kb/Work PB3024); offline, the lane's exit-0 attempt at the tip says the
                   same. Nobody touches it.
  NOT QUEUED       its pull request is open at the tip and was handed to the queue (auto-merge on, or the lane's attempt
                   at the tip ended ENQUEUED) but is NOT in it: GitHub queues it only once its required checks pass, and
                   a check-run that never resolves holds it out of the queue. The
                   row says how long it has waited, what GitHub says (the merge state, each required check-run and, while
                   one is unresolved, its job's own status) and the landing lane's QUEUE WATCH (land_lane.py), which
                   re-runs a stuck check, then closes, reopens and re-queues the pull request, then alerts the operator.
                   The first minutes after an enqueue read NOT QUEUED too, while the pull request's own run is still
                   running: the elapsed time and the watch say which it is. So does an exit-0 attempt at the tip whose
                   pull request is not open while its work is not on main (closed without merging), whenever
                   GitHub was observed; unobserved, the lane's record reads ENQUEUED. Auto-merge on at an older head than
                   the tip (a finisher's fix committed since) is not a hand-off of the tip, whatever that head's health:
                   one that conflicts with main, failed a required check or was removed promises nothing, and a healthy
                   one promises only its own commits. That pull request is the old landing's, and the branch reads by
                   its report again.
  BOUNCED          its pull request is open but the queue REMOVED it (a red merge group, a conflict, a timeout: the
                   reason is GitHub's), or a REQUIRED check FAILED on its head before the queue took it (it can never enter the queue at that head), or it CONFLICTS with main (merge state DIRTY:
                   no re-run or reopen clears it), and its head is still the branch's tip and no commit was pushed
                   after the removal (the head is read at the removal, not by headRefOid alone, which a push moves):
                   ONE finisher answers it with the reason named: the review lane's conflict finisher for a conflict,
                   its bounce finisher for a merge-group red that ended the landing lane's queue watch
                   (land_lane.bounce_stop; a red HELD for its cause's fix waits for the operator), the enqueue unit's
                   for a required check that failed before the queue took it. A pull request still IN the queue reads BOUNCED too when the queue's simulation
                   (foresee_queued: git_merge.foresee_queue on the queue's entries in order) finds its head
                   conflicting with an entry ahead of it, or with main: the FORESEEN CONFLICT, which the queue will
                   remove for merge_conflict with no failed run; Row.foreseen names the entries, and the
                   review lane's conflict finisher takes it while they are still queued. A finisher that fixes the branch returns DONE and lands nothing: its new tip
                   is reviewed again, then the landing lane lands it. A bounce resolved with no commit (infrastructure,
                   a red already on main) is re-armed by the enqueue unit (`land_lane.py rearm`), and
                   the lane lands it again at the same head. A tip that moved past the bounced head is the fix, and
                   reads by its report again.
                   The pull-request states come from ONE reader of GitHub's facts (scripts/orchestrator/queue_facts.py:
                   one GraphQL read, the merge queue's entries included, plus the jobs API for an unresolved required
                   check-run); offline, unauthenticated or with no gh it is a non-observation and the lifecycle is
                   git-only (never a claim that nothing is queued).
  LANDED           its work is on main by content (MERGED or LANDED below), whatever its age, and its worktree holds
                   nothing uncommitted: `--apply` deletes it once it is idle --min-age minutes (a fresher one is kept and
                   said: `LANDED, kept`). The age guards the DELETION, never the classification, so a branch whose pull
                   request just merged reads LANDED at once, not IN FLIGHT for three hours. "Merged"
                   alone is not "its work landed": a MERGED branch whose tip is a commit of origin/main's own first-parent
                   line (cut from main a moment ago, or fast-forwarded to it: no commit of its own, `Row.on_main_line`)
                   carries no work, and stays IN FLIGHT while fresh (touched in the last --min-age minutes).
  READY            its newest fix-lane report says READY and its HEAD is the tip (reports.Report.ready; kb/Work PB6357): the
                   implementer's targeted tests and cheap audits passed, the whole-population gate has not run, and
                   the branch waits for a TRAIN (scripts/orchestrator/train.py), which merges N such branches, gates them
                   once, has them reviewed once and lands them once. A READY branch a train branch or a hand integration
                   contains is IN FLIGHT, carried by it, and reads LANDED once that branch has. A READY report with no
                   READY stamp at its HEAD (reports.Report.unstamped) is READY too, and its evidence says the train lane
                   stamps it before a train carries it, or is stamping it now (its round, train_lane.stamp_rounds): the
                   lane's work, never a decision, until the lane PARKS its stamp, which reads DECISION with the park's
                   reason.
  TURNED BACK      its newest report is SPLIT under a lane's turn-back heading (reports.is_turn_back: a train dropped it,
                   its search named it red, or the landing refused it; or the train lane's READY stamp found its head
                   red with a red the branch brought, ready.attribute), whatever its age: the lane's own finisher job
                   owns it (jobs.turn_back; docs/rearchitecture/DESIGN-landing-pipeline.md section 7.4) until that job
                   closes it READY, or the lane parks it, when it reads DECISION.
  HELD             another live branch carrying the same note (its report's lead; a branch with no report, the open
                   notes its commits name) has better recorded evidence (landing_states.holds, the rule of evidence:
                   docs/rearchitecture/DESIGN-landing-pipeline.md section 7.5), and the row names it: no agent, no gate,
                   no train or landing starts on the branch (landing_states.held, which every starter asks) until that
                   branch lands, and the landing lane then abandons it (land_lane.step_held); if that branch is parked
                   or abandoned first, it reads its own state again. A hold the lane recorded stands whatever the order
                   says later (`hold_rows`).
  DECISION         everything else: a person or the operator decides — land it (via a finisher when SPLIT), or ABANDON it
                   with the decision recorded (`land_lane.py abandon`, the one writer) — and then it is deleted. A branch
                   the landing lane's record abandons reads DECISION whatever its report says, so nothing starts on it
                   before `--apply --abandon` removes it. Each row prints its evidence.
  OTHER ACCOUNT    (owner.py) the survey is read FOR one account (live_survey's `account`, the lane this
                   process runs as), and each account runs its own branches start to finish. A row whose
                   report names another account's lane as its owner (its `**account:**` field, else a train's members, else
                   the lane of its own dispatch-ledger group), in a state someone of this account would act on (READY, WAITING
                   FOR REVIEW, WAITING TO LAND, STOPPED, BOUNCED, DECISION: FOREIGN_OVER), reads OTHER ACCOUNT, its own state
                   in `own_state` and its evidence (assign_owners, the survey's last pass). No lane of this account
                   reviews, trains or lands it, and the planner holds it as in flight (no finisher over it).
  OWNER UNKNOWN    the same, for a row whose owner cannot be read (no field, no ledger lane of its wave, a field naming no
                   lane, two accounts' members): never read as this account's (no plausible default), so no lane of either
                   account acts on it until its report names its owner; the verdict line and every lane tick say so.

The CONTENT class (why this exists): `git merge-base --is-ancestor` clears only branches whose commits are
literally in main. A re-applied, rebased or conflict-resolved commit is no ancestor, so such a landed branch is never
cleared by ancestry. The test that decides it is content, and it is derived on each run (a merge-queue landing is a
merge commit, so a branch's commits are ancestors of main and MERGED decides; the rest covers branches landed by
re-applying their commits):

  MERGED   the branch tip is an ancestor of origin/main.
  LANDED   not an ancestor, but MERGING it into origin/main would change nothing: `git merge-tree --write-tree
           origin/main <branch>`, the merge the landing makes (git_merge.merged_tree, PB5110), merges
           cleanly to origin/main's own tree, or changes it only by DEVLOG entries main already carries or may never
           lose (`nothing_to_land`: a pending or stamped entry whose work main's log carries, devlog.carrier_of, and a
           stamped entry the merge would delete, which devlog.py check refuses). That is the one proof (train 1039b review):
           the earlier test (every added file and every declared C# name on main) called a branch that only MODIFIED
           existing files LANDED, so an unlanded method-body fix would have been deleted.
           Also LANDED when its own merge would change main but its work reached main as OTHER commits (carried()):
           a commit of the retired train applier on origin/main brought in exactly its head (a lander that edits a cluster in
           the train changes the merge), or every commit it holds beyond main is a merge whose tree is git's clean merge of
           its parents (clean_merges_of_main_work: a train that merged members, each of which then landed itself, has nothing
           of its own and no patch for `git cherry` to match), or every one of its commits is patch-equivalent to one on main (`git cherry`, a
           finisher's cherry-pick) and it declares no name main lacks. The row's evidence says which. carried() is
           asked even when an added file is absent from main: a carried commit's file reached main once, and main moved
           it since (the landing's stamp renames every DEVLOG/pending-<slug>.md).
           A branch's added files and declared names are measured from EVERY merge base it shares with origin/main
           (merge_bases), never from the one `origin/main...<branch>` picks by commit time.
  CHECK    every added file exists, but merging it would still change main: an unlanded fix to existing files, a
           train's re-resolved landing, a rename or a deliberate redesign all look alike. The C# names it declared that main lacks are listed as evidence: read them,
           and the branch's kb/Work notes, before removing.
  UNLANDED an added file is absent from origin/main and the branch is not carried: preserved work that never landed
           (a golden file, found this way).
           Never removed.

--apply unlocks and removes the worktree, then deletes the branch, of exactly the LANDED rows: never an IN FLIGHT branch,
never a worktree with an uncommitted edit or an untracked file, never UNLANDED or CHECK (useful work is never lost by accident). The classification IS that protection; nothing is archived (a bundle serves no use and wastes disk space). A branch that is not landed is deleted only when it
is ABANDONED: `--apply --abandon <branch>` removes a clean, idle DECISION row only when a record already holds
the decision (a line where the word ABANDONED directly follows the branch's name, with the reason; the word abandons
that branch, never a successor the line names): the landing lane's record (`land_lane.abandon`, the one writer, under
`<coord>/land-lane/abandoned/`) or a kb/Work note's line. Each removed branch's `origin/<branch>`
goes with it unless it holds commits the local branch did not (drop_remote); --apply first drops the remote-tracking refs whose
branch origin does not hold (prune_stale_remote_refs).
ORIGIN'S BRANCHES ARE SURVEYED TOO (a branch that exists only on origin is invisible to a survey whose only unit is a
local branch). Every branch of origin (`refs/remotes/origin/*`; not main,
and not the merge queue's `gh-readonly-queue/*`) with NO local branch is a row named `<branch>`, and one whose tip is neither
the local branch's nor an ancestor of it (origin moved on past, or away from, the local branch) is a row named
`origin/<branch>`. Such a row (Row.origin) is measured and given its lifecycle by the same rules, has no worktree, lock or
report, and so reads LANDED (its work is on main: --apply deletes the branch on origin, only while it is still the tip that
was judged), a DECISION naming what is not on main, ENQUEUED and the like when a pull request of it is open, or IN FLIGHT
while its tip is under --min-age old. Every reader fetches with `--prune` (fetch_origin) so a branch origin deleted leaves no row. --include-locked also takes a landed
worktree locked by hand (no pid). A DETACHED worktree (a read-only fleet's pin)
has no branch: it is listed with its lifecycle and never removed here. The train lane's own worktrees, its probe's and
its stamps' (train_lane.lane_worktree), are detached too and read IN FLIGHT however idle: the lane checks each out at the
head its use needs, so neither is ever a decision. On Windows a worktree can refuse to delete
("Invalid argument", "Access is denied") because the C# language server (csharp-ls) loaded an analyzer DLL from it:
stop csharp-ls and re-run.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import functools
import json
import os
import pathlib
import re
import subprocess
import sys
import time
from concurrent.futures import Future, ThreadPoolExecutor
from typing import TYPE_CHECKING, Callable, Iterable

REPO = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / 'scripts' / 'orchestrator'))
import coord  # noqa: E402  (the coordination directory, the live-process probe)
import csharp_modifiers  # noqa: E402  (scripts/: THE C# modifier vocabulary by position)
from pipeline import capacity  # noqa: E402  (scripts/: THE reader of the git common dir)
from pipeline import git  # noqa: E402  (the one door to git)
import git_batch  # noqa: E402  (scripts/: THE batched git reads, one process for many objects)
import git_merge  # noqa: E402  (scripts/: THE definition of a clean merge of main)
import jobs as jobs_mod  # noqa: E402  (the job records, and the one rule of a TURNED BACK branch: jobs.turn_back)
import landing_states  # noqa: E402  (the rule of evidence and the held loser: DESIGN-landing-pipeline.md section 7.5)
from devlog import ENTRY_NAME, PENDING_NAME  # noqa: E402  (scripts/: THE names of a DEVLOG entry, stamped and pending)
from worktree_lease import HOLD, LOCK_KINDS, LOCK_PID, Holder, Lease, layers, live_holder, lock_kind  # noqa: E402,F401  (scripts/: THE classification of a worktree lock)
import settle  # noqa: E402  (scripts/: THE settlers, and the proof that a commit is their own shrink)
from git_batch import Ancestry  # noqa: E402
import owner as owner_mod  # noqa: E402  (THE owning account of a branch)
import queue_facts  # noqa: E402  (THE reader of GitHub's facts about the open pull requests and the merge queue)
from queue_facts import PullRequest  # noqa: E402
from standard_streams import ensure_utf8  # noqa: E402
# THE fleet-report reader (scripts/orchestrator/reports.py): the survey's index of the reports, the
# newest report about a branch, the review stamp and a file's age, read there and never here
from reports import (FINISH_STATUSES, IndexedReport, RefusedReport, Review, age_minutes, newest_report, planner_continues,  # noqa: E402
                     refused_reports, report_index, same_commit)
if TYPE_CHECKING:
    from land_lane import Lane  # noqa: E402  (likewise: land_lane imports this module back)
    from train_state import Stamp  # noqa: E402  (a stamp round: survey() reads them through train_lane)

#: An added type declaration and an added member header (their modifiers from the one vocabulary). A
#: member header opens with a modifier other than `new`, which also opens an object creation (`new Pass(),`).
DECL = re.compile(r'^\+\s*(?:' + csharp_modifiers.alternation(csharp_modifiers.TYPE) + r'\s+)*'
                  r'(?:class|record|struct|enum|interface)\s+(?:struct\s+)?(\w+)')
METH = re.compile(r'^\+\s*(?:' + csharp_modifiers.alternation(csharp_modifiers.MEMBER - {"new"}) + r'\s+)+'
                  r'[\w<>\[\],.?()\s]+?\s+(\w+)\s*\(')
TEST = re.compile(r'^\+\s*public (?:async )?(?:void|Task)\s+(\w+)\s*\(')
LANDED_CONTENT = ('MERGED', 'LANDED')
STATES = ('IN FLIGHT', 'READY', 'TURNED BACK', 'WAITING FOR REVIEW', 'WAITING TO LAND', 'STOPPED', 'ENQUEUED', 'NOT QUEUED',
          'BOUNCED', landing_states.HELD, 'LANDED', landing_states.SHELVED, 'DECISION', owner_mod.OTHER_ACCOUNT,
          owner_mod.OWNER_UNKNOWN)
#: THE STATES `apply` REMOVES once idle: work on main (LANDED), and a train that is over (SHELVED).
REMOVED_STATES = ('LANDED', landing_states.SHELVED)
#: THE STATES SOMEONE OF THE READING ACCOUNT WOULD ACT ON: a train, a reviewer, a landing, a finisher or
#: a decision. A row in one of them whose branch another account owns reads OTHER ACCOUNT instead, and one whose owner
#: cannot be read OWNER UNKNOWN (assign_owners; Row.own_state keeps the state it reads for its owner). IN FLIGHT, the
#: queue's states, LANDED and SHELVED keep their own: nobody of either account acts on those.
FOREIGN_OVER = ('READY', 'TURNED BACK', 'WAITING FOR REVIEW', 'WAITING TO LAND', 'STOPPED', 'BOUNCED', landing_states.HELD,
                'DECISION')
#: live_survey's default `account`: the lane this process runs as (owner.mine).
MINE = object()
#: AN OPERATOR'S HOLD (worktree_lease.HOLD): a worktree lock whose reason begins `HELD` (`HELD by <setter> <YYYY-MM-DD>: <why>`, or
#: the older `HELD: <why>, <setter> <YYYY-MM-DD>`). It freezes the branch on someone's order, so the branch stays IN FLIGHT
#: and no finisher is planned over it, but it is no agent at work: the survey and the planner name it as a hold, with its
#: reason, its setter and its age, and session_probe.py asks the owner about every hold past its re-ask date
#: (`re-ask <YYYY-MM-DD>` in the reason; else HOLD_REASK_DAYS after the date it was set; a hold with no date is due at once).
#: Without it an owner-frozen branch reads "locked by a live agent ... started by hand" and holds its notes
#: with no end and no owner.
HOLD_DATE = re.compile(r'\b(\d{4}-\d{2}-\d{2})\b')
HOLD_REASK = re.compile(r'\bre-ask (\d{4}-\d{2}-\d{2})\b', re.I)
HOLD_SETTER = re.compile(r'^HELD by (.+?) \d{4}-\d{2}-\d{2}|,\s*([^,:]+?) \d{4}-\d{2}-\d{2}')
HOLD_REASK_DAYS = 7
#: live_survey's default `prs`: read the pull requests here (a caller that already read them passes its read, None
#: included: an unobserved read is not re-read into a different answer on the same pass).
UNREAD = object()


#: The `git` seam's real value where a reader of the survey takes one (land_lane, plan_wave, inflight, compact_notes):
#: the door in this repository, unchecked, `(*args, cwd=) -> CompletedProcess`.
REPO_GIT = functools.partial(git.run, cwd=REPO, check=False)


def absent_from(ref: str, paths: list[str], repo=REPO) -> list[str]:
    """The paths `ref` does not hold, from ONE `git cat-file --batch-check` (one output line per input line, `<ref>:<path>
    missing` for an absent one). One `cat-file -e` per path spawned a process per added file: a branch that splits the
    DEVLOG into 1,984 entry files (kb/Work PB3025) held the whole survey past five minutes (kb/Work PB3027, found there)."""
    if not paths:
        return []
    out = git.run('cat-file', '--batch-check', cwd=repo, check=False,
                  input=''.join(f'{ref}:{p}\n' for p in paths)).stdout.splitlines()
    if len(out) != len(paths):
        raise RuntimeError(f'git cat-file --batch-check answered {len(out)} lines for {len(paths)} paths')
    return [p for p, line in zip(paths, out) if line.endswith(' missing')]


def main_names(repo=REPO):
    out = git.run('grep', '-h', '-I', '-E', '-o', r'[A-Za-z_][A-Za-z0-9_]{3,}', 'origin/main', '--', 'src', 'tests',
                  'scripts', cwd=repo, check=False).stdout
    return set(out.split())


#: The DEVLOG/ files of main's tree, keyed by that tree's id: read once a pass (`nothing_to_land`).
_MAIN_LOG: dict[str, dict[str, str]] = {}


def nothing_to_land(branch: str, repo=REPO, main_tree: str | None = None, main: str = 'origin/main') -> str | None:
    """THE ONE RULE OF A BRANCH WITH NOTHING TO LAND: None when merging `branch` (a branch or a commit) into `main` would
    land work, else the evidence that it would not ('' when the merge leaves main's tree exactly as it is). THE MERGE IS
    THE LANDING'S OWN, git's own (git_merge.merged_tree). A merge that changes main's tree lands nothing when every
    change is a DEVLOG entry: an entry it adds that main's log already carries (devlog.carrier_of: the same work stamped
    by the landing that carried it, a pending entry whose landing main stamped), or a stamped entry it deletes, which no
    landing may do (devlog.py check). A branch whose work main received through another branch (a successor that
    cherry-picked it, a train that carried it, a merge of main that dropped its duplicate entry) is such a branch. Any
    git failure (unrelated histories, a conflict, a missing ref) is None: an unproven landing never reads landed.
    `main_tree`: main's tree id when the caller has read it (the survey's graph, once a pass)."""
    import devlog  # noqa: PLC0415  (scripts/: THE rule of an entry already carried)
    tree = git_merge.merged_tree(repo, [main, branch])
    base = main_tree or git.run('rev-parse', '--verify', '--quiet', f'{main}^{{tree}}', cwd=repo,
                                check=False).stdout.strip()
    if not tree or not base:
        return None
    if tree == base:
        return ''
    diff = git.run('diff', '--name-status', '--no-renames', base, tree, cwd=repo, check=False)
    changes = [line.split('\t', 1) for line in diff.stdout.splitlines() if line.strip()]
    if diff.returncode or not changes or any(len(c) != 2 or not c[1].startswith(f'{devlog.DIR}/') for c in changes):
        return None
    if base not in _MAIN_LOG:
        _MAIN_LOG.clear()
        _MAIN_LOG[base] = {n: t for n, t in devlog.commit_files(pathlib.Path(repo), main)[0].items() if devlog.key_of(n)}
    log = _MAIN_LOG[base]
    said = []
    for status, path in changes:
        name = path[len(devlog.DIR) + 1:]
        if status == 'D' and devlog.key_of(name):
            said.append(f'it deletes {path}, a stamped entry no landing may delete')
            continue
        if status != 'A' or not (devlog.key_of(name) or devlog.PENDING_NAME.match(name)):
            return None
        shown = git.run('show', f'{tree}:{path}', cwd=repo, check=False)
        if shown.returncode or (old := devlog.carrier_of(shown.stdout, log)) is None:
            return None
        said.append(f'it adds {path}, whose work main carries as {devlog.DIR}/{old}')
    return 'merging it into main changes only DEVLOG entries: ' + '; '.join(said)


def uncommitted(path) -> int:
    """The worktree's uncommitted paths that are work (coord.NEVER_WORK aside). A status git cannot
    produce (a corrupt index, a dubious-ownership refusal) counts as ONE dirty path: an unmeasured worktree is never
    removed (train 1039b review)."""
    r = git.run('status', '--porcelain', '--', '.', *coord.NEVER_WORK_PATHSPECS, cwd=path,
                check=False)
    if r.returncode != 0:
        return 1
    return len([l for l in r.stdout.splitlines() if l.strip()])


# A TRAIN CARRIED IT. A lander that edits a cluster in the train makes the branch's own merge change
# main, so the merge test alone reads CHECK: after train 1042b landed, three of its members read WAITING TO LAND (the next
# land unit would have re-carried them) and seven read DECISION; after train 1053, branch-records-r1716 (53Y) read
# WAITING TO LAND. The record of what a train took is its MANIFEST (`<coord>/scratch/train<label>-manifest.json`: per
# cluster its branch, base and head) plus, on origin/main, the train's commits: the retired train applier gave each
# cluster's commit a `Train-Cluster: <cluster>` trailer, and the train ends in a `Train <label>: ...` commit. A member whose
# trailer commit is in its train's range (train_clusters: back from the train's last commit to the member's base or to
# another train's commit, whichever is nearer, since trains reuse cluster letters) was brought in, its diff is in main's
# history, and deleting the branch loses nothing even where a later commit withdrew the fix. The commit BODY is not the
# record: landers rewrite it (train 1053's 53A and 53G kept only the trailer). A member with no trailer commit (a train
# before the train applier, or a lander that dropped the trailer: train 1053's 53P) stays a hand decision.
_trains: dict[tuple[str, str], dict[str, list[tuple[str, str]]]] = {}


def train_heads(repo=REPO, coord_dir: pathlib.Path | None = None) -> dict[str, list[tuple[str, str]]]:
    """{branch: [(the head a LANDED train took, the evidence)]}: the members of every train manifest whose train's
    `Train <label>:` commit is on origin/main and whose `Train-Cluster:` trailer commit is in that train's range. Read
    once per repository and coordination directory per process."""
    cdir = pathlib.Path(coord_dir) if coord_dir else coord.coord_path()
    key = (str(repo), str(cdir))
    if key in _trains:
        return _trains[key]
    final: dict[str, str] = {}             # train label -> its newest `Train <label>:` commit on origin/main
    for line in git.run('log', 'origin/main', '--format=%H %s', cwd=repo, check=False).stdout.splitlines():
        sha, _, subject = line.partition(' ')
        if (m := re.match(r'Train (\S+?):', subject)) and m.group(1) not in final:
            final[m.group(1)] = sha
    heads: dict[str, list[tuple[str, str]]] = {}
    ranges: dict[tuple[str, str], dict[str, str]] = {}
    for f in sorted((cdir / 'scratch').glob('train*-manifest.json')) if (cdir / 'scratch').is_dir() else ():
        label = f.name[len('train'):-len('-manifest.json')]
        if label not in final:
            continue
        try:
            members = coord.read_json(f, []) or []
        except ValueError:
            continue
        for m in members if isinstance(members, list) else ():
            b, h, c, base = (str(m.get(k) or '') for k in ('branch', 'head', 'cluster', 'base')) if isinstance(m, dict) else ('',) * 4
            if not (b and h and c and base):
                continue
            if (base, label) not in ranges:
                ranges[(base, label)] = train_clusters(base, final[label], label, repo)
            if sha := ranges[(base, label)].get(c):
                heads.setdefault(b, []).append((h, f'carried by train {label} as cluster {c} ({sha}), which took its '
                                                   f'head {h[:12]}'))
    _trains[key] = heads
    return heads


def train_clusters(base: str, last: str, label: str, repo=REPO) -> dict[str, str]:
    """{cluster: its `Train-Cluster:` trailer commit} of ONE train: walking back along the first parent from the train's
    last commit to the member's base or to the nearest commit of ANOTHER train (`Train <other>:`), whichever comes first.
    A member's base can predate an earlier train (the wave-1055 branches were cut before train 1056 landed) and every
    train reuses the letters A, B, C, so the whole base..last range credited one train's members with another train's B to F:
    a member its lander ejected would read LANDED by another train's commit, and --apply delete it."""
    out = git.run('log', '--first-parent', f'{base}..{last}',
                  '--format=%h%x00%s%x00%(trailers:key=Train-Cluster,valueonly)%x01', cwd=repo, check=False).stdout
    found: dict[str, str] = {}
    for rec in out.split('\x01'):
        sha, _, rest = rec.strip().partition('\x00')
        subject, _, value = rest.partition('\x00')
        if (m := re.match(r'Train (\S+?):', subject)) and m.group(1) != label:
            break
        if value.strip():
            found.setdefault(value.strip(), sha)
    return found


def clean_merges_of_main_work(head: str, graph: Ancestry, repo=REPO) -> bool:
    """Is every commit `head` holds beyond origin/main a two-parent merge whose tree IS git's clean merge of its parents
    (git_merge.is_clean_merge, PB5110)? Each parent is then on main or one of those merges, so the branch makes no
    change of its own: whatever it merged reached main by its own landing, and `git cherry` (which skips merges) can
    never say so. A train that merged members which later landed themselves is such a branch. A parent that is neither
    on main nor a merge is a commit of the branch's own (an unlanded member), which is no merge and fails this."""
    beyond = graph.beyond(head)
    return bool(beyond) and all(
        len(graph.parents(c)) == 2 and git_merge.is_clean_merge(repo, graph.parents(c), graph.tree(c)) for c in beyond)


def carried(branch, lost, graph: Ancestry, repo=REPO, coord_dir: pathlib.Path | None = None) -> str:
    """How a branch's work reached main as OTHER commits, or '': a landed train took exactly its head
    (train_heads), or every commit it holds beyond main is a clean merge of its parents (clean_merges_of_main_work: it
    merged work that then landed by its own path), or every one of its commits is patch-equivalent to a commit on main
    (`git cherry`: a finisher cherry-picked them) and it declares no name main lacks. A branch that
    moved past the head a train took is not carried (its later commits never were), and a cherry-picked branch with a
    name main lacks stays a DECISION (`worktree-wf_0cae47bc-172-2`: HolderState, StateOf)."""
    head = graph.sha(branch) or ''
    for took, evidence in train_heads(repo, coord_dir).get(branch, []):
        if head and head.startswith(took):
            return evidence
    if head and clean_merges_of_main_work(head, graph, repo):
        return 'every commit beyond main is a merge of work already on main, with no hand resolution (git_merge.is_clean_merge)'
    marks = git.run('cherry', 'origin/main', branch, cwd=repo, check=False)
    signs = [line[:1] for line in marks.stdout.splitlines() if line.strip()]
    if marks.returncode == 0 and signs and set(signs) == {'-'} and not lost:
        return (f'its one commit is patch-equivalent to a commit on main (git cherry)' if len(signs) == 1 else f'every one of its {len(signs)} commits is patch-equivalent to a commit on main (git cherry)')
    return ''


@dataclasses.dataclass(frozen=True)
class Replay:
    """How far OTHER unlanded branches replay one branch's commits (`replays`). `carrier`: the branch
    that replays the most of them (a tie: the later report), among the outranking branches that are carried by nobody,
    when those together replay EVERY commit (the branch's work rides on them; None otherwise). `fresh`: this branch's
    commits (oldest first) that no outranking branch holds, in or out of a carried branch. `by`: (branch, how many of
    this branch's commits it replays) for each outranking UNCARRIED branch that replays any (a carried one has no
    finisher to name)."""
    carrier: str | None
    fresh: tuple[str, ...]
    by: tuple[tuple[str, int], ...]


def replays(branches: list[str], carriers: list[str], rank: Callable[[str], int], graph: Ancestry) -> dict[str, Replay]:
    """{branch: Replay} for each of `branches`, by PATCH EQUIVALENCE of the commits each holds beyond origin/main: a
    commit is replayed on another branch when that branch holds the commit itself (a merge of it) or one with the same
    patch id (a cherry-pick, which is what a planner's SPLIT successor does). `carriers` are the branches allowed to
    carry work (the planner passes the unlanded branches that have a report); `rank` orders them for the tie.

    ONE ORDER, NO CYCLES: a branch is carried only by branches that OUTRANK it, by (how many distinct patches it holds,
    then rank, then name). Two branches that hold the same work cannot each carry the other, and the largest of a family
    that replay one another carries nothing, so exactly one of them still does the work. A branch with no patch of its
    own (every commit a merge or empty) has nothing to carry and is never carried. One batched read of the patch ids
    of every commit (git_batch.patch_ids), never a `git cherry` per pair of branches."""
    names = sorted(set(branches) | set(carriers))
    commits = {b: [c for c in reversed(graph.newest_first(graph.beyond(graph.sha(b) or b))) if len(graph.parents(c)) <= 1]
               for b in names}
    pid = git_batch.patch_ids(graph.repo, [c for cs in commits.values() for c in cs])
    held = {b: frozenset(pid[c] for c in cs if c in pid) for b, cs in commits.items()}

    def key(b: str) -> tuple[int, int, str]:
        return len(held[b]), rank(b), b

    # Highest key first, so every branch that outranks one is settled before it is read. A branch's carrier is always a
    # branch carried by NOBODY (one that has a finisher), never a middle link of a successor chain (each SPLIT successor
    # cherry-picks its predecessor: c-x, then a-mid, then b-top): naming a carried link strands the note on a branch
    # that never lands on its own. Every patch of a carried branch is held by an uncarried one: the
    # highest-keyed branch is uncarried, and a carried branch's patches are held by branches above it, by induction.
    settled: dict[str, Replay] = {}
    for b in sorted(names, key=key, reverse=True):
        mine = [c for c in commits[b] if c in pid]
        above = [c for c in carriers if c != b and held[c] and key(c) > key(b)]
        everywhere = frozenset().union(*(held[c] for c in above))
        fresh = tuple(x for x in mine if pid[x] not in everywhere)
        counted = [(c, sum(1 for x in mine if pid[x] in held[c])) for c in above if settled[c].carrier is None]
        by = tuple(sorted(((c, n) for c, n in counted if n), key=lambda t: (-t[1], t[0])))
        best = max(by, key=lambda t: (t[1], rank(t[0]), t[0]), default=None)   # most replayed, then the LATER report
        settled[b] = Replay(best[0] if mine and not fresh and best else None, fresh, by)
    return {b: settled[b] for b in branches}


def replay_view(ranked: dict[str, int], unlanded: Iterable[str], abandoned: set[str], graph: Ancestry) -> dict[str, Replay]:
    """`replays` over the branches both of its readers mean: the PLANNER (inflight.branch_replays:
    which branch gets a finisher) and the SURVEY (contained(): which branch is a DECISION row). One function builds the
    inputs, so the two cannot disagree on who carries whom. `ranked`: {branch: the position of its newest report,
    oldest first} for each UNLANDED branch that has a report: the branches allowed to carry work, the later report
    winning a tie. `unlanded`: the other unlanded branches (commits naming a note, no report). A branch a kb/Work note
    records ABANDONED (`abandoned`, abandon_records) carries nothing and is no source."""
    carriers = [b for b in ranked if b not in abandoned]
    return replays(sorted(set(carriers) | {b for b in unlanded if b not in abandoned}), carriers,
                   lambda b: ranked.get(b, -1), graph)


#: The threads the survey's subprocess reads share (a `git status` per worktree, merge-tree and diff-tree per branch):
#: the machine's cores, since each thread waits on a git process.
SURVEY_WORKERS = min(32, os.cpu_count() or 8)
#: The remote-tracking refs of origin's branches (`git fetch` keeps them current).
ORIGIN_REFS = 'refs/remotes/origin/'
#: The branches of origin that are no one's work: its default branch, and the merge queue's own merge-group branches.
ORIGIN_SKIP = ('HEAD', 'main')
ORIGIN_SKIP_PREFIX = ('gh-readonly-queue/',)


def fetch_origin(repo=REPO):
    """THE fetch every reader of the survey makes: `git fetch --prune origin`. Pruning keeps `refs/remotes/origin/*`
    equal to what origin holds, which the survey now reads as branches: GitHub deletes a merged pull
    request's head branch itself, and an unpruned tracking ref would stand as a branch no one can
    delete."""
    return git.run('fetch', '-q', '--prune', 'origin', cwd=repo, check=False)


def origin_branches(repo=REPO) -> dict[str, tuple[str, str, int]]:
    """{branch: (tip sha, `<short sha> <date> <subject>`, committer time)} of every branch of origin (its remote-tracking
    ref) but main and the merge queue's, from ONE `git for-each-ref`."""
    out: dict[str, tuple[str, str, int]] = {}
    for line in git.run('for-each-ref', ORIGIN_REFS,
                        '--format=%(refname)%00%(objectname)%00%(objectname:short) %(committerdate:short) %(subject)%00%(committerdate:unix)', cwd=repo, check=False).stdout.splitlines():
        ref, tip, last, when = line.split('\0')
        b = ref.removeprefix(ORIGIN_REFS)
        if b not in ORIGIN_SKIP and not b.startswith(ORIGIN_SKIP_PREFIX):
            out[b] = (tip, last[:90], int(when or 0))
    return out


def branch_graph(branches, repo=REPO) -> Ancestry:
    """THE ancestry every classify() of one pass reads (git_batch.Ancestry: one resolve and one `git log` for every
    branch, never a `merge-base` per branch)."""
    return Ancestry.read(repo, branches)


def merge_bases(branch, graph: Ancestry, repo=REPO) -> list[str]:
    """Every best common ancestor of origin/main and `branch` (`git merge-base --all`), the points its own change is
    measured from. A branch that merged a commit main later took by another path (a train whose member then landed
    itself) has two, neither containing the other, and `git diff origin/main...<branch>` picks ONE of them by commit
    time: measured from the member, the member's added files are not the branch's; from the train's base, they are.
    So a same-second history (a CI runner) and a slower one read the same branch differently. The caller unions over
    all of them: a file or name added since any one of them is reported, so the reading can only keep a branch, never
    delete one on a lucky choice. The graph names the on-main parents of the branch's commits; one such parent is the
    one merge base and costs no git process."""
    beyond = graph.beyond(graph.sha(branch) or branch)
    edge = sorted({p for c in beyond for p in graph.parents(c) if p not in beyond})
    if len(edge) <= 1:
        return edge
    return git.run('merge-base', '--all', 'origin/main', branch, cwd=repo, check=False).stdout.split()


def classify(branch, names, graph: Ancestry, repo=REPO, coord_dir: pathlib.Path | None = None):
    """(content class, added files absent from main, declared C# names main lacks, how a LANDED row's work reached main
    when its own merge would still change main: carried(), else ''). `graph` holds the branch (branch_graph)."""
    if graph.on_base(graph.sha(branch) or branch):
        return 'MERGED', [], [], ''
    # ANY added file absent from main counts (a branch that added only scripts/ and docs/ would be classified
    # LANDED and deleted), except the paths that are never work (coord.is_work: the one list).
    # There is no `tools/` exclusion: the claude-skills submodule's gitlink is
    # never an ADDED path of a branch cut from main, and an exclusion would hide every added file of tools/ArchCensus, tools/impact and
    # tools/rr: a branch adding only those would read CHECK with no added file named, not UNLANDED.
    # Measured from EVERY merge base (merge_bases), never `origin/main...<branch>`, which silently takes one of several.
    bases = merge_bases(branch, graph, repo)
    absent = absent_from('origin/main', sorted({
        f for base in bases
        for f in git.run('diff', '--name-only', '--diff-filter=A', base, branch, cwd=repo,
                         check=False).stdout.splitlines()
        if f and coord.is_work(f)}), repo)
    # The names the branch's NET change declares (merge base to tip), never each commit's: a name one WIP commit added
    # and a later commit deleted is not lost (908-1's RunsOfEqual, added in fb4c17001, gone at its head).
    declared = set()
    for base in bases:
        for line in git.run('diff', '-U0', base, branch, '--', '*.cs', cwd=repo, check=False).stdout.split('\n'):
            for rx in (DECL, METH, TEST):
                m = rx.match(line)
                if m and len(m.group(1)) > 3:
                    declared.add(m.group(1))
    lost = sorted(n for n in declared if n not in names)
    if absent:
        # A file only a carried commit added reached main once; absent now, main moved or deleted it after the landing,
        # as `devlog.py stamp` renames every DEVLOG/pending-<slug>.md. carried() is asked first, or such a branch could
        # never read LANDED (worktree-wf_31376f43-8da-8, landed by #2263 and read UNLANDED). Else a branch whose
        # only absent file is a DEVLOG entry main's log already carries has nothing to land (`nothing_to_land`).
        how = carried(branch, lost, graph, repo, coord_dir)
        if not how and (nothing := nothing_to_land(branch, repo, graph.base_tree())) is not None:
            how = nothing or 'merging it into main changes nothing'
        return ('LANDED', absent, lost, how) if how else ('UNLANDED', absent, lost, '')
    if (nothing := nothing_to_land(branch, repo, graph.base_tree())) is not None:
        return 'LANDED', absent, lost, nothing
    how = carried(branch, lost, graph, repo, coord_dir)
    return ('LANDED' if how else 'CHECK'), absent, lost, how


@dataclasses.dataclass
class Tree:
    path: str
    branch: str | None       # None: a detached worktree
    lock: str | None         # None: not locked; '' : locked with no reason; else the lock reason
    head: str


def worktrees(repo=REPO) -> list[Tree]:
    """Every linked worktree but the main checkout, with its branch (None when detached) and its lock reason."""
    found = []
    for blk in [b for b in git.run('worktree', 'list', '--porcelain', cwd=repo,
                                   check=False).stdout.split('\n\n') if b.strip()][1:]:
        path = re.search(r'^worktree (.+)$', blk, re.M).group(1)
        br = re.search(r'^branch refs/heads/(.+)$', blk, re.M)
        lk = re.search(r'^locked(?: (.*))?$', blk, re.M)
        head = re.search(r'^HEAD ([0-9a-f]+)$', blk, re.M)
        found.append(Tree(path, br.group(1) if br else None, (lk.group(1) or '') if lk else None, head.group(1) if head else ''))
    return found


def worktree_git_dir(path: str | pathlib.Path) -> pathlib.Path:
    """A linked worktree's own git directory, read from its `.git` file (`gitdir: <path>`, absolute or relative to the
    worktree) with no git process; the `.git` directory of a checkout that has one; else the worktree
    itself, whose `logs/HEAD` then simply does not exist (age_minutes ignores a missing path)."""
    dot = pathlib.Path(path) / '.git'
    if dot.is_dir():
        return dot
    try:
        text = dot.read_text(encoding='utf-8').strip()
    except OSError:
        return pathlib.Path(path)
    if not text.startswith('gitdir:'):
        return pathlib.Path(path)
    gitdir = pathlib.Path(text[len('gitdir:'):].strip())
    return gitdir if gitdir.is_absolute() else (pathlib.Path(path) / gitdir).resolve()


@dataclasses.dataclass(frozen=True)
class Hold:
    """An operator's hold (HOLD): the lock's whole reason, who set it, the day it was set and the day
    the owner is asked again (None: no date at all, so it is due now)."""
    reason: str
    setter: str
    set_on: dt.date | None
    reask_on: dt.date | None

    def due(self, today: dt.date) -> bool:
        return self.reask_on is None or today >= self.reask_on

    def describe(self, today: dt.date) -> str:
        age = f'{(today - self.set_on).days} days ago' if self.set_on else 'on no recorded day'
        when = f're-ask {self.reask_on}' if self.reask_on else 'no re-ask date'
        return f'HELD by {self.setter}, set {age}, {when}: {self.reason}'


def hold_of(reason: str | None) -> Hold | None:
    """The hold a lock reason states, or None when it is no hold (HOLD)."""
    if reason is None or not HOLD.match(reason):
        return None
    m = HOLD_SETTER.search(reason)
    setter = (m.group(1) or m.group(2)).strip() if m else 'an unnamed setter'
    d = HOLD_DATE.search(reason)
    set_on = dt.date.fromisoformat(d.group(1)) if d else None
    r = HOLD_REASK.search(reason)
    reask = (dt.date.fromisoformat(r.group(1)) if r else
             set_on + dt.timedelta(days=HOLD_REASK_DAYS) if set_on else None)
    return Hold(reason, setter, set_on, reask)


def _count(n: int, noun: str) -> str:
    """`n` of `noun`, with the noun in the plural unless n is one."""
    return f'{n} {noun}' if n == 1 else f'{n} {noun}s'


def lock_owner(reason: str, today: dt.date | None = None) -> str:
    """The live holder of a lock (the reason worktree_lease.live_holder reads through the stale layers), in words for
    the survey and the planner: a hold with its setter, age and reason; a live lease as it describes itself; a live
    agent with its lock; a hand lock as one."""
    h = hold_of(reason)
    if h:
        return f"an operator's hold, not an agent ({h.describe(today or dt.date.today())})"
    if (lease := Lease.parse(reason)) is not None:
        return lease.describe()
    if LOCK_PID.search(reason):
        return f'a live agent, {reason}'
    return f'a lock placed by hand with no pid and no HELD reason ({reason or "no reason"})'


def hold_lines(trees: Iterable['Tree'], today: dt.date | None = None) -> list[str]:
    """Every hold on a worktree, a due one first and marked as the owner's question: session_probe.py
    prints these, so no hold waits without an owner. A hold is read at the bottom of its lock's stack
    (worktree_lease.layers): a hold nests over nothing, and a gate run over it, live or killed, still leaves it held."""
    today = today or dt.date.today()
    holds = [(t, h) for t in trees if (stack := layers(t.lock)) and (h := hold_of(stack[-1]))]
    out = []
    for t, h in sorted(holds, key=lambda x: (not x[1].due(today), x[0].path)):
        tag = '⛔ OWNER QUESTION: keep or release? ' if h.due(today) else ''
        out.append(f'{tag}{t.branch or "(detached) " + pathlib.Path(t.path).name} — {h.describe(today)}')
    return out


@dataclasses.dataclass
class Row:
    name: str                       # the branch, or '(detached) <path name>'
    content: str                    # MERGED | LANDED | CHECK | UNLANDED | DETACHED
    absent: list[str]
    lost: list[str]
    ahead: int
    worktree: str | None
    lock: str | None
    dirty: int
    age_min: float                  # minutes since its last activity (branch reflog, worktree HEAD log, STATUS.md)
    last_commit: str
    report: IndexedReport | None = None    # the newest fix-lane report that names it
    state: str = ''
    why: str = ''
    how: str = ''                   # a LANDED row whose own merge would change main: how its work got there (carried)
    tip: str = ''                   # the branch's tip sha (a review stamp covers exactly one head)
    review_holds: bool = False      # its review stamp (CLEAN or FINDINGS) names an older head and every commit since
                                    # is mechanical (unreviewed_since: main's, a clean merge of main, register-only)
    report_since: list[str] | None = None   # unreviewed_since(the report's HEAD, tip), measured for a finished or READY
                                            # report: [] = the report covers the tip, None = it names no head of this
                                            # branch (or the report is neither)
    carrier: str = ''               # contained(): the branch it lands THROUGH; its IN FLIGHT is that branch's, and
                                    # nobody works on THIS one (owned() excludes it)
    on_main_line: bool = False      # a MERGED row's tip is a commit of origin/main's OWN first-parent line (Ancestry.on_base_line):
                                    # cut from main or fast-forwarded to it, no commit of its own, so "merged" says nothing
                                    # about its work; False for every other content class
    waits_on: str = ''              # carrying_findings(): the branch whose unanswered FINDINGS it carries, or that a
                                    # TORN findings file holding it names first; it lands after that one is answered
                                    # (or the file repaired), and nobody works on THIS one either (owned() excludes it)
    origin: str = ''                # the row stands for a branch of ORIGIN: the remote-tracking ref it
                                    # measures, `refs/remotes/origin/<branch>`; '' for a local branch or a detached tree.
                                    # Named `<branch>` when no local branch of that name exists, else `origin/<branch>`
                                    # (origin holds commits the local branch does not). It has no worktree.
    chain: str = ''                 # chain_links(): the slug of the dispatch whose one-file chain holds this CLEAN
                                    # link until the chain's last link lands it (kb/Work PB4396); nobody works on THIS
                                    # one (owned() excludes it)
    overflow: tuple[str, ...] = ()  # chain_links(): the pending overflow notes this held link waits for; its work is
                                    # FINISHED for the planner, which plans the overflow ONTO it (inflight.survey_states,
                                    # kb/Work PB4396); for a link a live dispatch continues
    foreseen: tuple[tuple[str, str], ...] = ()   # lifecycle(): a queued head the queue's simulation finds conflicting
                                    # with what is ahead of it: (the entry's branch, its head commit) per entry it
                                    # conflicts with, or (origin/main, origin/main) for main alone
    owner: str = ''                 # assign_owners(): the account lane that owns the branch (owner.py),
                                    # '' when it has no report or its owner cannot be read
    foreign: str = ''               # assign_owners(): OTHER ACCOUNT or OWNER UNKNOWN when THIS account's lanes and
                                    # planner must not act on the branch (whatever its state), '' when it is this account's
    named: tuple[str, ...] = ()     # own_named(): the OPEN note ids the subjects of its OWN commits beyond origin/main name
                                    # (survey's `terminal`; never a branch merged into it): what a report-less branch's
                                    # WIP is for (reports.planner_continues)
    own_state: str = ''             # assign_owners(): the state the row reads for its owner, when the survey reads it
                                    # OTHER ACCOUNT or OWNER UNKNOWN instead (FOREIGN_OVER); '' otherwise
    evidence: landing_states.Evidence | None = None   # hold_rows(): its recorded evidence, when another live branch
                                    # carries one of its notes (notes_carried; landing_states.row_evidence)
    hold: landing_states.Hold | None = None   # hold_rows(): the branch that holds it (state HELD, section 7.5)
    abandoned: str = ''             # hold_rows(): the landing lane's abandon record of the branch (abandon_records)
    unsupported: str = ''           # hold_rows(): the landing lane's abandon record of a hold whose note the branch carries
                                    # no more (carries_note): it is not read as abandoned, and the lane withdraws the
                                    # record (land_lane.step_held)
    ended: str = ''                 # jobs_ended(): its newest job ended short of DONE (`<job id> ended BLOCKED|PARKED`,
                                    # jobs.ended_short): no lane closes the tip it left (lane_closes)
    job: str = ''                   # job_rows(): the job that has the branch now (jobs.holding), whatever its state
                                    # reads: an agent works on it, so no hold weighs it (hold_rows)
    shelved: str = ''               # survey(): a train's branch whose train report is shelved, that report's file name
                                    # (train.shelved_branches): the train is over, so the branch reads SHELVED
    takers: tuple[str, ...] = ()    # survey(): of a SHELVED branch, the members whose newest report is turned back
                                    # under `## Train PARKED` naming it (Report.parked_by): they still take its own
                                    # commits, so `apply` keeps it
    refused: str = ''               # survey(): of a row with no report, what names each file that looks like a report of it and
                                    # that REPORT_NAME refuses (coord.refused_report_message); evidence() says it


def register_path(path: str) -> bool:
    """A path only the register's audits read: a DEVLOG entry (`devlog.py check`: the landing checks and CI run it) or a
    `kb/Work/` note (`work.py check`: the landing checks and CI run it, and its frontmatter claims and closed rows are
    audited against the traceability inventory by `work_inventory.py`, so a status, a harm flag, `inventory_rows` or
    `closes_rows` that is wrong fails an audit). THE ONE DEFINITION of a REGISTER-ONLY commit's paths;
    DESIGN-test-build-ci.md section 3.17.2 step 2 says why they need no gate and no reviewer."""
    note = path.removeprefix('kb/Work/')
    # a note (`<id>.md`) or one of its addenda (`<id>/<date>-slug.md`, kb/Work PB5110): work.py reads both
    return path.startswith('DEVLOG/') or (note != path and note.endswith('.md') and note.count('/') <= 1)


def stamp_only(paths: list[str]) -> bool:
    """A register-only commit's paths that are the landing's DEVLOG number stamp and nothing else: a numbered entry
    (`DEVLOG/NNNN-slug.md`, devlog.ENTRY_NAME) with at most the pending entry it replaces. No agent writes a numbered
    entry (the finisher brief: "never number or stamp it yourself"), so every other register-only commit after a
    FINDINGS stamp is an answer to the findings: a branch whose fix is a `kb/Work/` note (a notes-only branch) answers
    them with exactly such a commit, and it is re-reviewed, never handed to another finisher."""
    names = [p.removeprefix('DEVLOG/') for p in paths if p.startswith('DEVLOG/')]
    return (len(names) == len(paths) and any(ENTRY_NAME.match(n) for n in names)
            and all(ENTRY_NAME.match(n) or PENDING_NAME.match(n) for n in names))


def mechanical(commits: list[str], graph: Ancestry, repo=REPO, *, findings: bool = False) -> set[str]:
    """The commits (beyond the graph's base) that change nothing a reviewer reads or a test runs: a merge whose tree IS
    the clean merge of its two parents (no hand resolution: what `enqueue.py land`'s own merge of origin/main makes;
    git_merge.is_clean_merge, PB5110),
    or a REGISTER-ONLY commit: one that changes only DEVLOG/ and `kb/Work/` notes (`register_path`: an entry, its
    stamp, a note's text or frontmatter). `findings`: the commits follow a FINDINGS stamp, so a
    register-only commit is mechanical only when it is the DEVLOG number stamp (`stamp_only`). A SETTLED commit, one
    whose subject is the settlers' and whose every change is a settler's file only losing entries
    (settle.settled_commit: what the merged tree alone determines, never a grown baseline), is mechanical in both
    readings. Parents
    and trees come from the graph; every one-parent commit's files from ONE `git diff-tree --stdin`
    (git_batch.diff_names); a merge costs its one `git merge-tree`.
   """
    out = set()
    for c in commits:
        parents = graph.parents(c)
        if len(parents) == 2 and git_merge.is_clean_merge(repo, parents, graph.tree(c)):
            out.add(c)
    singles = [c for c in commits if len(graph.parents(c)) == 1]
    for c, paths in zip(singles, git_batch.diff_names(repo, [(c, graph.parents(c)[0]) for c in singles])):
        if paths and all(register_path(p) for p in paths) and (not findings or stamp_only(paths)):
            out.add(c)
        elif paths and settle.settled_commit(repo, c, graph.parents(c)[0], graph.subject(c), paths):
            out.add(c)
    return out


def unreviewed_since(reviewed: str, tip: str, *, repo=REPO, base: str = git_batch.BASE,
                     graph: Ancestry | None = None, findings: bool = False) -> list[str] | None:
    """THE REVIEW'S COVERAGE (MANDATORY-PRACTICES I10, L9; kb/Work PB3027, PB3023), one rule read by this survey and by
    `enqueue.py land`: the commits of `tip` after the `reviewed` head that no reviewer read, newest first — every commit
    not on `base` but a mechanical one (above). [] = the review still covers the tip; None = `reviewed` is not a commit
    of `tip` (unreadable, or another history), so it covers nothing. `graph`: the pass's Ancestry over `base` holding
    `tip` (the survey's, read once for every row); else one is read here for `tip` alone. `findings`: `reviewed` was
    stamped FINDINGS (mechanical's `findings`)."""
    if not tip:
        return None
    if graph is None:
        try:
            graph = Ancestry.read(repo, [tip], base)
        except git.GitError:   # a tip git cannot read: no review covers it
            return None
    elif graph.base != base:
        raise ValueError(f'unreviewed_since: the graph excludes {graph.base}, not {base}')
    full, head = graph.sha(reviewed), graph.sha(tip)
    if not full or not head:
        return None
    if not graph.is_ancestor(full, head):
        return None
    since = graph.newest_first(graph.beyond(head) - graph.beyond(full))
    skip = mechanical(since, graph, repo, findings=findings)
    return [c for c in since if c not in skip]


def review_holds(rv: Review, tip: str | None, *, repo=REPO, graph: Ancestry | None = None) -> bool:
    """A review stamp at an OLDER head still holds at `tip`: every commit since its head is mechanical
    (unreviewed_since == []: main merged in cleanly, the DEVLOG stamp, a notes-only commit after a CLEAN stamp; after a
    FINDINGS stamp a notes-only commit answers the findings). False when it names the tip itself."""
    return bool(tip) and not rv.covers(tip) and unreviewed_since(rv.sha, tip, repo=repo, graph=graph,
                                                                 findings=rv.verdict == 'FINDINGS') == []


def stamp_covers(rv: Review, tip: str | None, *, repo=REPO, graph: Ancestry | None = None) -> bool:
    """THE REVIEW STAMP'S COVERAGE OF A BRANCH TIP (coverage 2 of the module doc), one rule for both verdicts and both
    readers: lifecycle() here (a CLEAN stamp that covers is WAITING TO LAND, a FINDINGS stamp that covers is the next
    wave's finisher) and the planner's FINDINGS arm (plan_wave.plan `review_covers`). The stamp names
    the tip, or it holds there (review_holds). A stamp at an older head followed by real commits covers nothing: those
    commits are unreviewed, so the branch is WAITING FOR REVIEW, a diff-only re-review, and a
    finisher there would answer findings the branch has already answered (wave 1127 planned three)."""
    return bool(tip) and (rv.covers(tip) or review_holds(rv, tip, repo=repo, graph=graph))


def report_since(head: str | None, tip: str | None, *, repo=REPO, graph: Ancestry | None = None) -> list[str] | None:
    """THE REPORT'S COVERAGE OF A BRANCH TIP, the one reader: the commits of `tip` after the report's
    HEAD that no report describes (unreviewed_since: the review's coverage rule, mechanical commits aside), newest
    first. [] = the report covers the tip; None = it names no HEAD, the branch has no tip, or the HEAD is no commit of
    the tip's history, so it describes nothing. lifecycle() reads it off the row the survey measured (`Row.report_since`)
    and the planner through `Coverage.report`: both ask this function, so they never read one report two ways."""
    return unreviewed_since(head, tip, repo=repo, graph=graph) if head and tip else None


class Coverage:
    """What the tips THIS survey measured say about a branch's two coverages, for the planner (plan_wave.main): the
    review stamp's (`review`, the FINDINGS arm) and the report's (`report`, the stale-stamp arm),
    each the very function lifecycle() asks (stamp_covers, report_since), so the planner and lifecycle() never
    disagree on one branch. A branch the survey has no row for has no tip, and nothing covers it. Every answer reads ONE
    graph of the measured tips, read at the first question that needs it."""

    def __init__(self, rows: list[Row], repo=REPO):
        self.repo = repo
        self.tips = {r.name: r.tip for r in rows}
        self._graph: Ancestry | None = None

    def graph(self) -> Ancestry:
        if self._graph is None:
            self._graph = Ancestry.read(self.repo, [t for t in self.tips.values() if t])
        return self._graph

    def review(self, rv: Review | None, branch: str | None) -> bool:
        """The stamp covers the branch's tip: it names it, or it holds there (stamp_covers)."""
        tip = self.tips.get(branch or '')
        if not rv or not tip:
            return False
        return rv.covers(tip) or stamp_covers(rv, tip, repo=self.repo, graph=self.graph())

    def report(self, head: str | None, branch: str | None) -> bool:
        """The report whose HEAD is `head` covers the branch's tip (report_since == [])."""
        tip = self.tips.get(branch or '')
        return bool(head and tip) and report_since(head, tip, repo=self.repo, graph=self.graph()) == []


def lane_latest(row: Row, lane: Lane | None) -> tuple[dict, str] | None:
    """The landing lane's newest attempt for the branch and its class (land_lane.effective), or None."""
    return next(((a, c) for a, c in (lane.latest if lane else ()) if a.get('branch') == row.name), None)


def at_tip(row: Row, att: dict) -> bool:
    """The attempt ran at the branch's tip: its head, or the end head its run left (main merged in, the DEVLOG stamp)."""
    return any(row.tip and h and (row.tip.startswith(h) or h.startswith(row.tip))
               for h in (att.get('head'), att.get('end_head')))


def not_queued(row: Row, pr: PullRequest, lane: Lane | None, now: dt.datetime) -> tuple[str, str]:
    """NOT QUEUED (module doc): how long the pull request has waited since it was handed to the queue (auto-merge
    enabled, else the lane's ENQUEUED attempt ended), what GitHub says, and the landing lane's queue watch."""
    import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, lazily)
    latest = lane_latest(row, lane)
    att = latest[0] if latest and at_tip(row, latest[0]) else None
    since = pr.auto_merge_at or (att or {}).get('ended') or ''
    try:
        waited = f'{(now - dt.datetime.fromisoformat(since.replace("Z", "+00:00"))).total_seconds() / 60:.0f} min'
    except ValueError:
        waited = 'an unknown time'
    # The watch's reading is the one of the last lane tick (it reads after the survey): a pull request this survey finds
    # OUT of the queue under a QUEUED reading left it since, and the next tick reads that; said, never shown as current.
    #
    stale = (' (that reading is from before this survey: the pull request is out of the queue now, and the next lane '
             'tick reads it)' if att and (att.get('watch') or {}).get('state') == land_lane.IN_QUEUE else '')
    return 'NOT QUEUED', (f'pull request #{pr.number} ({pr.url}) was handed to the merge queue {waited} ago '
                          f'({since or "?"}) and is NOT in it: {queue_facts.describe(pr)}; '
                          + (land_lane.watch_text(att) + stale if att else
                             'no landing-lane attempt at this tip watches it (the lane watches only its own landings)'))


def landing_state(row: Row, rep: IndexedReport, rv: Review, lane: Lane | None, observed: bool = False,
                  pr: PullRequest | None = None) -> tuple[str, str]:
    """A report-covered, review-CLEAN-covered branch, by the landing lane's newest attempt AT THIS TIP (its head, or the
    end head its run left: main merged in, the DEVLOG stamp) — the third coverage of lifecycle().
    The lane's own classes (land_lane.classify/effective) and its own ACTION text decide; its status text is
    never parsed. A STOPPED attempt is never WAITING TO LAND: the lane does not relaunch a stop at the same head, so
    only a new head (its finisher's) or the enqueue unit's re-arm lands it. `observed`: GitHub's open pull requests
    were read (an exit-0 attempt with none open is NOT QUEUED, closed; unobserved, the lane's record says ENQUEUED).
    `pr`: the branch's open pull request when it is open at ANOTHER head than the tip (lifecycle answers one at the tip
    first), so the evidence of the exit-0 arm names it instead of claiming that none is open."""
    since = '' if rv.covers(row.tip) else ' (later commits mechanical: main merged in, the DEVLOG stamp)'
    clean = f'{rep.name}: Status {rep.status}, Review CLEAN at {rv.sha[:12]} ({rv.reviewer}){since}'
    waiting = ('WAITING TO LAND', clean + '; the landing lane lands it (enqueue.py land)')
    latest = lane_latest(row, lane)
    if latest is None:
        return waiting
    import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, lazily)
    att, cls = latest
    if cls == 'running':
        return 'WAITING TO LAND', clean + f'; being landed (attempt {att["id"]}, pid {att.get("pid")})'
    if not at_tip(row, att):
        return waiting                                  # an attempt at another head: this tip was never tried
    rearm = (lane.rearms or {}).get(row.name) if lane else None
    tried = f'landing attempt {att["id"]} {land_lane.outcome(att)} ({att.get("verdict") or "no verdict line"})'
    if rearm and rearm.get('head') == row.tip:
        return 'WAITING TO LAND', (f'{clean}; {tried}, re-armed by the enqueue unit at this head '
                                   f'({rearm.get("why") or "no reason given"}): the lane lands it again')
    if cls == land_lane.STOPPED:
        return 'STOPPED', (f'{clean}; {tried}: {land_lane.ACTION[land_lane.STOPPED]}'
                           + (' [collected: the enqueue unit has dispatched its owner]' if att.get('collected') else ''))
    if cls == land_lane.DONE and observed:
        # lifecycle() read every OPEN pull request first: one at this tip in the queue is ENQUEUED and one out of it NOT
        # QUEUED there, so an observed read that reaches here holds NO open pull request for a branch whose work is not
        # on main: it was closed without merging (the lane's queue watch alerts the operator).
        open_at = (f'its pull request #{pr.number} is open at {pr.head[:12]}, not at this tip ({pr.url}; was its head '
                   f'moved by hand?)' if pr else
                   'no pull request is open for it and its work is not on main (closed by hand?)')
        return 'NOT QUEUED', f'{tried} at this tip, but {open_at}; {land_lane.watch_text(att)}'
    if cls == land_lane.DONE:
        return 'ENQUEUED', (f'{tried} at this tip: its pull request went to the merge queue (GitHub not observed: '
                            'the lane\'s record says so): it lands when the queue merges it')
    return 'WAITING TO LAND', f'{clean}; {tried}: {land_lane.ACTION[cls]}'


def stamp_held(row: Row) -> bool:
    """The row's review stamp covers its tip (stamp_covers, measured by survey(): the stamp names the tip, or it holds
    there)."""
    rv = row.report.review if row.report else None
    return bool(rv) and (rv.covers(row.tip) or row.review_holds)


def findings_open(row: Row) -> bool:
    """A finished report on a branch not on main whose review stamp says FINDINGS and covers the tip (stamp_held): the
    findings are unanswered, whatever the report's age. THE one statement of it: finisher_due reads it, and lifecycle()
    reads it before its stale-report arm, so an old report with findings never reads "land it"."""
    rep = row.report
    return bool(row.content not in LANDED_CONTENT and rep and rep.finished
                and rep.review and rep.review.verdict == 'FINDINGS' and stamp_held(row))


def finisher_due(row: Row) -> bool:
    """A finished branch, not on main, whose branch review stamped FINDINGS at its tip: the planner owns its finisher
    (plan_wave.plan's FINDINGS arm, the same stamp_covers test), so the branch lands once that finisher has answered
    the findings, and everything it contains lands with it (contained()). Its row is a DECISION:
    nothing else decides it."""
    return row.state == 'DECISION' and findings_open(row)


def finisher_answers(row: Row) -> bool:
    """A DECISION row a finisher answers with no decision to make: its review findings (finisher_due), or a branch the
    planner continues (reports.planner_continues). The loop's chooser sends every other DECISION row to a `decide`
    unit (next_unit.triage); an unfinished branch whose lead is already landed is superseded, and that is a judgment."""
    return finisher_due(row) or (row.state == 'DECISION' and planner_continues(row.report, row.named))


def lane_closes(row: Row) -> bool:
    """The landing lane's `close_tip` closes the row's tip (DESIGN-landing-pipeline.md section 8.3, `jobs.subjects`): a
    finished report names a head, the tip is past it (`report_since`), the branch has a worktree to gate it in, and its
    newest job did not end short of DONE (`ended`: an agent that stopped BLOCKED, or was parked by its recovery, left the
    tip for a judgment, jobs.ended_short). A commit past the report's head is the lane's to describe, never a judgment."""
    return bool(row.report and row.report.finished and row.report.head and row.report_since and row.worktree and row.tip
                and not row.foreign and not row.ended)


def shelved_rows(rows: list[Row], shelved: dict[str, str] | None) -> None:
    """THE SHELVED TRAINS (DESIGN-landing-pipeline.md section 7.4), before lifecycle() reads them: each row whose branch
    is a train's whose report is shelved (`shelved`: train.shelved_branches) names that report (`Row.shelved`), and the
    members whose newest report is turned back under `## Train PARKED` naming that branch (`Row.takers`,
    Report.parked_by): they still take its own commits, which are on no other branch until they do."""
    taking: dict[str, list[str]] = {}
    for r in rows:
        if r.report and r.report.parked_by:
            taking.setdefault(r.report.parked_by, []).append(r.name)
    for r in rows:
        r.shelved = (shelved or {}).get(r.name, '')
        r.takers = tuple(sorted(taking.get(r.name, ()))) if r.shelved else ()


def jobs_ended(rows: list[Row], lane_jobs: list[jobs_mod.Job]) -> None:
    """Each row whose branch's newest job ended short of DONE carries it (`Row.ended`, jobs.ended_short), before
    lifecycle() reads lane_closes: the survey and the jobs step (jobs.subjects) read the one rule."""
    for r in rows:
        if (job := jobs_mod.ended_short(r.name, lane_jobs)) is not None:
            r.ended = f'{job.id} ended {job.outcome}'


def parked(row: Row) -> bool:
    """A subject the lane parked: DECISION's one meaning (DESIGN-landing-pipeline.md section 7.4), the `decide` unit's.
    A DECISION row no finisher answers (`finisher_answers`) and whose tip the lane does not close (`lane_closes`), or a
    branch an abandon record ends (`abandoned`). A parked branch a job has reads IN FLIGHT instead (`job_rows`)."""
    return bool(row.abandoned) or (row.state == 'DECISION' and not finisher_answers(row) and not lane_closes(row))


def job_rows(rows: list[Row], lane_jobs: list[jobs_mod.Job], cdir: pathlib.Path, now: float,
             stands: Callable[[jobs_mod.Job], bool] = jobs_mod.runner_stands) -> None:
    """A PARKED row a job has reads IN FLIGHT (DESIGN-landing-pipeline.md section 7.5): its newest job (jobs.holding:
    with no outcome, alive or resumable, a `decide` job whose DONE the lane has not closed yet, or a review-lane finisher
    that ENDED with the head moved, jobs.exit_answer, the lane has not closed yet) is a decision already
    taken on it (the `decide` unit's FINISH, `jobs.py decide`), so it is that job's until the lane closes its DONE
    (jobs.subjects): no `decide` unit is asked about it, the planner holds its notes (inflight.IDLE_STATES), no hold
    weighs it (landing_states.UNHELD). A job that ended BLOCKED leaves it the `decide` unit's again. A turned-back
    branch's own rule reads a live job itself (jobs.turn_back: TURNED BACK while one is alive). Every row a job has
    carries it (`Row.job`), whatever its state: hold_rows holds none of them."""
    for r in rows:
        job = jobs_mod.holding(cdir, r.name, now, lane_jobs, stands)
        r.job = job.id if job is not None else ''
        if parked(r) and job is not None:
            r.state, r.why = 'IN FLIGHT', (f'job {job.id} ({job.role}) has it: '
                                           + (f'it ENDED at {str(job.end_head)[:12]}, past the head it was given, and '
                                              'the lane closes it at its tip' if jobs_mod.exit_answer(job) else
                                              'it returned DONE, and the lane closes it at its tip' if job.outcome else
                                              'alive' if jobs_mod.alive(job, now, stands) else
                                              'registered and not started: the review lane starts it'
                                              if not jobs_mod.started(job) else
                                              'dead with no result, so the jobs step resumes it') + '; ' + evidence(r))


def findings_handed_back(cdir: pathlib.Path, branch: str, tip: str | None) -> bool:
    """Has the review lane handed `branch`'s review findings back to the planner at `tip`: ATTEMPT_LIMIT of its findings
    finishers ended there with the head unchanged, recorded as a FINDINGS hold (review_lane.plan_findings
)? It lasts while the branch is at that head, collected or not: the planner plans that finisher."""
    return any(h.get("kind") == coord.REVIEW_LANE_FINDINGS and h["branch"] == branch and same_commit(h.get("head"), tip)
               for h in coord.review_lane_holds(cdir))


def lane_findings_file(row: Row, cdir: pathlib.Path) -> str | None:
    """The findings file the REVIEW LANE answers for `row`, or None (the planner's, or nothing to answer).
    For a DECISION whose review FINDINGS stamp covers its tip (finisher_due), with a worktree and a report for a finisher
    to work in, and a last verdict a review finisher can still answer (review_findings.finisher_due: not the capped round,
    which the next wave's finisher takes), not handed back to the planner at its tip (`findings_handed_back`: the
    coordination directory `cdir`'s holds). No rolling wave answers findings of its own (the landing
    driver's review lane is the only review finisher), so the lane is the one answerer short of the planner.
    THE one statement of who answers a FINDINGS branch: the survey row the review lane reads (land_lane.row_dicts) and the
    planner's `lane_findings` (plan_wave) both call it, so exactly one of the lane and the planner dispatches a finisher."""
    import review_findings  # noqa: PLC0415  (scripts/orchestrator: the one reader of a findings file)
    if not (finisher_due(row) and row.worktree and row.report and row.report.review and row.report.review.file) \
            or findings_handed_back(cdir, row.name, row.tip):
        return None
    file = row.report.review.file
    return file if review_findings.finisher_due(review_findings.last_verdict(pathlib.Path(file))) else None


def foresee_queued(prs: dict[str, PullRequest] | None, repo=REPO) -> dict[str, git_merge.Foreseen]:
    """{branch: Foreseen} for each pull request in the merge queue whose head conflicts with main plus the entries ahead
    of it that stay: the queue's own build, simulated on the facts the survey read
    (git_merge.foresee_queue). The queue removes such an entry for `merge_conflict` with no failed
    run, so nothing else sees it before it happens. {} when GitHub was not observed or nothing is queued."""
    entries = sorted(((pr.position, b, pr.head) for b, pr in (prs or {}).items() if pr.in_queue and pr.position and pr.head))
    return git_merge.foresee_queue(repo, 'origin/main', [(b, head) for _, b, head in entries]) if entries else {}


def lifecycle(row: Row, *, in_flight_slugs: set[str], min_age: int, stale_hours: float = 24,
              live: Callable[[str | None], Holder] = live_holder,
              prs: dict[str, PullRequest] | None = None, lane: Lane | None = None,
              now: dt.datetime | None = None,
              foreseen: dict[str, git_merge.Foreseen] | None = None,
              lane_jobs: Iterable[jobs_mod.Job] = (),
              stamps: dict[str, Stamp] | None = None) -> tuple[str, str]:
    """THE lifecycle rule (module doc), as a pure function of what the survey measured: (state, the evidence). `lane`:
    the landing lane's view (land_lane.view: each branch's newest attempt and its class, the pending re-arms). `prs`:
    queue_facts.read's answer, None when GitHub was not observed (the git-only lifecycle). `now`:
    the time a NOT QUEUED row's wait is measured to (default: now). `foreseen`: foresee_queued's answer. `lane_jobs`:
    the coordination directory's jobs (jobs.load), which a TURNED BACK branch's owner step reads (jobs.turn_back).
    `stamps`: the train lane's stamp rounds (train_lane.stamp_rounds: {branch: its newest round})."""
    if (held := live(row.lock)).kind is not None:
        return 'IN FLIGHT', f'worktree locked by {lock_owner(held.reason or "")}'
    pr = (prs or {}).get(row.name)
    if pr and row.content not in LANDED_CONTENT:
        if pr.in_queue and (fs := (foreseen or {}).get(row.name)) and (not row.tip or row.tip == pr.head):
            where = f'the entries ahead of it ({", ".join(fs.ahead)})' if fs.ahead else 'main'
            return 'BOUNCED', (f'pull request #{pr.number} is in the merge queue, but its head CONFLICTS with {where} '
                               f'({", ".join(fs.files[:4])}): the queue will remove it for merge_conflict with no failed run '
                               f'(a FORESEEN CONFLICT, kb/Work PB3723), so ONE finisher brings {"those heads" if fs.ahead else "main"} '
                               f'in now, while they are still queued, from `land_lane.py conflict-brief {row.name}` ({pr.url})')
        if pr.in_queue:
            return 'ENQUEUED', f'pull request #{pr.number} is in the merge queue ({pr.url}): it lands when the queue merges it'
        at_head = not row.tip or row.tip == pr.head
        finisher = ('ONE finisher fixes the branch and returns DONE; its new tip is reviewed before enqueue.py land '
                    'takes it (kb/Work PB3023)')
        if at_head and (red := pr.red):
            return 'BOUNCED', (f'pull request #{pr.number}\'s required check {red.name} FAILED on its head before the '
                               f'merge queue took it ({red.conclusion.lower()}, workflow run {red.run}; {pr.url}), so it '
                               f'cannot enter the queue at this head (kb/Work PB3096, PB3527): {finisher}')
        if at_head and pr.conflicts:
            return 'BOUNCED', (f'pull request #{pr.number} conflicts with main (merge state DIRTY; {pr.url}): GitHub '
                               f'cannot queue it until the branch brings main in, which no re-run or reopen does '
                               f'(kb/Work PB3527 review R1-5; MANDATORY-PRACTICES L12): {finisher}')
        if pr.bounced and at_head:
            return 'BOUNCED', (f'pull request #{pr.number} was removed from the merge queue ({pr.bounced}; {pr.url}): '
                               f'{finisher}')
        import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, lazily)
        latest = lane_latest(row, lane)
        # A pull request is handed to the queue AT ONE HEAD: auto-merge on is GitHub's promise to queue THAT head, and
        # with auto-merge off only the lane's ENQUEUED attempt at this tip says it was handed. So NOT QUEUED reads only
        # a pull request AT THE BRANCH'S TIP: a pull-request state is read against the head it was observed at.
        # One at an older head (a finisher's fix committed locally, the push still to come) is the OLD
        # landing's, whatever that head's health. A head that cannot be queued (it conflicts with main, a required
        # check failed on it, the queue removed it) promises nothing (a finisher's tip on a CONFLICTING
        # auto-merge pull request read ENQUEUED, then NOT QUEUED, for ever); a healthy one promises only ITS commits,
        # never the tip's, so waiting on it would land the old head and leave the fix for a second landing. The branch
        # reads by its report again: WAITING FOR REVIEW until the tip is reviewed, then WAITING TO LAND, and
        # `enqueue.py land` pushes the tip onto the same pull request and queues it (the queue watch reads the moved
        # head as a new landing: watch_step). An old head would read NOT QUEUED, which neither the
        # lane's candidates nor the enqueue unit acts on, and would strand a re-armed, reviewed-CLEAN tip.
        if at_head and (pr.auto_merge_at or (latest and latest[1] == land_lane.DONE and at_tip(row, latest[0]))):
            return not_queued(row, pr, lane, now or dt.datetime.now(dt.timezone.utc))
    slug = next((s for s in sorted(in_flight_slugs) if re.match(re.escape(s) + r'(?![a-z0-9])', row.name.lower())), None)
    if slug:
        return 'IN FLIGHT', f'dispatch ledger: group {slug} is still in flight'
    fresh = row.age_min < min_age
    touched = f'changed {row.age_min:.0f} min ago, too recent to judge with --min-age {min_age}'
    if row.content == 'DETACHED':
        import train_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, through enqueue)
        if use := train_lane.lane_worktree_use(row.worktree or ''):
            return 'IN FLIGHT', (f"the train lane's own {use} worktree (train_lane.lane_worktree): it checks it out at the "
                                 f"head each {use} needs, under a lease while one runs; the lane's, never a decision")
        return ('IN FLIGHT', touched) if fresh else (
            'DECISION', f'detached worktree at {row.last_commit}, idle {row.age_min / 60:.1f} h'
            + (f', {_count(row.dirty, "uncommitted path")}' if row.dirty else '') + ': remove it when no fleet reads it')
    # LANDED is "its work is on main", so it needs a branch that HAD work: LANDED content (not an ancestor, yet merging it
    # changes nothing) always did, and a MERGED tip off main's own line is a commit a pull request brought in. A MERGED tip ON
    # that line (a branch cut from main a moment ago, or fast-forwarded to it) carries nothing, so the age alone keeps it
    # IN FLIGHT while it is fresh. The age guards DELETION, never the classification: a merged branch touched a minute ago
    # reads LANDED and `apply` keeps it until --min-age.
    if row.content in LANDED_CONTENT and not row.dirty and (not fresh or not row.on_main_line):
        return 'LANDED', (f'{row.content}{f" ({row.how})" if row.how else ""}: its work is on main; --apply deletes it'
                          + (f' once it is idle {min_age} min; it {touched}' if fresh else ''))
    if row.shelved:
        # A TRAIN THAT IS OVER (DESIGN-landing-pipeline.md section 7.4): its train report is shelved (a RED train or
        # subset, or a released train parked), so nothing lands its branch and its members ride later trains on their
        # own branches. The lane closes it: no unit is asked, and the age guards the deletion alone
        if row.takers:
            # ... but its own commits are on no other branch until each member turned back under `## Train PARKED`
            # (train.park_released) takes them: the members' finisher jobs are the owners, and `apply` keeps it
            return landing_states.SHELVED, (f'{row.shelved}: the train report is shelved, so the train is over; '
                                            f'--apply keeps it while {", ".join(row.takers)} still take its own '
                                            'commits (turned back under `## Train PARKED`)')
        return landing_states.SHELVED, (f'{row.shelved}: the train report is shelved, so the train is over and its '
                                        'members ride later trains on their own branches; --apply deletes it'
                                        + (f' once it is idle {min_age} min; it {touched}' if fresh else ''))
    rep = row.report
    if row.content not in LANDED_CONTENT and rep and rep.finished:
        # A FINISHED report (reports.Report.finished) decides the branch only where it COVERS the tip: its HEAD is the
        # tip, or every commit after it is mechanical (unreviewed_since, the coverage rule of the review stamp and of
        # `enqueue.py land`). Never the report's age (enqueue.py's merge and DEVLOG stamp postdate it).
        if rep.lead_terminal:
            return 'DECISION', (f'{rep.name}: {rep.status}, but {rep.lead} is already landed: superseded (its work '
                                'reached main through another branch); confirm nothing unique remains, then delete it; '
                                + evidence(row))
        if rep.age_min > stale_hours * 60 and not findings_open(row):   # an old report WITH findings is the finisher's, below
            return 'DECISION', (f'{rep.name}: {rep.status} {rep.age_min / 60:.0f} h ago and never landed (over '
                                f'{stale_hours:g} h): land it or record why not; ' + evidence(row))
        uncovered = ('the report names no HEAD and carries no review stamp, so it describes no commit of the branch'
                     if not rep.head else
                     f'the report\'s HEAD {rep.head[:12]} is not a commit of this branch' if row.report_since is None else
                     f'{_count(len(row.report_since), "commit")} since the report\'s HEAD {rep.head[:12]} that no report '
                     f'describes (newest {row.report_since[0][:12]}): '
                     + ('the landing lane gates the tip and writes the report (lane_closes, DESIGN-landing-pipeline.md '
                        'section 8.3)' if lane_closes(row) else
                        f'its newest job {row.ended} short of DONE, so no lane closes it' if row.ended else
                        'no worktree to gate it in, so no lane closes it')
                     if row.report_since else '')
        if uncovered:
            return ('IN FLIGHT', touched) if fresh else ('DECISION', f'{rep.name}: {rep.status}, but {uncovered}; '
                                                         + evidence(row))
        rv = rep.review
        covered = stamp_held(row)
        if covered and rv.verdict == 'CLEAN':
            return landing_state(row, rep, rv, lane, observed=prs is not None, pr=pr)
        if covered and rv.verdict == 'FINDINGS':
            late = (f' (the report is {rep.age_min / 60:.0f} h old: the finisher is overdue, the landing is not)'
                    if rep.age_min > stale_hours * 60 else '')
            return 'DECISION', (f'{rep.name}: {rep.status}, but its branch review found {_count(rv.findings, "finding")} '
                                f'({rv.file}): a finisher answers them: the review lane starts it (lane_findings_file, kb/Work '
                                f'PB6578), else the next wave plans it (plan_wave.py, kb/Work PB3027){late}; ' + evidence(row))
        unreviewed = ('no review stamp' if rv is None else
                      f'Review {rv.verdict} at {rv.sha[:12]}, but the branch is at {row.tip[:12] or "?"}')
        return 'WAITING FOR REVIEW', (f'{rep.name}: Status {rep.status}, {unreviewed}: one cobol-reviewer reviews it (the '
                                      'review skill\'s branch form, kb/Work PB3027)')
    if (row.content not in LANDED_CONTENT and rep and (rep.ready or rep.unstamped) and same_commit(rep.head, row.tip)
            and not rep.lead_terminal):
        # THE TRAIN'S INPUT (kb/Work PB6357 item 1): an implementer's READY report whose HEAD is the tip, the one head
        # the train lane takes it at (train.ready_branches, or train.unstamped_branches to stamp it, by the same
        # reports.same_commit). It runs no whole-population gate and takes no review of its own; train.py gates it once
        # with its siblings
        if rep.unstamped:
            # no READY stamp at its HEAD: the train lane stamps it before a train carries it (train_lane.ensure_stamps),
            # the lane's work while it stamps, never a stall; a stamp the lane PARKED waits for a hand: a decision
            st = (stamps or {}).get(row.name)
            st = st if st is not None and same_commit(st.head, rep.head) else None
            if st is not None and st.phase == 'PARKED':
                parked = (st.parked or {}).get('why')
                return 'DECISION', (f'{rep.name}: READY with no ready-check at its HEAD, and the train lane PARKED '
                                    f'its stamp after {st.tries} stamp(s): {parked}: fix the cause, then stamp the '
                                    'report (ready.py stamp) or report READY at a new head; ' + evidence(row))
            if st is not None and st.phase:
                return 'READY', (f'{rep.name}: READY, being stamped by the train lane (ready.py stamp, try {st.tries}, '
                                 f'{st.phase}): a train carries it once it is stamped')
            return 'READY', (f'{rep.name}: READY with no ready-check at its HEAD: the train lane stamps it (ready.py stamp, '
                             'started detached by train_lane.ensure_stamps), then a train carries it')
        return 'READY', f'{rep.name}: READY, waits for a train (train.py plan; kb/Work PB6357)'
    if row.content not in LANDED_CONTENT and rep and rep.turned_back and rep.head and not rep.lead_terminal:
        # TURNED BACK (DESIGN-landing-pipeline.md section 7.4): a lane turned the READY report SPLIT, so the implementer's
        # work is done and the lane's own finisher job owns the branch (jobs.turn_back, the one rule), whatever the
        # worktree's age, until the lane parks it: then it is a DECISION, the `decide` unit's. A branch with no
        # worktree has nowhere to start its finisher in: parked, said
        tb = jobs_mod.turn_back(row.name, rep.head, rep.turn_backs, lane_jobs,
                                (now or dt.datetime.now(dt.timezone.utc)).timestamp())
        said = f'{rep.name}: SPLIT by a lane under `{rep.turned_back}`'
        if tb.step == 'PARKED':
            return 'DECISION', f'{said}, and {tb.why}: the lane parked it; ' + evidence(row)
        if not row.worktree and tb.step == 'START':
            return 'DECISION', (f'{said}, and no worktree holds the branch to start its finisher job in: the lane '
                                'parked it; ' + evidence(row))
        return 'TURNED BACK', f'{said}: {tb.why}'
    if fresh:
        return 'IN FLIGHT', touched
    if row.content not in LANDED_CONTENT and rep and (rep.ready or rep.unstamped) and not rep.lead_terminal:
        # A READY report the tip moved past, by any commit (a mechanical one too): no train takes it. Its owner step in
        # the design is the landing lane's close_tip (DESIGN-landing-pipeline.md sections 7.4 and 8.3), which takes a
        # finished report alone (jobs.subjects), so it reads as a finished report's uncovered tip does: IN FLIGHT while
        # fresh, then a DECISION naming the commits since the HEAD (`report_since`)
        past = ('the report names no HEAD, so it describes no commit of the branch' if not rep.head else
                f'its HEAD {rep.head[:12]} is not a commit of this branch' if row.report_since is None else
                f'{_count(len(row.report_since), "commit")} since its HEAD {rep.head[:12]} that no report describes '
                f'(newest {row.report_since[0][:12]})' if row.report_since else
                f'the tip is past its HEAD {rep.head[:12]} by mechanical commits only (a clean merge of main, a '
                'register-only commit)')
        return 'DECISION', (f'{rep.name}: READY, but {past}, and the train lane takes a READY branch only at its '
                            'report\'s HEAD (train.ready_branches); ' + evidence(row))
    return 'DECISION', evidence(row)


def evidence(row: Row) -> str:
    ev = [row.content + (f' ({_count(len(row.absent), "added file")} absent from main, e.g. {row.absent[0]})' if row.absent else '')
          + (f' (names not on main: {" ".join(row.lost[:5])})' if row.content == 'CHECK' else ''),
          f'{_count(row.ahead, "commit")} ahead', f'idle {row.age_min / 60:.1f} h', f'last: {row.last_commit}']
    if row.origin:
        ev.insert(0, 'a branch of origin' + (' that origin moved on past its local branch' if row.name.startswith('origin/')
                                             else ' with no local branch') + ' (kb/Work PB3413)')
    if row.dirty:
        ev.append(f'{_count(row.dirty, "uncommitted path")} in its worktree')
    if row.lock is not None:
        ev.append(f'stale lock ({row.lock})')
    rep = row.report
    ev.append(f'{rep.name}: {rep.status or "no status"} ({rep.lead} {"landed" if rep.lead_terminal else "open"})'
              if rep else (row.refused or 'no fix-lane report names it'))
    return '; '.join(ev)


def note_terminal(work_dir: pathlib.Path | None = None) -> Callable[[str], bool]:
    """`terminal(note id)`: the note is landed or retired (work.py's one frontmatter reader and status set)."""
    sys.path.insert(0, str(REPO / 'scripts' / 'spec'))
    import work  # noqa: PLC0415
    status = {i.get('id'): i.get('status') for i in (work.load(work_dir) if work_dir else work.load())}
    return lambda n: status.get(n) in work.TERMINAL_STATUSES


def in_flight_slugs(coord_dir: pathlib.Path | None, terminal: Callable[[str], bool],
                    reports_dir: pathlib.Path | None = None) -> set[str]:
    """The `w<wave><letter>` slugs of the dispatch-ledger wave groups still in flight, by the planner's own liveness rule
    (inflight.inflight_file_sets, source 3: a group with a note that is not landed or retired and that no report in
    `reports_dir` answers), read from its `meta` (each entry's recorded slug), never parsed back out of
    an owner label. A dispatch made without a rendered group has no ledger entry; its worktree is
    caught by its live lock or its recency instead."""
    from inflight import inflight_file_sets  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, lazily)
    from reports import load_reports  # noqa: PLC0415
    meta: dict[str, dict] = {}
    inflight_file_sets(coord_dir=coord_dir, with_git=False, terminal=terminal, meta=meta,
                       reports=load_reports(reports_dir) if reports_dir else ())
    return {m['slug'] for m in meta.values() if m.get('slug')}


def live_survey(repo=REPO, *, coord_dir: pathlib.Path | None = None, reports_dir: pathlib.Path | None = None,
                terminal: Callable[[str], bool] | None = None, min_age: int = 180, stale_hours: float = 24,
                live: Callable[[str | None], Holder] = live_holder, gh=None,
                prs: dict[str, PullRequest] | None | object = UNREAD, fetching: Future | None = None,
                account: str | None | object = MINE) -> list[Row]:
    """THE lifecycle as every production reader takes it: this module's main, the landing lane (land_lane.survey) and
    the planner's file-set partition (plan_wave.main) all call this, never `survey` with arguments of their own, so
    each reads the fix-lane reports, the dispatch ledger's in-flight slugs and the OPEN PULL REQUESTS the same way. A
    reader that surveyed without the pull requests could never see ENQUEUED from GitHub or BOUNCED at all, and would
    plan over a branch the merge queue rejected as if it were still queued.
    `gh`: queue_facts.read's runner (a self-test fake). `prs`: the pull requests the caller already read with
    queue_facts.read on this pass (the landing lane's tick, whose queue watch reads the same facts; None when that read
    was not observed), else (UNREAD) read here. The caller fetches origin first when it needs a current main.
    A note's landed-or-retired status is read from `repo`'s own register: the landing lane's tick of
    another checkout (`land_lane.py tick --repo`) read THIS script's checkout's register instead.
    `fetching`: the caller's `git fetch` of origin still running (main starts it first): the register, the reports and the
    ledger are read while it runs, and it is awaited before the survey reads a ref.
    `account`: the account lane the survey is read FOR (assign_owners): default (MINE) the lane this
    process runs as (owner.mine over `coord_dir`), so each account's lanes and planner read the other's branches OTHER
    ACCOUNT; None reads no owner at all (a self-test of the lifecycle alone)."""
    with ThreadPoolExecutor(max_workers=1) as reader:   # the `gh` round trip (~2 s) starts first and overlaps everything below
        pulls = reader.submit(queue_facts.read, gh) if prs is UNREAD else prs
        terminal = terminal or note_terminal(pathlib.Path(repo) / 'kb' / 'Work')
        rdir = reports_dir or coord.reports_dir(str(coord_dir) if coord_dir else None)
        reports = report_index(rdir, terminal)
        refused = refused_reports(rdir)
        slugs, chains = in_flight_slugs(coord_dir, terminal, rdir), chain_records(coord_dir, terminal)
        cdir = pathlib.Path(coord_dir) if coord_dir else coord.coord_path()
        from train import shelved_branches  # noqa: PLC0415  (scripts/orchestrator: it imports enqueue, as the survey does)
        shelved = shelved_branches(rdir, cdir)
        if fetching:
            fetching.result()
        return survey(repo, reports=reports, refused=refused, slugs=slugs, chains=chains,
                      min_age=min_age, stale_hours=stale_hours, live=live, coord_dir=coord_dir, prs=pulls,
                      account=owner_mod.mine(cdir) if account is MINE else account, terminal=terminal, shelved=shelved)


def survey(repo=REPO, *, prs: dict[str, PullRequest] | None | Future, reports: list[IndexedReport] = (),
           refused: list[RefusedReport] = (),
           slugs: set[str] = frozenset(), min_age: int = 180, stale_hours: float = 24,
           live: Callable[[str | None], Holder] = live_holder, coord_dir: pathlib.Path | None = None,
           chains: Iterable[ChainRecord] = (), account: str | None,
           terminal: Callable[[str], bool] | None = None, shelved: dict[str, str] | None = None) -> list[Row]:
    """Every local branch but main, every branch of origin (Row.origin) and every detached worktree, measured and given its lifecycle state. `prs`:
    {branch: its open pull request into main} (queue_facts.read), or None when GitHub was not observed (the git-only
    lifecycle); REQUIRED so no caller reads a git-only lifecycle by omission; production readers call live_survey, and
    a self-test passes its own (None is an explicit offline, {} an observed "no pull request is open"). A `prs` that is a
    Future (live_survey's read, running beside this survey's git work) is awaited where the lifecycle first needs it.
    `account`: the account lane the survey is read for (assign_owners), REQUIRED like `prs`; None reads
    no owner (a self-test of the lifecycle alone). `terminal(note id)`: whether a note is landed or retired, for each
    unlanded row's `named`; None names no note (a self-test that plants no register). `shelved`: {train branch: its
    shelved report} (train.shelved_branches over the reports directory; None: no train is read shelved).
    `refused`: reports.refused_reports, the files that look like a report and that REPORT_NAME refuses: a row with no
    report that one names says so (Row.refused), never only "no report".

    THE SLOW READS RUN CONCURRENTLY (the SessionStart hook runs this survey): every worktree's `git status`
    (~1 s each on a 48,000-file tree, 80 trees), the `git grep` of main's names and the pull-request read start at once
    on one pool of SURVEY_WORKERS threads, each result is taken where a row first needs it, and the per-row coverage
    checks (merge-tree, diff-tree) run on the pool too instead of one after another."""
    pool = ThreadPoolExecutor(max_workers=SURVEY_WORKERS)
    names_read = pool.submit(main_names, repo)
    trees = worktrees(repo)
    by_branch = {t.branch: t for t in trees if t.branch}
    common = capacity.git_common_dir(pathlib.Path(repo))  # the one reader of it

    # Every branch's tip and last-commit line from ONE `git for-each-ref`, and the ancestry every row reads (MERGED, the
    # count ahead, the review's coverage, contained(), carrying_findings()) from ONE graph: never a `rev-parse`,
    # `log -1`, `rev-list --count` or `merge-base` per branch (they were most of the 3,048 git processes
    # of this script's self-test).
    refs = {}
    for line in git.run('for-each-ref', 'refs/heads',
                        '--format=%(refname:short)%00%(objectname)%00%(objectname:short) %(committerdate:short) %(subject)', cwd=repo, check=False).stdout.splitlines():
        b, tip, last = line.split('\0', 2)
        if b != 'main':
            refs[b] = (tip, last[:90])
    graph = branch_graph(list(refs), repo)
    # the branches of ORIGIN with no local branch to carry their lifecycle, or holding commits their
    # local branch does not: each gets a row of its own (below). The graph reads their tips in one more batch.
    origin = origin_branches(repo)
    graph.extend(ORIGIN_REFS + b for b, (tip, _, _) in origin.items() if (b not in refs or refs[b][0] != tip))
    remote_rows = {}    # row name -> (origin branch, tip, last, committer time)
    for b, (tip, last, when) in origin.items():
        if b not in refs:
            remote_rows[b] = (b, tip, last, when)
        elif refs[b][0] != tip and (graph.on_base(tip) or tip not in graph.beyond(refs[b][0])):
            remote_rows[f'origin/{b}'] = (b, tip, last, when)   # origin moved on past (or away from) the local tip
    reports = list(reports)
    detached = [t for t in trees if not t.branch]
    dirty_read = {t.path: pool.submit(uncommitted, t.path) for t in trees if t.branch in refs or not t.branch}
    names = names_read.result()
    # every other name a row asks the graph about, resolved in the same single process as a batch
    graph.names(*{x for r in reports for x in (r.head, r.review.sha if r.review else None) if x},
                *{t.head for t in detached if t.head})

    def measure(b: str) -> Row:
        tip, last = refs[b]
        kind, absent, lost, how = classify(b, names, graph, repo, coord_dir)
        named = () if terminal is None or kind not in ('UNLANDED', 'CHECK') else own_named(graph, tip, terminal)
        t = by_branch.get(b)
        stamps = [common / 'logs' / 'refs' / 'heads' / b]
        dirty = 0
        if t:
            stamps += [worktree_git_dir(t.path) / 'logs' / 'HEAD', pathlib.Path(t.path) / 'STATUS.md']
            dirty = dirty_read[t.path].result()
        path = t.path if t else None
        report = newest_report(reports, b, path)
        misses = [] if report else [m.message for m in refused if newest_report([m], b, path)]
        return Row(b, kind, absent, lost, len(graph.beyond(tip)), path, t.lock if t else None, dirty,
                   age_minutes(*stamps), last, report, how=how, tip=tip, refused='; '.join(misses),
                   on_main_line=kind == 'MERGED' and graph.on_base_line(tip), named=named)

    shown = {}
    valid = sorted({sha for t in detached if t.head and (sha := graph.sha(t.head))})
    if valid:   # every detached worktree's last-commit line from ONE `git log --no-walk`; an unreadable head reads ''
        for line in git.run('log', '--no-walk=unsorted', '--format=%H %h %cs', *valid, cwd=repo,
                            check=False).stdout.splitlines():
            sha, _, rest = line.partition(' ')
            shown[sha] = rest

    def measure_detached(t: Tree) -> Row:
        dirty = dirty_read[t.path].result()
        last = shown.get(graph.sha(t.head) or '', '') if t.head else '?'
        return Row(f'(detached) {pathlib.PurePath(t.path).name}', 'DETACHED', [], [], 0, t.path, t.lock, dirty,
                   age_minutes(worktree_git_dir(t.path) / 'logs' / 'HEAD', pathlib.Path(t.path) / 'STATUS.md'), last)

    def measure_origin(name: str) -> Row:
        """A branch of origin, measured as a local one is: its content against origin/main, by the same
        classify(). It has no worktree, no lock, no report (nothing runs in it, and a report is about a branch a
        worktree holds) and no uncommitted edit, so it reads LANDED or a DECISION (or ENQUEUED and the like when a
        pull request of it is open), and its age is its tip's commit time."""
        branch, tip, last, when = remote_rows[name]
        ref = ORIGIN_REFS + branch
        kind, absent, lost, how = classify(ref, names, graph, repo, coord_dir)
        return Row(name, kind, absent, lost, len(graph.beyond(tip)), None, None, 0, max(0.0, (time.time() - when) / 60),
                   last, None, how=how, tip=tip, on_main_line=kind == 'MERGED' and graph.on_base_line(tip), origin=ref)

    # subprocess-bound (~1-3 s a branch, 35 s for 29 one by one): measured on the pool the statuses already run on
    rows = (list(pool.map(measure, refs)) + list(pool.map(measure_detached, detached))
            + list(pool.map(measure_origin, remote_rows)))
    import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back; its attempt reader, never its text)
    lane = land_lane.view(pathlib.Path(coord_dir) if coord_dir else coord.coord_path())
    lane_jobs = jobs_mod.load(pathlib.Path(coord_dir) if coord_dir else coord.coord_path())
    import train_lane  # noqa: PLC0415  (scripts/orchestrator: its stamp rounds, read as the landing lane's view is)
    stamps = train_lane.stamp_rounds(pathlib.Path(coord_dir) if coord_dir else coord.coord_path())
    prs = prs.result() if isinstance(prs, Future) else prs
    queue_foreseen = foresee_queued(prs, repo)

    def coverage(r: Row) -> None:
        """The two coverages lifecycle() reads of a row NOT on main (stamp_held, findings_open and the report arms all
        sit below the LANDED_CONTENT return): the review stamp's, and the report's (`report_since`) for exactly the
        reports an arm reads it for, a finished one and a READY one. A LANDED row's `review_holds` stays False, and its
        merge-tree and diff-tree reads are never made: for a repository holding a hundred landed branches they are most
        of the survey."""
        if r.content in LANDED_CONTENT:
            return
        rv = r.report.review if r.report else None
        if rv:
            r.review_holds = review_holds(rv, r.tip, repo=repo, graph=graph)
        if r.report and (r.report.finished or r.report.ready or r.report.unstamped) and r.report.head and r.tip:
            r.report_since = report_since(r.report.head, r.tip, repo=repo, graph=graph)

    list(pool.map(coverage, rows))
    pool.shutdown()
    jobs_ended(rows, lane_jobs)   # before lifecycle() reads lane_closes
    shelved_rows(rows, shelved)   # before lifecycle() reads SHELVED
    for r in rows:
        r.state, r.why = lifecycle(r, in_flight_slugs=set(slugs), min_age=min_age, stale_hours=stale_hours, live=live,
                                   prs=prs, lane=lane, foreseen=queue_foreseen, lane_jobs=lane_jobs, stamps=stamps)
        if r.state == 'BOUNCED' and r.name in queue_foreseen and prs and r.name in prs and prs[r.name].in_queue:
            r.foreseen = (tuple((b, prs[b].head) for b in queue_foreseen[r.name].ahead)
                          or (('origin/main', 'origin/main'),))
    cdir = pathlib.Path(coord_dir) if coord_dir else coord.coord_path()
    job_rows(rows, lane_jobs, cdir, time.time())   # before the rules below read IN FLIGHT and DECISION
    contained(rows, graph, reports, pathlib.Path(repo) / 'kb' / 'Work', cdir)
    chain_links(rows, chains)   # before the landing holds below read WAITING TO LAND (kb/Work PB4396)
    import review_findings  # noqa: PLC0415  (scripts/orchestrator: the one reader of a findings file)
    scratch = (pathlib.Path(coord_dir) if coord_dir else coord.coord_path()) / 'scratch'
    stamped = [r.review.file for r in reports if r.review and r.review.file]
    found = review_findings.unanswered(review_findings.findings_files(scratch, also=stamped))
    for v in found:   # said on every survey (session-probe, the landing lane's log) until the operator repairs it
        if v['torn']:
            print(f'prune_worktrees: a findings file is TORN and holds every branch it names (review R5-1, R6-1): {v["torn"]}; '
                  f'the operator: {review_findings.remedy(pathlib.Path(v["file"]), v["line"])}', file=sys.stderr)
    carrying_findings(rows, graph, found, reports)
    carrying_landing_branch(rows, graph)
    hold_rows(rows, lane.held, abandon_records([r.name for r in rows], None, cdir), green_at_tip, terminal, graph,
              lambda b: land_lane.hold_abandon_note(cdir, b))
    if account is not None:   # LAST: every rule above reads the lifecycle a branch has for its owner
        assign_owners(rows, owner_mod.Accounts(account, coord.ledger_groups(scratch.parent),
                                               lambda b: newest_report(reports, b, None)))
    return rows


def assign_owners(rows: list[Row], accounts: owner_mod.Accounts) -> None:
    """THE OWNERSHIP PASS (owner.py): each row with a report gets its owning account lane (`owner`), and
    when THIS account (`accounts.mine`) must not act on it, `foreign` (OTHER ACCOUNT: another account owns it; OWNER
    UNKNOWN: its owner cannot be read, which is never read as this account's). A foreign row in a state someone of this
    account would act on (FOREIGN_OVER) reads that foreign state instead, its own state kept in `own_state` and its
    evidence, so this account's review, train and landing lanes take no such branch and the planner holds it as in
    flight (inflight.survey_states: neither state is finished work; plan_wave holds every foreign branch's unit).
    A LANDED row, and one with no report, keeps its state and has no owner to read."""
    for r in rows:
        if r.report is None or r.state == 'LANDED':
            continue
        r.owner = accounts.owner(r.report).lane or ''
        if not (f := accounts.foreign(r.report)):
            continue
        r.foreign = f[0]
        if r.state in FOREIGN_OVER:
            r.own_state, r.state, r.why = r.state, f[0], f'{f[1]}; for its owner it reads {r.state}: {r.why}'
    assign_integration_owners(rows, accounts.mine)


def assign_integration_owners(rows: list[Row], mine: str) -> None:
    """A hand integration (`integration-<slug>`) has no report of its own: it belongs to the account whose lane carries it
    (DESIGN-landing-pipeline.md section 6.2), the one account that owns every part it carries (`Row.carrier`). Parts of two
    accounts, or parts with no readable owner, leave it with no owner, which an alert names loudly (owner.alert_lane).
    An integration another account owns reads OTHER ACCOUNT as any foreign branch does."""
    for r in rows:
        if r.owner or r.report is not None or not landing_states.integration(r.name):
            continue
        parts = {p.owner for p in rows if p.carrier == r.name}
        if len(parts) != 1 or not (lane := next(iter(parts))):
            continue
        r.owner = lane
        if lane != mine:
            r.foreign = owner_mod.OTHER_ACCOUNT
            if r.state in FOREIGN_OVER:
                r.own_state, r.state = r.state, r.foreign
                r.why = (f'the `{lane}` account runs it, not this `{mine}` account (it carries branches of that account); '
                         f'for its owner it reads {r.own_state}: {r.why}')


def foreign_rows(rows: list[Row]) -> dict[str, str]:
    """{branch: why}: every branch THIS account's planner must not plan over because another account owns it or its owner
    cannot be read (Row.foreign, whatever its state: a SPLIT branch touched a minute ago reads IN FLIGHT and is still
    the other account's to finish). plan_wave holds such a branch's unit, as it holds a locked one."""
    def why(r: Row) -> str:
        if r.state == r.foreign:
            return f'{r.foreign}: {r.why}'
        if r.owner:
            return f'{r.foreign}: the `{r.owner}` account runs it, not this account ({r.state}: {r.why})'
        return f'{r.foreign}: ⛔ its owner cannot be read; {owner_mod.REMEDY} ({r.state}: {r.why})'
    return {r.name: why(r) for r in rows if r.foreign}


#: The states whose branch has an owner and lands, so a branch it contains that cannot land by itself lands through
#: it. STOPPED is one: its landing attempt stopped, the enqueue unit's finisher owns it.
CARRIER_STATES = ('IN FLIGHT', 'WAITING FOR REVIEW', 'WAITING TO LAND', 'STOPPED', 'ENQUEUED', 'NOT QUEUED', 'BOUNCED')


#: The states of a branch with NO clean review stamp at its tip that contained() can read as carried: a finished report
#: still WAITING FOR REVIEW (no stamp, or a stamp at an older head), and a DECISION, whatever its report says or whether
#: it has one. Every other state keeps its own lifecycle inside a carrier: a CLEAN stamp at the tip (WAITING TO LAND,
#: STOPPED) or a pull request (ENQUEUED, BOUNCED) is that branch's own landing, which nothing postpones.
CARRIED_STATES = ('DECISION', 'READY', 'WAITING FOR REVIEW')


def contained(rows: list[Row], graph: Ancestry, reports: list[IndexedReport], work_dir: pathlib.Path | None,
              cdir: pathlib.Path | None) -> None:
    """A branch that lands THROUGH another one is IN FLIGHT, not a decision, not a review and not a second landing: its
    tip is an ancestor of the tip of a fix-lane branch (one a report names) that is IN FLIGHT, waiting or STOPPED
    (CARRIER_STATES) or whose review ended FINDINGS (finisher_due: the planner owns its finisher, and everything it
    contains lands with that branch), and it carries NO clean stamp at its tip (CARRIED_STATES: a DECISION, or a
    finished report WAITING FOR REVIEW), so it cannot land by itself: an unreviewed checkpoint
    never lands alone. That is a branch a review finisher merged (the wave's
    finisher rewrites the report for its own branch; a later wave's finisher writes a new report and leaves the
    FINDINGS-stamped one behind), an unfinished predecessor its successor merged, and a DONE predecessor whose own
    review never ended (its reviewer hit its ceiling: NO-RESULT), which its successor's review covered with its own
    (a same-file successor merges its predecessor's branch, wf_rolling_wave.js successorNote). Reading that one WAITING FOR REVIEW sent a second reviewer over
    content already reviewed, whose findings would then hold the CLEAN successor.
    A branch reviewed CLEAN at its tip keeps its own lifecycle, contained or not: a same-file predecessor reviewed CLEAN is WAITING TO LAND and lands at once,
    its successor's pull request merging on top, where until then it read IN FLIGHT and waited for its successor (the
    train era's hold: wave 1118 kept six DONE branches of one chain off main for seven hours). Once the carrier lands,
    the content test reads a carried branch LANDED and --apply deletes it. Two names for one commit carry nothing.

    AN UNFINISHED (SPLIT, NOT STARTED) BRANCH IS CARRIED TOO: the planner reads one a finished branch
    contains (inflight.branch_carrier) or that another branch REPLAYS (inflight.branch_replays: the planner's own
    FINISH-FIRST pred tells a SPLIT successor to CHERRY-PICK its predecessor, so the successor is no descendant of it)
    as carried: under --drain it waits for the carrier, and otherwise its finisher's pred names the carrier (as for a
    carried FINDINGS branch). Either way the work lands through the carrier, and the survey listed it as a DECISION row
    regardless: the predecessor of a merge stayed a
    DECISION beside its carrier, and a cherry-picked one until its successor landed. Its row now names its carrier by
    the planner's own rule (`replay_view`, the same function): a branch every commit of which an outranking, uncarried
    branch holds lands through that branch. The replay arm reads only a DECISION row the planner plans from (no report,
    or an unfinished one; never a FINDINGS stamp: its finisher answers the findings), and the carrier may be in any
    state: the planner owns its finisher, so the carried row is no decision either.

    THE REPORT DECIDES NOTHING HERE: the ancestry arm carries every DECISION row, whatever its report
    says, because a report describes the branch and the carrier's tip contains the branch's commits, so they land with the
    carrier and its review covers them. A DONE report 30 h old, one a later commit has outrun, and one whose lead note
    already landed each read DECISION (land it or abandon it) beside a carrier that lands the same commits. The arm's
    first form skipped every DECISION that had a report unless its review ended FINDINGS added the
    unfinished ones, so a SPLIT predecessor its successor merged read DECISION until then.

    A TRAIN CARRIES ITS READY MEMBERS WHATEVER ITS OWN STATE, as the train lane reads them (train.live_trains: each member
    at the tip the train merged, while the train's report is not shelved and its branch is not on main), and
    train.ready_branches takes no member a live train carries. So a READY member of a released train that reads DECISION
    is carried by that train, whose decision decides both, and never reads READY with no lane to take it. The survey
    indexes a released train's report alone: the members of the train the train lane is gating read READY, and the
    landing driver names them once, as that train's path (landing_driver.paths).

    A HAND INTEGRATION CARRIES IN EVERY STATE (DESIGN-landing-pipeline.md section 6.2): a row whose branch is named
    `integration-<slug>` (landing_states.integration: the name is its one declaration, with or without a report), with
    a tip, whose content is not landed and which no record abandons (abandon_records over `work_dir` and `cdir`, the
    records abandon_record reads), carries every candidate whose tip its tip contains, one cut at that very commit
    included (another integration there aside: two names for one commit carry nothing), however long it stands idle:
    its own row reads IN FLIGHT, then DECISION, the operator's to decide, and that decision decides what it carries,
    as a train's does its READY members. Once its content is on main what it carried reads LANDED by content; once it is
    abandoned each returns to its own lifecycle. A branch of any other name with no report carries nothing: a
    successor in flight never holds its READY predecessor (the hold above). THE ORDER, first match wins: a
    carrier a report names, then (for a READY row) a train that lists it, then an integration, then the replay arm. A
    candidate inside both a carrier a report names and an integration is that nearer carrier's, which lands it itself or
    lands through the integration in turn."""
    carriers = [c for c in rows if c.report and c.tip and (c.state in CARRIER_STATES or finisher_due(c))]
    trains = [t for t in rows if t.report and t.report.members and t.tip and t.content not in LANDED_CONTENT]
    integrations = [i for i in rows if landing_states.integration(i.name) and i.tip and i.content not in LANDED_CONTENT]
    candidates = []
    replayable = set()   # the candidates the replay arm reads too: the rows the planner plans a finisher from
    for r in rows:
        if not r.tip or r.dirty or r.content in LANDED_CONTENT or r.state not in CARRIED_STATES:
            continue
        candidates.append(r)
        # the replay arm is the planner's own: it plans a finisher only from a DECISION with no report or an unfinished
        # one (never from a FINDINGS stamp, whose finisher answers the findings), so only those rows are read for it
        findings = bool(r.report and r.report.review and r.report.review.verdict == 'FINDINGS')
        if r.state == 'DECISION' and not findings and (r.report is None or r.report.unfinished):
            replayable.add(r.name)
    if not candidates:
        return
    # NO git process per carrier or pair: the survey's graph (git_batch.Ancestry; the pairwise
    # `merge-base --is-ancestor` was 1,746 of the 4,636 git processes of this script's self-test). A
    # candidate is not MERGED (LANDED_CONTENT, above: classify() reads the graph's `on_base`), so its tip is no ancestor
    # of origin/main, and it is an ancestor of a carrier's tip exactly when it is one of the commits that tip has beyond
    # origin/main (graph.beyond). With no origin/main (a repository that never fetched one) the graph excludes nothing:
    # every commit of the carrier's tip.
    replay = survey_replays(rows, reports, graph, work_dir, cdir) if replayable else {}
    # an abandoned integration carries nothing (its record names the branch, which an origin row measures)
    branch_of = {i.name: i.origin.removeprefix(ORIGIN_REFS) or i.name for i in integrations}
    gone = abandon_records(sorted(set(branch_of.values())), work_dir, cdir) if integrations else {}
    integrations = [i for i in integrations if branch_of[i.name] not in gone]
    by_name = {r.name: r for r in rows}
    for r in candidates:
        c = next((c for c in carriers if c.tip != r.tip and r.tip in graph.beyond(c.tip)), None)
        if c is None and r.state == 'READY':
            c = next((t for t in trains if r.name in t.report.members and r.tip in graph.beyond(t.tip)), None)
        hand = c is None
        if hand:
            c = next((i for i in integrations if i is not r and r.tip in graph.beyond(i.tip)
                      and not (i.tip == r.tip and landing_states.integration(r.name))), None)
        if c:
            r.state, r.carrier = 'IN FLIGHT', c.name
            kind = 'a hand integration, ' if hand else ''
            r.why = f'contained in {c.name} ({kind}{c.state}), which lands it; ' + evidence(r)
        elif r.name in replayable and (rp := replay.get(r.name)) and rp.carrier:
            r.state, r.carrier = 'IN FLIGHT', rp.carrier
            r.why = (f'replayed by {rp.carrier} ({by_name[rp.carrier].state}): every commit is also on that branch, '
                     f'which lands them (kb/Work PB3170, PB3652); ' + evidence(r))


def survey_replays(rows: list[Row], reports: list[IndexedReport], graph: Ancestry,
                   work_dir: pathlib.Path | None, cdir: pathlib.Path | None) -> dict[str, Replay]:
    """{branch: Replay} for the survey's unlanded branches, by the planner's own function (replay_view).
    A branch with a report is ranked by the position of its newest report in `reports` (oldest first), as the planner
    ranks it; a branch with no report is carried but carries nothing. `work_dir` (kb/Work) and `cdir` (the landing
    lane's records): where an ABANDONED branch is recorded, which carries nothing and is no source (abandon_records)."""
    pos = {id(rep): i for i, rep in enumerate(reports)}
    unlanded = [r for r in rows if r.tip and r.content not in LANDED_CONTENT]
    ranked = {r.name: pos[id(r.report)] for r in unlanded if r.report and id(r.report) in pos}
    if not ranked:
        return {}   # nobody can carry
    names = [r.name for r in unlanded if r.content in ('UNLANDED', 'CHECK')]
    abandoned = set(abandon_records(sorted(set(ranked) | set(names)), work_dir, cdir))
    return replay_view(ranked, names, abandoned, graph)


def findings_lead(v: dict, reports: list[IndexedReport], rows: list[Row]) -> str:
    """The note whose branch review recorded the last verdict `v` (review_findings.last_verdict): the report whose stamp
    names its file; else, for a wave's file (`review-w<wave>-<letter>.jsonl`), that group's report
    (`w<wave><letter>-PB<lead>-report.md`), which a review finisher rewrites for its own branch but never renames; else
    the report of the branch the verdict reviewed. '' when none is known: then no branch is exempt as the same note's."""
    import review_findings  # noqa: PLC0415
    path = os.path.normcase(os.path.abspath(v['file']))
    for rep in reports:
        if rep.review and rep.review.file and os.path.normcase(os.path.abspath(rep.review.file)) == path:
            return rep.lead
    m = review_findings.WAVE_FINDINGS.match(pathlib.Path(v['file']).name)
    hit = next((rep for rep in reports if rep.name.startswith(f'w{m["wave"]}{m["letter"]}-')), None) if m else None
    if hit:
        return hit.lead
    branch = v['branch'] or next(iter(v.get('branches') or []), '')   # a torn reading names its branches instead
    row = next((r for r in rows if branch and r.name == branch and r.report), None)
    return row.report.lead if row else ''


def review_answers(v: dict, r: Row, graph: Ancestry) -> bool:
    """Does `r`'s own review answer the findings of the reading `v`? See findings_answered_by."""
    return findings_answered_by(v, r.report.review if r.report else None, graph)


def answered_by_carrier(findings_review, carrier_review, graph: Ancestry) -> bool:
    """The planner's side of the same rule: are the FINDINGS a report's stamp names (`findings_review`,
    whose findings file is read for its last verdict, the one reader) answered by the CLEAN review of the branch that
    carries it (`carrier_review`)? Then a finisher of the carried branch would fix again what the carrier's own review
    and finisher fixed, and the planner plans none."""
    import review_findings  # noqa: PLC0415  (scripts/orchestrator)
    if not findings_review or not findings_review.file:
        return False
    v = review_findings.last_verdict(pathlib.Path(findings_review.file))
    return bool(v) and findings_answered_by(v, carrier_review, graph)


def findings_answered_by(v: dict, rv, graph: Ancestry) -> bool:
    """Does the review `rv` (reports.Review, or None) answer the findings of the reading `v`? ONE FINDINGS CASE, ONE OWNER
    (review_findings.capped): a CAPPED verdict (the round after the last review finisher) belongs to its branch's
    next-wave finisher, which no review of a successor answers; an UNCAPPED one had a review finisher dispatched that
    came back without answering, and the successor that merged the branch is reviewed over the whole branch, the
    predecessor's commits as its own (the whole origin/main...HEAD, the review skill's branch form), so a CLEAN review of
    a head that contains the verdict's head answers them. A torn reading answers nothing."""
    if v['torn'] or v['capped'] or not rv or rv.verdict != 'CLEAN' or not v['head']:
        return False
    return any(c.startswith(v['head']) for c in graph.beyond(graph.sha(rv.sha) or rv.sha))


def carrying_findings(rows: list[Row], graph: Ancestry, findings: list[dict] = (), reports: list[IndexedReport] = ()) -> None:
    """A WAITING TO LAND branch that carries ANOTHER note's unanswered review findings waits for them:
    its tip contains, not yet on main, the head at which a branch review's LAST verdict is FINDINGS with blocking
    findings (`findings`: review_findings.unanswered over review_findings.findings_files, the ONE reader the survey's
    lane_findings_file reads too), and that review is of a different note (findings_lead). That is a same-file
    successor of a predecessor whose review ended FINDINGS: at the round cap, or with a review finisher that came back
    without answering them (BLOCKED, SPLIT, STALLED, killed). EACH CASE HAS ONE OWNER (review_answers):
    a CAPPED verdict's findings belong to the predecessor's next-wave finisher (plan_wave.py plans it), and the
    successor's own CLEAN stamp says nothing about them: landing it would put them on main. It reads IN FLIGHT, waiting
    on the branch that review stamped (`waits_on`), and is WAITING TO LAND again once a later round of that review
    records CLEAN or that head is on main. An UNCAPPED verdict's findings belong to the SUCCESSOR's review, which covers
    the predecessor's commits as its own (the whole origin/main...HEAD), so a successor CLEAN over a head that contains the
    verdict's head is not held: waiting for the predecessor's finisher to fix again what the successor's finisher fixed
    held finished work behind the slower of the two. The FINDINGS file decides, never a
    report's stamp: a review finisher rewrites the group's one report for its own branch with no Review
    line whatever it returns, so a hold read from the stamp released the successor exactly when nobody had answered
    them. A finisher of the SAME note carries the findings on purpose, to answer them, and lands.
    A TORN findings file (its reading's `torn`: the survey lists the files by name, and any content
    problem, or a file it cannot open, is a tear) holds every WAITING TO LAND branch it names and every one whose tip
    contains, not yet on main, a head it names, the same note's included: no verdict is read from it. A file that names
    no branch (it could not be read, or no line of it is a record) holds the branches of the note whose review it
    records (findings_lead: the stamp naming it, or its wave name) and every branch containing their tips. The held
    row's `why` names the tear and the repair."""
    if not findings:
        return
    import review_findings  # noqa: PLC0415  (scripts/orchestrator: the repair command a torn file's row names)
    holds = []   # (reading, its note, the branches it holds by name, the heads it holds by containment)
    for v in findings:
        lead = findings_lead(v, list(reports), rows)
        if v['torn']:
            names = set(v['branches']) or {x.name for x in rows if lead and x.report and x.report.lead == lead}
            heads = [*v['heads'], *(x.tip for x in rows if x.name in names and x.tip)]
        else:
            names, heads = set(), [v['head']]
        holds.append((v, lead, names, [h for h in heads if h]))
    for r in rows:
        if r.state != 'WAITING TO LAND' or not r.tip or not r.report:
            continue
        unlanded = graph.beyond(r.tip)
        hit = next(((v, lead, names) for v, lead, names, heads in holds
                    if (v['torn'] or not (lead and lead == r.report.lead)) and not review_answers(v, r, graph)
                    and (r.name in names or any(c.startswith(h) for h in heads for c in unlanded))), None)
        if not hit:
            continue
        v, lead, names = hit
        r.state = 'IN FLIGHT'
        if v['torn']:
            r.waits_on = next(iter([*v['branches'], *sorted(names)]), pathlib.Path(v['file']).name)
            r.why = (f'carries {r.waits_on} ({lead or "note unknown"}), whose findings file {v["file"]} is TORN '
                     f'({v["torn"]}): a torn file holds every branch it names, whatever its records say, and no writer '
                     f'appends to it until the operator mends it ({review_findings.remedy(pathlib.Path(v["file"]), v["line"])}) '
                     '(kb/Work PB3381 review R5-1, R6-1); ' + evidence(r))
        else:
            r.waits_on = v['branch']
            r.why = (f'carries {v["branch"]} ({lead or "note unknown"}), whose review FINDINGS ({v["blocking"]}) at '
                     f'{v["head"][:12]} are unanswered (round {v["round"]} of {v["file"]}, its last verdict): it '
                     'lands once that note\'s finisher has answered them and landed it (kb/Work PB3381); ' + evidence(r))


@dataclasses.dataclass(frozen=True)
class ChainRecord:
    """One dispatch's record of a ONE-FILE CHAIN (kb/Work PB4396), from the dispatch ledger (make_dispatch_specs.py
    writes what the planner's groups.json states): the branches it CONTINUES, which land with its own branch, and the
    notes of its OVERFLOW that no other dispatch has taken yet, while which its own branch does not land."""
    slug: str                       # the dispatch's `w<wave><letter>`, the prefix of its report's name
    notes: tuple[str, ...]          # its notes: its report's lead is one of them (a slug alone is no unique name)
    continues: tuple[str, ...]
    pending: tuple[str, ...]


def chain_records(coord_dir: pathlib.Path | None, terminal: Callable[[str], bool]) -> list[ChainRecord]:
    """The ledger's chain records (coord.ledger_groups, the one reader), of every entry with a note still open: an entry
    whose notes are all landed or retired holds nothing (its branch landed, and the chain with it). An overflow note is
    PENDING while it is open and no other live entry names it: once a later dispatch takes it, that dispatch's own
    `continues` holds the branch, and a note planned elsewhere releases it."""
    if not coord_dir:
        return []
    live = [g for g in coord.ledger_groups(pathlib.Path(coord_dir)) if not all(terminal(i) for i in g.get('notes', []))]
    out = []
    for g in live:
        taken = {i for h in live if h is not g for i in h.get('notes', [])}
        pending = tuple(i for i in g.get('overflow', []) if not terminal(i) and i not in taken)
        if g.get('continues') or pending:
            out.append(ChainRecord(g.get('slug') or f"w{g['wave']}{g['letter'].lower()}", tuple(g.get('notes', [])),
                                   tuple(g.get('continues', [])), pending))
    return out


def chain_links(rows: list[Row], chains: Iterable[ChainRecord]) -> None:
    """ONE STEP PER FILE (kb/Work PB4396): the links of a one-file chain land
    ONCE, with the last link, so a link reviewed CLEAN that a later link carries, or will carry, is IN FLIGHT, not
    WAITING TO LAND. It does not land each clean link as it comes for same-file chains: the owner
    chose one step over landing each link early. Two records say so, both from the dispatch ledger (chain_records):
      * a branch a live dispatch CONTINUES (the planner planned that group ONTO it: groups.continuation_pred) lands with
        the continuation, whose branch merged or will merge it, unless the continuation IS that branch (a finisher that
        pushes to the branch it continues, its report naming it): that landing is the branch's own;
      * the branch of a dispatch whose OVERFLOW is still pending (the notes of its file family it could not hold) waits
        for the next link, which the next wave plans onto it.
    The branch of a dispatch is the one its report names (the report whose name starts with the dispatch's slug and
    whose lead is one of its notes; a review finisher rewrites that report for its own branch, which then is the
    chain's). Only WAITING TO LAND changes: a
    pull request already queued lands as queued, and every other state has its own owner. `chain` names the dispatch,
    and owned() excludes the row: nobody works on it. An overflow link carries its pending notes (`overflow`), so the
    planner reads it as FINISHED work and plans the overflow ONTO it (inflight.survey_states): read as running, the
    overflow's group would wait for it, and it for the overflow, forever. The landing of the last link carries every earlier link's commits
    (the continuation merged them), so carrying_landing_branch, which runs after this, does not hold it behind them."""
    by_name = {r.name: r for r in rows}
    for c in chains:
        mine = next((r for r in rows if r.report and r.report.name.startswith(c.slug + '-') and r.report.lead in c.notes),
                    None)
        for b in c.continues:
            r = by_name.get(b)
            if mine is not None and mine.name == b:
                continue   # the dispatch continued the branch IN PLACE: its landing is this branch's own, never behind itself
            if r and r.state == 'WAITING TO LAND':
                r.state, r.chain = 'IN FLIGHT', c.slug
                r.why = (f'continued by dispatch {c.slug}' + (f' on {mine.name}' if mine else '') +
                         ': one step per file, the chain lands once, with its last link (kb/Work PB4396); ' + evidence(r))
        if c.pending and mine and mine.state == 'WAITING TO LAND':
            mine.state, mine.chain, mine.overflow = 'IN FLIGHT', c.slug, c.pending
            mine.why = (f'dispatch {c.slug} left an overflow ({", ".join(c.pending)}) that a later wave plans onto this '
                        'branch: one step per file, the chain lands once, with its last link (kb/Work PB4396; '
                        '`plan_wave.py --release` drops the record); ' + evidence(mine))


def carrying_landing_branch(rows: list[Row], graph: Ancestry) -> None:
    """A branch is landed ONCE: of two branches where one CONTAINS the other's tip, not yet on main, and
    both have a landing of their own (WAITING TO LAND, or ENQUEUED: a pull request in the merge queue), exactly one
    lands the contained work. contained() lets a predecessor reviewed CLEAN land on its own, so the
    survey must also keep its carrier from landing the same commits again, with the predecessor's DEVLOG entry folded
    into the carrier's (otherwise two pull requests, two merge bases, a PublicAPI line twice).
      * a WAITING TO LAND carrier whose predecessor is WAITING TO LAND or ENQUEUED is IN FLIGHT, waiting on it
        (`waits_on`), and is WAITING TO LAND again once the predecessor is on main: its landing then merges main first,
        has ONE merge base, and stamps only its own entry (`enqueue.open_predecessors` and `devlog.stamp` hold the same
        rule at the landing itself);
      * a WAITING TO LAND branch contained in an ENQUEUED one lands through it (`carrier`): the queued pull request
        already carries its commits and stamped its entry.
    A STOPPED, BOUNCED or NOT QUEUED branch has a finisher to wait for, and holds nothing. The states read are the ones
    the survey assigned BEFORE this function changed any (a chain A, B, C holds C behind B and B behind A alike)."""
    landing = [r for r in rows if r.state in ('WAITING TO LAND', 'ENQUEUED') and r.tip]
    held = []
    for r in (x for x in landing if x.state == 'WAITING TO LAND'):
        carried_by = next((q for q in landing if q.state == 'ENQUEUED' and q.tip != r.tip and r.tip in graph.beyond(q.tip)), None)
        pred = next((p for p in landing if p.tip != r.tip and p.tip in graph.beyond(r.tip)), None)
        if carried_by or pred:
            held.append((r, carried_by, pred))
    for r, carried_by, pred in held:
        r.state = 'IN FLIGHT'
        if carried_by:
            r.carrier = carried_by.name
            r.why = (f'contained in {carried_by.name} (ENQUEUED): its pull request already carries these commits and '
                     'its stamped entry, so this branch lands through it and reads LANDED once it merges '
                     '(kb/Work PB3693); ' + evidence(r))
        else:
            r.waits_on = pred.name
            r.why = (f'carries {pred.name} ({pred.state}), which lands on its own: this branch lands once that pull '
                     'request is on main, so its landing has one merge base and stamps only its own DEVLOG entry '
                     '(kb/Work PB3693); ' + evidence(r))


def owned(rows: list[Row]) -> set[str]:
    """The branches with a live owner of their OWN: IN FLIGHT by lifecycle() (a live agent's lock, its dispatch still
    out, a touch inside --min-age, which is how a resumed branch whose tip moved past its report reads), never by
    contained(). A contained branch reads IN FLIGHT because its work lands through its carrier, and the carrier may be
    any finished branch that merged it (a continuation or a successor of ANOTHER note, MANDATORY-PRACTICES O2): that says
    nothing about who works on THIS branch. The planner's FINDINGS arm reads this set (plan_wave.plan `owned`):
    the bare state made a carried FINDINGS branch wait for an answer nobody was writing."""
    return {r.name for r in rows if r.state == 'IN FLIGHT' and not r.carrier and not r.waits_on and not r.chain}


def locked(rows: list[Row], live: Callable[[str | None], Holder] = live_holder) -> dict[str, str]:
    """{branch: the reason of its lock's live holder}: the LOCK-ONLY half of owned(), the branches whose worktree a live
    lock holds (worktree_lease.live_holder, the lock read through its stale layers: the one liveness rule lifecycle()
    reads first). owned() folds three signals into one set: this lock, a dispatch-ledger
    group still out, and a touch inside --min-age. The planner's finisher arm needs them apart. A ledger dispatch
    leaves its own record (dispatch_ledger.held_by_dispatch), and a just-touched SPLIT branch is the normal state of one
    whose agent has just returned (holding it would stall every finisher for --min-age), but a lock is someone working
    IN that worktree right now with no record anywhere else, e.g. an agent the operator started by hand on a SPLIT
    branch: a finisher planned over it would cherry-pick the same commits twice (plan_wave.plan's branch-unit hold).
    The reason says WHO holds it (lock_owner: an operator's hold, a live agent, a hand lock).
    `live`: the survey's reader of a lock's live holder (a self-test's fake)."""
    return {r.name: held.reason or '' for r in rows if (held := live(r.lock)).kind is not None}


def verdict(rows: list[Row]) -> str:
    n = {s: sum(1 for r in rows if r.state == s) for s in STATES}
    return (f'=== BRANCH LIFECYCLE: {len(rows)} · {n["IN FLIGHT"]} in flight · '
            + (f'{n["READY"]} ready for a train · ' if n['READY'] else '') + f'{n["WAITING FOR REVIEW"]} waiting for '
            f'review · {n["WAITING TO LAND"]} waiting to land · {n["STOPPED"]} stopped · {n["ENQUEUED"]} enqueued · '
            f'{n["NOT QUEUED"]} not queued · {n["BOUNCED"]} bounced · '
            f'{n["LANDED"]} landed (--apply deletes) · {n["DECISION"]} need a DECISION'
            + (' (owner rule 2026-10-08, kb/Work PB2600: land it or abandon it in its kb/Work note, then delete)' if n['DECISION'] else '')
            + f' · {n[owner_mod.OTHER_ACCOUNT]} another account\'s'
            + (f' · ⛔ {n[owner_mod.OWNER_UNKNOWN]} OWNER UNKNOWN (no lane of either account acts on them: {owner_mod.REMEDY})'
               if n[owner_mod.OWNER_UNKNOWN] else '')
            + (f' · {sum(1 for r in rows if r.origin)} of the rows are branches of origin (kb/Work PB3413)'
               if any(r.origin for r in rows) else '') + ' ===')


def note_rank(work_dir: pathlib.Path | None = None) -> Callable[[str], tuple[int, int]]:
    """`rank(note id)`: a sort key, most urgent first: minus the note's harm weight (clusters.harm_weights, the
    planner's weights), then a compiler note (0) before a process-only one (1). A note main does not hold yet (filed on
    its own branch) ranks as harmless process work."""
    sys.path.insert(0, str(REPO / 'scripts' / 'spec'))
    import work  # noqa: PLC0415
    from clusters import harm_weights  # noqa: PLC0415  (scripts/orchestrator: the notes' one weight reading)
    weights = harm_weights()
    # a prerequisite of a harmed note lands as the work it unblocks (work.with_inherited_harm)
    items = {i.get('id'): i for i in work.with_inherited_harm(work.load(work_dir) if work_dir else work.load())}

    def rank(note: str) -> tuple[int, int]:
        i = items.get(note)
        if i is None:
            return (0, 1)
        return (-sum(w for k, w in weights.items() if i.get(k) is True), 1 if i.get('process_only') is True else 0)
    return rank


def landing_order(rows: list[Row], rank: Callable[[str], tuple[int, int]]) -> list[Row]:
    """The WAITING TO LAND rows in the order the landing lane lands them, one at a time (kb/Work PB3023's ranking):
    by their report's lead note (`rank`: the most harmful first, a compiler fix before process work), then
    the OLDEST report first, then the name."""
    return sorted((r for r in rows if r.state == 'WAITING TO LAND'),
                  key=lambda r: (*rank(r.report.lead), -r.report.age_min, r.name))


#: What may stand between a branch's name and the word ABANDONED in its record: markup and punctuation, one
#: parenthetical ("(wave 1077 group E, SPLIT)"), and the copula or the noun the record puts there ("branch `x` is
#: ABANDONED"). Any other word, above all another branch's name, means the word is about something else; so does
#: `not`, which is why "not abandoned" (the opposite decision) cannot match.
RECORD_GAP = r'(?:[\s`*_:,;"\'’]|\([^()]*\)|\b(?:is|was|are|now|branch|worktree)\b)*'


def branch_name(branch: str) -> re.Pattern[str]:
    """`branch` as a whole word: no name character (word, `.`, `-`) on either side, nor a path separator before it."""
    return re.compile(r'(?<![\w.\-/\\])' + re.escape(branch) + r'(?![\w.\-])')


def abandon_record(branch: str, work_dir: pathlib.Path | None, cdir: pathlib.Path | None) -> str | None:
    """Where the decision to abandon `branch` is recorded (abandon_records), or None when no record says so (the owner's
    rule: the decision is recorded BEFORE the delete)."""
    return abandon_records([branch], work_dir, cdir).get(branch)


def abandon_records(branches: list[str], work_dir: pathlib.Path | None, cdir: pathlib.Path | None) -> dict[str, str]:
    """{branch: where its abandonment is recorded} for each of `branches` that has a record: the landing lane's record
    of it under `cdir` (land_lane.abandon_record_of, written by the one writer `land_lane.abandon`; its path under
    `cdir`), else a line of a kb/Work note in `work_dir` (the note's id) where the word ABANDONED directly follows the
    branch (as a whole word), with only `RECORD_GAP` between them. A note names a successor too ("`old` ABANDONED,
    superseded by `new`", or "`new` carries it, so `old` is ABANDONED"), and that line must not pass for a decision to
    abandon `new`; the rule reads the line alone, since a rule that asked the survey which other names were branches
    would stop refusing once `old` itself was deleted. The notes are read in ONE pass for the whole list (the planner
    asks it of every unlanded branch, and most notes never say the word). None for either directory reads none of it:
    the survey reads the lane's records alone, the register being two seconds of reading."""
    found: dict[str, str] = {}
    if cdir is not None:
        import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back, lazily; its records' place)
        for b in branches:
            if (p := land_lane.abandon_record_of(cdir, b)) is not None:
                found[b] = p.relative_to(cdir).as_posix()
    if work_dir is None or not work_dir.is_dir():
        return found
    records = {b: re.compile(branch_name(b).pattern + RECORD_GAP + r'\babandoned\b', re.I) for b in branches}
    for p in sorted([*work_dir.glob('*.md'), *work_dir.glob('*/*.md')]):   # a note and its addenda (kb/Work PB5110)
        text = p.read_text(encoding='utf-8', errors='replace')
        if 'abandoned' not in text.lower():
            continue
        lines = text.splitlines()
        for b, record in records.items():
            if b not in found and any(record.search(l) for l in lines):
                found[b] = p.stem if p.parent == work_dir else p.parent.name
    return found


def record_place(where: str) -> str:
    """An abandon record's place as a line names it: the lane's file under the coordination directory, or a kb/Work
    note."""
    return where if '/' in where else f'kb/Work/{where}.md'


def abandon_refused(r: Row, rows: list[Row], owner_words: str | None, green: Callable[[Row], bool]) -> str | None:
    """landing_states.abandon_refusal for the row `r` against every other live row carrying one of its notes
    (`notes_carried`, as hold_rows reads them; a LANDED or abandoned row is not live): DESIGN-landing-pipeline.md
    section 7.5."""
    notes = set(notes_carried(r))
    live = [x for x in rows if x is not r and notes & set(notes_carried(x)) and x.state != 'LANDED' and not x.abandoned]
    if not live:
        return None
    return landing_states.abandon_refusal(landing_states.row_evidence(r, green),
                                          [landing_states.row_evidence(x, green) for x in live], owner_words)


def own_named(graph: Ancestry, tip: str, terminal: Callable[[str], bool]) -> tuple[str, ...]:
    """The OPEN note ids (`terminal` false) that the subjects of the branch's OWN commits name (Ancestry.own: its
    first-parent line beyond the base, merges aside): a branch merged into it names its own notes, never this one's."""
    from inflight import PB  # noqa: PLC0415  (scripts/orchestrator: the planner's reader of a commit subject's note ids)
    return tuple(sorted({n for c in graph.own(tip) for n in PB.findall(graph.subject(c)) if not terminal(n)}))


def carries_note(row: Row, note: str, terminal: Callable[[str], bool] | None) -> bool:
    """Whether the branch still carries `note`, the note a hold or an abandon record weighed it by (DESIGN-landing-
    pipeline.md section 7.5): its report's lead, whatever that note's status, when its report names one; with none, its
    own commits name it (`named`, open notes only) or the note landed, which `named` leaves out. A branch whose own
    report leads another note carries that note's work, not this one."""
    if row.report is not None and row.report.lead:
        return row.report.lead == note
    return note in row.named or bool(terminal and terminal(note))


def notes_carried(row: Row) -> tuple[str, ...]:
    """The notes a branch carries, as the rule of evidence compares branches (DESIGN-landing-pipeline.md section 7.5):
    its report's lead while that note is open, or with no report the open notes its commits name (`named`): a landed
    note is work two branches cannot compete for. A train carries none: its members were each weighed before they
    rode (the train lane asks `landing_states.held`), and its name or its report's lead is one member's, never the
    train's own."""
    from train import TRAIN_PREFIX  # noqa: PLC0415  (scripts/orchestrator: it imports enqueue, as the survey does)
    if row.name.startswith(TRAIN_PREFIX) or (row.report is not None and row.report.members):
        return ()
    if row.report is not None:
        return (row.report.lead,) if row.report.lead and not row.report.lead_terminal else ()
    return tuple(row.named)


def hold_rows(rows: list[Row], recorded: dict[str, dict], abandoned: dict[str, str], green: Callable[[Row], bool],
              terminal: Callable[[str], bool] | None, graph: Ancestry,
              abandon_note: Callable[[str], str | None]) -> None:
    """THE HELD LOSER (DESIGN-landing-pipeline.md section 7.5), after every other rule of the survey and before the
    owners. A branch the landing lane's record abandons (`abandoned`, abandon_records over the lane's records) reads
    DECISION, so nothing starts on it before `--apply --abandon` removes it, unless an agent or the queue has it
    (`unheld`: landing_states.UNHELD, or a job that has it, `Row.job`: a turned-back branch's running finisher among
    them), or the record is the lane's abandon of a hold (`abandon_note`: its note, land_lane.hold_abandon_note) whose
    note the branch carries no more (`carries_note`): that record ended nothing, the row reads its own state and names
    the record `unsupported`, which the lane withdraws (land_lane.step_held). Of the live branches carrying each note (`notes_carried`; not LANDED, not abandoned), and only where two do,
    each gets its `evidence` (landing_states.row_evidence), and landing_states.holds holds every one the first branch
    that can win (not `parked`) outranks: it reads HELD, its row naming that branch, the note and both evidence rows
    (`hold`). `recorded`: the landing lane's hold records ({branch: record}, land_lane.step_held): each stands while
    its step (landing_states.hold_step, over its winner's row, `terminal(note)` and whether the held branch still
    carries the note, `carries_note`) is not RELEASE, whatever the order says now, and once its note landed the branch
    carries it no more; a standing hold's branch gets its `evidence` read now, which an abandon record carries beside
    the rows the hold recorded; a standing record whose branch is unheld this
    survey holds nothing now, and its branch wins nothing (it would hold its own winner). Two branches one of whose
    tips contains the other's (`graph`) are one line of work, and neither holds the other."""
    def unheld(r: Row) -> bool:
        return r.state in landing_states.UNHELD or bool(r.job)
    for r in rows:
        note = abandon_note(r.name) if r.name in abandoned and r.state != 'LANDED' else None
        if note is not None and not carries_note(r, note, terminal):
            r.unsupported = abandoned[r.name]
        elif r.name in abandoned and r.state != 'LANDED' and not unheld(r):
            r.abandoned = abandoned[r.name]
            r.state, r.why = 'DECISION', (f'ABANDONED ({record_place(r.abandoned)}): `prune_worktrees.py --apply '
                                          f'--abandon {r.name}` removes it; ' + evidence(r))
    live = [r for r in rows if r.tip and not r.abandoned and r.state != 'LANDED' and r.content not in LANDED_CONTENT]
    live_names = {r.name for r in live}
    by_name = {r.name: r for r in rows}

    def reading(name: str) -> str | None:
        w = by_name.get(name)
        return None if w is None else 'LANDED' if w.state == 'LANDED' else 'PARKED' if parked(w) else 'LIVE'
    standing, recorded_unheld = {}, set()
    for b, rec in recorded.items():
        if b not in live_names:
            continue
        step = landing_states.hold_step(reading(rec['winner']), bool(terminal and terminal(rec['note'])),
                                        carries_note(by_name[b], rec['note'], terminal))
        if step == landing_states.RELEASE:
            continue
        if unheld(by_name[b]):
            recorded_unheld.add(b)
        else:
            standing[b] = landing_states.Hold(b, rec['winner'], rec['note'], tuple(rec.get('rows') or ('', '')), step)
            if by_name[b].evidence is None:
                by_name[b].evidence = landing_states.row_evidence(by_name[b], green)
    by_note: dict[str, list[Row]] = {}
    for r in live:
        for n in notes_carried(r):
            by_note.setdefault(n, []).append(r)
    shared = {n: rs for n, rs in by_note.items() if len(rs) > 1}
    if not shared and not standing:
        return
    carriers = {}
    for n, rs in shared.items():
        for r in rs:
            if r.evidence is None:
                r.evidence = landing_states.row_evidence(r, green)
        carriers[n] = [r.evidence for r in rs]
    tips = {r.name: r.tip for r in live}

    def related(a: str, b: str) -> bool:
        return tips[a] in graph.beyond(tips[b]) or tips[b] in graph.beyond(tips[a])
    for b, h in landing_states.holds(carriers, {r.name for r in live if parked(r)} | recorded_unheld,
                                     {r.name for r in live if unheld(r)}, standing, related).items():
        r = by_name[b]
        r.hold, r.state, r.why = h, landing_states.HELD, h.why()


def prune_stale_remote_refs(*, repo=REPO, say: Callable[[str], None] = print) -> int:
    """Drop the remote-tracking refs whose branch is gone from origin (`git remote prune origin`), so that
    `refs/remotes/origin/*` says what origin holds before drop_remote reads it. GitHub deletes a merged
    pull request's head branch itself (`delete_branch_on_merge`, ruleset.py), and nothing pruned the tracking refs: 178
    were listed beside 21 on origin, and a `git push --delete` of one failed with `remote ref does not exist`, which
    --apply reported as an error beside a real one. Returns how many were dropped. A prune that fails (no network, a
    refused credential) is said and drops nothing: the deletes that follow then report their own real failures."""
    def tracking() -> set[str]:
        return set(git.run('for-each-ref', '--format=%(refname)', 'refs/remotes/origin/', cwd=repo,
                           check=False).stdout.split())
    before = tracking()
    res = git.run('remote', 'prune', 'origin', cwd=repo, check=False)
    if res.returncode != 0:
        say(f'could not prune the stale origin refs: {res.stderr.strip()[:120]}')
        return 0
    dropped = len(before - tracking())
    if dropped:
        say(f'pruned {_count(dropped, "remote-tracking ref")} whose branch origin no longer holds')
    return dropped


def drop_remote(branch: str, tip: str, *, repo=REPO, say: Callable[[str], None] = print) -> None:
    """Delete `origin/<branch>` with the local branch just removed, when it holds nothing the local one did not (its
    commit is the local tip or an ancestor of it). A squash landing leaves the pushed branch on origin, and nothing else
    ever deleted one (`note-budget-borrow`, `r1-pb2118`). A remote that moved on is kept, said so. It
    reads `refs/remotes/origin/<branch>` as origin's state, which apply() made true with prune_stale_remote_refs: a
    branch origin already deleted has no ref here, so a failing push is a real failure."""
    remote = git.run('rev-parse', '--verify', '--quiet', f'refs/remotes/origin/{branch}', cwd=repo,
                     check=False).stdout.strip()
    if not remote:
        return
    if not tip or git.run('merge-base', '--is-ancestor', remote, tip, cwd=repo, check=False).returncode != 0:
        say(f'kept origin/{branch}: it holds commits the local branch did not ({remote[:12]})')
        return
    delete_origin(branch, repo=repo, say=say)


def delete_origin(branch: str, *, expect: str = '', repo=REPO, say: Callable[[str], None] = print) -> bool:
    """`git push origin --delete <branch>`, said; True when origin does not hold it. `expect`: the tip the survey judged
    (a LANDED origin row): the delete is refused if origin's branch has moved since, so a push that
    landed after the survey is never deleted on a verdict about the tip before it."""
    lease = [f'--force-with-lease={branch}:{expect}'] if expect else []
    res = git.run('push', '-q', 'origin', *lease, '--delete', branch, cwd=repo, check=False)
    say(f'deleted origin/{branch}' if res.returncode == 0 else
        f'could not delete origin/{branch}: {res.stderr.strip()[:120]}')
    return res.returncode == 0


def green_at_tip(row: Row) -> bool:
    """A GREEN local gate record covers the row's tip (enqueue.tested_locally, the evidence a landing reads, against
    origin/main: a record at an ancestor covers the tip only when every commit since is main's or mechanical)."""
    if not row.worktree or not row.tip:
        return False
    import enqueue  # noqa: PLC0415  (it imports this module back, lazily)
    return enqueue.tested_locally(pathlib.Path(row.worktree), row.tip).ok


def apply(rows: list[Row], *, repo=REPO, include_locked: bool = False, abandon: list[str] = (), min_age: int = 180,
          work_dir: pathlib.Path = REPO / 'kb' / 'Work', cdir: pathlib.Path | None, say: Callable[[str], None] = print,
          owner_words: str | None = None, green: Callable[[Row], bool] = green_at_tip) -> int:
    """Remove the LANDED and SHELVED rows (REMOVED_STATES; a SHELVED train whose own commits a member still takes,
    `Row.takers`, is kept); with --include-locked also a landed, clean, idle worktree that is IN FLIGHT only because
    it was locked by hand (no pid); and each branch named by --abandon that is a clean, idle DECISION row whose
    decision to abandon it is recorded (abandon_record: the landing lane's record under `cdir`, or a kb/Work note),
    unless the rule of evidence (landing_states.prefer, DESIGN-landing-pipeline.md section 7.5) ranks it above a live
    branch carrying one of its notes and no owner's words (`owner_words`, --owner) were passed. Nothing is archived:
    the classification IS the protection (a bundle serves no use and wastes disk space).
    Returns the count removed."""
    def hand_locked(r: Row) -> bool:
        return r.lock == '' and r.content in LANDED_CONTENT and not r.dirty and r.age_min >= min_age
    doomed = []
    for r in rows:
        if r.content == 'DETACHED':
            continue
        if r.state == landing_states.SHELVED and r.takers:   # its commits are on no other branch yet
            say(f'{r.state}, kept: {r.name}: {", ".join(r.takers)} still take its own commits (turned back under '
                '`## Train PARKED`)')
        elif r.state in REMOVED_STATES and r.age_min < min_age:   # the age guards the deletion: an agent may still use the worktree
            say(f'{r.state}, kept: {r.name} changed {r.age_min:.0f} min ago, too recent to judge with --min-age {min_age}')
        elif r.state in REMOVED_STATES or (include_locked and r.state == 'IN FLIGHT' and hand_locked(r)):
            doomed.append(r)
    by_name = {r.name: r for r in rows}
    for b in abandon:
        r = by_name.get(b)
        # a DECISION whose owner cannot be read (OWNER UNKNOWN over DECISION) is abandoned like any other: the note's
        # recorded decision is the owner's word; another account's DECISION is that account's to abandon
        decision = r is not None and (r.state == 'DECISION' or (r.state == owner_mod.OWNER_UNKNOWN and r.own_state == 'DECISION'))
        if not decision or r.dirty or r.content == 'DETACHED':
            say(f'not abandoned: {b} is {"no branch" if r is None else r.state + (" with uncommitted edits" if r and r.dirty else "")}'
                ' (only a clean DECISION row of this account, or of no readable owner, can be abandoned)')
        elif not (where := abandon_record(b, work_dir, cdir)):
            say(f'not abandoned: no record holds the decision to abandon {b} (a line where the word ABANDONED '
                f'directly follows its name, with the reason): record it first (`land_lane.py abandon {b} --why ...`)')
        elif refusal := abandon_refused(r, rows, owner_words, green):
            say(f'not abandoned: {refusal}')
        else:
            say(f'abandoning {b}: decision recorded in {record_place(where)}')
            doomed.append(r)
    removed = 0
    prune_stale_remote_refs(repo=repo, say=say)
    for r in doomed:
        if r.origin:   # a branch of origin: nothing local to remove, and origin's copy only while it is
            # still the tip the survey judged
            removed += delete_origin(r.origin.removeprefix(ORIGIN_REFS), expect=r.tip, repo=repo, say=say)
            continue
        if r.worktree:
            # re-measured at the moment of removal: an agent may have started writing since the survey
            if uncommitted(r.worktree):
                say(f'skipped (dirty worktree): {r.name}')
                continue
            if r.lock is not None:
                git.run('worktree', 'unlock', r.worktree, cwd=repo, check=False)
            res = git.run('worktree', 'remove', '--force', r.worktree, cwd=repo, check=False)
            if res.returncode != 0:
                say(f'could not remove the worktree of {r.name}: {res.stderr.strip()[:120]} (stop csharp-ls and re-run)')
                continue
        tip = git.run('rev-parse', '--verify', '--quiet', f'refs/heads/{r.name}', cwd=repo, check=False).stdout.strip()
        res = git.run('branch', '-D', r.name, cwd=repo, check=False)
        if res.returncode != 0:
            say(f'could not delete the branch {r.name}: {res.stderr.strip()[:120]}')
            continue
        removed += 1
        drop_remote(r.name, tip, repo=repo, say=say)
    git.run('worktree', 'prune', cwd=repo, check=False)
    say(f'removed {removed} branches and their worktrees')
    return removed


def survey_json(rows: list[Row], order: list[Row]) -> str:
    """The survey as `--json` prints it (the operator tick reads it): every row with its state and evidence, its
    report's path as a string (`dataclasses.asdict` carries the pathlib.Path)."""
    return json.dumps({'verdict': verdict(rows), 'rows': [dataclasses.asdict(r) for r in rows],
                       'landing_order': [r.name for r in order]}, indent=1, default=str)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--apply', action='store_true', help='remove the LANDED rows (and each --abandon branch)')
    ap.add_argument('--abandon', action='append', default=[], metavar='BRANCH',
                    help='with --apply: also remove this DECISION branch, once a record holds it ABANDONED '
                         '(land_lane.py abandon)')
    ap.add_argument('--owner', metavar='WORDS', help="with --abandon: the owner's words that abandon a branch the rule of "
                                                     "evidence ranks above another carrying its note (section 7.5)")
    ap.add_argument('--include-locked', action='store_true', help='also take a LANDED worktree locked by hand (no pid)')
    ap.add_argument('--min-age', type=int, default=180, help='a branch touched in the last N minutes is IN FLIGHT (default 180)')
    ap.add_argument('--stale-hours', type=float, default=24,
                    help='a DONE report older than this that never landed needs a DECISION (default 24)')
    ap.add_argument('--reports', type=pathlib.Path, help='the fix-lane reports directory (default coord.reports_dir())')
    ap.add_argument('--brief', action='store_true',
                    help='the verdict line and the rows someone must act on: READY, WAITING FOR REVIEW, WAITING TO LAND (in '
                         'landing order), STOPPED, NOT QUEUED (with how long it has waited), BOUNCED and DECISION')
    ap.add_argument('--json', action='store_true', help='the survey as JSON: every row with its state and evidence')
    ap.add_argument('--holds', action='store_true', help="every operator's HOLD on a worktree, each past its re-ask date "
                                                         "marked as the owner's question (kb/Work PB6496), and exit")
    ap.add_argument('--no-fetch', action='store_true')
    ap.add_argument('--self-test', action='store_true')
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if a.holds:
        print('\n'.join(hold_lines(worktrees())) or 'no worktree is held')
        return 0
    # The origin fetch (~2.5 s of network) and the landing order's register read (~1.5 s) run beside the survey's own reads;
    # nothing in the survey reads a ref until the fetch is done.
    with ThreadPoolExecutor(max_workers=2) as side:
        fetching = None if a.no_fetch else side.submit(fetch_origin)
        ranking = side.submit(note_rank)
        rows = live_survey(reports_dir=a.reports, min_age=a.min_age, stale_hours=a.stale_hours, fetching=fetching)
        order = landing_order(rows, ranking.result())
    if a.json:
        print(survey_json(rows, order))
        return 0
    for st in STATES:
        for r in order if st == 'WAITING TO LAND' else sorted((r for r in rows if r.state == st), key=lambda r: r.name):
            if a.brief and st in ('IN FLIGHT', 'ENQUEUED', 'LANDED', owner_mod.OTHER_ACCOUNT):
                continue
            print(f'{st:15} {r.name}{" [worktree]" if r.worktree and r.content != "DETACHED" else " [origin]" if r.origin else ""} — {r.why}')
    print(verdict(rows))
    if not a.apply:
        if not a.brief:
            print('dry run: nothing removed. --apply removes the LANDED rows; --apply --abandon <branch> a DECISION row '
                  'a record holds ABANDONED (land_lane.py abandon).')
        return 0
    apply(rows, include_locked=a.include_locked, abandon=a.abandon, min_age=a.min_age, cdir=coord.coord_path(),
          owner_words=a.owner)
    return 0


# ── the self-test ────────────────────────────────────────────────────────────────────────────────────────────────────
def self_test() -> int:
    """A scratch repository with one branch in every lifecycle state, surveyed and then pruned (--apply)."""
    from scratch_repo import ScratchRepo, ScratchRepoError, isolate, remove_tree, scratch_dir  # noqa: PLC0415
    fails = []
    check = lambda ok, what: None if ok else fails.append(what)  # noqa: E731
    tmp = scratch_dir('prune-selftest-')
    try:
        isolate()      # never act on the caller's repository
        # Every fixture command is CHECKED (ScratchRepoError carries git's message): an unchecked command that failed
        # while the fixture is built leaves a branch where the fixture never meant it, and a lifecycle FAIL on that
        # branch is the only trace (for example `lane-free` reading MERGED with its own commit absent).
        scratch = ScratchRepo.init(tmp / 'repo')
        repo = scratch.path

        def commit(path, text, msg, cwd=repo):
            scratch.write({path: text}, cwd)
            scratch.git('add', path, cwd=cwd)
            scratch.git('commit', '-q', '-m', msg, cwd=cwd)

        commit('src/A.cs', 'class Alpha {}\n', 'base')
        scratch.origin(tmp / 'origin.git')
        scratch.git('push', '-q', 'origin', 'main')
        scratch.git('fetch', '-q', 'origin')
        # merged: an ancestor of main. landed-by-content: re-applied on main as a different commit.
        scratch.git('branch', 'merged')
        scratch.git('switch', '-q', '-c', 'landed-content')
        commit('src/B.cs', 'class Bravo {}\n', 'bravo')
        scratch.git('switch', '-q', 'main')
        commit('src/B.cs', 'class Bravo {}\n', 'bravo, as the train re-applied it')
        scratch.git('push', '-q', 'origin', 'main')
        scratch.git('fetch', '-q', 'origin')
        # MERGED, and TOUCHED A MINUTE AGO (the survey ages every reflog but the FRESH ones below).
        # `merged-own` had one commit of its own that a pull request merged (a merge commit, as the merge queue leaves it):
        # its tip is off main's first-parent line, so its work is on main and it reads LANDED at once. `merged-bare` was cut
        # from main with no commit, and `merged-ff` was cut from an older main and fast-forwarded to the newer: each is
        # an ancestor of main with no commit of its own, so "merged" says nothing about work and the age keeps it IN FLIGHT.
        scratch.git('switch', '-q', '-c', 'merged-own', 'main')
        commit('src/MO.cs', 'class MergedOwnX {}\n', 'merged-own: its one commit')
        scratch.git('switch', '-q', 'main')
        scratch.git('merge', '-q', '--no-ff', '-m', 'Merge pull request #1 from merged-own', 'merged-own')
        scratch.git('push', '-q', 'origin', 'main')
        scratch.git('fetch', '-q', 'origin')
        scratch.git('branch', 'merged-bare', 'main')
        scratch.git('switch', '-q', '-c', 'merged-ff', 'merged')
        scratch.git('merge', '-q', '--ff-only', 'main')
        scratch.git('switch', '-q', 'main')
        # unlanded with no report (DECISION), unlanded with a DONE report (WAITING TO LAND), a SPLIT report (DECISION),
        # a DONE report whose lead note is already landed (superseded: DECISION), a DONE report 30 h old (stale:
        # DECISION), a DONE report followed by a commit no report describes (resumed since: DECISION, whatever the
        # report's age), a ledger slug, a fresh one
        main_at = scratch.git('rev-parse', 'main')
        for b, f in (('orphan', 'src/C.cs'), ('done-branch', 'src/D.cs'), ('split-branch', 'src/E.cs'),
                     ('w9999a-ledger', 'src/F.cs'), ('fresh', 'src/G.cs'), ('superseded', 'src/H.cs'),
                     ('stale-done', 'src/I.cs'), ('resumed', 'src/J.cs'),
                     # THE BRANCH REVIEW (kb/Work PB3027): DONE with no stamp, a FINDINGS stamp at its tip, a CLEAN
                     # stamp at a head the branch has since moved past; `pred` carries no report and lands through
                     # `succ`, which was cut from it and is DONE and reviewed CLEAN
                     ('unreviewed', 'src/N.cs'), ('review-findings', 'src/O.cs'), ('reviewed-moved', 'src/S.cs'),
                     ('pred', 'src/T.cs'), ('fnd-pred', 'src/W.cs'), ('reviewed-stamped', 'src/Y.cs'),
                     ('reviewed-noted', 'src/Y2.cs'), ('reviewed-noted-src', 'src/Y3.cs'),
                     ('reviewed-settled', 'src/Y4.cs'), ('reviewed-grown', 'src/Y5.cs'),
                     # a FINDINGS stamp at a head the branch moved past (its answers committed after
                     # the review), and one followed only by the DEVLOG stamp
                     ('findings-moved', 'src/FM.cs'), ('findings-stamped', 'src/FS.cs'), ('findings-resumed', 'src/FR.cs'),
                     ('findings-noted', 'src/FN.cs'),
                     # ONE RULE FOR A FINISHED BRANCH: the report's coverage, the review's,
                     # and the landing lane's newest attempt at the tip. `lane-pred` carries no report and lands
                     # through `lane-stopped`, cut from it; the other `lane-*` are each one attempt's outcome; a
                     # DISCHARGED report with branch work, one whose HEAD is its base, and a DONE report naming no HEAD
                     ('lane-pred', 'src/LP.cs'), ('lane-free', 'src/LF.cs'), ('lane-done', 'src/LD.cs'),
                     ('lane-running', 'src/LR.cs'), ('discharged', 'src/DS.cs'), ('discharged-empty', 'src/DE.cs'),
                     ('no-head', 'src/NH.cs'), ('no-head-bare', 'src/NB.cs')):
            scratch.git('switch', '-q', '-c', b, 'main')
            commit(f, f'class {b.replace("-", "_").title()}X {{}}\n', b)
        scratch.git('switch', '-q', '-c', 'lane-stopped', 'lane-pred')
        commit('src/LS.cs', 'class LaneStoppedX {}\n', 'lane-stopped')
        # a branch is landed ONCE. `wpred` and `wsucc` (cut from it) are both reviewed CLEAN, so both are
        # WAITING TO LAND, and the successor waits for the predecessor's pull request instead of folding its entry.
        # `qpred` was reviewed CLEAN and `qsucc`, cut from it, is already in the merge queue: the queued pull request
        # carries `qpred`'s commits, so `qpred` lands through it.
        for b, f, base in (('wpred', 'src/WP.cs', 'main'), ('wsucc', 'src/WS.cs', 'wpred'), ('qpred', 'src/QP.cs', 'main'),
                           ('qsucc', 'src/QS.cs', 'qpred')):
            scratch.git('switch', '-q', '-c', b, base)
            commit(f, f'class {b.title()}X {{}}\n', b)
        once_at = {b: scratch.git('rev-parse', b) for b in ('wpred', 'wsucc', 'qpred', 'qsucc')}
        # an UNFINISHED (SPLIT) branch another branch carries is no decision. `rp-pred` is replayed by
        # cherry-pick (the planner's FINISH-FIRST pred) in `rp-succ`; `rp-part` has one commit `rp-partc` lacks;
        # `rp-gone` is replayed by `rp-dead`, which a kb/Work note records ABANDONED (a dead branch carries nothing);
        # `an-pred` is an ANCESTOR of `an-succ` (a finished branch awaiting its review)
        scratch.git('switch', '-q', '-c', 'rp-pred', 'main')
        commit('src/RP.cs', 'class RpPredX {}\n', 'rp-pred')
        rp_pred = scratch.git('rev-parse', 'rp-pred')
        scratch.git('switch', '-q', '-c', 'rp-succ', 'main')
        scratch.git('cherry-pick', rp_pred)
        commit('src/RS.cs', 'class RpSuccX {}\n', 'rp-succ')
        scratch.git('switch', '-q', '-c', 'rp-part', 'main')
        commit('src/RQ.cs', 'class RpPartOneX {}\n', 'rp-part one')
        rp_part_one = scratch.git('rev-parse', 'rp-part')
        commit('src/RR.cs', 'class RpPartTwoX {}\n', 'rp-part two')
        scratch.git('switch', '-q', '-c', 'rp-partc', 'main')
        scratch.git('cherry-pick', rp_part_one)
        commit('src/RT.cs', 'class RpPartcX {}\n', 'rp-partc')
        scratch.git('switch', '-q', '-c', 'rp-gone', 'main')
        commit('src/RG.cs', 'class RpGoneX {}\n', 'rp-gone')
        rp_gone = scratch.git('rev-parse', 'rp-gone')
        scratch.git('switch', '-q', '-c', 'rp-dead', 'main')
        scratch.git('cherry-pick', rp_gone)
        commit('src/RD.cs', 'class RpDeadX {}\n', 'rp-dead')
        scratch.git('switch', '-q', '-c', 'an-pred', 'main')
        commit('src/AP.cs', 'class AnPredX {}\n', 'an-pred')
        scratch.git('switch', '-q', '-c', 'an-succ', 'an-pred')
        commit('src/AS.cs', 'class AnSuccX {}\n', 'an-succ')
        # a branch is carried whatever its own report says. `cw-pred` (SPLIT), `cw-stale` (a DONE report
        # 30 h old), `cw-moved` (a DONE report, then a commit it does not describe) and `cw-lost` (a DONE report whose lead
        # note is already landed) are each an ancestor of `cw-succ`, DONE and reviewed CLEAN at its tip (WAITING TO LAND)
        scratch.git('switch', '-q', '-c', 'cw-pred', 'main')
        commit('src/CP.cs', 'class CwPredX {}\n', 'cw-pred')
        scratch.git('switch', '-q', '-c', 'cw-stale', 'cw-pred')
        commit('src/CS.cs', 'class CwStaleX {}\n', 'cw-stale')
        scratch.git('switch', '-q', '-c', 'cw-moved', 'cw-stale')
        commit('src/CM.cs', 'class CwMovedX {}\n', 'cw-moved')
        cw_moved_at = scratch.git('rev-parse', 'cw-moved')
        commit('src/CM.cs', 'class CwMovedX { int AfterTheReport; }\n', 'a commit no report describes')
        scratch.git('switch', '-q', '-c', 'cw-lost', 'cw-moved')
        commit('src/CL.cs', 'class CwLostX {}\n', 'cw-lost')
        scratch.git('switch', '-q', '-c', 'cw-succ', 'cw-lost')
        commit('src/CU.cs', 'class CwSuccX {}\n', 'cw-succ')
        scratch.git('switch', '-q', 'main')
        scratch.write({'kb/Work/PB9.md': '`rp-dead` is ABANDONED, superseded by nothing.\n'})
        lane_at = {b: scratch.git('rev-parse', b) for b in ('lane-stopped', 'lane-free', 'lane-done', 'lane-running',
                                                                  'discharged', 'discharged-empty', 'no-head', 'no-head-bare')}
        resumed_at = scratch.git('rev-parse', 'resumed')
        scratch.git('switch', '-q', 'resumed')
        commit('src/J.cs', 'class ResumedX { int AfterTheReport; }\n', 'a commit no report describes')
        reviewed_at = scratch.git('rev-parse', 'reviewed-moved')
        scratch.git('switch', '-q', 'reviewed-moved')
        commit('src/S.cs', 'class ReviewedMovedX { int AfterTheReview; }\n', 'a commit after the review')
        # `reviewed-stamped`: CLEAN at a head, then only the DEVLOG stamp enqueue.py makes: still reviewed (kb/Work PB3023)
        stamped_at = scratch.git('rev-parse', 'reviewed-stamped')
        scratch.git('switch', '-q', 'reviewed-stamped')
        commit('DEVLOG/0042-the-fix.md', '## Entry 42 — 2026-10-11 20:00 PDT — the fix\n\nWhy.\n', 'DEVLOG 42: stamp')
        # CLEAN at a head, then a commit that changes only a register note and a DEVLOG entry: still
        # reviewed; a note commit that also changes a source file is not
        noted_at = scratch.git('rev-parse', 'reviewed-noted')
        scratch.git('switch', '-q', 'reviewed-noted')
        scratch.write({'kb/Work/PB9101.md': 'a note\n', 'DEVLOG/pending-noted.md': '## Noted\n\nWhy.\n'})
        scratch.git('add', 'kb/Work/PB9101.md', 'DEVLOG/pending-noted.md')
        scratch.git('commit', '-q', '-m', 'register-only: a note and a DEVLOG entry')
        noted_src_at = scratch.git('rev-parse', 'reviewed-noted-src')
        scratch.git('switch', '-q', 'reviewed-noted-src')
        scratch.write({'kb/Work/PB9102.md': 'a note\n', 'src/Y3b.cs': 'class NotedSrcX {}\n'})
        scratch.git('add', 'kb/Work/PB9102.md', 'src/Y3b.cs')
        scratch.git('commit', '-q', '-m', 'a note and a source file')
        # CLEAN at a head, then the settlers' one commit (DESIGN-landing-pipeline.md section 5.3): it changes only the files a settler owns,
        # and adds no entry, so it is mechanical and the branch stays reviewed
        settled_dir = settle.SETTLERS[0].writes[0]
        settled_at = scratch.git('rev-parse', 'reviewed-settled')
        scratch.git('switch', '-q', 'reviewed-settled')
        scratch.write({settled_dir + 'src/Y4.cs.json': '[]\n'})
        scratch.git('add', settled_dir)
        scratch.git('commit', '-q', '-m', 'settle: citation-baseline')
        # the same subject over a GROWN baseline (an entry a hand `--write-baseline --grow` added): not the settlers'
        # shrink, so the reviewer must read it and the branch waits for review
        grown_at = scratch.git('rev-parse', 'reviewed-grown')
        scratch.git('switch', '-q', 'reviewed-grown')
        scratch.write({settled_dir + 'src/Y5.cs.json': '[{"line": 3, "citation": "x", "kind": "no-such-clause", "reason": "r"}]\n'})
        scratch.git('add', settled_dir)
        scratch.git('commit', '-q', '-m', 'settle: citation-baseline')
        fmoved_at = scratch.git('rev-parse', 'findings-moved')
        scratch.git('switch', '-q', 'findings-moved')
        commit('src/FM.cs', 'class FindingsMovedX { int R1_1Answered; }\n', 'review R1-1: answered after the review')
        # a FINDINGS stamp at the report's HEAD, then a commit NO report describes (a resumed agent)
        fresumed_at = scratch.git('rev-parse', 'findings-resumed')
        scratch.git('switch', '-q', 'findings-resumed')
        commit('src/FR.cs', 'class FindingsResumedX { int AfterTheReport; }\n', 'a commit no report describes')
        fstamped_at = scratch.git('rev-parse', 'findings-stamped')
        scratch.git('switch', '-q', 'findings-stamped')
        commit('DEVLOG/0043-the-findings.md', '## Entry 43 — 2026-10-11 21:00 PDT — findings\n\nWhy.\n', 'DEVLOG 43: stamp')
        # A FINDINGS stamp, then a notes-only commit answering it (a branch whose fix is a note): the
        # answer is unreviewed work, WAITING FOR REVIEW, never the same findings handed to another finisher
        fnoted_at = scratch.git('rev-parse', 'findings-noted')
        scratch.git('switch', '-q', 'findings-noted')
        scratch.write({'kb/Work/PB9103.md': 'the blocker the review named\n', 'DEVLOG/pending-noted-answer.md': '## Answer\n\nWhy.\n'})
        scratch.git('add', 'kb/Work/PB9103.md', 'DEVLOG/pending-noted-answer.md')
        scratch.git('commit', '-q', '-m', 'review R1-1: the blocker filed as a note')
        scratch.git('switch', '-q', '-c', 'succ', 'pred')
        commit('src/V.cs', 'class SuccessorX {}\n', 'succ')
        # `fnd-pred` was reviewed FINDINGS; a later wave's finisher `fnd-fix` merged it and was reviewed CLEAN
        scratch.git('switch', '-q', '-c', 'fnd-fix', 'fnd-pred')
        commit('src/W2.cs', 'class FindingsFixedX {}\n', 'the findings answered')
        # `cpred` was reviewed CLEAN and `csucc`, its same-file successor cut from it, is not reviewed
        # yet: the predecessor lands at once, never held behind its successor. `xpred` ended FINDINGS at the cap and
        # `xsucc` (another note) merged it and was reviewed CLEAN: it carries xpred's unanswered findings, so it waits.
        for b, f in (('cpred', 'src/CP.cs'), ('xpred', 'src/XP.cs')):
            scratch.git('switch', '-q', '-c', b, 'main')
            commit(f, f'class {b.title()}X {{}}\n', b)
        # `upred` is DONE with NO stamp (its reviewer never returned: NO-RESULT) and `usucc`, its successor,
        # merged it and was reviewed CLEAN over the whole branch: an unreviewed checkpoint never lands alone, so `upred`
        # lands through `usucc` (IN FLIGHT, carried), never WAITING FOR REVIEW for a second reviewer.
        scratch.git('switch', '-q', '-c', 'upred', 'main')
        commit('src/UP.cs', 'class UpredX {}\n', 'upred')
        # `rpred` was reviewed FINDINGS (its findings file says so) and its review finisher came back
        # BLOCKED with NO commit, its branch `rpred-fix` fast-forwarded to rpred's head, after REWRITING the group's one
        # report for `rpred-fix` with no Review line, as its contract says. `rsucc` (another note) merged rpred and was
        # reviewed CLEAN: no report stamps rpred's findings any more, yet rsucc carries them, so it waits.
        scratch.git('switch', '-q', '-c', 'rpred', 'main')
        commit('src/RP.cs', 'class RpredX {}\n', 'rpred')
        # `tpred` ended FINDINGS at the round cap (round 3), and a round-4 review
        # was killed mid-append of its first finding, leaving a torn line. `tsucc` (another note) merged tpred and was
        # reviewed CLEAN. The tear answers nothing, so tsucc still carries tpred's unanswered findings and waits.
        scratch.git('switch', '-q', '-c', 'tpred', 'main')
        commit('src/TP.cs', 'class TpredX {}\n', 'tpred')
        scratch.git('branch', 'rpred-fix', 'rpred')
        scratch.git('switch', '-q', '-c', 'rsucc', 'rpred')
        commit('src/RS.cs', 'class RsuccX {}\n', 'rsucc')
        # a FINDINGS-stamped branch is a CARRIER (the planner owns its finisher), whatever its
        # predecessors' own report: `gpred` (no report) lands with `gsucc` (FINDINGS at its tip, DECISION), and a
        # FINDINGS predecessor `hpred` lands with `hsucc`, a plain successor not yet reviewed (WAITING FOR REVIEW)
        for b in ('gpred', 'hpred'):
            scratch.git('switch', '-q', '-c', b, 'main')
            commit(f'src/{b.title()}.cs', f'class {b.title()}X {{}}\n', b)
        for b, base, f in (('csucc', 'cpred', 'src/CS.cs'), ('xsucc', 'xpred', 'src/XS.cs'), ('usucc', 'upred', 'src/US.cs'),
                           ('tsucc', 'tpred', 'src/TS.cs'), ('gsucc', 'gpred', 'src/GS.cs'), ('hsucc', 'hpred', 'src/HS.cs')):
            scratch.git('switch', '-q', '-c', b, base)
            commit(f, f'class {b.title()}X {{}}\n', b)
        tips = {b: scratch.git('rev-parse', b) for b in ('done-branch', 'review-findings', 'succ', 'fnd-pred', 'fnd-fix',
                                                                'unreviewed', 'reviewed-moved', 'cpred', 'csucc',
                                                                'xpred', 'xsucc', 'upred', 'usucc', 'pred', 'rpred',
                                                                'rsucc', 'tpred', 'tsucc', 'gsucc', 'hpred', 'hsucc', 'findings-moved',
                                                                'findings-noted')}
        # modified-only: an unlanded change to an EXISTING file that declares no new name (train 1039b review: the
        # name test called it LANDED, and --apply would have deleted it)
        scratch.git('switch', '-q', '-c', 'modified-only', 'main')
        commit('src/A.cs', 'class Alpha { int Fixed() => 1; }\n', 'a method-body fix')
        # THE WORK REACHED MAIN AS OTHER COMMITS. `carried`: train 9999 (its manifest, its trailer
        # commit, its `Train 9999:` commit) took its head and the lander edited it in the train, so its own merge would
        # change main; `carried-moved`: the same, but the branch got a commit after the head the train took;
        # `unlanded-train`: named with its head by the manifest of train 7777, which never landed; `add-del`: a name one
        # commit added and the next deleted; `picked`: its commit cherry-picked onto main, which then edited the file;
        # `picked-lost`: the same, but main renamed the class it declares
        landed_coord = tmp / 'coord-landed'
        (landed_coord / 'scratch').mkdir(parents=True)
        manifest: list[dict] = []

        def train_commit(branch, path, text, cluster):
            tip = scratch.git('rev-parse', branch)
            base = scratch.git('merge-base', branch, 'main')      # where the branch was cut, as the train applier recorded
            manifest.append({'cluster': cluster, 'branch': branch, 'base': base, 'head': tip})
            # the body a lander rewrote: only the trailer survives (train 1053's 53A and 53G)
            commit(path, text, f'{cluster} PB1: the cluster as the lander edited it\n\nTrain-Cluster: {cluster}\n')
        scratch.git('switch', '-q', '-c', 'unlanded-train', 'main')
        commit('src/U.cs', 'class UniformUnlanded {}\n', 'unlanded-train')
        (landed_coord / 'scratch' / 'train7777-manifest.json').write_text(json.dumps(
            [{'cluster': 'K', 'branch': 'unlanded-train', 'base': scratch.git('rev-parse', 'main'),
              'head': scratch.git('rev-parse', 'unlanded-train')}]), encoding='utf-8', newline="\n")
        for b, f, name in (('carried', 'src/K.cs', 'KiloCarried'), ('carried-moved', 'src/M.cs', 'MikeMoved'),
                           ('picked', 'src/P.cs', 'PapaPicked'), ('picked-lost', 'src/Q.cs', 'QuebecLost'),
                           # a file added under tools/ is work, not the claude-skills submodule's gitlink
                           ('tools-only', 'tools/Extra/New.cs', 'ToolsOnly')):
            scratch.git('switch', '-q', '-c', b, 'main')
            commit(f, f'class {name} {{}}\n', b)
        # `picked-stamped` adds a file and its pending DEVLOG entry; main cherry-picks it and the
        # landing's stamp renames the entry, so the entry is absent from main and the branch is still LANDED
        scratch.git('switch', '-q', '-c', 'picked-stamped', 'main')
        scratch.write({'src/S2.cs': 'class SierraStamped {}\n', 'DEVLOG/pending-sierra.md': '## Sierra\n\nWhy.\n'})
        scratch.git('add', 'src/S2.cs', 'DEVLOG/pending-sierra.md')
        scratch.git('commit', '-q', '-m', 'picked-stamped')
        scratch.git('switch', '-q', '-c', 'add-del', 'main')
        commit('src/A.cs', 'class Alpha {}\nclass TransientName {}\n', 'a WIP name')
        commit('src/A.cs', 'class Alpha { int Kept() => 2; }\n', 'the WIP name deleted, a body fix kept')
        # `ejected` changes only an existing file (no added file to read UNLANDED by), so the train record decides it
        scratch.git('switch', '-q', '-c', 'ejected', 'main')
        commit('src/A.cs', 'class Alpha { int Ejected() => 3; }\n', 'a method-body fix its train ejected')
        scratch.git('switch', '-q', 'main')
        # an EARLIER train reusing the letters lands after train 9999's members were cut (train 1056 before train 1055),
        # so their base..last range holds its K and E; `ejected` is train 9999's cluster E in the manifest,
        # but its lander ejected it: no E commit in train 9999, and the earlier train's E must not carry it
        commit('src/K0.cs', 'class KiloEarlier {}\n', 'K PB2: an earlier train\'s cluster K\n\nTrain-Cluster: K\n')
        commit('src/E0.cs', 'class EchoEarlier {}\n', 'E PB3: an earlier train\'s cluster E\n\nTrain-Cluster: E\n')
        commit('DEVLOG/9998-train.md', 'train 9998\n', 'Train 9998: DEVLOG 0, the earlier train\'s last commit')
        train_commit('carried', 'src/K.cs', 'class KiloCarried { int EditedInTrain; }\n', 'K')
        k9999 = scratch.git('log', '-1', '--format=%h')
        train_commit('carried-moved', 'src/M.cs', 'class MikeMoved { int EditedInTrain; }\n', 'M')
        manifest.append({'cluster': 'E', 'branch': 'ejected', 'base': scratch.git('merge-base', 'ejected', 'main'),
                         'head': scratch.git('rev-parse', 'ejected')})
        commit('DEVLOG/9999-train.md', 'train 9999\n', 'Train 9999: DEVLOG 1, the train\'s last commit')
        (landed_coord / 'scratch' / 'train9999-manifest.json').write_text(json.dumps(manifest), encoding='utf-8', newline="\n")
        for b, f, text in (('picked', 'src/P.cs', 'class PapaPicked { int LaterOnMain; }\n'),
                           ('picked-lost', 'src/Q.cs', 'class QuebecRenamed {}\n')):
            scratch.git('cherry-pick', b)
            commit(f, text, f'main edits the file {b} added')
        scratch.git('cherry-pick', 'picked-stamped')
        scratch.git('mv', 'DEVLOG/pending-sierra.md', 'DEVLOG/0001-sierra.md')
        scratch.git('commit', '-q', '-m', 'DEVLOG 1: stamp the entry')
        # A TRAIN BRANCH WHOSE ONLY COMMIT IS A MERGE OF MEMBERS THAT THEN LANDED THEMSELVES. `train-clean`: one merge, git's
        # own clean merge of main and the member; the member lands on main, which stamps (renames) its pending entry.
        # `train-hand-edit` and `train-hand-add`: the merge carries a hand resolution main lacks (an edit to an existing
        # file; an added file), so neither is a merge of work already on main.
        for member, mfile, mentry in (('tm-member', 'src/TM.cs', 'tm'), ('tm-edit', 'src/TME.cs', 'tme'), ('tm-add', 'src/TMA.cs', 'tma')):
            scratch.git('switch', '-q', '-c', member, 'main')
            scratch.write({mfile: f'class {member.replace("-", "")} {{}}\n', f'DEVLOG/pending-{mentry}.md': f'## {mentry}\n\nWhy.\n'})
            scratch.git('add', mfile, f'DEVLOG/pending-{mentry}.md')
            scratch.git('commit', '-q', '-m', member)
        # the train's own first parent is a commit main also holds (the train's base), so neither parent of its merge
        # contains the other and the merge base is not the member. Origin/main and each train then have TWO merge bases,
        # tm-base and the member; tm-base is dated an hour BEFORE the members, so `git diff origin/main...<train>` takes
        # the member (the newer), as it did on a CI runner whose fixture commits all fell in one second, and the train's
        # added files read from that base alone would be only src/TB.cs, which main has (merge_bases)
        scratch.git('switch', '-q', '-c', 'tm-base', 'main')
        scratch.write({'src/TB.cs': 'class TrainBaseX {}\n'})
        scratch.git('add', 'src/TB.cs')
        scratch.git('commit', '-q', '-m', "the train's base", when=int(time.time()) - 3600)
        for train, member in (('train-clean', 'tm-member'), ('train-hand-edit', 'tm-edit'), ('train-hand-add', 'tm-add')):
            scratch.git('switch', '-q', '-c', train, 'tm-base')
            scratch.git('merge', '-q', '--no-ff', '--no-commit', member)
            if train == 'train-hand-edit':
                scratch.write({'src/A.cs': 'class Alpha { int HandResolved() => 4; }\n'})
                scratch.git('add', 'src/A.cs')
            elif train == 'train-hand-add':
                scratch.write({'src/HandOnly.cs': 'class HandOnlyX {}\n'})
                scratch.git('add', 'src/HandOnly.cs')
            scratch.git('commit', '-q', '-m', f'Train 1: merge {member}')
        scratch.git('switch', '-q', 'main')
        scratch.git('merge', '-q', '--no-ff', '-m', 'Merge pull request #6 from tm-base', 'tm-base')
        for member, mentry in (('tm-member', 'tm'), ('tm-edit', 'tme'), ('tm-add', 'tma')):
            scratch.git('merge', '-q', '--no-ff', '-m', f'Merge pull request #7 from {member}', member)
            scratch.git('mv', f'DEVLOG/pending-{mentry}.md', f'DEVLOG/0002-{mentry}.md')
            scratch.git('commit', '-q', '-m', f'DEVLOG 2: stamp {mentry}')
        scratch.git('switch', '-q', 'carried-moved')
        commit('src/M.cs', 'class MikeMoved { int AfterTheTrain; }\n', 'a commit after the head the train took')
        # a pushed branch that lands is deleted on origin too; a remote that moved on is kept
        scratch.git('push', '-q', 'origin', 'landed-content')
        scratch.git('switch', '-q', '-c', 'tmp-remote', 'merged')
        commit('src/R.cs', 'class RomeoRemoteOnly {}\n', 'a commit only the remote holds')
        scratch.git('push', '-q', 'origin', 'tmp-remote:merged')
        scratch.git('switch', '-q', 'main')
        scratch.git('branch', '-D', 'tmp-remote')
        scratch.git('push', '-q', 'origin', 'main')
        scratch.git('fetch', '-q', 'origin')
        # `lane-stopped` got what `enqueue.py land` commits before its gate: origin/main merged in cleanly, the DEVLOG
        # stamp; its attempt then stopped at that tip with exit 5 (GATE RED). The attempts are written by the lane's own
        # writer (land_lane.launch) and completed in its runner's record shape (run_attempt: rc, verdict, end_head).
        scratch.git('switch', '-q', 'lane-stopped')
        scratch.git('merge', '-q', '--no-edit', 'origin/main')
        commit('DEVLOG/0043-lane.md', '## Entry 43 — 2026-10-15 12:00 PDT — lane\n\nWhy.\n', 'DEVLOG 43: stamp the entry')
        scratch.git('switch', '-q', 'main')
        import land_lane  # noqa: PLC0415  (scripts/orchestrator: it imports this module back)

        def attempt(branch: str, head: str, rc: int | None, verdict: str = '', end_head: str | None = None) -> None:
            rec = land_lane.launch(landed_coord, repo, {'name': branch, 'tip': head, 'worktree': str(repo)}, 'self-test',
                                   lambda argv, log: 4242)
            if rc is not None:
                land_lane.update(rec, {'rc': rc, 'verdict': verdict, 'ended': '2026-10-15T19:00:00+00:00',
                                       'end_head': end_head or head})
        attempt('lane-stopped', lane_at['lane-stopped'], 5, 'GATE RED (Linux) on x',
                scratch.git('rev-parse', 'lane-stopped'))
        attempt('lane-free', lane_at['lane-free'], 12, 'GATE BUSY (Windows) on g2')   # a retry-when-free exit; exit 3 is a STOP
        attempt('lane-done', lane_at['lane-done'], 0, 'ENQUEUED')
        attempt('qsucc', once_at['qsucc'], 0, 'ENQUEUED')
        attempt('lane-running', lane_at['lane-running'], None)
        attempt('done-branch', 'an-older-head', 5, 'GATE RED (Windows) on an-older-head')   # not at this tip: ignored
        wt = tmp / 'worktrees'
        # worktrees: dirty-but-merged (DECISION), locked by a live agent, locked by a dead pid (LANDED), detached
        scratch.git('worktree', 'add', '-q', '-b', 'dirty-merged', str(wt / 'dirty-merged'), 'main')
        (wt / 'dirty-merged' / 'scratch.txt').write_text('uncommitted\n', encoding='utf-8', newline="\n")
        scratch.git('worktree', 'add', '-q', '-b', 'agent-live', str(wt / 'agent-live'), 'main')
        scratch.git('worktree', 'lock', '--reason', 'claude agent live (pid 101)', str(wt / 'agent-live'))
        scratch.git('worktree', 'add', '-q', '-b', 'agent-dead', str(wt / 'agent-dead'), 'main')
        scratch.git('worktree', 'lock', '--reason', 'claude agent dead (pid 102)', str(wt / 'agent-dead'))
        # an operator's HOLD, no pid: IN FLIGHT (frozen), named as a hold and never as a live agent
        scratch.git('worktree', 'add', '-q', '-b', 'agent-held', str(wt / 'agent-held'), 'main')
        scratch.git('worktree', 'lock', '--reason', 'HELD by the operator 2026-11-16: 2002 work is frozen by the owner',
                    str(wt / 'agent-held'))
        scratch.git('worktree', 'add', '-q', '--detach', str(wt / 'pin'), 'main')
        # unreadable: a landed worktree whose status git cannot produce (a corrupt index) holding an untracked file
        scratch.git('worktree', 'add', '-q', '-b', 'unreadable', str(wt / 'unreadable'), 'main')
        (wt / 'unreadable' / 'precious.txt').write_text('uncommitted\n', encoding='utf-8', newline="\n")
        (repo / '.git' / 'worktrees' / 'unreadable' / 'index').write_bytes(b'not an index')
        rdir = tmp / 'reports'
        rdir.mkdir()
        hours = lambda h: time.time() - h * 3600  # noqa: E731
        # a FINDINGS stamp names its findings file where the review wrote it (the coordination scratch below): the
        # survey reads every stamped path, and one that cannot be opened is a tear
        at_scratch = lambda rel: (landed_coord / 'scratch' / rel).as_posix()  # noqa: E731
        for name, text, h in (
                # the attended shape: Status, Worktree (a Windows path), Branch, HEAD, Base
                ('w9998a-PB1-report.md', 'Status: DONE\nWorktree: E:\\x\\.claude\\worktrees\\done-wt\n'
                                         f'Branch: `done-branch`\nHEAD: {tips["done-branch"][:9]}\nBase: 1234567\n'
                                         f'**Review:** CLEAN w9998a-review-r1 {tips["done-branch"]}\n', 10),
                ('w9998k-PB12-report.md', f'Status: DONE\nBranch: unreviewed · head {tips["unreviewed"][:12]}\n', 10),
                ('w9998l-PB13-report.md', f'Status: DONE\nBranch: review-findings\nHEAD: {tips["review-findings"]}\n'
                                          f'**Review:** FINDINGS 2 w9998l-review-r1 {tips["review-findings"]} '
                                          'E:/s/review-w9998-l.jsonl\n', 10),
                # rewritten for the commit after the review: the report covers the tip, the stamp does not
                ('w9998m-PB14-report.md', f'Status: DONE\nBranch: reviewed-moved\nHEAD: {tips["reviewed-moved"]}\n'
                                          f'**Review:** CLEAN w9998m-review-r1 {reviewed_at[:12]}\n', 10),
                ('w9998n-PB15-report.md', f'Status: DONE\nBranch: succ\nHEAD: {tips["succ"]}\n'
                                          f'**Review:** CLEAN w9998n-r1 {tips["succ"]}\n', 10),
                ('w9998q-PB17-report.md', f'Status: DONE\nBranch: reviewed-stamped\nHEAD: {stamped_at[:12]}\n'
                                          f'**Review:** CLEAN w9998q-review-r1 {stamped_at[:12]}\n', 10),
                ('w9989a-PB76-report.md', f'Status: DONE\nBranch: reviewed-noted\nHEAD: {scratch.git("rev-parse", "reviewed-noted")}\n'
                                          f'**Review:** CLEAN w9989a-review-r1 {noted_at[:12]}\n', 10),
                ('w9989b-PB77-report.md', f'Status: DONE\nBranch: reviewed-noted-src\nHEAD: {scratch.git("rev-parse", "reviewed-noted-src")}\n'
                                          f'**Review:** CLEAN w9989b-review-r1 {noted_src_at[:12]}\n', 10),
                ('w9989c-PB9201-report.md', f'Status: DONE\nBranch: reviewed-settled\nHEAD: {scratch.git("rev-parse", "reviewed-settled")}\n'
                                          f'**Review:** CLEAN w9989c-review-r1 {settled_at[:12]}\n', 10),
                ('w9989d-PB9202-report.md', f'Status: DONE\nBranch: reviewed-grown\nHEAD: {scratch.git("rev-parse", "reviewed-grown")}\n'
                                          f'**Review:** CLEAN w9989d-review-r1 {grown_at[:12]}\n', 10),
                # rewritten for the answers committed after the FINDINGS review (the report covers the
                # tip, the stamp does not), and a FINDINGS stamp followed only by the DEVLOG stamp (it still covers)
                ('w9992a-PB50-report.md', f'Status: DONE\nBranch: findings-moved\nHEAD: {tips["findings-moved"]}\n'
                                          f'**Review:** FINDINGS 1 w9992a-r1 {fmoved_at[:12]} E:/s/review-w9992-a.jsonl\n', 10),
                # 30 h old, over --stale-hours: an old report WITH findings is still the finisher's, never "land it"
                ('w9992b-PB51-report.md', f'Status: DONE\nBranch: findings-stamped\nHEAD: {fstamped_at[:12]}\n'
                                          f'**Review:** FINDINGS 1 w9992b-r1 {fstamped_at[:12]} E:/s/review-w9992-b.jsonl\n', 30),
                ('w9992d-PB53-report.md', f'Status: DONE\nBranch: findings-noted\nHEAD: {tips["findings-noted"]}\n'
                                          f'**Review:** FINDINGS 1 w9992d-r1 {fnoted_at[:12]} E:/s/review-w9992-d.jsonl\n', 10),
                ('w9992c-PB52-report.md', f'Status: DONE\nBranch: findings-resumed\nHEAD: {fresumed_at[:12]}\n'
                                          f'**Review:** FINDINGS 1 w9992c-r1 {fresumed_at[:12]} E:/s/review-w9992-c.jsonl\n', 10),
                ('w9998o-PB16-report.md', f'Status: DONE\nBranch: fnd-pred\nHEAD: {tips["fnd-pred"]}\n'
                                          f'**Review:** FINDINGS 1 w9998o-r1 {tips["fnd-pred"]} {at_scratch("review-w9998-o.jsonl")}\n', 10),
                ('w9998p-PB16-report.md', f'Status: DONE\nBranch: fnd-fix\nHEAD: {tips["fnd-fix"]}\n'
                                          f'**Review:** CLEAN w9998p-r1 {tips["fnd-fix"]}\n', 10),
                ('w9997a-PB30-report.md', f'Status: DONE\nBranch: cpred\nHEAD: {tips["cpred"]}\n'
                                          f'**Review:** CLEAN w9997a-r1 {tips["cpred"]}\n', 10),
                ('w9997b-PB31-report.md', f'Status: DONE\nBranch: csucc\nHEAD: {tips["csucc"]}\n', 10),
                ('w9997c-PB32-report.md', f'Status: DONE\nBranch: xpred\nHEAD: {tips["xpred"]}\n'
                                          f'**Review:** FINDINGS 1 w9997c-r3 {tips["xpred"]} {at_scratch("w9997/review-w9997-c.jsonl")}\n', 10),
                ('w9997d-PB33-report.md', f'Status: DONE\nBranch: xsucc\nHEAD: {tips["xsucc"]}\n'
                                          f'**Review:** CLEAN w9997d-r1 {tips["xsucc"]}\n', 10),
                ('w9997e-PB34-report.md', f'Status: DONE\nBranch: upred\nHEAD: {tips["upred"]}\n', 10),
                ('w9997f-PB35-report.md', f'Status: DONE\nBranch: usucc\nHEAD: {tips["usucc"]}\n'
                                          f'**Review:** CLEAN w9997f-r1 {tips["usucc"]}\n', 10),
                # the finisher's rewrite of rpred's report (BLOCKED, its own branch, no Review line)
                ('w9996a-PB40-report.md', f'Status: BLOCKED\nBranch: rpred-fix\nHEAD: {tips["rpred"]}\n\n'
                                          '## Review findings\n- R1-1 not answered: blocked\n', 10),
                ('w9996b-PB41-report.md', f'Status: DONE\nBranch: rsucc\nHEAD: {tips["rsucc"]}\n'
                                          f'**Review:** CLEAN w9996b-r1 {tips["rsucc"]}\n', 10),
                # tpred's report keeps its capped FINDINGS stamp; tsucc is reviewed CLEAN
                ('w9993a-PB42-report.md', f'Status: DONE\nBranch: tpred\nHEAD: {tips["tpred"]}\n'
                                          f'**Review:** FINDINGS 1 w9993a-r3 {tips["tpred"]} {at_scratch("w9993/review-w9993-a.jsonl")}\n', 10),
                ('w9993b-PB43-report.md', f'Status: DONE\nBranch: tsucc\nHEAD: {tips["tsucc"]}\n'
                                          f'**Review:** CLEAN w9993b-r1 {tips["tsucc"]}\n', 10),
                # gsucc ended FINDINGS (a finisher is due) and carries gpred, which has no report;
                # hpred ended FINDINGS and hsucc, which merged it, is finished and not reviewed yet
                ('w9991a-PB44-report.md', f'Status: DONE\nBranch: gsucc\nHEAD: {tips["gsucc"]}\n'
                                          f'**Review:** FINDINGS 1 w9991a-r1 {tips["gsucc"]} E:/s/review-w9991-a.jsonl\n', 10),
                ('w9991b-PB45-report.md', f'Status: DONE\nBranch: hpred\nHEAD: {tips["hpred"]}\n'
                                          f'**Review:** FINDINGS 1 w9991b-r1 {tips["hpred"]} E:/s/review-w9991-b.jsonl\n', 10),
                ('w9991c-PB46-report.md', f'Status: DONE\nBranch: hsucc\nHEAD: {tips["hsucc"]}\n', 10),
                # the report, the review and the landing lane's attempt at the tip
                ('w9998r-PB18-report.md', f'Status: DONE\nBranch: lane-stopped · head {lane_at["lane-stopped"][:12]}\n'
                                          f'**Review:** CLEAN w9998r-r1 {lane_at["lane-stopped"]}\n', 10),
                ('w9998s-PB19-report.md', f'Status: DONE\nBranch: lane-free\nHEAD: {lane_at["lane-free"]}\n'
                                          f'**Review:** CLEAN w9998s-r1 {lane_at["lane-free"]}\n', 10),
                ('w9998t-PB20-report.md', f'Status: DONE\nBranch: lane-done\nHEAD: {lane_at["lane-done"]}\n'
                                          f'**Review:** CLEAN w9998t-r1 {lane_at["lane-done"]}\n', 10),
                ('w9998u-PB21-report.md', f'Status: DONE\nBranch: lane-running\nHEAD: {lane_at["lane-running"]}\n'
                                          f'**Review:** CLEAN w9998u-r1 {lane_at["lane-running"]}\n', 10),
                ('w9998v-PB22-report.md', f'**Status:** DISCHARGED · **branch:** `discharged` · **base:** `{main_at[:9]}` · '
                                          f'**HEAD:** `{lane_at["discharged"][:9]}`\n'
                                          f'**Review:** CLEAN w9998v-r1 {lane_at["discharged"]}\n', 10),
                ('w9998w-PB23-report.md', f'Status: DISCHARGED\nBranch: discharged-empty · base {main_at} · head {main_at}\n'
                                          f'**Review:** CLEAN w9998w-r1 {lane_at["discharged-empty"]}\n', 10),
                # a header whose HEAD gives no sha takes the head its review stamp names; with no stamp
                # either it describes no commit of the branch
                ('w9998x-PB24-report.md', 'Status: DONE\nBranch: no-head\n**HEAD:** see the trailing commit\n'
                                          f'**Review:** CLEAN w9998x-r1 {lane_at["no-head"]}\n', 10),
                ('w9998y-PB25-report.md', 'Status: DONE\nBranch: no-head-bare\n**HEAD:** see the trailing commit\n', 10),
                # SPLIT branches another branch carries (replayed by cherry-pick, or an ancestor of a
                # finished one), and the ones that stay decisions (partly replayed, replayed by an ABANDONED branch)
                # both ends of a chain reviewed CLEAN, and a CLEAN predecessor inside a queued successor
                *((f'w9989{n}-PB7{i}-report.md', f'Status: DONE\nBranch: {b}\nHEAD: {once_at[b]}\n'
                                                 f'**Review:** CLEAN w9989{n}-r1 {once_at[b]}\n', 10)
                  for i, (n, b) in enumerate((('a', 'wpred'), ('b', 'wsucc'), ('c', 'qpred'), ('d', 'qsucc')))),
                ('w9990a-PB60-report.md', 'SPLIT\nBranch: rp-pred\n', 10),
                ('w9990b-PB61-report.md', 'SPLIT\nBranch: rp-succ\n', 10),
                ('w9990c-PB62-report.md', 'SPLIT\nBranch: rp-part\n', 10),
                ('w9990d-PB63-report.md', 'SPLIT\nBranch: rp-partc\n', 10),
                ('w9990e-PB64-report.md', 'SPLIT\nBranch: rp-gone\n', 10),
                ('w9990f-PB65-report.md', 'SPLIT\nBranch: rp-dead\n', 10),
                ('w9990g-PB66-report.md', 'SPLIT\nBranch: an-pred\n', 10),
                ('w9990h-PB67-report.md', f'Status: DONE\nBranch: an-succ\nHEAD: {scratch.git("rev-parse", "an-succ")}\n', 10),
                # every DECISION that is an ancestor of a finished branch lands through it, whatever its report
                ('w9990i-PB68-report.md', 'SPLIT\nBranch: cw-pred\n', 10),
                ('w9990j-PB69-report.md', f'Status: DONE\nBranch: cw-stale\nHEAD: {scratch.git("rev-parse", "cw-stale")}\n', 30),
                ('w9990k-PB74-report.md', f'Status: DONE\nBranch: cw-moved\nHEAD: {cw_moved_at}\n', 10),
                ('w9990l-PB4-report.md', f'Status: DONE\nBranch: cw-lost\nHEAD: {scratch.git("rev-parse", "cw-lost")}\n', 10),
                ('w9990m-PB75-report.md', f'Status: DONE\nBranch: cw-succ\nHEAD: {scratch.git("rev-parse", "cw-succ")}\n'
                                          f'**Review:** CLEAN w9990m-r1 {scratch.git("rev-parse", "cw-succ")}\n', 10),
                ('w9998b-PB2-report.md', 'SPLIT\nBranch: split-branch\n', 10),
                ('w9998c-PB3-report-v2.md', 'Status: DONE\nBranch: orphan\n', 10),        # suffixed: invisible, and said so
                ('w1op25-suite85-pins-report.md', 'Status: DONE\nBranch: orphan\n', 11),   # no PB lead: invisible, and said so
                ('clerk-pins-report.md', 'Status: DONE\nBranch: orphan\n', 10),            # another role's: no refused report
                ('w9998d-PB4-report.md', '**Status:** DONE · **branch:** `superseded`\n', 10),
                ('w9998e-PB5-report.md', 'DONE\n**worktree:** `E:/x/.claude/worktrees/stale-wt` · branch stale-done\n', 30),
                ('w9998f-PB6-report.md', f'Status: DONE\nBranch: resumed\nHEAD: {resumed_at}\n', 10),
                ('w9998g-PB7-report.md', 'Status: DONE\nBranch: other\n\n## Notes\nits predecessor was orphan\n', 10),
                # a header whose branch field names another branch is not about the one it names as its base
                ('w9998h-PB9-report.md', 'Status: DONE\nWorktree: E:\\x\\worktrees\\zz (branch zz)\nBase: orphan\n', 10),
                # a carried branch's lead note is still open, so without the train record it read WAITING TO LAND
                ('w9998i-PB10-report.md', 'Status: DONE\nBranch: carried\n', 10),
                ('w9998j-PB11-report.md', 'Status: DONE\nBranch: carried-moved\n', 11)):
            (rdir / name).write_text(text, encoding='utf-8', newline="\n")
            os.utime(rdir / name, (hours(h), hours(h)))
        # THE FINDINGS FILES, the one source of unanswered findings, written by the
        # review's own tool where each wave keeps them: xpred's (capped), fnd-pred's (answered by its own note's later
        # finisher), rpred's (its finisher came back BLOCKED with no commit), and pred's, whose FINDINGS a later round
        # answered CLEAN, so succ, which contains it, carries nothing. An R2 shard sharing the name lives two levels
        # down (`<coord>/scratch/r2-<sha>/batch-<n>`), outside the survey's search by name.
        import review_findings  # noqa: PLC0415  (scripts/orchestrator)
        fscratch = landed_coord / 'scratch'

        def review_file(path: pathlib.Path, rounds: list[tuple[str, str, list[str]]], cap: int = 0) -> None:
            for k, (branch, head, severities) in enumerate(rounds, 1):
                review_findings.start(path, k, branch, head, f'w-self-test-r{k}')
                for n, sev in enumerate(severities, 1):
                    review_findings.finding(path, k, json.dumps({'file': 'src/X.cs', 'line': n, 'category': 'correctness',
                                                                 'summary': 's', 'severity': sev, 'failure_scenario': 'x'}))
                review_findings.verdict(path, k, review_findings.BLOCKING_AT_CAP if k == cap else review_findings.BLOCKING_DEFAULT)
        review_file(fscratch / 'w9997' / 'review-w9997-c.jsonl', [('xpred', tips['xpred'], ['high'])], cap=1)
        review_file(fscratch / 'review-w9998-o.jsonl', [('fnd-pred', tips['fnd-pred'], ['high'])])
        review_file(fscratch / 'w9996' / 'review-w9996-a.jsonl', [('rpred', tips['rpred'], ['high', 'low'])])
        review_file(fscratch / 'w9995' / 'review-w9995-a.jsonl', [('pred', tips['pred'], ['high']), ('pred', tips['pred'], [])])
        # tpred's three rounds, the third capped, then a round-4 finding torn mid-append
        tfile = fscratch / 'w9993' / 'review-w9993-a.jsonl'
        review_file(tfile, [('tpred', tips['tpred'], ['high'])] * 3, cap=3)
        review_findings.start(tfile, 4, 'tpred', tips['tpred'], 'w-self-test-r4')
        tear_at = len(tfile.read_text(encoding='utf-8').splitlines()) + 1
        with tfile.open('a', encoding='utf-8', newline='\n') as f:
            f.write('{"kind": "finding", "round": 4, "file": "src/X.cs", "li')
        # a torn file naming a branch and head this repository lacks: the survey says it, holds nothing else, and goes on
        # (every check below runs)
        torn = fscratch / 'w9994' / 'review-w9994-t.jsonl'
        review_findings.start(torn, 1, 'gone', '0abcdef', 'w9994t-r1')
        with torn.open('a', encoding='utf-8', newline='\n') as f:
            f.write('{"kind": "verdict", "round": 1, "bra')
        (fscratch / 'r2-0abc' / 'batch-1').mkdir(parents=True)
        (fscratch / 'r2-0abc' / 'batch-1' / 'review-cli--code--f1.jsonl').write_text('{"type": "read", "file": "x.cs"}\n', encoding='utf-8', newline='\n')
        # BRANCHES OF ORIGIN. `ro-landed` exists only on origin and its work is on main (its commit, made
        # 10 h ago, is merged into main); `ro-unlanded` exists only on origin and carries a file main lacks; `ro-moved`
        # has a local branch, and origin moved on past it by a commit; a merge-queue branch is no one's work. None has
        # a worktree; all are committed 10 h ago, so none is fresh.
        ro_when = int(hours(10))

        def ro_commit(path: str, text: str, msg: str, offset: int = 0) -> None:
            scratch.write({path: text})
            scratch.git('add', path)
            scratch.git('commit', '-q', '-m', msg, when=ro_when + offset)

        scratch.git('switch', '-q', '-c', 'ro-tmp', 'main')
        ro_commit('src/RoLanded.cs', 'class RoLandedX {}\n', 'ro-landed')
        scratch.git('push', '-q', 'origin', 'ro-tmp:refs/heads/ro-landed')
        scratch.git('switch', '-q', 'main')
        scratch.git('merge', '-q', '--no-ff', '--no-edit', 'ro-tmp')
        scratch.git('push', '-q', 'origin', 'main')
        scratch.git('branch', '-q', '-D', 'ro-tmp')
        scratch.git('switch', '-q', '-c', 'ro-tmp', 'main')
        ro_commit('src/RoUnlanded.cs', 'class RoUnlandedX {}\n', 'ro-unlanded')
        scratch.git('push', '-q', 'origin', 'ro-tmp:refs/heads/ro-unlanded')
        scratch.git('push', '-q', 'origin', 'ro-tmp:refs/heads/gh-readonly-queue/main/pr-1-abc')
        scratch.git('switch', '-q', 'main')
        scratch.git('branch', '-q', '-D', 'ro-tmp')
        scratch.git('switch', '-q', '-c', 'ro-moved', 'main')
        ro_commit('src/RoMoved.cs', 'class RoMovedX {}\n', 'ro-moved: the local tip')
        scratch.git('push', '-q', 'origin', 'ro-moved')
        ro_commit('src/RoMoved2.cs', 'class RoMoved2X {}\n', 'ro-moved: origin moved on', 60)
        scratch.git('push', '-q', 'origin', 'ro-moved')
        scratch.git('reset', '-q', '--hard', 'HEAD~1')
        scratch.git('switch', '-q', 'main')
        scratch.git('fetch', '-q', '--prune', 'origin')
        # age everything but `fresh` past --min-age: the branch reflogs, each worktree's HEAD log
        common = repo / '.git'
        for p in list((common / 'logs').rglob('*')):
            if p.is_file() and p.name not in ('fresh', 'merged-own', 'merged-bare', 'merged-ff'):
                os.utime(p, (hours(10), hours(10)))
        for d in (common / 'worktrees').iterdir():
            os.utime(d / 'logs' / 'HEAD', (hours(10), hours(10)))
        os.utime(common / 'logs' / 'refs' / 'heads' / 'stale-done', (hours(40), hours(40)))  # idle since before its report
        alive = {101: 'claude.exe', 102: None}
        live = lambda reason: live_holder(reason, alive_pid=lambda pid: alive.get(pid))  # noqa: E731
        terminal = lambda n: n == 'PB4'  # noqa: E731
        rows = {r.name: r for r in survey(repo, reports=report_index(rdir, terminal),
                                          refused=refused_reports(rdir), slugs={'w9999a'}, min_age=180,
                                          stale_hours=24, live=live, coord_dir=landed_coord, prs=None, account=None)}
        want = {'merged': 'LANDED', 'merged-own': 'LANDED', 'merged-bare': 'IN FLIGHT', 'merged-ff': 'IN FLIGHT',
                'tm-base': 'LANDED', 'tm-member': 'LANDED', 'tm-edit': 'LANDED', 'tm-add': 'LANDED', 'train-clean': 'LANDED',
                'train-hand-edit': 'DECISION', 'train-hand-add': 'DECISION',
                'landed-content': 'LANDED', 'orphan': 'DECISION', 'done-branch': 'WAITING TO LAND',
                'split-branch': 'DECISION', 'w9999a-ledger': 'IN FLIGHT', 'fresh': 'IN FLIGHT', 'superseded': 'DECISION',
                'stale-done': 'DECISION', 'resumed': 'DECISION',
                'dirty-merged': 'DECISION', 'agent-live': 'IN FLIGHT', 'agent-dead': 'LANDED', 'agent-held': 'IN FLIGHT', '(detached) pin': 'DECISION',
                'modified-only': 'DECISION', 'unreadable': 'DECISION',
                'carried': 'LANDED', 'carried-moved': 'DECISION', 'add-del': 'DECISION', 'picked': 'LANDED', 'picked-stamped': 'LANDED',
                'picked-lost': 'DECISION', 'tools-only': 'DECISION', 'unlanded-train': 'DECISION', 'ejected': 'DECISION',
                'unreviewed': 'WAITING FOR REVIEW', 'review-findings': 'DECISION', 'reviewed-moved': 'WAITING FOR REVIEW',
                'pred': 'IN FLIGHT', 'succ': 'WAITING TO LAND', 'fnd-pred': 'IN FLIGHT', 'fnd-fix': 'WAITING TO LAND',
                'reviewed-stamped': 'WAITING TO LAND', 'reviewed-noted': 'WAITING TO LAND',
                'reviewed-noted-src': 'WAITING FOR REVIEW', 'reviewed-settled': 'WAITING TO LAND',
                'reviewed-grown': 'WAITING FOR REVIEW',
                'lane-stopped': 'STOPPED', 'lane-pred': 'IN FLIGHT', 'lane-free': 'WAITING TO LAND',
                'lane-done': 'ENQUEUED', 'lane-running': 'WAITING TO LAND', 'discharged': 'WAITING TO LAND',
                'discharged-empty': 'DECISION', 'no-head': 'WAITING TO LAND', 'no-head-bare': 'DECISION',
                'cpred': 'WAITING TO LAND', 'csucc': 'WAITING FOR REVIEW', 'xpred': 'IN FLIGHT', 'xsucc': 'IN FLIGHT',
                'upred': 'IN FLIGHT', 'usucc': 'WAITING TO LAND',
                'rpred': 'IN FLIGHT', 'rpred-fix': 'IN FLIGHT', 'rsucc': 'WAITING TO LAND',
                'tpred': 'IN FLIGHT', 'tsucc': 'IN FLIGHT',
                'gpred': 'IN FLIGHT', 'gsucc': 'DECISION', 'hpred': 'IN FLIGHT', 'hsucc': 'WAITING FOR REVIEW',
                'findings-moved': 'WAITING FOR REVIEW', 'findings-stamped': 'DECISION', 'findings-noted': 'WAITING FOR REVIEW',
                'rp-pred': 'IN FLIGHT', 'rp-succ': 'DECISION', 'rp-part': 'DECISION', 'rp-partc': 'DECISION',
                'rp-gone': 'DECISION', 'rp-dead': 'DECISION', 'an-pred': 'IN FLIGHT', 'an-succ': 'WAITING FOR REVIEW',
                'cw-pred': 'IN FLIGHT', 'cw-stale': 'IN FLIGHT', 'cw-moved': 'IN FLIGHT', 'cw-lost': 'IN FLIGHT',
                'cw-succ': 'WAITING TO LAND',
                'findings-resumed': 'DECISION', 'wpred': 'WAITING TO LAND', 'wsucc': 'IN FLIGHT',
                'qpred': 'IN FLIGHT', 'qsucc': 'ENQUEUED',
                # branches of origin
                'ro-landed': 'LANDED', 'ro-unlanded': 'DECISION', 'ro-moved': 'DECISION', 'origin/ro-moved': 'DECISION',
                'origin/merged': 'IN FLIGHT'}
        for name, state in want.items():
            got = rows.get(name)
            check(got is not None and got.state == state, f'{name}: want {state}, got {got.state if got else "no row"} ({got.why if got else ""})')
        # a branch is landed ONCE
        check((rows['wsucc'].waits_on, rows['wsucc'].carrier, 'which lands on its own' in rows['wsucc'].why,
               rows['wpred'].waits_on, rows['wpred'].carrier) == ('wpred', '', True, '', ''),
              f'a WAITING TO LAND successor waits for its WAITING TO LAND predecessor, which lands on its own: '
              f'{rows["wsucc"].state} {rows["wsucc"].why}')
        check((rows['qpred'].carrier, rows['qpred'].waits_on, 'contained in qsucc (ENQUEUED)' in rows['qpred'].why,
               rows['qsucc'].carrier) == ('qsucc', '', True, ''),
              f'a WAITING TO LAND predecessor inside an ENQUEUED successor lands through it: {rows["qpred"].why}')
        check('wsucc' not in [r.name for r in landing_order(list(rows.values()), lambda note: (0, 1))]
              and 'wpred' in [r.name for r in landing_order(list(rows.values()), lambda note: (0, 1))],
              'the landing lane is offered the predecessor, never its waiting successor')
        # kb/Work PB4396: ONE STEP PER FILE. The ledger's chain records (written from the planner's groups.json by
        # make_dispatch_specs.py through dispatch_ledger.record_dispatch, read by chain_records): wsucc's dispatch
        # (w9989b) CONTINUES wpred, so the CLEAN wpred lands with wsucc, never alone, and wsucc is not held behind
        # it; wpred's own dispatch (w9989a) left an overflow (open, no other dispatch names it), so wpred waits
        # for the next link; an overflow note another dispatch has taken, or one that landed, holds nothing.
        import dispatch_ledger  # noqa: PLC0415  (scripts/orchestrator: THE ledger writer)
        chain_coord = tmp / 'coord-chain'
        chain_coord.mkdir()
        dispatch_ledger.record_dispatch(chain_coord, '9989', [
            {'letter': 'a', 'notes': ['PB70'], 'files': ['src/WP.cs'], 'overflow': ['PB990', 'PB991', 'PB992']},
            {'letter': 'b', 'notes': ['PB71'], 'files': ['src/WS.cs'], 'continues': ['wpred']},
            {'letter': 'e', 'notes': ['PB991'], 'files': ['src/WP.cs']}], lambda n: False)
        records = chain_records(chain_coord, lambda n: n == 'PB992')
        check([(c.slug, c.notes, c.continues, c.pending) for c in records]
              == [('w9989a', ('PB70',), (), ('PB990',)), ('w9989b', ('PB71',), ('wpred',), ())],
              f'the chain records: a continuation, and an overflow pending only while open and taken by no other '
              f'dispatch: {records}')
        check(chain_records(chain_coord, lambda n: True) == [] and chain_records(None, lambda n: False) == [],
              'a ledger whose notes are all landed holds no chain, and no coordination directory holds none')
        # (w9989a is also the slug of reviewed-noted's report, of another lead: the lead tells them apart)
        for label, chain in (('a continuation', [ChainRecord('w9989b', ('PB71',), ('wpred',), ())]),
                             ('an overflow', [ChainRecord('w9989a', ('PB70',), (), ('PB990',))])):
            crows = {r.name: r for r in survey(repo, reports=report_index(rdir, terminal), slugs={'w9999a'}, min_age=180,
                                               stale_hours=24, live=live, coord_dir=landed_coord, prs=None, chains=chain,
                                               account=None)}
            check((crows['wpred'].state, crows['wpred'].chain, crows['wsucc'].state, crows['wsucc'].waits_on,
                   'wpred' in owned(list(crows.values())))
                  == ('IN FLIGHT', chain[0].slug, 'WAITING TO LAND', '', False)
                  and crows['wpred'].overflow == chain[0].pending,
                  f'{label}: the CLEAN chain link wpred is IN FLIGHT (owned by no one), and wsucc lands: '
                  f'{crows["wpred"].state} {crows["wpred"].why} / {crows["wsucc"].state} {crows["wsucc"].why}')
            check('one step per file' in crows['wpred'].why and chain[0].slug in crows['wpred'].why,
                  f'{label}: the held link names the rule and the dispatch: {crows["wpred"].why}')
        # ONE RULE FOR A FINISHED BRANCH: coverage, never age; the lane's attempt at the tip
        check('exit 5' in rows['lane-stopped'].why and 'step 4 finisher' in rows['lane-stopped'].why
              and 'later commits mechanical' in rows['lane-stopped'].why,
              f'a stopped attempt at a tip of mechanical commits after the report is STOPPED, its owner named: '
              f'{rows["lane-stopped"].why}')
        check('contained in lane-stopped (STOPPED)' in rows['lane-pred'].why,
              f'a predecessor of a STOPPED branch lands through it: {rows["lane-pred"].why}')
        check('exit 12' in rows['lane-free'].why and 'gate lock' in rows['lane-free'].why,
              f'an exit-12 attempt waits with the lane\'s retry rule named: {rows["lane-free"].why}')
        check('exit 0' in rows['lane-done'].why, f'an exit-0 attempt at the tip reads ENQUEUED offline: {rows["lane-done"].why}')
        check('being landed' in rows['lane-running'].why, f'a running attempt is said: {rows["lane-running"].why}')
        check('the landing lane lands it' in rows['done-branch'].why and 'an-older' not in rows['done-branch'].why,
              f'an attempt at another head does not decide this tip: {rows["done-branch"].why}')
        check('DISCHARGED' in rows['discharged-empty'].why and 'Review CLEAN' not in rows['discharged-empty'].why,
              f'a DISCHARGED report whose HEAD is its base is not finished: {rows["discharged-empty"].why}')
        check('names no HEAD' in rows['no-head-bare'].why,
              f'a report naming no HEAD and carrying no review stamp covers nothing: {rows["no-head-bare"].why}')
        check('Review CLEAN at' in rows['no-head'].why and rows['no-head'].report.head == lane_at['no-head'],
              f'a report whose HEAD gives no sha is covered by the head its CLEAN stamp names (PB3476): '
              f'{rows["no-head"].why}')
        check('1 commit since the report' in rows['resumed'].why,
              f'a commit after the report that no report describes is a DECISION, counted: {rows["resumed"].why}')
        check(rows['landed-content'].content == 'LANDED', 'a branch re-applied on main classifies LANDED by content')
        # a merged branch touched a minute ago reads LANDED when it carried work (its tip is off main's
        # own line), IN FLIGHT when it carried none (cut from main, or fast-forwarded to it)
        check(all(rows[b].content == 'MERGED' and rows[b].age_min < 180 for b in ('merged-own', 'merged-bare', 'merged-ff'))
              and not rows['merged-own'].on_main_line
              and all(rows[b].on_main_line for b in ('merged', 'merged-bare', 'merged-ff')),
              'the fixture: three merged branches touched a minute ago; only merged-own has a commit of its own')
        check('idle 180 min' in rows['merged-own'].why and 'changed' in rows['merged-own'].why,
              f'a fresh LANDED row says why --apply keeps it: {rows["merged-own"].why}')
        check(not any(rows[b].why.startswith('MERGED') for b in ('merged-bare', 'merged-ff')),
              'a merged branch with no commit of its own reads by its age, not by "its work is on main"')
        idle_bare = dataclasses.replace(rows['merged-bare'], age_min=999.0)
        check(lifecycle(idle_bare, in_flight_slugs=set(), min_age=180, live=live)[0] == 'LANDED',
              'a merged branch with no commit of its own reads LANDED once it is idle (the age guard, as before)')
        check(lifecycle(dataclasses.replace(rows['merged-own'], dirty=1), in_flight_slugs=set(), min_age=180, live=live)[0]
              == 'IN FLIGHT', 'a fresh merged branch with uncommitted edits is not LANDED: its worktree holds work')
        check(rows['orphan'].why.count('looks like a fix-lane report') == 2 and 'w9998c-PB3-report-v2.md' in rows['orphan'].why
              and 'w1op25-suite85-pins-report.md' in rows['orphan'].why
              and 'w<wave><letter>-PB<lead note>-report.md' in rows['orphan'].why
              and 'no fix-lane report names it' not in rows['orphan'].why and rows['done-branch'].refused == '',
              'a report name REPORT_NAME refuses (a suffix, no PB lead) stays invisible to the lanes, and the survey names each '
              'file and the name they need; a correctly named report reads as before; a name below the header binds nothing: '
              + rows['orphan'].why)
        check([p.name for p in coord.refused_report_names(rdir)] == ['w1op25-suite85-pins-report.md', 'w9998c-PB3-report-v2.md'],
              'the refused names are the wave-named files REPORT_NAME refuses, never a file of another role (clerk-...-report.md)')
        check('SPLIT' in rows['split-branch'].why, 'a DECISION row names its report status')
        check('already landed' in rows['superseded'].why, 'a DONE report whose lead note landed is superseded')
        check('never landed' in rows['stale-done'].why, 'a DONE report over --stale-hours is a DECISION, said so')
        check('uncommitted' in rows['dirty-merged'].why, 'a dirty landed worktree is a DECISION, with the reason')
        check('no review stamp' in rows['unreviewed'].why, 'a DONE branch with no review stamp waits for its reviewer')
        check('but the branch is at' in rows['reviewed-moved'].why, 'a stamp at an older head is unreviewed work, said so')
        check('2 findings' in rows['review-findings'].why and 'finisher' in rows['review-findings'].why,
              'a FINDINGS stamp is a finisher DECISION, with the findings file')
        # The planner reads THIS survey's coverage (Coverage.review), so a FINDINGS
        # stamp at a head the branch moved past is WAITING FOR REVIEW to both and gets no finisher; one followed only by
        # the DEVLOG stamp still covers its tip, and gets its finisher
        import plan_wave  # noqa: PLC0415  (it imports this module back)
        check('Review FINDINGS at' in rows['findings-moved'].why and 'finding' in rows['findings-stamped'].why,
              f'a FINDINGS stamp at an older head is unreviewed work; one followed only by the DEVLOG stamp covers: '
              f'{rows["findings-moved"].why} / {rows["findings-stamped"].why}')
        coverage = Coverage(list(rows.values()), repo=repo)
        from reports import load_reports  # noqa: PLC0415
        from clusters import Note  # noqa: PLC0415
        preps = load_reports(rdir)
        pnotes = {n: Note(n, 'open', 'process', n, [], '', 0) for n in ('PB50', 'PB51', 'PB52')}
        plan = plan_wave.plan(pnotes, [{'file': f'src/{f}.cs', 'files': [], 'harm': 0, 'notes': [{'id': n}]}
                                       for n, f in (('PB50', 'FM'), ('PB51', 'FS'), ('PB52', 'FR'))], [], preps,
                              lambda b: rows[b].content if b in rows else 'ABSENT', {}, coord.rules(), 100,
                              review_covers=lambda rep: coverage.review(rep.review, rep.branch),
                              report_covers=lambda rep: coverage.report(rep.head, rep.branch))
        fins = {i: g.pred for g in plan['groups'] if g.kind == 'finisher' for i in g.notes}
        check(('PB50' in fins, plan['waiting'].get('PB50', '').startswith('WAITING FOR REVIEW'),
               'FINISH-FIRST: the branch review of w9992b' in fins.get('PB51', ''), 'PB51' in plan['waiting'])
              == (False, True, True, False),
              f'the planner plans no finisher for a FINDINGS stamp at an older head (WAITING FOR REVIEW, as the survey '
              f'reads it) and one for a stamp that covers the tip: groups {fins}, waiting {plan["waiting"]}')
        # The drift test: the planner names WAITING FOR REVIEW for a FINDINGS-stamped branch exactly where
        # lifecycle() reads it WAITING FOR REVIEW; a report followed by a commit no report describes is a DECISION there
        # and RESUMED here (no reviewer is ever dispatched for it), and neither is a finisher
        said = {n: ('WAITING FOR REVIEW' if plan['waiting'].get(n, '').startswith('WAITING FOR REVIEW') else
                    'RESUMED' if plan['waiting'].get(n, '').startswith('RESUMED') else 'planned' if n in fins else '?')
                for n in ('PB50', 'PB51', 'PB52')}
        check(said == {'PB50': 'WAITING FOR REVIEW', 'PB51': 'planned', 'PB52': 'RESUMED'}
              and all((rows[b].state == 'WAITING FOR REVIEW') == (said[n] == 'WAITING FOR REVIEW')
                      for n, b in (('PB50', 'findings-moved'), ('PB51', 'findings-stamped'), ('PB52', 'findings-resumed'))),
              f'the planner and lifecycle() read one FINDINGS branch one way (PB3446): planner {said}, survey '
              f'{[rows[b].state for b in ("findings-moved", "findings-stamped", "findings-resumed")]}')
        check('1 commit since the report' in rows['findings-resumed'].why,
              f'a FINDINGS report followed by a commit no report describes is a DECISION: {rows["findings-resumed"].why}')
        # the survey's promise "a finisher answers them, and the next wave plans it" holds for a lead the
        # fix lane's clusters do not hold (a `process_only` note, or one only its branch has), and for a report over
        # --stale-hours (findings-stamped is 30 h old): the DECISION row says the finisher is due, not "land it", and the
        # planner, asked on the same rows with NO cluster holding the lead note, plans that finisher
        check('next wave plans it' in rows['findings-stamped'].why and 'never landed' not in rows['findings-stamped'].why
              and 'finisher is overdue' in rows['findings-stamped'].why,
              f'an old report with unanswered findings is the finisher\'s, not "land it": {rows["findings-stamped"].why}')
        check(finisher_due(rows['findings-stamped']) and not finisher_due(rows['stale-done']),
              'finisher_due and the stale-report arm read the same FINDINGS rule (findings_open)')
        unseen_plan = plan_wave.plan(pnotes, [], [], preps, lambda b: rows[b].content if b in rows else 'ABSENT', {},
                                     coord.rules(), 100,
                                     review_covers=lambda rep: coverage.review(rep.review, rep.branch),
                                     report_covers=lambda rep: coverage.report(rep.head, rep.branch))
        check([g.notes for g in unseen_plan['groups'] if g.kind == 'finisher'] == [['PB51']],
              f'every DECISION row that promises the next wave plans a finisher is planned one, with no cluster holding '
              f'its lead: {[(g.kind, g.notes) for g in unseen_plan["groups"]]}')
        check('contained in succ' in rows['pred'].why, f'a predecessor lands through its successor: {rows["pred"].why}')
        # the survey reads the planner's own carrier rule (replay_view) and ancestry for a SPLIT branch too
        check((rows['rp-pred'].carrier, 'replayed by rp-succ (DECISION)' in rows['rp-pred'].why,
               rows['rp-succ'].carrier, rows['rp-part'].carrier, rows['rp-partc'].carrier, rows['rp-gone'].carrier)
              == ('rp-succ', True, '', '', '', ''),
              f'a SPLIT branch another SPLIT branch replays by cherry-pick is carried, not a decision; a partly '
              f'replayed one and one replayed by an ABANDONED branch are decisions: {rows["rp-pred"].why}')
        check((rows['an-pred'].carrier, 'contained in an-succ (WAITING FOR REVIEW)' in rows['an-pred'].why)
              == ('an-succ', True),
              f'a SPLIT branch that a finished branch contains lands through it (the planner\'s branch_carrier): '
              f'{rows["an-pred"].why}')
        cw = ('cw-pred', 'cw-stale', 'cw-moved', 'cw-lost')
        check(all(rows[b].carrier == 'cw-succ' and 'contained in cw-succ (WAITING TO LAND)' in rows[b].why for b in cw),
              f'a SPLIT, a stale, a resumed and a superseded DECISION that a branch WAITING TO LAND contains land through '
              f'it, whatever their reports say (kb/Work PB3386): {[(b, rows[b].carrier, rows[b].why) for b in cw]}')
        check('contained in fnd-fix' in rows['fnd-pred'].why,
              f'a FINDINGS branch its finisher merged lands through the finisher: {rows["fnd-pred"].why}')
        # owned(): IN FLIGHT by the branch's OWN lifecycle only; a contained branch names its carrier and is not owned
        # (the planner's FINDINGS arm waits only on an owned branch)
        live_set = owned(list(rows.values()))
        check((rows['fnd-pred'].carrier, rows['pred'].carrier, rows['lane-pred'].carrier, rows['fresh'].carrier)
              == ('fnd-fix', 'succ', 'lane-stopped', ''), 'contained() names the carrier; a fresh branch has none')
        check(live_set == {n for n, s in want.items() if s == 'IN FLIGHT'} - {'fnd-pred', 'pred', 'lane-pred', 'xpred', 'xsucc', 'upred', 'rpred', 'rpred-fix', 'rsucc', 'tpred', 'tsucc', 'gpred', 'hpred', 'rp-pred', 'an-pred', 'cw-pred', 'cw-stale', 'cw-moved', 'cw-lost', 'wsucc', 'qpred'},
              f'owned = IN FLIGHT by its own lifecycle (lock, ledger, touch), never by containment: {sorted(live_set)}')
        # locked() is the LOCK-ONLY half of owned(): a live agent's lock, never a ledger group or a
        # recent touch (which owned() folds in), and never a lock whose pid is dead
        lock_set = locked(list(rows.values()), live)
        check(set(lock_set) == {'agent-live', 'agent-held'} and set(lock_set) <= live_set
              and lock_set['agent-held'].startswith('HELD by the operator')
              and {'fresh', 'w9999a-ledger'} <= live_set and not ({'fresh', 'w9999a-ledger'} & set(lock_set)),
              f'locked = the branches a live lock holds (an agent, a hold), with the reason; owned also holds the ledger '
              f'and the touch: {lock_set}')
        check("an operator's hold, not an agent (HELD by the operator, set " in rows['agent-held'].why
              and 'live agent' not in rows['agent-held'].why
              and 'a live agent, claude agent live (pid 101)' in rows['agent-live'].why,
              f"a HELD lock reads as an operator's hold with its setter and reason, a pid lock as a live agent (PB6496): "
              f"{rows['agent-held'].why} / {rows['agent-live'].why}")
        # the three lock kinds and the hold's re-ask date, as pure functions
        alive_fake = {101: 'claude.exe'}.get
        check([lock_kind(r, alive_fake) for r in (None, 'HELD: pinned tree, Mythos session 2026-11-12',
                                                  'claude agent live (pid 101)', 'claude agent dead (pid 102)',
                                                  'HELD by x 2026-11-01: names claude agent (pid 102)', 'by hand')]
              == [None, 'hold', 'agent', 'dead agent', 'hold', 'hand'],
              'lock_kind tells a hold, a live agent, a dead pid and a hand lock apart, a HELD reason first')
        # the IN FLIGHT rule reads the lock's live holder through its stale layers (worktree_lease.live_holder)
        taken = dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds')
        gone = {'pid': 2 ** 31 - 3, 'started_at': taken}
        imp = Lease('L-imp', 'implementer', 'pb1-branch', None, taken, 'an implementer', {}, None)
        killed = lambda under: Lease('L-gate', 'gate', 'gate.py', None, taken, 'a gate killed mid-run', gone,  # noqa: E731
                                     under).reason()
        layered = lambda name, under: Row(name, 'UNLANDED', [], [], 1, f'E:/w/{name}', killed(under), 0, 10_000.0,  # noqa: E731
                                          'c0ffee')
        over_live = layered('pb1-branch', imp.reason())
        over_stale = layered('pb2-branch', dataclasses.replace(imp, heartbeat=gone).reason())
        check(lifecycle(over_live, in_flight_slugs=set(), min_age=180)
              == ('IN FLIGHT', f'worktree locked by {imp.describe()}')
              and lifecycle(over_stale, in_flight_slugs=set(), min_age=180)[0] != 'IN FLIGHT'
              and locked([over_live, over_stale]) == {'pb1-branch': imp.reason()},
              'a gate killed over an implementer\'s live lease leaves the worktree IN FLIGHT, locked by the implementer '
              '(and `locked` names its lease); over a stale lease nothing holds it')
        today = dt.date(2026, 11, 29)
        h1 = hold_of('HELD by the resume unit 2026-11-27: 2002 frozen; re-ask 2026-12-10')
        h2 = hold_of('HELD: pinned tree of wave 4, Mythos session 2026-11-12')
        h3 = hold_of('HELD until the toolchain lands')
        check(h1 and (h1.setter, h1.set_on, h1.reask_on, h1.due(today)) == ('the resume unit', dt.date(2026, 11, 27),
                                                                             dt.date(2026, 12, 10), False)
              and h2 and (h2.setter, h2.reask_on, h2.due(today)) == ('Mythos session', dt.date(2026, 11, 19), True)
              and h3 and (h3.setter, h3.set_on, h3.due(today)) == ('an unnamed setter', None, True)
              and hold_of('claude agent (pid 3)') is None,
              f'a hold names its setter and day; its re-ask date is its own, else {HOLD_REASK_DAYS} days after it was set, '
              f'and a hold with no date is due now: {h1} {h2} {h3}')
        lines = hold_lines([Tree('E:/w/a', 'a', h1.reason, ''), Tree('E:/w/pin', None, h2.reason, ''),
                            Tree('E:/w/c', 'c', 'claude agent (pid 3)', ''), Tree('E:/w/d', 'd', None, '')], today)
        check(len(lines) == 2 and lines[0].startswith('⛔ OWNER QUESTION: keep or release? (detached) pin — HELD by Mythos session')
              and lines[1].startswith('a — HELD by the resume unit, set 2 days ago, re-ask 2026-12-10:'),
              f"hold_lines lists every hold, a due one first as the owner's question, and no other lock: {lines}")
        gated = Lease('L-gate', 'gate', 'gate.py', None, taken, 'a gate run over a hold', gone, h1.reason).reason()
        under_gate = hold_lines([Tree('E:/w/a', 'a', gated, ''), Tree('E:/w/e', 'e', imp.reason(), '')], today)
        check(len(under_gate) == 1 and under_gate[0].startswith('a — HELD by the resume unit'),
              f'a hold a gate nested over, live or killed, is still listed: it lies at the bottom of the stack; a lease '
              f'is no hold: {under_gate}')
        # no hold. A predecessor reviewed CLEAN keeps its own lifecycle inside an unreviewed successor;
        # a successor carrying another note's unanswered FINDINGS waits on that branch; a finisher of the SAME note
        # (fnd-fix, above) carries them to answer them and lands
        check('the landing lane lands it' in rows['cpred'].why and not rows['cpred'].carrier,
              f'a predecessor reviewed CLEAN lands at once, not through its successor: {rows["cpred"].why}')
        check((rows['xsucc'].waits_on, 'carries xpred (PB32)' in rows['xsucc'].why, rows['xpred'].carrier)
              == ('xpred', True, 'xsucc'),
              f'a successor carrying its predecessor\'s unanswered FINDINGS waits on it: {rows["xsucc"].why}')
        # the hold is read from the FINDINGS FILE, never a report's stamp: rpred's finisher came back BLOCKED
        # with no commit and rewrote the report for its own branch with no Review line, so no report shows the findings
        # any more. ONE OWNER PER CASE: rpred's verdict is UNCAPPED (a review finisher followed it), so
        # rsucc's own review, CLEAN over a head that contains rpred's, answers it and rsucc lands; xsucc's predecessor
        # ended CAPPED (no finisher followed), whose findings belong to xpred's next-wave finisher, so xsucc waits
        # (above). review_answers pins the rule at each of its edges.
        check((rows['rsucc'].waits_on, rows['rsucc'].carrier, rows['rpred'].carrier, 'the landing lane lands it' in rows['rsucc'].why)
              == ('', '', 'rsucc', True),
              f'a successor CLEAN over its predecessor\'s UNCAPPED findings is not held: {rows["rsucc"].state} {rows["rsucc"].why}')
        graph_now = branch_graph([r.tip for r in rows.values() if r.tip], repo)
        uncapped = {'torn': '', 'capped': False, 'head': tips['rpred']}
        check([review_answers(v, rows[b], graph_now) for v, b in (
                  (uncapped, 'rsucc'), ({**uncapped, 'capped': True}, 'rsucc'), ({**uncapped, 'torn': 'cut'}, 'rsucc'),
                  ({**uncapped, 'head': tips['xpred']}, 'rsucc'), ({**uncapped, 'head': ''}, 'rsucc'),
                  (uncapped, 'rpred'), (uncapped, 'orphan'))]
              == [True, False, False, False, False, False, False],
              'review_answers: only an uncapped, untorn verdict whose head the row\'s CLEAN review contains is answered')
        # the planner's side reads the same rule from the findings file itself (answered_by_carrier): rpred's uncapped
        # file is answered by rsucc's CLEAN review, xpred's capped one is not, a stamp naming no file answers nothing
        stamp_of = lambda b, f: Review('FINDINGS', 1, 'w-self-test', tips[b], str(f) if f else None)  # noqa: E731
        rs_review = rows['rsucc'].report.review
        check([answered_by_carrier(stamp_of('rpred', fscratch / 'w9996' / 'review-w9996-a.jsonl'), rs_review, graph_now),
               answered_by_carrier(stamp_of('xpred', fscratch / 'w9997' / 'review-w9997-c.jsonl'), rows['xsucc'].report.review,
                                   graph_now),
               answered_by_carrier(stamp_of('rpred', None), rs_review, graph_now),
               answered_by_carrier(stamp_of('rpred', fscratch / 'w9996' / 'review-w9996-a.jsonl'), None, graph_now)]
              == [True, False, False, False],
              'answered_by_carrier: the planner reads the findings file\'s last verdict through the survey\'s rule')
        # a torn file holds every branch it names and every branch containing a head it names. tpred's
        # file is torn by a round-4 append after its capped round 3, so tsucc is HELD (never WAITING TO LAND), and its
        # why names the tear and the repair
        check((rows['tsucc'].state, rows['tsucc'].waits_on, 'carries tpred (PB42)' in rows['tsucc'].why,
               f'review-w9993-a.jsonl:{tear_at} (byte ' in rows['tsucc'].why and 'not JSON' in rows['tsucc'].why,
               'review_findings.py repair ' in rows['tsucc'].why) == ('IN FLIGHT', 'tpred', True, True, True),
              f'a successor whose predecessor\'s findings file is torn is held, the tear named: '
              f'{rows["tsucc"].state} {rows["tsucc"].why}')
        # Both directions of one rule: a branch whose review ended FINDINGS is a carrier, because the
        # planner owns its finisher. A predecessor with no report of its own lands with it (gpred: IN FLIGHT, carried,
        # never a DECISION row for the operator to decide by hand) and the FINDINGS branch itself stays the DECISION
        # row its finisher answers; a FINDINGS predecessor inside a plain, unreviewed successor (hpred) is carried by
        # it, is not owned, and so keeps its finisher (plan_wave's FINDINGS arm), while hsucc keeps reading its review
        check((rows['gpred'].carrier, 'contained in gsucc (DECISION)' in rows['gpred'].why, rows['gsucc'].carrier)
              == ('gsucc', True, ''),
              f'a predecessor of a FINDINGS-stamped branch lands through it: {rows["gpred"].why}')
        check((rows['hpred'].carrier, rows['hsucc'].carrier) == ('hsucc', ''),
              f'a FINDINGS predecessor inside an unreviewed successor is carried by it: {rows["hpred"].why}')
        # THE PROPERTY at representative cuts (review_findings.py --self-test proves it at every byte):
        # the survey's own reader (unanswered over findings_files) and carrying_findings, re-run on tsucc for each body
        # of tpred's findings file. Expected results from the rule: a cut inside a record holds tsucc; among them the
        # swallowed-record cut of the reviewer's probe case 3 (round 2's FINDINGS verdict lost its newline and round
        # 3's start was glued on; the round-4 reader read round 1 CLEAN and released tsucc) and a cut inside a "§"
        # (the round-4 reader raised UnicodeDecodeError out of the survey); a cut at a record boundary reads exactly
        # its records' verdict (round 1 CLEAN: tsucc lands; round 2 FINDINGS: held).
        kept = tfile.read_bytes()

        def body(name: str, rounds: list[tuple[str, list[str]]], then: bytes = b'', capped_at: int = 0) -> bytes:
            p = tmp / 'cuts' / f'review-{name}.jsonl'
            for k, (summary, severities) in enumerate(rounds, 1):
                review_findings.start(p, k, 'tpred', tips['tpred'], f'w-cut-r{k}')
                for n, sev in enumerate(severities, 1):
                    review_findings.finding(p, k, json.dumps({'file': 'src/X.cs', 'line': n, 'category': 'c', 'severity': sev,
                                                              'summary': summary, 'failure_scenario': 'x'},
                                                             ensure_ascii=False))
                review_findings.verdict(p, k, review_findings.BLOCKING_AT_CAP if k == capped_at else review_findings.BLOCKING_DEFAULT)
            return p.read_bytes() + then

        two = body('two', [('s', []), ('s', ['high'])], capped_at=2)
        glued = json.dumps({'kind': 'start', 'round': 3, 'branch': 'tpred', 'head': tips['tpred'],
                            'reviewer': 'w-cut-r3'}).encode() + b'\n'
        sect = json.dumps({'kind': 'finding', 'round': 2, 'summary': '§14.9 wrong'}, ensure_ascii=False).encode()  # citation-audit: example
        one = body('one', [('s', [])])
        cuts = (('probe case 3: round 2 FINDINGS lost its newline, round 3 start glued on', two[:-1] + glued, 'IN FLIGHT', True),
                ('round 2 FINDINGS lost its newline', two[:-1], 'IN FLIGHT', True),
                ('inside a "§" of a round-2 finding', body('sect', [('§ 1', [])]) + json.dumps(
                    {'kind': 'start', 'round': 2, 'branch': 'tpred', 'head': tips['tpred'], 'reviewer': 'w-cut-r2'}).encode()
                 + b'\n' + sect[:sect.index('§'.encode()) + 1], 'IN FLIGHT', True),
                ('at a record boundary after round 1 CLEAN', one, 'WAITING TO LAND', False),
                ('at a record boundary after a CAPPED round 2 FINDINGS', two, 'IN FLIGHT', False),
                # the same cut after an UNCAPPED round 2 (a review finisher followed it): tsucc's own
                # CLEAN review answers it
                ('at a record boundary after an UNCAPPED round 2 FINDINGS', body('uncapped', [('s', []), ('s', ['high'])]),
                 'WAITING TO LAND', False),
                # discovery is BY NAME, so a file the survey cannot read, or whose first line is no record,
                # is still listed and read TORN. Each is made at the file's FIRST read (where the round-5 discovery
                # opened it and dropped it): a BOM (an operator's hand edit through Windows PowerShell 5.1), a read
                # denied (pathlib's open raising PermissionError) and a real directory in the file's place. A file that
                # names no branch holds the branches of the note whose review it records (tpred, by its wave name) and
                # every branch containing their tips
                ('with a UTF-8 byte-order mark', review_findings.BOM + two, 'IN FLIGHT', True),
                ('unreadable: opening it raises PermissionError', two, 'IN FLIGHT', True),
                ('unreadable: a directory in its place', None, 'IN FLIGHT', True))
        real_open = pathlib.Path.open

        def deny(self, *a, **k):
            if self == tfile:
                raise PermissionError(13, 'Permission denied', str(self))
            return real_open(self, *a, **k)

        for what, cut, want_state, torn_cut in cuts:
            if cut is None:
                tfile.unlink()
                tfile.mkdir()
            else:
                tfile.write_bytes(cut)
            cut_rows = [dataclasses.replace(r) for r in rows.values()]
            ts = next(r for r in cut_rows if r.name == 'tsucc')
            ts.state, ts.waits_on, ts.why = 'WAITING TO LAND', '', ''
            if 'PermissionError' in what:
                pathlib.Path.open = deny
            try:
                carrying_findings(cut_rows, branch_graph([r.tip for r in cut_rows if r.tip], repo),
                                  review_findings.unanswered(review_findings.findings_files(fscratch)),
                                  report_index(rdir, terminal))
                got = (ts.state, ts.waits_on, 'TORN' in ts.why)
            except Exception as e:  # noqa: BLE001  (the round-4 reader raised here; a raise is a failed check, never a crash)
                got = (f'RAISED {e!r}', '', False)
            finally:
                pathlib.Path.open = real_open
                if cut is None:
                    tfile.rmdir()
            check(got == (want_state, 'tpred' if want_state == 'IN FLIGHT' else '', torn_cut),
                  f'tpred\'s findings file cut {what}: tsucc reads {want_state}{" (TORN)" if torn_cut else ""}: {got} {ts.why}')
        tfile.write_bytes(kept)
        check(not rows['succ'].waits_on and 'unanswered' not in rows['succ'].why,
              f'a FINDINGS round that a later round answered CLEAN holds nothing: {rows["succ"].why}')
        check((rows['upred'].carrier, 'contained in usucc (WAITING TO LAND)' in rows['upred'].why) == ('usucc', True),
              f'a finished predecessor with no clean stamp at its tip lands through its successor, never alone and '
              f'never reviewed twice (review R1-2): {rows["upred"].why}')
        check(set(rows) == set(want), f'every branch and detached worktree has a row: {sorted(set(rows) ^ set(want))}')
        check(rows['modified-only'].content == 'CHECK', 'a branch that only modifies an existing file is not LANDED')
        check(rows['unreadable'].dirty > 0, 'a worktree whose status git cannot produce counts as dirty')
        check(f'carried by train 9999 as cluster K ({k9999})' in rows['carried'].why,
              f'a train-carried branch names its own train\'s commit ({k9999}), not an earlier train\'s: {rows["carried"].why}')
        check(rows['ejected'].content == 'CHECK' and not rows['ejected'].how,
              f'an ejected member is not carried by an earlier train\'s commit of its letter: {rows["ejected"].why}')
        check(rows['carried-moved'].content == 'CHECK', 'a branch that moved past the head its train took is not carried')
        check('TransientName' not in rows['add-del'].lost,
              f'a name one commit added and the next deleted is not lost: {rows["add-del"].lost}')
        check(rows['tools-only'].content == 'UNLANDED' and rows['tools-only'].absent == ['tools/Extra/New.cs'],
              f'a branch that adds only a file under tools/ is UNLANDED work, its file named, not an unnamed CHECK (kb/Work PB3474): '
              f'{rows["tools-only"].content} {rows["tools-only"].absent}')
        check('patch-equivalent' in rows['picked'].why, f'a cherry-picked branch says so: {rows["picked"].why}')
        check(rows['picked-stamped'].content == 'LANDED' and rows['picked-stamped'].absent == ['DEVLOG/pending-sierra.md'],
              f'a cherry-picked branch whose pending DEVLOG entry the stamp renamed is LANDED (kb/Work PB3318): '
              f'{rows["picked-stamped"].content} {rows["picked-stamped"].absent}')
        check(rows['train-clean'].content == 'LANDED' and 'merge' in rows['train-clean'].how
              and rows['train-clean'].absent == ['DEVLOG/pending-tm.md'],
              f'a train branch whose one commit merges members that landed themselves is LANDED: '
              f'{rows["train-clean"].content} {rows["train-clean"].how!r} {rows["train-clean"].absent}')
        check(rows['train-hand-edit'].content == 'UNLANDED' and rows['train-hand-add'].content == 'UNLANDED',
              f'a train merge with a hand resolution main lacks is never carried: '
              f'{rows["train-hand-edit"].content} / {rows["train-hand-add"].content}')
        check(rows['picked-lost'].content == 'CHECK' and rows['picked-lost'].lost == ['QuebecLost'],
              f'a cherry-picked branch with a name main lacks stays CHECK: {rows["picked-lost"].lost}')
        # THE PULL-REQUEST STATES (kb/Work PB3023): ONE reader (queue_facts.read); a PR in the queue is
        # ENQUEUED; one handed to the queue but not in it (auto-merge on, or the lane's ENQUEUED attempt at the tip) is
        # NOT QUEUED with how long it has waited; one the queue removed, or whose required check FAILED before the queue,
        # still at the branch's tip, is BOUNCED with the reason; a bounced PR whose branch moved on (the finisher's fix)
        # reads by its report again; offline it is a non-observation (None)
        ci = lambda job, status, concl='': {'databaseId': job, 'name': 'ci-gate', 'status': status,  # noqa: E731
                                           'conclusion': concl or None, 'completedAt': '2026-10-22T18:46:46Z'}
        fake_gh = queue_facts.fake([
            queue_facts.node(17, 'done-branch', tips['done-branch']),
            queue_facts.node(18, 'succ', tips['succ'], removed='FAILED_CHECKS'),
            queue_facts.node(19, 'fnd-fix', 'an-older-head', removed='FAILED_CHECKS'),
            queue_facts.node(20, 'unreviewed', 'x', auto='2026-10-22T18:44:50Z', removed='FAILED_CHECKS',
                             runs=[ci(201, 'IN_PROGRESS')]),
            queue_facts.node(21, 'lane-done', lane_at['lane-done']),
            queue_facts.node(22, 'discharged', lane_at['discharged'], auto='2026-10-22T18:44:50Z',
                             runs=[ci(221, 'COMPLETED', 'FAILURE')])],
            entries=[17], jobs={201: {'status': 'completed', 'completed_at': '2026-10-22T18:46:46Z'}})
        prs = queue_facts.read(fake_gh)
        then = dt.datetime(2026, 10, 22, 19, 35, 50, tzinfo=dt.timezone.utc)
        pr_rows = {r.name: r for r in survey(repo, reports=report_index(rdir, terminal), slugs={'w9999a'}, min_age=180,
                                             stale_hours=24, live=live, coord_dir=landed_coord, prs=prs, account=None)}
        got = {b: pr_rows[b].state for b in ('done-branch', 'succ', 'fnd-fix', 'unreviewed', 'pred', 'merged',
                                             'lane-done', 'discharged')}
        check(got == {'done-branch': 'ENQUEUED', 'succ': 'BOUNCED', 'fnd-fix': 'WAITING TO LAND',
                      'unreviewed': 'WAITING FOR REVIEW', 'pred': 'IN FLIGHT', 'merged': 'LANDED',
                      'lane-done': 'NOT QUEUED', 'discharged': 'BOUNCED'}
              and 'FAILED_CHECKS' in pr_rows['succ'].why and '#17' in pr_rows['done-branch'].why
              and 'ci-gate FAILED' in pr_rows['discharged'].why,
              f'the merge queue states: a PR in the queue is ENQUEUED, one handed to it but not in it NOT QUEUED, a '
              f'removed one or one whose required check failed, at the tip, BOUNCED with its reason, a moved tip reads by '
              f'its report (`unreviewed`: auto-merge is on at the OLD head `x`, which is not a hand-off of the tip, '
              f'kb/Work PB3628), a predecessor of a bounced branch lands through it: {got}')
        dirty = {**prs, 'lane-done': dataclasses.replace(prs['lane-done'], merge_state='DIRTY')}
        conflicted = lifecycle(pr_rows['lane-done'], in_flight_slugs=set(), min_age=180, live=live, prs=dirty,
                               lane=land_lane.view(landed_coord), now=then)
        check(conflicted[0] == 'BOUNCED' and 'conflicts with main (merge state DIRTY' in conflicted[1],
              f'a pull request that conflicts with main (merge state DIRTY) at the tip is BOUNCED, the finisher\'s: no '
              f're-run or reopen clears a conflict (kb/Work PB3527 review R1-5): {conflicted}')
        # A PULL-REQUEST STATE IS READ AGAINST THE HEAD IT WAS OBSERVED AT: `succ` is removed
        # by the queue with its headRefOid AT the tip, so BOUNCED; the same pull request after a finisher PUSHED a commit
        # (the removal is followed by a commit in the timeline, and headRefOid is the tip again) reads by its report
        # (CLEAN: WAITING TO LAND), not BOUNCED for ever. Through the one reader, queue_facts.read.
        pushed = queue_facts.read(queue_facts.fake([queue_facts.node(18, 'succ', tips['succ'], removed='FAILED_CHECKS',
                                                                     pushed=2)]))
        after_push = lifecycle(pr_rows['succ'], in_flight_slugs=set(), min_age=180, live=live, prs=pushed,
                               lane=land_lane.view(landed_coord), now=then)
        before_push = lifecycle(pr_rows['succ'], in_flight_slugs=set(), min_age=180, live=live,
                                prs=queue_facts.read(queue_facts.fake([queue_facts.node(
                                    18, 'succ', tips['succ'], removed='FAILED_CHECKS')])),
                                lane=land_lane.view(landed_coord), now=then)
        check(before_push[0] == 'BOUNCED' and after_push[0] == 'WAITING TO LAND' and pushed['succ'].head == tips['succ'],
              f'a bounced pull request whose fixed tip was pushed (headRefOid is the tip again, a commit follows the removal '
              f'in the timeline) reads by its report, never BOUNCED for ever: before {before_push}, after {after_push}')
        # The second half (variant 1), one rule: auto-merge on is GitHub's promise to queue the pull
        # request at ITS head, never at the tip. `fnd-fix`'s finisher tip (reviewed CLEAN) is not the head of its pull
        # request #19, so whatever that head's health (DIRTY, a failed required check, removed by the queue with
        # auto-merge still on, or healthy with its check still running) the tip reads by its report and the lane lands
        # it: waiting on a healthy old head would land that head and leave the fix for a second landing, and NOT QUEUED
        # is a state no reader acts on for a tip (it would strand the tip). The `healthy` expectation reads by its report, like the others.
        stuck_head = {'dirty': queue_facts.node(19, 'fnd-fix', 'an-older-head', auto='2026-10-22T18:44:50Z', state='DIRTY'),
                      'red': queue_facts.node(19, 'fnd-fix', 'an-older-head', auto='2026-10-22T18:44:50Z',
                                              runs=[ci(191, 'COMPLETED', 'FAILURE')]),
                      'removed': queue_facts.node(19, 'fnd-fix', 'an-older-head', auto='2026-10-22T18:44:50Z',
                                                  removed='FAILED_CHECKS'),
                      'healthy': queue_facts.node(19, 'fnd-fix', 'an-older-head', auto='2026-10-22T18:44:50Z',
                                                  runs=[ci(191, 'IN_PROGRESS')])}
        past_head = {k: lifecycle(pr_rows['fnd-fix'], in_flight_slugs=set(), min_age=180, live=live,
                                  prs=queue_facts.read(queue_facts.fake([n])), lane=land_lane.view(landed_coord),
                                  now=then)[0]
                     for k, n in stuck_head.items()}
        check(past_head == dict.fromkeys(stuck_head, 'WAITING TO LAND'),
              f'a tip past the head of an auto-merge pull request reads by its report whatever that head\'s health '
              f'(PB3275, PB3628): {past_head}')
        # the same pull request AT the tip, auto-merge on and its check-run stuck: handed to the queue, not in it
        at_tip_prs = queue_facts.read(queue_facts.fake(
            [queue_facts.node(20, 'unreviewed', tips['unreviewed'], auto='2026-10-22T18:44:50Z',
                              runs=[ci(201, 'IN_PROGRESS')])],
            jobs={201: {'status': 'completed', 'completed_at': '2026-10-22T18:46:46Z'}}))
        nq = lifecycle(pr_rows['unreviewed'], in_flight_slugs=set(), min_age=180, live=live, prs=at_tip_prs, now=then)
        check(nq[0] == 'NOT QUEUED' and 'handed to the merge queue 51 min ago (2026-10-22T18:44:50Z)' in nq[1]
              and 'ci-gate in_progress, its job completed 2026-10-22T18:46:46Z' in nq[1] and 'merge state BLOCKED' in nq[1],
              f'a NOT QUEUED row says how long it has waited, the merge state and the stuck check-run\'s job: {nq}')
        # a pull request at an OLDER head than the tip is the old landing's, never a hand-off of the tip.
        # `discharged` is reviewed CLEAN at its tip; its pull request sits at an older head with auto-merge on, a red
        # required check and a conflict (PR #467's shape: the finisher's fix committed locally, the push still to come).
        # It must read WAITING TO LAND, re-armed or not, and the lane's candidates must hold it.
        old_head = queue_facts.read(queue_facts.fake([
            queue_facts.node(22, 'discharged', 'an-older-head', auto='2026-10-22T18:44:50Z', state='DIRTY',
                             runs=[ci(221, 'COMPLETED', 'FAILURE')]),
            queue_facts.node(21, 'lane-done', 'an-older-head')]))
        stranded = lifecycle(pr_rows['discharged'], in_flight_slugs=set(), min_age=180, live=live, prs=old_head,
                             lane=land_lane.view(landed_coord), now=then)
        check(stranded[0] == 'WAITING TO LAND',
              f'a pull request at an older head than the tip (auto-merge on, red, conflicting) is not NOT QUEUED or '
              f'BOUNCED: the branch reads by its report and the lane lands the tip: {stranded}')
        disc_tip = pr_rows['discharged'].tip
        land_lane.rearm(landed_coord, 'discharged', 'finisher 2 fixed the bounce', say=lambda s: None,
                        tip_for=lambda wt: disc_tip)
        try:
            lane_now = land_lane.view(landed_coord)
            rearmed = lifecycle(pr_rows['discharged'], in_flight_slugs=set(), min_age=180, live=live, prs=old_head,
                                lane=lane_now, now=then)
            pending = land_lane.rearms(landed_coord)
            held = land_lane.candidates([{'name': 'discharged', 'state': rearmed[0], 'tip': disc_tip, 'worktree': 'wt',
                                          'why': '', 'lead': None}], [], {}, pending)
        finally:
            land_lane.rearm_path(landed_coord, 'discharged').unlink(missing_ok=True)
        check(rearmed[0] == 'WAITING TO LAND' and [r['name'] for r in held] == ['discharged'],
              f'a re-armed branch whose pull request sits at an older head is a landing-lane candidate (PB3628: it read '
              f'NOT QUEUED, which no reader acts on, and waited for hours): {rearmed} {held}')
        moved = lifecycle(pr_rows['lane-done'], in_flight_slugs=set(), min_age=180, live=live, prs=old_head,
                          lane=land_lane.view(landed_coord), now=then)
        check(moved[0] == 'NOT QUEUED' and 'pull request #21 is open at an-older-hea, not at this tip' in moved[1]
              and 'no pull request is open' not in moved[1],
              f'an exit-0 attempt at the tip whose pull request sits at another head says so, never "none is open": {moved}')
        check(prs['lane-done'].auto_merge_at == '' and 'exit 0' not in pr_rows['lane-done'].why
              and 'queue watch' in pr_rows['lane-done'].why,
              f'with auto-merge off, the lane\'s ENQUEUED attempt at the tip is what says the PR was handed to the queue, '
              f'and the row names the lane\'s queue watch: {pr_rows["lane-done"].why}')
        # A watch reading of QUEUED under a survey that finds the pull request out of the queue is shown as the last
        # reading with its time, never as the current state (an ENDED watch says so: land_lane.watch_text).
        done_att = next(a for a in land_lane.attempts(landed_coord) if a['branch'] == 'lane-done')
        land_lane.update(done_att, {'watch': {'state': land_lane.IN_QUEUE, 'why': 'pull request #20 is in the merge queue',
                                              'at': '2026-10-15T19:30:00+00:00', 'queued_at': '2026-10-15T19:30:00+00:00'}})
        stale_row = lifecycle(pr_rows['lane-done'], in_flight_slugs=set(), min_age=180, live=live, prs=prs,
                              lane=land_lane.view(landed_coord), now=then)
        check(stale_row[0] == 'NOT QUEUED' and 'queue watch QUEUED' in stale_row[1]
              and 'read at 2026-10-15T19:30:00+00:00' in stale_row[1] and 'out of the queue now' in stale_row[1]
              and 'has ENDED' not in stale_row[1],
              f'a QUEUED watch reading under a pull request found out of the queue is said to be the last reading, with '
              f'its time: {stale_row}')
        land_lane.update(done_att, {'watch': {'state': land_lane.ALERTED, 'why': 'stalled read 3',
                                              'at': '2026-10-15T19:40:00+00:00'}})
        ended_row = lifecycle(pr_rows['lane-done'], in_flight_slugs=set(), min_age=180, live=live, prs=prs,
                              lane=land_lane.view(landed_coord), now=then)
        check('queue watch ALERTED' in ended_row[1] and 'the watch has ENDED' in ended_row[1]
              and 'out of the queue now' not in ended_row[1],
              f'an ENDED watch (ALERTED) says nothing reads the pull request again: {ended_row}')
        # THE ONE PRODUCTION SURVEY: live_survey reads the open pull requests itself, so
        # every reader (main, the landing lane, the planner's partition) sees the queue states; and no production
        # reader calls survey directly with arguments of its own (the planner once omitted `prs` and never saw BOUNCED)
        live_rows = {r.name: r.state for r in live_survey(repo, coord_dir=landed_coord, reports_dir=rdir,
                                                           terminal=terminal, live=live, gh=fake_gh, account=None)}
        check({b: live_rows.get(b) for b in ('done-branch', 'succ', 'fnd-fix')}
              == {'done-branch': 'ENQUEUED', 'succ': 'BOUNCED', 'fnd-fix': 'WAITING TO LAND'},
              f'live_survey reads the pull requests (ENQUEUED, BOUNCED): {live_rows}')
        direct = [p.name for p in (REPO / 'scripts' / 'orchestrator').glob('*.py')
                  if re.search(r'prune_worktrees\.survey\(', p.read_text(encoding='utf-8'))]
        check(not direct, f'production readers call prune_worktrees.live_survey, never survey: {direct}')

        def offline_gh(args):
            import ruleset  # noqa: PLC0415
            raise ruleset.Unobserved('no network')
        offline_rows = {r.name: r.state for r in live_survey(repo, coord_dir=landed_coord, reports_dir=rdir,
                                                              terminal=terminal, live=live, gh=offline_gh, account=None)}
        check(queue_facts.read(offline_gh) is None and offline_rows.get('lane-done') == 'ENQUEUED'
              and offline_rows.get('done-branch') == 'WAITING TO LAND',
              f'offline the pull-request states are unobserved and the lifecycle is git-only: {offline_rows}')
        none_open = {r.name: r for r in survey(repo, reports=report_index(rdir, terminal), slugs={'w9999a'}, min_age=180,
                                               stale_hours=24, live=live, coord_dir=landed_coord, prs={}, account=None)}
        check(none_open['lane-done'].state == 'NOT QUEUED' and 'no pull request is open' in none_open['lane-done'].why,
              f'observed with no pull request open, an exit-0 attempt at the tip is NOT QUEUED (closed), never ENQUEUED: '
              f'{none_open["lane-done"].state} {none_open["lane-done"].why}')
        # THE LANDING ORDER (kb/Work PB3023's ranking): the WAITING TO LAND rows, the most harmful lead
        # first, a compiler fix before process work at equal harm, the oldest report first; nothing else
        def waiting(name, lead, age):
            return Row(name, 'CHECK', [], [], 1, None, None, 0, 999.0, '',
                       IndexedReport(pathlib.Path(f'w1a-{lead}-report.md'), 'DONE', lead, False, age), 'WAITING TO LAND')
        ranks = {'PB1': (-8, 0), 'PB2': (-4, 0), 'PB3': (0, 0), 'PB4': (0, 1)}
        eight = [waiting(f'b{i}', lead, age) for i, (lead, age) in enumerate(
            (('PB4', 500), ('PB3', 10), ('PB3', 90), ('PB1', 5), ('PB4', 50), ('PB2', 7), ('PB3', 30), ('PB4', 900)))]
        order = landing_order(eight + [dataclasses.replace(eight[0], name='landed-row', state='LANDED')],
                              lambda n: ranks.get(n, (0, 1)))
        check([r.name for r in order] == ['b3', 'b5', 'b2', 'b6', 'b1', 'b7', 'b0', 'b4'],
              f'the landing order is the most harmful lead first, compiler before process, oldest first: '
              f'{[r.name for r in order]}')
        printed = json.loads(survey_json(eight[:2], order[:2]))
        check([r['report']['path'] for r in printed['rows']] == ['w1a-PB4-report.md', 'w1a-PB3-report.md']
              and printed['landing_order'] == ['b3', 'b5'],
              f'--json prints each row with its report path as a string (kb/Work PB4055): {printed["rows"][:1]}')
        check(verdict(list(rows.values())).startswith('=== BRANCH LIFECYCLE: 98 · 27 in flight · 9 waiting for review · '
                                                      '15 waiting to land · 1 stopped · 2 enqueued · 0 not queued · '
                                                      '0 bounced · 13 landed'),
              f'verdict line: {verdict(list(rows.values()))}')
        # the pure rule: a lock with no pid is honoured; a ledger slug matches only at a word boundary
        r0 = dataclasses.replace(rows['orphan'], lock='')
        check(lifecycle(r0, in_flight_slugs=set(), min_age=180)[0] == 'IN FLIGHT', 'a hand lock (no pid) is live')
        r1 = dataclasses.replace(rows['orphan'], name='w99990-other')
        check(lifecycle(r1, in_flight_slugs={'w9999'}, min_age=180, live=live)[0] == 'DECISION', 'slug w9999 does not bind w99990-…')
        # the in-flight slugs are the ledger entries' recorded slugs: a retired hand entry has none
        sdir = scratch_dir('slugs-')
        (sdir / 'inflight-groups.json').write_text(json.dumps({'groups': [
            {'wave': '9998', 'letter': 'B', 'slug': 'w9998b', 'notes': ['PB1'], 'files': ['src/F.cs'], 'at': 1.0},
            {'wave': '9998', 'letter': 'C', 'notes': ['PB2'], 'files': ['src/G.cs'], 'at': 1.0},
            {'wave': 'hand', 'letter': '', 'hand': True, 'notes': ['PB3'], 'files': ['src/H.cs'], 'at': 1.0}]}),
            encoding='utf-8', newline='\n')
        check(in_flight_slugs(sdir, lambda n: False) == {'w9998b', 'w9998c'},
              f'in-flight slugs: {in_flight_slugs(sdir, lambda n: False)}')
        # a group its report answers (it returned, SPLIT included) is not in flight by slug
        (srep := sdir / 'reports').mkdir()
        (srep / 'w9998b-PB1-report.md').write_text('# PB1\n\n**Status:** SPLIT\n', encoding='utf-8', newline='\n')
        check(in_flight_slugs(sdir, lambda n: False, srep) == {'w9998c'},
              f'an answered group is not in flight: {in_flight_slugs(sdir, lambda n: False, srep)}')
        # --apply removes exactly the LANDED rows plus the --abandon branches whose decision a kb/Work note records,
        # archives nothing, and loses nothing else
        notes = tmp / 'Work'
        notes.mkdir()
        # the record names a successor before and after the word: neither passes for a decision to abandon it
        (notes / 'PB8.md').write_text('---\nid: PB8\n---\nsplit-branch carries the rest, so the orphan branch: ABANDONED '
                                      '2026-10-08, the approach was replaced by PB9 on split-branch.\nsplit-branch: not '
                                      'abandoned, a finisher takes it.\n', encoding='utf-8', newline="\n")
        # GitHub deleted the merged head branch of `picked` behind the tracking ref (nothing prunes it)
        origin_git = tmp / 'origin.git'
        scratch.git('push', '-q', 'origin', 'picked')
        scratch.git('fetch', '-q', 'origin')
        scratch.git('update-ref', '-d', 'refs/heads/picked', cwd=origin_git)
        check(bool(git.run('rev-parse', '--verify', '--quiet', 'refs/remotes/origin/picked', cwd=repo,
                           check=False).stdout.strip()),
              'the stale tracking ref of a branch origin deleted is the fixture of the apply below')
        out = []
        n = apply(list(rows.values()), repo=repo, abandon=['orphan', 'split-branch', 'fresh', 'dirty-merged'],
                  work_dir=notes, cdir=None, say=out.append)
        left = set(scratch.git('branch', '--format=%(refname:short)').split())
        check(n == 13, f'--apply removed {n}, want 13 (11 LANDED + orphan + the origin-only ro-landed): {out}')
        # a branch of origin whose work is on main is deleted on origin, with no local branch to remove;
        # an unlanded one and one origin moved on past stay, and the merge queue's are no rows at all
        on_origin = set(git.run('ls-remote', '--heads', 'origin', cwd=repo,
                                check=False).stdout.replace('refs/heads/', '').split()[1::2])
        check('ro-landed' not in on_origin and {'ro-unlanded', 'ro-moved'} <= on_origin
              and any(l == 'deleted origin/ro-landed' for l in out),
              f'--apply deletes the LANDED branch of origin and keeps the others: {sorted(on_origin)} {out}')
        lease_out: list[str] = []
        refused = delete_origin('ro-unlanded', expect='0' * 40, repo=repo, say=lease_out.append)
        check(not refused and lease_out and lease_out[0].startswith('could not delete origin/ro-unlanded')
              and 'ro-unlanded' in set(git.run('ls-remote', '--heads', 'origin', cwd=repo,
                                               check=False).stdout.replace('refs/heads/', '').split()[1::2]),
              f'a delete is refused when origin\'s branch is no longer the tip the survey judged: {lease_out}')
        queued = queue_facts.PullRequest(77, 'https://github.com/o/r/pull/77', rows['ro-unlanded'].tip, True)
        check(lifecycle(rows['ro-unlanded'], in_flight_slugs=set(), min_age=180, live=live, prs={'ro-unlanded': queued})[0]
              == 'ENQUEUED', 'a branch of origin with a pull request in the merge queue reads ENQUEUED, as a local one does')
        # THE QUEUE SIMULATED. `qa` and `qb` both rewrite one file of main, `qc` another: queued in that
        # order, `qb` conflicts with `qa` ahead of it (the queue removes it for merge_conflict, with no failed run), `qc`
        # does not. A queued head is a BOUNCED row naming the entry ahead, a finisher's while that one is still queued.
        qheads = {}
        for qn, (qpath, qtext) in {'qa': ('src/A.cs', 'class Alpha { int QA; }\n'), 'qb': ('src/A.cs', 'class Alpha { int QB; }\n'),
                                   'qc': ('src/QC.cs', 'class QcX {}\n')}.items():
            scratch.git('switch', '-q', '-c', qn, 'origin/main')
            commit(qpath, qtext, qn)
            qheads[qn] = scratch.git('rev-parse', 'HEAD')
            scratch.git('switch', '-q', 'main')
        qprs = {qn: queue_facts.PullRequest(i, f'https://github.com/o/r/pull/{i}', qheads[qn], True, position=i)
                for i, qn in ((1, 'qa'), (2, 'qb'), (3, 'qc'))}
        qseen = foresee_queued(qprs, repo)
        check(set(qseen) == {'qb'} and qseen['qb'].files == ('src/A.cs',) and qseen['qb'].ahead == ('qa',),
              f'the queue simulated: qb conflicts with the entry ahead of it, qa and qc do not: {qseen}')
        check(foresee_queued(None, repo) == {} and foresee_queued({}, repo) == {}
              and foresee_queued({'qb': dataclasses.replace(qprs['qb'], position=0, in_queue=False)}, repo) == {},
              'GitHub not observed, an empty queue and a pull request not in the queue foresee nothing')
        qrow = dataclasses.replace(rows['ro-unlanded'], name='qb', tip=qheads['qb'], origin='')
        qstate = lifecycle(qrow, in_flight_slugs=set(), min_age=180, live=live, prs=qprs, foreseen=qseen)
        check(qstate[0] == 'BOUNCED' and 'FORESEEN CONFLICT' in qstate[1] and 'qa' in qstate[1] and 'src/A.cs' in qstate[1]
              and lifecycle(dataclasses.replace(qrow, name='qa', tip=qheads['qa']), in_flight_slugs=set(), min_age=180,
                            live=live, prs=qprs, foreseen=qseen)[0] == 'ENQUEUED',
              f'a queued head that conflicts with the entry ahead of it is BOUNCED, naming it; the entry ahead stays ENQUEUED: {qstate}')
        queued_rows = {r.name: r for r in survey(repo, reports=[], slugs=set(), min_age=180, live=live, coord_dir=landed_coord,
                                                 prs=qprs, account=None)}
        check(queued_rows['qb'].state == 'BOUNCED' and queued_rows['qb'].foreseen == (('qa', qheads['qa']),)
              and queued_rows['qa'].state == 'ENQUEUED' and not queued_rows['qa'].foreseen
              and queued_rows['qc'].state == 'ENQUEUED',
              f'the survey reads a foreseen conflict into the row (BOUNCED, the entry ahead named with its head): '
              f'{[(r.name, r.state, r.foreseen) for r in queued_rows.values() if r.name in qheads]}')
        for qn in qheads:
            scratch.git('branch', '-q', '-D', qn)
        check(not any('gh-readonly-queue' in name for name in rows),
              f'the merge queue\'s own branches are no one\'s work and get no row: {sorted(rows)}')
        check(not {'merged', 'landed-content', 'agent-dead', 'orphan', 'carried', 'picked', 'picked-stamped'} & left, f'LANDED/abandoned branches remain: {sorted(left)}')
        check('merged-own' in left and any('LANDED, kept: merged-own changed' in l for l in out),
              f'--apply keeps a LANDED branch touched inside --min-age, and says so (kb/Work PB3609): {out}')
        check({b for b, s in want.items() if s != 'LANDED' and b != 'orphan' and not b.startswith('(')
               and not rows[b].origin} <= left,
              f'a branch neither landed nor recorded abandoned was removed: {sorted(left)}')
        check(any('no record holds the decision' in l and 'split-branch' in l for l in out),
              'an --abandon with no recorded decision is refused, said so')
        check(any('fresh is IN FLIGHT' in l for l in out) and any('uncommitted' in l for l in out),
              'an --abandon of an IN FLIGHT or dirty branch is refused, said so')
        # the guard reads the line alone: with `orphan` already deleted (nothing in the survey names it), the record
        # that abandoned it still does not abandon the branch it names (review finding)
        check(abandon_record('orphan', notes, None) == 'PB8' and abandon_record('split-branch', notes, None) is None,
              'a record abandons the branch the word follows, not the successor it names, with no survey to ask')
        shapes = tmp / 'Shapes'
        shapes.mkdir()
        (shapes / 'PB1.md').write_text(
            '**2026-10-10, lander: branch `old-a` (wave 1, SPLIT) ABANDONED,** superseded by `new-a`.\n'
            '`new-b` carries it, so `old-b` is ABANDONED.\n'
            '`old-c` (successor `new-c`) ABANDONED: replaced.\n'
            'Branch `old-d` is not abandoned: `new-d` ABANDONED instead.\n', encoding='utf-8', newline='\n')
        got = {b: abandon_record(b, shapes, None) for b in ('old-a', 'new-a', 'old-b', 'new-b', 'old-c', 'new-c', 'old-d', 'new-d')}
        check(got == {'old-a': 'PB1', 'new-a': None, 'old-b': 'PB1', 'new-b': None, 'old-c': 'PB1', 'new-c': None,
                      'old-d': None, 'new-d': 'PB1'}, f'record shapes: {got}')
        check(not list(tmp.rglob('*.bundle')), 'nothing was archived')
        check((wt / 'dirty-merged' / 'scratch.txt').exists(), 'an uncommitted file survived')
        check((wt / 'unreadable' / 'precious.txt').exists(), 'a file in an unmeasurable worktree survived')
        heads = set(scratch.git('ls-remote', '--heads', 'origin').split())
        check('refs/heads/landed-content' not in heads and any('deleted origin/landed-content' in l for l in out),
              f'a landed branch is deleted on origin too: {out}')
        check('refs/heads/merged' in heads and any('kept origin/merged' in l for l in out),
              f'a remote branch holding commits the local one did not is kept: {out}')
        # a branch origin already deleted is no failure: apply pruned its tracking ref first, so no
        # `could not delete` line stands beside the real ones, and origin/* says what origin holds
        check(not any('could not delete' in l for l in out)
              and not git.run('rev-parse', '--verify', '--quiet', 'refs/remotes/origin/picked', cwd=repo,
                              check=False).stdout.strip()
              and any('pruned 1 remote-tracking ref' in l for l in out),
              f'a branch origin already deleted reports no error and loses its tracking ref: {out}')
        # ... and a delete origin REFUSES still reports (the real failure the old noise buried), its ref kept
        scratch.git('branch', 'denied', 'main')
        scratch.git('push', '-q', 'origin', 'denied')
        scratch.git('fetch', '-q', 'origin')
        scratch.git('config', 'receive.denyDeletes', 'true', cwd=origin_git)
        denied = []
        drop_remote('denied', scratch.git('rev-parse', 'denied'), repo=repo, say=denied.append)
        check(len(denied) == 1 and denied[0].startswith('could not delete origin/denied:')
              and bool(git.run('rev-parse', '--verify', '--quiet', 'refs/remotes/origin/denied', cwd=repo,
                               check=False).stdout.strip()),
              f'a delete origin refuses is reported as the failure it is, the tracking ref kept: {denied}')
        # THE TRAIN'S INPUT, READ AS THE TRAIN LANE READS IT: a replay of the `mythos` survey its coordination directory
        # is named for, where no row of 96 read READY and the four READY members of the train on
        # `train-20261213T053532Z` (a commit past its own report, so a DECISION) each read DECISION, idle 13.8 to 18.3 h.
        # Its own repository, every branch idle 14 h, every READY report with no stamp at its HEAD: `ready-tip`, READY at
        # its tip, is the train lane's to stamp before a train carries it; `ready-moved` is one commit past its READY
        # report's HEAD and `ready-noted` one register-only commit past it, and the train lane takes neither;
        # `ready-carried`, READY at its tip, is that train's member; `split-tip`, `blocked-tip` and `nstart-tip` hold an
        # unfinished report at the tip, whose coverage no arm reads
        import landing_driver  # noqa: PLC0415  (scripts/orchestrator: the driver's paths, read off the survey file)
        import next_unit  # noqa: PLC0415  (scripts/orchestrator: the loop's chooser of a decide unit)
        import train  # noqa: PLC0415  (scripts/orchestrator: the train lane's own reader of a READY report)
        rscratch = ScratchRepo.init(tmp / 'ready-repo')
        rrepo = rscratch.path
        rscratch.commit('base', {'src/A.cs': 'class Alpha {}\n'})
        rscratch.origin(tmp / 'ready-origin.git')
        rscratch.git('push', '-q', 'origin', 'main')
        rscratch.git('fetch', '-q', 'origin')
        rstatus = {'ready-tip': 'READY', 'ready-moved': 'READY', 'ready-noted': 'READY', 'ready-carried': 'READY',
                   'split-tip': 'SPLIT', 'blocked-tip': 'BLOCKED', 'nstart-tip': 'NOT STARTED'}
        rheads = {}
        for n, b in enumerate(rstatus, 1):
            rscratch.git('switch', '-q', '-c', b, 'main')
            rscratch.commit(f'PB{n}: the fix on {b}', {f'src/Ready{n}.cs': f'class Ready{n}X {{}}\n'})
            rheads[b] = rscratch.git('rev-parse', 'HEAD')
        rscratch.git('switch', '-q', 'ready-moved')
        rscratch.commit('PB2: a commit after the READY report', {'src/ReadyMoved.cs': 'class ReadyMovedX {}\n'})
        rscratch.git('switch', '-q', 'ready-noted')
        rscratch.commit('PB3: a register-only commit after the READY report', {'kb/Work/PB3.md': '---\nid: PB3\n---\n'})
        rtrain = 'train-20261213T053532Z'
        rscratch.git('switch', '-q', '-c', rtrain, 'main')
        rscratch.git('merge', '-q', '--no-ff', '-m', 'Train 20261213T053532Z: ready-carried', 'ready-carried')
        rtrain_head = rscratch.git('rev-parse', 'HEAD')
        rscratch.commit('a commit on the train past its report', {'src/TrainLater.cs': 'class TrainLaterX {}\n'})
        rscratch.git('switch', '-q', 'main')
        rrdir = tmp / 'ready-reports'
        rrdir.mkdir()
        for n, b in enumerate(rstatus, 1):
            (rrdir / f'w9999{"abcdefg"[n - 1]}-PB{n}-report.md').write_text(
                f'# PB{n}\n\n**Status:** {rstatus[b]} · **branch:** `{b}` · **HEAD:** `{rheads[b]}` · '
                f'**account:** `operator`\n', encoding='utf-8', newline='\n')
        (rrdir / 'w9999t1-PB4-report.md').write_text(
            f'# PB4 — train 20261213T053532Z\n\n**Status:** DONE · **Train:** `20261213T053532Z` · **branch:** `{rtrain}` · '
            f'**HEAD:** `{rtrain_head}` · **account:** `operator`\n\n## Members\n'
            f'- `ready-carried` (PB4, report w9999d-PB4-report.md, tip `{rheads["ready-carried"][:12]}`)\n',
            encoding='utf-8', newline='\n')
        for p in (rrepo / '.git' / 'logs').rglob('*'):
            if p.is_file():
                os.utime(p, (hours(14), hours(14)))
        rcoord = tmp / 'survey-mythos-20261213T181401Z'
        rcoord.mkdir()
        rrows = survey(rrepo, reports=report_index(rrdir, lambda n: False), slugs=set(), min_age=180, stale_hours=24,
                       live=live, coord_dir=rcoord, prs=None, account=None)
        ready = {r.name: r for r in rrows}
        check(ready['ready-tip'].state == 'READY' and 'the train lane stamps it' in ready['ready-tip'].why
              and ready['ready-tip'].report_since == [],
              f'a READY report at the tip with no stamp at its HEAD, idle past --min-age, reads READY, the train lane\'s '
              f'to stamp: {ready["ready-tip"].state}: {ready["ready-tip"].why}')
        check(ready['ready-moved'].state == 'DECISION'
              and ready['ready-moved'].report_since == [rscratch.git('rev-parse', 'ready-moved')]
              and f'1 commit since its HEAD {rheads["ready-moved"][:12]}' in ready['ready-moved'].why
              and 'train.ready_branches' in ready['ready-moved'].why,
              f'a tip one commit past its READY report\'s HEAD is a DECISION naming that commit: '
              f'{ready["ready-moved"].state}: {ready["ready-moved"].why}')
        check(ready['ready-noted'].state == 'DECISION' and ready['ready-noted'].report_since == []
              and 'mechanical commits only' in ready['ready-noted'].why,
              f'a tip one register-only commit past its READY report\'s HEAD is a DECISION too, no train takes it: '
              f'{ready["ready-noted"].state}: {ready["ready-noted"].why}')
        check(ready['ready-carried'].state == 'IN FLIGHT' and ready['ready-carried'].carrier == rtrain
              and ready[rtrain].state == 'DECISION',
              f'a READY member of a released train that reads DECISION is carried by that train: '
              f'{ready["ready-carried"].state}: {ready["ready-carried"].why}; the train: {ready[rtrain].state}')
        unfinished_tips = ('split-tip', 'blocked-tip', 'nstart-tip')
        check(all(ready[b].report_since is None and ready[b].state == 'DECISION' for b in unfinished_tips),
              f'an unfinished report\'s coverage is never measured, and its row reads DECISION: '
              f'{[(b, ready[b].state, ready[b].report_since) for b in unfinished_tips]}')

        def rtip(b: str) -> str | None:
            p = rscratch.run('rev-parse', '--verify', '--quiet', f'refs/heads/{b}^{{commit}}')
            return p.stdout.strip() if p.returncode == 0 else None

        def rlanded(b: str) -> bool:
            return rscratch.run('merge-base', '--is-ancestor', f'refs/heads/{b}', 'origin/main').returncode == 0
        rcarried = train.live_trains(rrdir, rtip, rlanded)
        raccounts = owner_mod.Accounts('operator', (), {}.get)
        taken, refused = train.ready_branches(load_reports(rrdir), rtip, rlanded, rcarried, accounts=raccounts)
        to_stamp = train.unstamped_branches(load_reports(rrdir), rtip, rlanded, rcarried, accounts=raccounts)
        check(sorted(r.name for r in rrows if r.state == 'READY') == [r.branch for r in to_stamp] == ['ready-tip']
              and taken == [] and refused.get('ready-tip') == train.UNSTAMPED
              and set(refused) == {'ready-tip', 'ready-moved', 'ready-noted', 'ready-carried'},
              f'the survey reads READY exactly where the train lane takes the branch, here to stamp it '
              f'(train.unstamped_branches; train.ready_branches takes no report with no stamp at its HEAD): '
              f'{[r.name for r in rrows if r.state == "READY"]} against {[r.branch for r in to_stamp]}, taken '
              f'{[r.branch for r in taken]}, refused {refused}')
        land_lane.lane_dir(rcoord).mkdir(parents=True, exist_ok=True)
        rat = dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds')
        coord.write_json(land_lane.survey_path(rcoord), {'at': rat, 'rows': land_lane.row_dicts(rrows, None, rcoord)})
        rpaths = landing_driver.paths(rcoord, owner_mod.mine(rcoord))
        check([(p.path, p.step) for p in rpaths] == [('ready-tip', 'build')],
              f'the landing driver names the READY branch with the step build, and no branch no lane takes: '
              f'{[p.line() for p in rpaths]}')
        check('· 1 ready for a train ·' in verdict(rrows), f'the verdict counts the READY row: {verdict(rrows)}')
        decide = {k.split('@', 1)[0] for k in next_unit.triage(land_lane.row_dicts(rrows, None, rcoord), set(),
                                                                lambda names: {}, jobs_have=lambda names: {}).decide}
        check({'ready-moved', 'ready-noted', rtrain} <= decide and not decide & {'ready-tip', 'ready-carried'},
              f'the decide unit is offered the READY branches no train takes and the train, never a READY branch or a '
              f'train\'s member: {sorted(decide)}')
        # CONTROL: the coverage rule that measures a finished report alone measures no READY report here, so a READY
        # arm reading the coverage reads no row READY, and the commit past ready-moved's HEAD reads as a HEAD that is no
        # commit of the branch. The coverage as the survey measures it would read the register-only tip READY as well,
        # which the train lane refuses: the READY arm reads the train lane's own test (reports.same_commit of the HEAD
        # and the tip), and the coverage only for the evidence of a tip past the HEAD
        old_since = {b: (report_since(r.report.head, r.tip, repo=rrepo) if r.report.finished and r.report.head else None)
                     for b, r in ready.items() if r.report and (r.report.ready or r.report.unstamped)}
        check(len(old_since) == 4 and not [b for b, v in old_since.items() if v == []]
              and sorted(b for b, r in ready.items()
                         if r.report and (r.report.ready or r.report.unstamped) and r.report_since == [])
              == ['ready-carried', 'ready-noted', 'ready-tip'],
              f'CONTROL: the finished-only coverage measures no READY report ({old_since}); the survey\'s measures '
              f'{[(b, r.report_since) for b, r in ready.items() if r.report and (r.report.ready or r.report.unstamped)]}')
        moved_old = lifecycle(dataclasses.replace(ready['ready-moved'], report_since=old_since['ready-moved']),
                              in_flight_slugs=set(), min_age=180, live=live)
        check('is not a commit of this branch' in moved_old[1],
              f'CONTROL: with no coverage measured, the commit past the HEAD is misread: {moved_old}')
        # A HAND INTEGRATION IS A CARRIER FROM THE MOMENT ITS BRANCH EXISTS, IN EVERY STATE (DESIGN-landing-pipeline.md
        # section 6.2). The graph is the incident's: a READY branch merged into a hand integration, and the held
        # train-20261213T182238Z (report DONE, a FINDINGS stamp at an older head, then its finisher's commit) taken as a
        # parent. Read with no name declaring an integration (each CONTROL), the fresh report-less integration carries
        # nothing, so the train lane offers the READY branch a train of its own, and the idle one reads DECISION and
        # carries nothing, so the held train reads WAITING FOR REVIEW
        import review_findings  # noqa: PLC0415  (scripts/orchestrator: the held train's findings file, by its writer)
        import train_lane  # noqa: PLC0415  (scripts/orchestrator: the train lane's survey filter of its READY branches)
        iscratch = ScratchRepo.init(tmp / 'integration-repo')
        irepo = iscratch.path
        iscratch.commit('base', {'src/A.cs': 'class Alpha {}\n'})
        iscratch.origin(tmp / 'integration-origin.git')
        iscratch.git('push', '-q', 'origin', 'main')
        iscratch.git('fetch', '-q', 'origin')
        pins, member, itrain = 'w20262477c-pins', 'w20262477a-member', 'train-20261213T182238Z'
        hand, other = 'integration-all', 'acct1-pipeline-all'
        iscratch.git('switch', '-q', '-c', pins, 'main')
        iscratch.commit('PB1: the pins', {'src/Pins.cs': 'class PinsX {}\n'})
        iscratch.git('switch', '-q', '-c', member, 'main')
        iscratch.commit('PB2: the member', {'src/Member.cs': 'class MemberX {}\n'})
        iscratch.git('switch', '-q', '-c', itrain, 'main')
        iscratch.git('merge', '-q', '--no-ff', '-m', f'Train 20261213T182238Z: {member}', member)
        reviewed = iscratch.git('rev-parse', 'HEAD')   # the head the train's review stamped FINDINGS
        iscratch.commit('PB2: the finisher answers the findings', {'src/Member.cs': 'class MemberX { int A; }\n'})
        itips = {b: iscratch.git('rev-parse', b) for b in (pins, member, itrain)}
        iscratch.git('switch', '-q', '-c', hand, 'main')
        iscratch.git('merge', '-q', '--no-ff', '-m', f'Merge {pins} into {hand}', pins)
        iscratch.git('merge', '-q', '--no-ff', '-m', f'Merge {itrain} into {hand}', itrain)
        iscratch.git('switch', '-q', 'main')
        iscratch.git('push', '-q', 'origin', hand)
        iscratch.git('fetch', '-q', 'origin')
        icoord = tmp / 'integration-coord'
        land_lane.lane_dir(icoord).mkdir(parents=True, exist_ok=True)
        ifindings = icoord / 'scratch' / f'review-{itrain}.jsonl'
        ifindings.parent.mkdir(parents=True, exist_ok=True)
        review_findings.start(ifindings, 1, itrain, reviewed, 'w20262477t1-review')
        review_findings.finding(ifindings, 1, json.dumps({'file': 'src/Member.cs', 'line': 1, 'category': 'c',
                                                          'severity': 'high', 'summary': 's',
                                                          'failure_scenario': 'f'}))
        review_findings.verdict(ifindings, 1)
        irdir = tmp / 'integration-reports'
        irdir.mkdir()
        for name, b in (('w20262477c-PB1-report.md', pins), ('w20262477a-PB2-report.md', member)):
            (irdir / name).write_text(
                f'# {b}\n\n**Status:** READY · **branch:** `{b}` · **HEAD:** `{itips[b]}` · **account:** '
                f'`operator`\n**ready-check:** `{itips[b]}` · audits GREEN · preflight GREEN (3 classes)\n',
                encoding='utf-8', newline='\n')
        (irdir / 'w20262477t1-PB2-report.md').write_text(
            f'# PB2 — train 20261213T182238Z\n\n**Status:** DONE · **Train:** `20261213T182238Z` · '
            f'**branch:** `{itrain}` · **HEAD:** `{itips[itrain]}` · **account:** `operator`\n'
            f'**Review:** FINDINGS 1 w20262477t1-review {reviewed} {ifindings.as_posix()}\n\n## Members\n'
            f'- `{member}` (PB2, report w20262477a-PB2-report.md, tip `{itips[member][:12]}`)\n',
            encoding='utf-8', newline='\n')
        named = irdir / 'w20262477x-PB3-report.md'   # the hand's shape: a report naming the integration, no status

        def name_integration(on: bool) -> None:
            """The status-less report naming the integration, as the hand writes one (on), or none."""
            named.unlink(missing_ok=True)
            if on:
                head = iscratch.git('rev-parse', hand)
                named.write_text(f'# the integration\n\n**branch:** `{hand}` · **HEAD:** `{head}` · **account:** '
                                 '`operator`\n', encoding='utf-8', newline='\n')

        def idle(h: float, *branches: str) -> None:
            """Each named branch's reflog (every reflog when none is named) last written `h` hours ago: the survey's
            age of a branch no worktree holds."""
            logs = irepo / '.git' / 'logs'
            for p in ([logs / 'refs' / 'heads' / b for b in branches] if branches
                      else [p for p in logs.rglob('*') if p.is_file()]):
                os.utime(p, (hours(h), hours(h)))

        def itip(b: str) -> str | None:
            p = iscratch.run('rev-parse', '--verify', '--quiet', f'refs/heads/{b}^{{commit}}')
            return p.stdout.strip() if p.returncode == 0 else None

        def ilanded(b: str) -> bool:
            return iscratch.run('merge-base', '--is-ancestor', f'refs/heads/{b}', 'origin/main').returncode == 0

        def isurvey() -> tuple[dict[str, Row], list[str], list[str]]:
            """The survey's rows; then the READY branches the train lane offers a train from them, read as
            train_lane.real_effects' `ready` reads them (train.ready_branches, then train_lane.offered over the survey
            file the landing tick writes), and what it says."""
            rows_now = survey(irepo, reports=report_index(irdir, lambda n: False), slugs=set(), min_age=180,
                              stale_hours=24, live=live, coord_dir=icoord, prs=None, account=None)
            coord.write_json(land_lane.survey_path(icoord), {
                'at': dt.datetime.now(dt.timezone.utc).isoformat(timespec='seconds'),
                'rows': land_lane.row_dicts(rows_now, None, icoord)})
            taken_now, _ = train.ready_branches(load_reports(irdir), itip, ilanded,
                                                train.live_trains(irdir, itip, ilanded),
                                                accounts=owner_mod.Accounts('operator', (), {}.get))
            said: list[str] = []
            offered = [r.branch for r in train_lane.offered(taken_now, icoord, said.append)]
            return {r.name: r for r in rows_now}, offered, said

        def undeclared() -> tuple[dict[str, Row], list[str], list[str]]:
            """CONTROL: isurvey with no name declaring an integration (landing_states.integration answering False for
            every name), so only a carrier a report names carries."""
            declares = landing_states.integration
            landing_states.integration = lambda name: False
            try:
                return isurvey()
            finally:
                landing_states.integration = declares

        def reading(got: dict[str, Row], *names: str) -> list[tuple[str, str]]:
            return [(got[b].state, got[b].carrier) for b in names]
        # (a) THE TAKE: the integration just pushed, so its own row reads IN FLIGHT, and no report names it
        idle(14)
        idle(0, hand)
        got, offered, said = isurvey()
        check(reading(got, hand, pins, itrain, member)
              == [('IN FLIGHT', ''), ('IN FLIGHT', hand), ('IN FLIGHT', hand), ('IN FLIGHT', itrain)]
              and got[pins].why.startswith(f'contained in {hand} (a hand integration, IN FLIGHT), which lands it; ')
              and offered == [] and any(s.startswith(f'train lane: {pins}: rides no train: contained in {hand} ')
                                        for s in said),
              f'(a) THE TAKE: the READY branch a fresh report-less integration merged reads IN FLIGHT, carried by it, '
              f'and the train lane offers no train a READY branch; the held train is carried too, and its member by '
              f'the train, the nearer carrier: {reading(got, hand, pins, itrain, member)}, {got[pins].why!r}, '
              f'offered {offered}, said {said}')
        got, offered, _ = undeclared()
        check(reading(got, pins, itrain) == [('READY', ''), ('WAITING FOR REVIEW', '')] and offered == [pins],
              f'(a) CONTROL, no name declaring an integration: the READY branch reads READY and the train lane offers '
              f'it a train: {reading(got, pins, itrain)}, offered {offered}')
        # (b) THE IDLE CARRIER: every branch idle past --min-age, so the integration's own row reads DECISION, with no
        # report and with the status-less report naming it
        idle(14)
        for on in (False, True):
            name_integration(on)
            got, offered, _ = isurvey()
            check(reading(got, hand, pins, itrain, member)
                  == [('DECISION', ''), ('IN FLIGHT', hand), ('IN FLIGHT', hand), ('IN FLIGHT', itrain)]
                  and got[itrain].why.startswith(f'contained in {hand} (a hand integration, DECISION), which lands it; ')
                  and offered == [],
                  f'(b) THE IDLE CARRIER ({"a status-less report names it" if on else "no report"}): the idle '
                  f'integration reads DECISION and still carries the READY branch and the held train, which waits for '
                  f'no reviewer: {reading(got, hand, pins, itrain, member)}, offered {offered}')
        got, offered, _ = undeclared()
        check(reading(got, hand, pins, itrain) == [('DECISION', ''), ('READY', ''), ('WAITING FOR REVIEW', '')]
              and 'one cobol-reviewer reviews it' in got[itrain].why and offered == [pins],
              f'(b) CONTROL, no name declaring an integration, a status-less report naming it: the idle integration '
              f'carries nothing, so a reviewer is sent over the held train and a train offered the READY branch: '
              f'{reading(got, hand, pins, itrain)}, offered {offered}')
        # (c) THE CONTROL: the same graph, its carrier named otherwise and report-less
        name_integration(False)
        iscratch.git('branch', '-m', hand, other)
        iscratch.git('push', '-q', 'origin', other, f':{hand}')
        iscratch.git('fetch', '-q', '--prune', 'origin')
        idle(14)
        got, offered, _ = isurvey()
        check(hand not in got and reading(got, other, pins, itrain, member)
              == [('DECISION', ''), ('READY', ''), ('WAITING FOR REVIEW', ''), ('IN FLIGHT', itrain)]
              and offered == [pins],
              f'(c) THE CONTROL: a report-less branch of another name carries nothing (a successor in flight never '
              f'holds its READY predecessor): {reading(got, other, pins, itrain, member)}, offered {offered}')
        # (d) THE RELEASE: once a record abandons the integration (the landing lane's, then a kb/Work note's line),
        # what it carried returns to its own lifecycle; once its content is on main, what it carried reads LANDED
        iscratch.git('branch', '-m', other, hand)
        iscratch.git('push', '-q', 'origin', hand, f':{other}')
        iscratch.git('fetch', '-q', '--prune', 'origin')
        idle(14)
        record = land_lane.lane_dir(icoord) / land_lane.ABANDONED / f'{land_lane.slug(hand)}.md'
        record.parent.mkdir(parents=True, exist_ok=True)
        record.write_text(landing_states.abandon_text(hand, 'the operator', 'each part lands on its own', []),
                          encoding='utf-8', newline='\n')
        got, offered, _ = isurvey()
        check(reading(got, hand, pins, itrain) == [('DECISION', ''), ('READY', ''), ('WAITING FOR REVIEW', '')]
              and got[hand].why.startswith('ABANDONED (') and offered == [pins],
              f'(d) THE RELEASE, the landing lane\'s abandon record: a train is offered the READY branch and the held '
              f'train waits for its reviewer: {reading(got, hand, pins, itrain)}, {got[hand].why!r}, '
              f'offered {offered}')
        record.unlink()
        iscratch.write({'kb/Work/PB3.md': f'`{hand}` is ABANDONED: each part lands on its own.\n'})
        got, offered, _ = isurvey()
        check(reading(got, pins, itrain) == [('READY', ''), ('WAITING FOR REVIEW', '')] and offered == [pins],
              f'(d) THE RELEASE, a kb/Work note\'s line (abandon_record reads both records): '
              f'{reading(got, pins, itrain)}, offered {offered}')
        iscratch.write({'kb/Work/PB3.md': None})
        iscratch.git('merge', '-q', '--no-ff', '-m', f'Merge pull request #1 from {hand}', hand)
        iscratch.git('push', '-q', 'origin', 'main')
        iscratch.git('fetch', '-q', 'origin')
        got, offered, _ = isurvey()
        check(reading(got, hand, pins, itrain, member) == [('LANDED', '')] * 4 and offered == [],
              f'(d) THE RELEASE, landed: once the integration\'s content is on main, everything it carried reads '
              f'LANDED by content: {reading(got, hand, pins, itrain, member)}, offered {offered}')
        # NOTHING TO LAND, the recorded shapes: (a) a successor cherry-picked a branch's commits and landed, and the
        # branch's turn-back finisher merged main, so its merge leaves main's tree as it is; (b) a branch whose work
        # landed through another branch, all but its pending DEVLOG entry, whose work main's log carries; (c) a landed
        # train subset whose finisher's merge of main dropped its duplicate stamped entry, so its merge would only delete
        # it. Each has nothing to land; a branch with one real change, or a pending entry main's log lacks, has.
        nscratch = ScratchRepo.init(tmp / 'nothing-repo')
        nrepo = nscratch.path
        entry = lambda n, title, body: f'## Entry {n} — 2026-12-12 10:55 PST — {title}\n\n{body}\n\n'  # noqa: E731
        nscratch.commit('base', {'src/A.cs': 'class Alpha {}\n', 'DEVLOG/README.md': '# Log\n',
                                 'DEVLOG/0001-first.md': entry(1, 'first', 'The first work.')})
        nscratch.origin(tmp / 'nothing-origin.git')
        nscratch.git('push', '-q', 'origin', 'main')
        nscratch.git('switch', '-q', '-c', 'pred', 'main')
        nscratch.commit('the fix', {'src/B.cs': 'class Bravo {}\n',
                                    'DEVLOG/pending-the-fix.md': '## PB1: the fix\n\nThe fix of bravo.\n'})
        nscratch.git('switch', '-q', 'main')
        nscratch.commit('the successor lands the fix', {'src/B.cs': 'class Bravo {}\n', 'DEVLOG/0002-pb1-the-fix.md':
                                                        entry(2, 'PB1: the fix', 'The fix of bravo.')})
        nscratch.git('push', '-q', 'origin', 'main')
        nscratch.git('fetch', '-q', 'origin')
        nscratch.git('switch', '-q', '-c', 'pending-only', 'pred')
        nscratch.git('rm', '-q', 'src/B.cs')
        nscratch.git('commit', '-q', '-m', 'drop the file main has')
        nscratch.git('switch', '-q', '-c', 'merged-main', 'pred')
        nscratch.git('merge', '-q', '-s', 'ours', '-m', 'Merge origin/main: main already carries every commit', 'origin/main')
        nscratch.git('rm', '-q', 'DEVLOG/pending-the-fix.md')
        nscratch.git('checkout', '-q', 'origin/main', '--', '.')
        nscratch.git('commit', '-q', '--amend', '--no-edit')
        nscratch.git('switch', '-q', '-c', 'drops-entry', 'origin/main')
        nscratch.git('rm', '-q', 'DEVLOG/0002-pb1-the-fix.md')
        nscratch.git('commit', '-q', '-m', 'Merge origin/main: drop the duplicate entry')
        nscratch.git('switch', '-q', '-c', 'real-work', 'origin/main')
        nscratch.commit('more', {'src/C.cs': 'class Charlie {}\n', 'DEVLOG/pending-more.md': '## PB2: more\n\nCharlie.\n'})
        nscratch.git('switch', '-q', '-c', 'new-entry-only', 'origin/main')
        nscratch.commit('a note', {'DEVLOG/pending-note.md': '## PB3: a note\n\nA note main lacks.\n'})
        nscratch.git('switch', '-q', 'main')
        got = {b: nothing_to_land(b, nrepo) for b in ('merged-main', 'pending-only', 'drops-entry', 'real-work',
                                                      'new-entry-only')}
        check(got['merged-main'] == '' and 'DEVLOG/pending-the-fix.md, whose work main carries as DEVLOG/0002-pb1-the-fix.md'
              in (got['pending-only'] or '') and 'deletes DEVLOG/0002-pb1-the-fix.md' in (got['drops-entry'] or '')
              and got['real-work'] is None and got['new-entry-only'] is None,
              f'nothing_to_land: a merge of main that changes nothing, an entry main carries, a stamped entry it would '
              f'delete; never a real change or an entry main lacks: {got}')

        # REPLAY: a read of a worktree takes no index lock (git_batch.py, A READ TAKES NO LOCK). A writer there (the
        # landing's merge) was refused because a lane's `git status` held `index.lock`; status takes it to write back
        # the index it refreshed. One entry is made stale (its file's stat information changed, its content not), so
        # a status that writes the index back is seen to: the control, the bare form, rewrites it; `uncommitted`
        # leaves it as it is, and answers the same while a writer holds the lock.
        lscratch = ScratchRepo.init(tmp / 'lock-free')
        lscratch.commit('base', {'f.txt': 'same\n'})
        index = pathlib.Path(lscratch.git('rev-parse', '--absolute-git-dir')) / 'index'
        stamps = iter(range(1_000_000_000, 1_000_000_100))

        def stale() -> bytes:
            """The index's bytes once f.txt's modification time differs from every time the index has recorded."""
            t = next(stamps)
            os.utime(lscratch.path / 'f.txt', (t, t))
            return index.read_bytes()

        before = stale()
        control = lscratch.run('status', '--porcelain')
        check(control.returncode == 0 and index.read_bytes() != before,
              f'REPLAY control: the bare `git status` writes back the index it refreshed (so it took index.lock): '
              f'{control.stderr}')
        before = stale()
        dirty = uncommitted(lscratch.path)
        check(dirty == 0 and index.read_bytes() == before,
              f'REPLAY: the survey\'s read of a worktree (uncommitted) leaves the index as it was: {dirty}')
        lock = index.with_name('index.lock')
        lock.write_bytes(b"a writer's")
        try:
            held = uncommitted(lscratch.path)
            check(held == 0 and lock.read_bytes() == b"a writer's",
                  f'REPLAY: while a writer holds index.lock, the read answers the same and leaves the writer\'s lock: '
                  f'{held}')
        finally:
            lock.unlink()
    except ScratchRepoError as e:
        fails.append(f'the fixture could not be built, so nothing above it was measured: {e}')
    finally:
        remove_tree(tmp)
    for f in fails:
        print(f'FAIL  {f}')
    print(f'=== PRUNE_WORKTREES SELF-TEST: {"GREEN" if not fails else f"RED ({len(fails)})"} ===')
    return 1 if fails else 0


if __name__ == '__main__':
    ensure_utf8()
    sys.exit(main())
