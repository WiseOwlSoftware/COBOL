#!/usr/bin/env python3
"""enqueue.py — THE LANDING STEP, A SCRIPT: one finished branch, brought up to main, its local gate verified, its DEVLOG
entry stamped, checked, and handed to GitHub's merge queue as one pull request (kb/Work PB3023, PB3024, PB3612;
DESIGN-test-build-ci.md sections 3.17.2 step 3, 3.17.5 and 3.17.6). No agent lands anything: the loop's landing lane
(land_lane.py) runs this per WAITING TO LAND branch, and an agent is dispatched only for what a script
cannot decide (a conflict, an untested tip, a red gate, a queue bounce).

    python scripts/orchestrator/enqueue.py land <branch> [--worktree <path>] [--lane L] [--fix-first "<cause>"]
                                                [--solo "<the owner's words>"] [--dry-run]
    python scripts/orchestrator/enqueue.py queue --title "<one-line subject>" --body-file <forensic message>
                                                 [--fix-first "<cause>"] [--dry-run]
    python scripts/orchestrator/enqueue.py checks [--rev HEAD] [--base origin/main]
    python scripts/orchestrator/enqueue.py --self-test

`land <branch>`, from any checkout (the branch's worktree is found by `git worktree list`, or named by --worktree):
  0. THE LAND LOCK, before the worktree is read: one `land` of a branch at a time. The worktree's git
     directory holds `cobol-land.lock`, an exclusive OS lock (freed when its holder dies, so a dead run never blocks
     the branch) that a run holds until its outcome line. A second run, a hand-run `land` beside the landing lane's
     (the loop's lane records only its own attempts) or two by hand, ends `=== ENQUEUE: REFUSED — another land of
     <branch> runs (<holder>) ===` with exit 13 and nothing touched: it raced the first on the merge, the DEVLOG stamp,
     the push and the gates' files, and the loser's gate would delete the winner's clone mid-test. It is
     no red and no stop (no report line, no finisher): the lane retries it once the lock is free. A dry run takes none.
  0b. NO SOLO LANDING WHILE A TRAIN WAITS (kb/Work PB6357 item 3): a branch that is no TRAIN (train.py: a
     `train-<id>` branch, or one whose report carries a `Train:` header) is refused, exit 18 (a wait the lane retries once none waits), nothing touched, while READY
     branches that it does not contain wait for a train (`train.solo_refusal`): a fix landing alone pays a whole gate,
     review and queue run that a train shares between N fixes. A `--lane` (the registrar, the golden lane, the clerk), a
     `--fix-first` landing, a landing the owner exempts with `--solo "<the owner's words>"`, and an INERT change (notes and
     the DEVLOG only: its gate is the audits alone and shares nothing, `train.inert_change`) pass. The
     refusal names who retries it: the landing lane, for a branch a fix-lane report names; for any other, nothing, and it
     gives the command (`train.lane_retries`).
  1. The worktree must be clean (the paths coord.NEVER_WORK names aside: dirty_paths): a landing carries only commits.
     THE QUEUE GUARD, before anything is merged or gated: `ruleset.py check` must report the merge queue ACTIVE, or the
     exit is 8 with the branch unchanged. Main accepts only queued pull requests (the ruleset binds administrators too),
     so there is no other path to land by, and a gate spent while the queue is not ACTIVE could land nothing.
     THE REVIEW (MANDATORY-PRACTICES I10, L9; kb/Work PB3027): the branch's newest fix-lane report must carry
     `**Review:** CLEAN <reviewer> <head>` naming a commit of the branch, and every later commit must be main's, a clean
     merge of main (its tree the auto-merge of its parents) or register-only (DEVLOG and kb/Work notes); anything else (a finisher's fix, a
     hand-resolved conflict) is unreviewed: exit 11, the report gains `BLOCKED: enqueue — not reviewed …`, and the new
     tip goes to a reviewer. Only the lanes I10 does not review (UNREVIEWED_LANES: the registrar, the golden lane, the
     clerk) skip it, naming themselves with `--lane`.
  2. `git fetch` origin's main and, when the branch does not already contain it, MERGE it into the branch (never a
     rebase: a branch that merged a same-file predecessor or a sibling carries conflict resolutions in its merge
     commits, which a rebase throws away and asks for again; the queue lands by merge commit anyway, so the branch's
     history stays as written). WITH PLAIN GIT (scripts/git_merge.py, owner decision kb/Work PB5110: "No custom merge
     drivers are required"): every shared registry is one file per entry (the construct catalogue, the inventory, the
     refusals, a work note's addenda), so two landings never edit one file for an addition and git merges them, here and
     in the merge queue alike. A conflict is aborted, the branch's report gains `BLOCKED: … conflict in <files>`, and the exit is 4: a finisher resolves it.
     A merge git REFUSED, with no file in conflict, is no conflict (reading it as `CONFLICT in
     …` would cost a finisher for a merge with nothing to resolve): git_merge.merge says so (`Merged.incomplete`, abi_pin's
     Failure) and the cause's class is the gate's
     one classification (gate_verdict.NOT_RUN_CAUSES, the `merge-*` rows). An ENVIRONMENT cause (`merge-blocked`: a
     build output locked by another process, a full disk, no SDK, git's refusal of the merge commit) is exit 2 with NO
     report line, the verdict `MERGE NOT COMPLETED`: the lane retries it once and a second at this head is the
     operator's. A BRANCH cause (`merge-failed`: the merged tree's pin or build or measuring test) blocks like a red,
     exit 5, the report gaining `BLOCKED: enqueue — bringing origin/main in … could not be completed`, a finisher's.
  3. THE EVIDENCE, NOT A GATE (kb/Work PB3612: "Taking one hour to finish a branch is
     stupidly ridiculously slow … Developers merge separate branches into a continually moving main all the time
     without problems", and the merge group is the FIRST run of the merged
     tree). A branch is gated locally ONCE, at its head, by its implementer or finisher (`build-local`, gate.py: the
     whole population on Windows, under the one slot; the Linux half is not in the per-change gate). THE
     LANDING GATES NOTHING: not the merge with main, not a moved main, not a lane's tip. The merge queue's CI (`ci-gate`,
     the whole population on the exact merge, both operating systems) is the gate for the merge, and the landing lane
     classifies every red it bounces (land_lane.py). FIRST THE GATE LOCK: before the
     record is read, and again before every later write of the worktree (each catch-up merge and the stamp of step 4), a
     gate of the worktree that runs now (`gate_busy`: the worktree's gate lock is held, `gate_runs.live_gate`, an OS lock
     freed when its holder dies, so never a reused process id; or a run is STARTING, `gate_runs.gate_phase`: spawned moments
     ago by the launcher, its child alive, the lock not yet taken, for START_WINDOW_S at most) ends the
     landing exit 12, GATE BUSY, with no report line and nothing written: the landing lane waits for that lock
     (`land_lane.wait_free`) and lands the head again, and a gate that ends GREEN then is the record it reads. Whatever
     record exists, no landing writes a worktree a gate is measuring (an older GREEN record can cover the tip
     and the landing would merge main into the worktree under a running gate, which then reads RED). THEN THE RECORD
     (`tested_locally`): the worktree's gate verdict files must hold a GREEN run of the committed head's own tree
     (`head_tree` equals the `tree` it measured), whose head covers this one (it IS this head, or every later commit is
     main's, a clean merge of main or register-only (DEVLOG and kb/Work notes): `prune_worktrees.unreviewed_since`, the
     review's coverage rule). None is exit 14, UNTESTED, before anything is merged: the report gains `BLOCKED: enqueue —
     no local gate is recorded …` and a finisher gates the tip (or, when the newest GREEN record was written by a gate
     OLDER than this lander, `gate_runs.predates_landing`, merges main into the branch first, since gating with the branch's
     own older driver writes the same record). The lanes MANDATORY-PRACTICES I10 does not review
     (UNREVIEWED_LANES: they write no fix-lane report) are held to the same record: each gates its own tip before it
     lands (its notes and goldens take the gate's inert or code lane by their paths), and with none it is exit 14 too.
     THEN THE LINUX RECORD OF A CHANGE THAT TOUCHES A SCRIPT (`linux_tested`; DESIGN-test-build-ci.md section 3.15). The
     per-change gate runs nothing on Linux, and a script that is green on Windows and red on Linux reaches the merge
     queue as a bounce. So a branch whose change against its merge base with origin/main touches a path under
     `scripts/` lands only when the worktree's Linux run record (scripts/linux_gate_record.py: the newest run of the
     Linux tool there, the record module's COMMAND) reads GREEN, with the Linux self-tests, RepoDrift and the inert
     watch GREEN, at a head that covers the tip by the same coverage rule. None is exit 14, UNTESTED ON LINUX, before
     anything is merged: the report gains `BLOCKED: enqueue — no Linux run is recorded GREEN …` with the command.
     THE LANDING STARTS NO RUN: the landing lane's runner makes it before it starts the landing (land_lane.py
     `linux_first`), and a landing by hand runs it by hand. A change that touches no script owes none, and neither
     does a branch that carries the record's writer neither at its tip nor at its merge base: its own tool can
     leave no record, and it is held to the rule from its first merge of main.
  4. MAIN AGAIN, then the stamp, then `queue` (below). Main moves while a branch waits (the queue merges other pull
     requests), and `queue` takes only a head that descends from main; so origin/main is fetched again and, when it
     moved, MERGED in once more, never gated: the merge group, which builds this pull
     request on the current main, runs the whole population (DESIGN-test-build-ci.md section 3.17.2 step 4). A
     conflict here is exit 4, as in step 2. Then `devlog.py stamp
     <branch>`: the branch's `DEVLOG/pending-<slug>.md` is numbered (alloc.py devlog: number order is stamp order) and
     stamped in one commit; an entry stamped by an earlier run keeps its number, even when main has since landed a
     higher one (the queue orders landings after their stamps). Then `queue`, the pull request titled with
     that entry's title and carrying the entry and the commit list as its body. Should main move again between the
     fetch and `queue`'s own (seconds), step 4 runs again, at most CATCH_UP times. A branch that merged a PREDECESSOR
     (a branch of its own lineage that was stamped and queued first) carries that branch's stamped entry beside its
     own until the predecessor's pull request merges; `devlog.py stamp` folds only pending entries (a stamped entry is
     another pull request's title and keeps its number), so the branch adds two entries and has no
     single one to title its pull request with. When every extra stamped entry belongs to an OPEN pull request into
     main that add the entry (`open_predecessors`: GitHub's own list of the files each current head changes, else
     the branch containing the head; the branch's own pull request is none), and exactly one entry is left, that is exit 15, PREDECESSOR QUEUED: nothing is queued, no report line, the
     branch keeps the merge and the stamp, and the lane lands it again at this head once no such pull request is open
     (`land_lane.predecessor_free`, the same reader). A pull request that CLOSED without merging is
     not open, so the same branch then ends exit 6 NO ENTRY as before: a stop for a finisher, not a wait.
     THE SAME WAIT COVERS A PREDECESSOR NOT YET STAMPED HERE: a branch that merged a predecessor carries
     the predecessor's PENDING entry, and the predecessor, reviewed CLEAN, lands on its own. Folding that pending entry
     into this branch's would put the predecessor's work on main through two pull requests (two merge bases, the
     PublicAPI `merge=union` duplicates). So when the branch carries more than one pending entry and an open
     pull request into main already adds a stamped entry of the same title (`open_predecessors`, the pending arm), it
     is exit 15 BEFORE anything is stamped; once that pull request merges, main comes in, the pending file leaves with
     it (or `devlog.py stamp` drops it, its title being a stamped entry of the tree) and only this branch's own entry
     is stamped. `devlog.py stamp` is all or nothing: a failed git write is rolled back and ends the
     landing exit 2 (the lane retries it once), never exit 6 "needs a pending entry".
Every outcome ends on ONE line `=== ENQUEUE: <OUTCOME> … ===` for a caller to block on (MANDATORY-PRACTICES P2).

`queue`, run in the landing worktree on its committed, up-to-date HEAD:
  1. ⛔ THE QUEUE GUARD, FIRST: `ruleset.py check` must report the merge queue ACTIVE on main, or nothing is pushed or
     opened (exit 8). A pull request runs only the cheap CI jobs, so its
     `ci-gate` passes on them; opened before the ruleset exists, `gh pr merge --auto` would merge it with NO
     whole-population run. scripts/orchestrator/landing_rules.py holds that no other file in the tree opens or queues a pull
     request, so this guard is the only door.
  2. HEAD must be on a branch (not main, not detached) and a descendant of a freshly fetched origin/main (`land` merges
     it in; exit 2 otherwise).
  3. `checks` (below) on origin/main..HEAD.
  4. Push HEAD to the branch of the same name on origin (forced: the branch is this landing's own and moves on a
     rebase), then PUBLISH THIS HOST'S PASSES to origin's `refs/cobol-build-store/passes` (`buildgraph.publish`, kb/Work
     PB5235: the merge group's plan runs on Windows only the targets with no pass at the merged tree's key; a publish
     that fails is exit 16, STORE NOT PUBLISHED, with no pull request opened), then reuse the branch's open pull request
     or open one (`gh pr create`), and queue it (`gh pr merge --auto`; the merge method is the queue's own, MERGE, so the
     branch's commits stay ancestors of main).
     FIX FIRST (`--fix-first "<cause>"`, kb/Work PB5483; DESIGN-test-build-ci.md section 3.17.2 step 3): a root fix
     main is waiting on is queued at the FRONT instead, by GraphQL's `enqueuePullRequest(jump: true, expectedHeadOid:
     <the pushed head>)` (`jump_to_front`), after an entry of the pull request already in the queue is dequeued (an
     enqueue of a queued pull request does not move it; one already first at the head is left). The cause is required
     and names the red (a kb/Work note the worktree carries and/or a failed run id: `fix_first_cause`); `land` refuses
     an unstated one with exit 2 before it takes the land lock, and every other guard and step is unchanged. When
     GitHub refuses the jump (its pull-request check has not passed yet, the head moved) the pull request is queued at
     the back with `gh pr merge --auto` like any landing, and the exit is 17, ENQUEUED, NOT JUMPED.
  5. Print `ENQUEUED pr=<n> sha=<sha> branch=<branch> url=<url>`, write the landing's measurement record (kb/Work
     PB3028, landing_measure.py: each carried change's DONE from git (landing_measure.done_times), enqueued now, the
     worktree's local gate seconds;
     a record that cannot be written is a loud warning, never a failed landing) and exit 0. It never waits for CI:
     the merge group runs the matrix, and a red there bounces only this PR (`landing_measure.py complete` reads the
     outcome from GitHub).

`checks` — THE LANDING CHECKS, one sequence in one place (`land` runs it before it opens the pull request), each
refusing on the landing's own range before a CI run is spent:
  devlog.py check   (exactly one new, stamped DEVLOG/ entry, numbered above the tree it was stamped on and unique)
                    → exit 6
  landing_check.py  (a never-carried path or a duplicate public-API symbol; an in-flight overlap by member only
                    warns) → exit 3 (STOP: a finisher's new commit, never retry as is)
  work.py check     (the work register of the MERGED head, read by that head's own work.py: a branch is gated at its
                    own head, so a note main gained since — one carrying a key the branch's rule now refuses — meets
                    the rule here, not for the first time in the merge group's CI) → exit 6
  rename_diagnostic_prefix.py --check   (the DIAGNOSTIC PREFIX audit of the MERGED head, by that head's own copy: a
                    branch cut before the codes became COBOL#### that merges main CLEANLY — a new note or test spelling
                    an old-prefix code conflicts with nothing — is gated at its own head, whose gate has no such audit,
                    so the old spelling meets the audit here, not for the first time in CI's `audits` job; the finisher
                    converts the tree with the same script) → exit 6
  rename_retired_names.py --check   (the RETIRED NAMES audit of the MERGED head, by that head's own copy, for the
                    same reason: a branch cut before the code took the product's name, WiseOwl.Cobol, that merges main
                    cleanly — a new note tagged or worded with a retired name — meets it here; kb/Work PB3837) → exit 6
  code_read_landing.py   (the CODE READS of an older edition, by the MERGED head's own copy: a change that moves or deletes
                    a member a stored code read names, or that changes the rule text a stored code read covers (its
                    rule-digest), leaves that read owed a re-read or a read, a term edition_status.py counts, with
                    every other check green, because the gate's CODE READS audit calls them information; the check
                    refuses it naming the rows, whatever the edition's status on main, unless the branch carries
                    their re-read (code_reads.py import --replace))
                    → exit 6
  edges_landing.py   (the TOLERATED EDGES of the MERGED head against `--base`, by that head's own copy: a change that adds
                    a walked pair to a tolerated row of docs/rearchitecture/architecture-edges.json, or adds a row, keeps
                    every gate green while the row's census `uses` falls behind the code, and the next change that
                    records a census goes red for it; refused unless the change records a census (the file's `census`
                    key moves), DESIGN-architecture-review §8.1 "The landing of a pair") → exit 6
  comment_history.py added   (the COMMENT HISTORY ADDED audit of the MERGED head, by that head's own copy: a history mark -- a
                    date, a wave or run number, a review round id, the past tense of the code, the id of a defect or
                    analysis note -- on a comment line the change adds or changes since its merge-base with `--base`
                    refuses it, file:line and what; a mark on a line the change leaves alone is not counted, so the
                    files that still carry old marks block nothing) → exit 6
  coverage.py --edition 85 --check   (the POINTS RECORD of the MERGED head, by that head's own copy: a test accepted at 85
                    with no points record, or a changed one whose record was not re-measured, makes `suite_status.py
                    --edition 85` read ERROR with no gate seeing it; the finisher runs `coverage.py --edition 85
                    --record`) → exit 6
A check that cannot read its range is exit 2 (NOT RUN, never a pass). No landing check reads a record of one tree:
a merge group is built on every group queued ahead of it, so a committed record of the branch's own
tree (the arch-oracle baseline the retired landing oracle held it to) cannot describe the tree that
lands, and two such landings queued together bounced each other; the oracle's baseline is the capture of a
change's base commit, made on demand by scripts/arch/compare_oracle.py, and nothing is committed.

Exit: 0 queued or nothing to land · 2 usage or state (a dirty worktree, no branch, HEAD behind main, a check could not
run, a clean merge of main could not be completed for a cause in the environment (step 2), main still moving after
CATCH_UP merges) · 3/6 a landing check refused (above) · 4 bringing main in conflicted · 5 a clean merge of main could
not be completed because of the merged tree itself (step 2) · 8 the merge queue is not ACTIVE (nothing merged, pushed or
opened) · 9 GitHub refused the push, the pull request or the queue (main untouched; re-run after the cause is fixed —
every step is idempotent) · 11 the branch is not reviewed at its tip (`land` only; above) · 12 GATE BUSY: a gate of the
worktree is running or starting (`land` only; nothing written, nothing is red, no report line; step 3)
· 13 another `land` of the branch is running: its land lock
is held (`land` only; nothing ran, nothing is red, no report line; step 0) · 14 the branch is not TESTED at its tip: no
recorded GREEN local gate covers it (`land` only; nothing merged; step 3) · 15 the branch carries a stamped entry of a
predecessor's still-open pull request (`land` only; nothing queued, no report line; step 4) · 16 the passes could not
be published (`queue` step 4) · 17 --fix-first: GitHub refused the jump, and the pull request is queued at the back
with auto-merge (`queue` step 4; the record says NOT JUMPED). A shared file never holds a
branch (owner): git merges two edits of one file, and a merge group that does conflict bounces the pull
request, which a finisher fixes then.

AFTER `ENQUEUED`: the pull request is only HANDED to the queue (auto-merge on): GitHub queues it once its required
checks pass. Nothing here waits for that (no sleep loop in a landing): the landing lane's QUEUE WATCH (land_lane.py)
follows it into the merge queue on every tick and, when it stalls, applies `rerun_check` and then
`requeue` (below: this is the only file that queues a pull request) before it alerts the operator.
"""
from __future__ import annotations

import argparse
import dataclasses
import datetime as dt
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
from typing import Callable, NamedTuple

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import buildgraph  # noqa: E402  (scripts/: the build store and its transport to CI, kb/Work PB5235)
import abi_pin  # noqa: E402  (scripts/: the ABI pin's Failure, the class a merge that could not be completed carries)
import coord  # noqa: E402
import detached  # noqa: E402  (scripts/: THE one opener of a file several processes append to, `detached.open_shared_text`)
import devlog  # noqa: E402  (scripts/: the one definition of a landing's new entry, its pending entries and its stamp)
from pipeline import capacity  # noqa: E402  (the OS lock: the land lock)
from pipeline import git  # noqa: E402  (the one door to git)
from pipeline import subject  # noqa: E402  (scripts/pipeline/: THE rule of a subject with nothing to land)
import landing_measure  # noqa: E402
import linux_gate_record  # noqa: E402  (scripts/: the record of a Linux run, and the run a landing asks for)
import git_batch  # noqa: E402  (scripts/: the coverage rule's base, origin/main, `tested_locally`'s default)
import git_merge  # noqa: E402  (scripts/: the one merge of main into a branch, plain git, PB5110)
import train  # noqa: E402  (the READY branches waiting for a train: the solo landing's refusal, kb/Work PB6357)
import queue_facts  # noqa: E402  (THE reader of GitHub's facts about the open pull requests and the merge queue)
import ruleset  # noqa: E402
import verdict_line  # noqa: E402  (scripts/: the one home of the `=== ENQUEUE: ` verdict line)
import worktree_lease  # noqa: E402  (scripts/: THE worktree lease)
import settle as settlers  # noqa: E402  (scripts/: THE settlers after a clean merge)
from standard_streams import ensure_utf8  # noqa: E402

EXIT_CONFLICT = 4
EXIT_MERGE_INCOMPLETE = 5   # a clean merge of main could not be completed because of the merged tree itself: a finisher's
EXIT_QUEUE_NOT_ACTIVE = 8
EXIT_GITHUB = 9
EXIT_UNREVIEWED = 11
EXIT_GATE_BUSY = 12   # a gate of the worktree is running (it holds its gate lock, or its verdict is not in yet): nothing ran, nothing is red
EXIT_LAND_BUSY = 13   # another `land` of this branch holds the worktree's land lock: nothing ran, nothing is red
EXIT_UNTESTED = 14    # no recorded GREEN local gate covers the branch's tip: nobody tested it (kb/Work PB3612)
EXIT_PREDECESSOR_QUEUED = 15   # the branch carries a stamped DEVLOG entry of a still-open pull request: nothing is wrong, main will have it
EXIT_STORE_UNPUBLISHED = 16   # the branch is pushed but this host's passes could not be published to the store ref: no pull request is opened (kb/Work PB5235)
#: A landing check refused the branch (`CHECKS`: DEVLOG, register, diagnostic prefix, retired names, code reads, edges,
#: comment history, the conformance suite), or the DEVLOG stamp left no single entry to title it (NO ENTRY, DEVLOG STAMP
#: FAILED): the branch is STOPPED, a train's as any other's (its report, its members' and its gate stay as they are), and
#: the review lane's refusal finisher takes it, briefed by the refusing check's own lines (`refusing_output`).
EXIT_REFUSED = 6
EXIT_TRAIN_WAITING = 18   # step 0b: READY branches wait for a train and the branch is no train: nothing ran, nothing is red; landed once none waits (kb/Work PB6357)
EXIT_NOT_JUMPED = 17   # --fix-first: GitHub refused the jump to the queue's front; the pull request is queued at the BACK with auto-merge, as any landing (kb/Work PB5483)
#: THE LAND LOCK: `<worktree git dir>/cobol-land.lock`, an exclusive OS lock (capacity.ExclusiveLock,
#: freed when its holder dies, so a dead run never blocks a branch) that one `land` of a branch holds from before its first
#: read to its outcome line. A branch is checked out in exactly one worktree, so the worktree's lock IS the branch's. Two
#: runs on one branch race on the worktree (merge, DEVLOG stamp, push) and on everything the gates write: the second run's gate deletes the first's clone mid-test,
#: and the first holds a gate slot while its test hangs.
LAND_LOCK_NAME = "cobol-land.lock"
# How many times `land` brings a moved main in before it gives up (exit 2): main moves about once per landing the queue
# merges, and between `land`'s fetch and `queue`'s only by seconds.
CATCH_UP = 3
# The line `queue` prints once the pull request is queued, and its one reader (land_lane.py records the number, so its
# queue watch can follow the pull request into the merge queue).
QUEUED = "ENQUEUED pr={number} sha={sha} branch={branch} url={url}"
QUEUED_LINE = re.compile(r"^ENQUEUED pr=(?P<pr>\d+) sha=(?P<sha>\S+) branch=(?P<branch>\S+) url=(?P<url>\S+)\s*$")
# The lanes MANDATORY-PRACTICES I10 does not review: they write no fix-lane report, change no compiled program's source
# (the registrar's and the clerk's notes; the golden lane's spec-derived goldens, which the gate runs), and their briefs
# name themselves with `land --lane <lane>`. Every other branch lands only under a CLEAN review stamp (review_gate).
UNREVIEWED_LANES = ("registrar", "golden", "clerk")


class Check(NamedTuple):
    """One landing check. `command`: a script under scripts/ and its arguments, run from the worktree's own tree when
    `in_tree` (the merged head's copy of the script, the one CI runs), else from this lane's. `takes_range`: it is
    passed `--rev <head>`; `takes_base`: and `--base <origin/main>`. A refusal is the script's exit 1; any other
    non-zero is "could not run", except when `every_nonzero_refuses` (landing_check.py: its own contract is that every
    non-zero is a STOP, re-plan, never retry as is)."""
    name: str
    command: tuple[str, ...]
    refused: int
    takes_base: bool = True
    every_nonzero_refuses: bool = False
    takes_range: bool = True
    in_tree: bool = False


# The register check reads the merged head's kb/Work with the merged head's own work.py: a note main gained since the
# branch's gate (a branch is gated at its own head, never again after main comes in) is read by the rule the branch
# carries, so a rule a branch adds (a stored `blocked:` key is refused) cannot meet a note it never saw
# for the first time in the merge group's CI. Its refusal is exit 6, a finisher's, like DEVLOG's.
# The diagnostic-prefix audit is the same shape for the same reason (kb/Work PB3575): a branch cut before
# the rename merges main cleanly, its own gate never ran the audit, and CI's `audits` job would be the first to see the
# old spelling. It reads the merged head's tree with that head's own script; its refusal is exit 6 (the finisher runs
# the rename), and its exit 2 (the tree could not be listed) is NOT RUN.
# The code-read check is the same shape for a different reason: the gate's CODE READS audit calls a read
# whose code moved information, never red, while `edition_status.py` counts it, so it needs main to be refused; it reads
# the merged head against `--base` with that head's own script. Its refusal is exit 6 (the finisher re-reads the rows).
CHECKS = (Check("devlog.py check", ("devlog.py", "check"), EXIT_REFUSED),
          Check("landing_check.py", ("orchestrator/landing_check.py",), 3, every_nonzero_refuses=True),
          Check("work.py check", ("spec/work.py", "check"), EXIT_REFUSED, takes_base=False, takes_range=False, in_tree=True),
          Check("rename_diagnostic_prefix.py --check", ("rename_diagnostic_prefix.py", "--check"), EXIT_REFUSED, takes_base=False,
                takes_range=False, in_tree=True),
          Check("rename_retired_names.py --check", ("rename_retired_names.py", "--check"), EXIT_REFUSED, takes_base=False,
                takes_range=False, in_tree=True),
          Check("code_read_landing.py", ("spec/code_read_landing.py",), EXIT_REFUSED, in_tree=True),
          Check("edges_landing.py", ("arch/edges_landing.py",), EXIT_REFUSED, in_tree=True),
          Check("comment_history.py added", ("comment_history.py", "added"), EXIT_REFUSED, in_tree=True),
          Check("coverage.py --check", ("../conformance-suite/harness/coverage.py", "--edition", "85", "--check"), EXIT_REFUSED,
                takes_base=False, takes_range=False, in_tree=True))

Say = Callable[[str], None]
Gh = Callable[[list[str]], tuple[int, str, str]]
# (branch, pull-request number, the fix-first attempt or None): write the landing's record (kb/Work PB3028)
Measure = Callable[[str, int, "dict | None"], None]
Publish = Callable[[pathlib.Path, "Say"], None]   # (worktree, say): publish this host's passes to the store ref, or raise


def publish_passes(cwd: pathlib.Path, say: Say) -> None:
    """THE LANDING PUBLISHES ITS PASSES (kb/Work PB5235; DESIGN-test-build-ci.md section 3.14.14): every pass this host's
    store holds goes to origin's `refs/cobol-build-store/passes`, where the merge group's plan (scripts/ci_plan.py) reads
    the pass of each target at the merged tree's key. Raises when it cannot."""
    buildgraph.publish(cwd, buildgraph.Store.for_repo(cwd), "origin", say=say)


#: The line `run_checks` says before each landing check runs, then the check's name: the boundary of each check's own
#: output in a landing's log, so `refusing_output` reads the refusing check's lines alone (
#: a PASSING check's warnings, such as landing_check.py's in-flight overlap lines, name paths too).
CHECK_MARK = "-- enqueue: landing check "


def run_checks(rev: str, base: str, run: Callable[[Check, list[str]], int], say: Say = print) -> int:
    """The landing checks in order, each announced by a `CHECK_MARK` line; the first refusal's code, else 0.
    `run(check, args)` returns the exit of the script `check.command[0]` (a path under scripts/) run with
    `check.command[1:]` and then `args`; its output follows the mark (the real runner flushes what was said first)."""
    for check in CHECKS:
        range_args = ["--rev", rev, *(["--base", base] if check.takes_base else [])] if check.takes_range else []
        say(f"{CHECK_MARK}{check.name}")
        rc = run(check, range_args)
        if rc == 0:
            continue
        if rc == 1 or check.every_nonzero_refuses:
            say(f"⛔ enqueue: {check.name} refused this landing (above) — nothing pushed, nothing opened.")
            return check.refused
        say(f"⛔ enqueue: {check.name} could not read the range (exit {rc}, above) — NOT RUN, never a pass.")
        return 2
    return 0


def refusing_output(log: str) -> list[str]:
    """The lines of a landing's log that the REFUSING check printed: those after the last `CHECK_MARK` line (`run_checks`
    stops at the first refusal, so the last check announced is the one that refused) up to enqueue's own `⛔ enqueue:`
    line. Never a line of a check that passed (its warnings name paths a refusal does not concern). A log with no mark
    yields none (NO ENTRY and DEVLOG STAMP FAILED refuse before any check runs): the refusal's brief is then its verdict
    line alone (review_lane.refusal_brief)."""
    lines = log.splitlines()
    marks = [i for i, ln in enumerate(lines) if ln.startswith(CHECK_MARK)]
    if not marks:
        return []
    out = []
    for ln in lines[marks[-1] + 1:]:
        if ln.startswith("⛔ enqueue:"):
            break
        out.append(ln)
    return out


def _script_runner(cwd: pathlib.Path) -> Callable[[Check, list[str]], int]:
    def run(check: Check, args: list[str]) -> int:
        root = cwd / "scripts" if check.in_tree else HERE.parent
        sys.stdout.flush()   # the check's mark (and all said before it) precede the check's own output in the log
        return subprocess.run([sys.executable, str(root / check.command[0]), *check.command[1:], *args],
                              cwd=cwd).returncode
    return run


def queue_state() -> tuple[str, str]:
    state, detail, diffs = ruleset.check(ruleset.real_gh, ruleset.load_committed())
    return state, detail + "".join(f"; {d}" for d in diffs[:3])


def measure_landing(cwd: pathlib.Path, branch: str, pr: int, changes: int | None, landing_gates: int | None,
                    fix_first: dict | None = None, say: Say = print) -> None:
    """Write the landing's record into the coordination directory (landing_measure.record_enqueued). `landing_gates`: the
    gates the landing itself ran (`land`: 0 or 1, kb/Work PB3612); None for a hand-queued pull request (UNMEASURED).
    `fix_first`: this landing's fix-first attempt (`FixFirst.attempt`, kb/Work PB5483), or None."""
    d = coord.coord_dir()
    rec = landing_measure.record_enqueued(d / landing_measure.FILE, cwd, branch, pr, d / "scratch" / "reports", changes,
                                          landing_gates=landing_gates, fix_first=fix_first)
    say(f"landing-measure: recorded PR #{pr} ({branch}): DONE {rec['done'] or 'UNMEASURED'}, enqueued {rec['enqueued']}, "
        f"local gate {rec['local_gate_s'] if rec['local_gate_s'] is not None else 'UNMEASURED'} s "
        f"in {rec['local_gate_runs'] or 0} run(s), {'UNMEASURED' if rec['landing_gate_runs'] is None else rec['landing_gate_runs']} "
        "of them run by the landing itself"
        + (f"; fix first: {'JUMPED' if fix_first['jumped'] else 'NOT JUMPED'} ({fix_first['cause']})" if fix_first else ""))


# ── FIX FIRST: a root fix main is waiting on goes to the FRONT of the merge queue (kb/Work PB5483) ───────────────────
# Rerunning things far too many times, often in CI, rather than chasing down and fixing the ultimate issue
# is the failure this guards against: the fix should get into the build immediately, not wait for all preceding jobs to encounter
# the same problem. A landing joins the BACK of the queue, so the branch that removes a red (a flake, a CI-only fault)
# waits behind every pull request queued before it, and each of those can meet the same red first. `land --fix-first
# "<cause>"` enqueues it with GraphQL's `enqueuePullRequest(jump: true, expectedHeadOid: <the pushed head>)`. The cause is
# REQUIRED and must name the red: a kb/Work note the worktree carries (`PB5483`, `R13`) and/or a failed workflow run
# (`run <id>`, or its actions/runs/<id> URL). Jumping is for a fix main is waiting on, never for impatience.
NOTE_ID = re.compile(r"\b((?:PB|R|A)\d+)\b")
RUN_ID = re.compile(r"(?:actions/runs/|\brun[ #:]*)(\d{6,})\b", re.IGNORECASE)
#: The pull request's merge-queue entry, read before the jump: an entry already in the queue is DEQUEUED first, because
#: enqueuing a queued pull request does not move it (kb/Work PB5483), unless it is already first and at the pushed head.
ENTRY_QUERY = ("query($id:ID!){node(id:$id){... on PullRequest{headRefOid mergeQueueEntry{position jump "
               "headCommit{oid}}}}}")
DEQUEUE_MUTATION = "mutation($id:ID!){dequeuePullRequest(input:{id:$id}){mergeQueueEntry{id}}}"
#: THE JUMP. `jump` and `expectedHeadOid` are variables, so the request itself carries both (the self-test reads them).
ENQUEUE_MUTATION = ("mutation($id:ID!,$jump:Boolean!,$oid:GitObjectID!){enqueuePullRequest(input:{pullRequestId:$id,"
                    "jump:$jump,expectedHeadOid:$oid}){mergeQueueEntry{position jump headCommit{oid}}}}")


@dataclasses.dataclass(frozen=True)
class FixFirst:
    """A landing that removes a red main is waiting on: the cause as stated, and the note ids and run ids it names."""
    cause: str
    notes: tuple[str, ...]
    runs: tuple[int, ...]

    def attempt(self, jumped: bool, detail: str) -> dict:
        """The landing record's `fix_first` entry for one attempt (landing_measure.py)."""
        return {"cause": self.cause, "notes": list(self.notes), "runs": list(self.runs), "jumped": jumped,
                "detail": one_line(detail, 300), "at": landing_measure.now_iso()}


def fix_first_cause(text: str, wt: pathlib.Path) -> tuple[FixFirst | None, str]:
    """(the parsed cause, "") or (None, why it is refused). A cause names at least one red: a kb/Work note id whose note
    the worktree carries (`kb/Work/<id>.md`), or a failed workflow run id. A note id it cannot find is refused, never
    dropped: an unresolvable cause fails loudly."""
    text = " ".join((text or "").split())
    notes = tuple(dict.fromkeys(NOTE_ID.findall(text)))
    runs = tuple(dict.fromkeys(int(r) for r in RUN_ID.findall(text)))
    if not notes and not runs:
        return None, (f"--fix-first {text!r} names no red: a cause is a kb/Work note id (PB1234) and/or a failed run "
                      "(`run 19283746501` or its actions/runs/<id> URL). Jumping the queue is for a fix main is waiting "
                      "on; a landing with no such cause joins the back like any other")
    if missing := [n for n in notes if not (wt / "kb" / "Work" / f"{n}.md").is_file()]:
        return None, f"--fix-first names {', '.join(missing)}, which {wt} does not carry as kb/Work/<id>.md"
    return FixFirst(text, notes, runs), ""


def _graphql(gh: Gh, query: str, **variables: str) -> tuple[dict | None, str]:
    """One GraphQL call through `gh api graphql`: (its `data`, "") or (None, why). A `-F` variable is typed by gh (`true`
    is a Boolean); `-f` is a string, so a commit id or node id is never read as a number."""
    args = ["api", "graphql", "-f", f"query={query}"]
    for name, value in variables.items():
        args += ["-F" if value in ("true", "false") else "-f", f"{name}={value}"]
    try:
        rc, out, err = gh(args)
    except ruleset.Unobserved as exc:
        return None, f"GitHub gave no answer ({exc})"
    try:
        doc = json.loads(out) if out.strip() else {}
    except ValueError:
        doc = {}
    if rc != 0 or doc.get("errors") or not isinstance(doc.get("data"), dict):
        msgs = "; ".join(str(e.get("message", e)) for e in doc.get("errors") or [] if isinstance(e, dict))
        return None, f"exit {rc}: {msgs or (out + err).strip()[:300] or 'no data'}"
    return doc["data"], ""


def jump_to_front(number: str, sha: str, *, gh: Gh) -> tuple[bool, str]:
    """Put pull request `number`, at the pushed head `sha`, at the FRONT of the merge queue (kb/Work PB5483): (True, what
    GitHub answered) or (False, why not). An entry already in the queue is dequeued first (enqueuing it again does not
    move it), unless it is already first at `sha`; the enqueue carries `jump: true` and `expectedHeadOid: sha`, so a head
    that moved since the push is GitHub's refusal, never a jump of a commit nobody checked."""
    try:
        rc, out, err = gh(["pr", "view", number, "--json", "id", "--jq", ".id"])
    except ruleset.Unobserved as exc:
        return False, f"gh pr view #{number}: GitHub gave no answer ({exc})"
    node = out.strip()
    if rc != 0 or not node:
        return False, f"gh pr view #{number} gave no node id (exit {rc}): {(out + err).strip()}"
    data, why = _graphql(gh, ENTRY_QUERY, id=node)
    if data is None:
        return False, f"the merge-queue entry of #{number} could not be read: {why}"
    entry = (data.get("node") or {}).get("mergeQueueEntry")
    if entry and entry.get("position") == 1 and (entry.get("headCommit") or {}).get("oid") == sha:
        return True, f"#{number} is already first in the merge queue at {sha[:12]}"
    if entry:
        gone, why = _graphql(gh, DEQUEUE_MUTATION, id=node)
        if gone is None:
            return False, f"#{number} is queued at position {entry.get('position')} and could not be dequeued: {why}"
    data, why = _graphql(gh, ENQUEUE_MUTATION, id=node, jump="true", oid=sha)
    if data is None:
        return False, f"GitHub refused to enqueue #{number} at the front: {why}"
    queued = (data.get("enqueuePullRequest") or {}).get("mergeQueueEntry") or {}
    if queued.get("jump") is not True:
        return False, f"GitHub enqueued #{number} but not as a jump (entry {queued})"
    return True, (f"#{number} enqueued at the FRONT of the merge queue (position {queued.get('position')}, jump, head "
                  f"{sha[:12]}{', dequeued from position ' + str(entry.get('position')) + ' first' if entry else ''})")


def queue(cwd: pathlib.Path, title: str, body_file: str, *, gh: Gh, state: Callable[[], tuple[str, str]],
          checks: Callable[[str, str], int], measure: Measure | None = None, dry_run: bool = False,
          publish: Publish = publish_passes, fix_first: FixFirst | None = None, say: Say = print) -> int:
    # 1. THE GUARD — before every other step, so a refusal has pushed and opened nothing.
    st, detail = state()
    if st != ruleset.ACTIVE:
        say(f"⛔ enqueue: the merge queue is not ACTIVE on main (ruleset: {st} — {detail}). Nothing pushed, nothing "
            "opened: a pull request would run only CI's cheap jobs and could merge with no whole-population run. "
            "Re-run once `python scripts/orchestrator/ruleset.py check` reports ACTIVE.")
        return EXIT_QUEUE_NOT_ACTIVE
    # 2. What lands.
    if not title.strip():
        say("⛔ enqueue: --title is empty — the pull request's title is the landing's one-line subject")
        return 2
    body = pathlib.Path(body_file)
    if not body.is_file() or not (message := body.read_text(encoding="utf-8")).strip():
        say(f"⛔ enqueue: --body-file {body_file} is missing or empty — it is the landing's forensic message")
        return 2
    if body_size(message) > BODY_LIMIT:
        say(f"⛔ enqueue: --body-file {body_file} is {body_size(message)} long and GitHub takes {BODY_LIMIT} as a pull "
            "request's body: nothing pushed, nothing opened. Shorten it, and name the file that holds the rest.")
        return 2
    here = worktree_state(cwd)
    branch, dirty = here.branch, here.dirty
    if not branch or branch == "main":
        say(f"⛔ enqueue: HEAD is {'detached' if not branch else 'on main'} — a landing is queued from its own branch")
        return 2
    if dirty:
        say("⚠ enqueue: the working tree is DIRTY — these paths are NOT part of what is queued:")
        for ln in dirty:
            say(f"    {ln}")
    f = git.run("fetch", "--quiet", "origin", "+refs/heads/main:refs/remotes/origin/main", cwd=cwd, check=False)
    if f.returncode != 0:
        say(f"⛔ enqueue: git fetch origin main failed: {f.stderr.strip()}")
        return 2
    base = git.run("rev-parse", "refs/remotes/origin/main", cwd=cwd, check=False).stdout.strip()
    sha = here.head
    if sha == base:
        say(f"enqueue: origin/main is already at {sha[:12]} — nothing to land.")
        return 0
    if git.run("merge-base", "--is-ancestor", base, sha, cwd=cwd, check=False).returncode != 0:
        say(f"⛔ enqueue: HEAD ({sha[:12]}) is not a descendant of origin/main ({base[:12]}): bring main in first "
            "(`enqueue.py land <branch>` merges it), then re-run.")
        return 2
    # 3. The landing checks.
    rc = checks(sha, base)
    if rc:
        return rc
    # 4. Push, open (or reuse), queue.
    if dry_run:
        say(f"enqueue (dry run): would push {sha[:12]} to origin/{branch}, publish this host's passes to origin's "
            f"{buildgraph.STORE_REF}, open or reuse its pull request into main titled {title!r}, and queue it with "
            + (f"`enqueuePullRequest(jump: true, expectedHeadOid: {sha[:12]})` (fix first: {fix_first.cause})."
               if fix_first else "`gh pr merge --auto`."))
        return 0
    p = git.run("push", "--quiet", "--force", "origin", f"{sha}:refs/heads/{branch}", cwd=cwd, check=False)
    if p.returncode != 0:
        say(f"⛔ enqueue: could not push {branch} (git exit {p.returncode}): {p.stderr.strip()} — main untouched.")
        return EXIT_GITHUB
    # The passes, before the pull request: the merge group's plan reads them once the pull request is queued, and a
    # merge group that finds none runs every target, so a publish that fails is a named stop, never a silent one.
    try:
        publish(cwd, say)
    except Exception as e:  # noqa: BLE001  — every cause is named, and the landing stops
        say(f"⛔ enqueue: STORE NOT PUBLISHED — {branch} is pushed, but this host's passes could not be published to "
            f"origin's {buildgraph.STORE_REF} ({type(e).__name__}: {str(e).strip() or 'no message'}). No pull request "
            "was opened or queued; re-run once `python scripts/buildgraph.py publish` succeeds.")
        return EXIT_STORE_UNPUBLISHED
    rc, out, err = gh(["pr", "list", "--head", branch, "--base", "main", "--state", "open",
                       "--json", "number,url", "--jq", ".[0] | select(.) | \"\\(.number) \\(.url)\""])
    if rc != 0:
        say(f"⛔ enqueue: gh could not list {branch}'s pull requests (exit {rc}): {(out + err).strip()}")
        return EXIT_GITHUB
    if out.strip():
        number, url = out.split()[0], out.split()[1]
        say(f"enqueue: reusing the open pull request #{number} for {branch} ({url}); its head is now {sha[:12]}.")
    else:
        rc, out, err = gh(["pr", "create", "--base", "main", "--head", branch, "--title", title,
                           "--body-file", str(body)])
        m = re.search(r"/pull/(\d+)\s*$", out.strip())
        if rc != 0 or not m:
            say(f"⛔ enqueue: gh pr create failed (exit {rc}): {(out + err).strip()} — main untouched.")
            return EXIT_GITHUB
        number, url = m.group(1), out.strip().splitlines()[-1]
        say(f"enqueue: opened pull request #{number}: {url}")
    # FIX FIRST (kb/Work PB5483): the jump to the front. Refused, the pull request is queued as every landing is (auto-merge,
    # the back of the queue), so a refusal never loses the landing, and the exit (17) and the record say it did not jump.
    attempt = None
    if fix_first is not None:
        jumped, detail = jump_to_front(number, sha, gh=gh)
        attempt = fix_first.attempt(jumped, detail)
        say(f"enqueue: fix first ({fix_first.cause}): {detail}" if jumped else
            f"⛔ enqueue: fix first ({fix_first.cause}): NOT JUMPED — {detail}. Queuing #{number} at the BACK with "
            "auto-merge like any landing; re-run `enqueue.py land <branch> --fix-first \"<cause>\"` once GitHub would "
            "take it (its pull-request check has passed): the re-run dequeues it and jumps.")
    if attempt is None or not attempt["jumped"]:
        rc, out, err = gh(["pr", "merge", number, "--auto"])
        if rc != 0 and "already" not in (out + err).lower():
            say(f"⛔ enqueue: gh pr merge --auto #{number} failed (exit {rc}): {(out + err).strip()} — the pull request is "
                "open but NOT queued; re-run once the cause is fixed.")
            return EXIT_GITHUB
    say(QUEUED.format(number=number, sha=sha, branch=branch, url=url))
    # 5. Measure it (kb/Work PB3028). The pull request IS queued: a record that cannot be written is a loud warning,
    # never a failed landing and never silence.
    if measure is not None:
        try:
            measure(branch, int(number), attempt)
        except (OSError, ValueError, SystemExit) as e:
            say(f"⚠ enqueue: PR #{number} is queued but its landing record was NOT written ({e}); record it with "
                f"`python scripts/orchestrator/landing_measure.py record --pr {number} --branch {branch}`")
    return EXIT_NOT_JUMPED if attempt is not None and not attempt["jumped"] else 0


# ── the queue watch's remedies ──────────────────────────────────────────────────────────────────
# The landing lane's queue watch (land_lane.py) follows each pull request this script queued into GitHub's merge queue
# and, when one is not in it past the grace, applies these, one per stalled read: they live HERE because this is the
# only file that queues a pull request (scripts/orchestrator/landing_rules.py), behind the same ACTIVE guard as `queue`.
# THEIR CONTRACT IS AN ANSWER, NEVER AN EXCEPTION: GitHub that gives no answer
# (ruleset.Unobserved: gh missing, or silent past its timeout) is (False, why), so the watch records a FAILED read and
# escalates on the next one, and the tick that runs the watch goes on to launch its landings. A raised Unobserved aborted
# the whole tick before any landing started, and since the read was never saved every tick repeated the same remedy.
def rerun_check(repo: str, run_id: int, *, gh: Gh) -> tuple[bool, str]:
    """Re-run the workflow run whose required check-run is stuck (its job completed, its check-run never resolved):
    the re-run reports a fresh check-run on the same head commit. (ok, what GitHub said)."""
    try:
        rc, out, err = gh(["run", "rerun", str(run_id), "-R", repo])
    except ruleset.Unobserved as exc:
        return False, f"gh run rerun {run_id}: GitHub gave no answer ({exc})"
    return rc == 0, (out + err).strip() or f"gh run rerun {run_id}: exit {rc}"


def requeue(repo: str, number: int, head: str, *, gh: Gh, state: Callable[[], tuple[str, str]]) -> tuple[bool, str]:
    """Close and reopen the pull request (GitHub re-evaluates its head commit and runs its pull-request checks again)
    and queue it again with auto-merge, as `queue` does: what cleared PR #385 when a re-run did not. Refused, touching
    nothing, while the merge queue is not ACTIVE (queue's guard), when its state cannot be read, and while a workflow
    run on the head commit `head` has not completed or the head's runs cannot be read: the reopen starts a new run that
    CANCELS the one in flight (build-and-test.yml's cancel-in-progress), whose `ci-gate` then fails and the branch
    reads BOUNCED with no defect. (ok, what happened; a step GitHub did not answer names itself, and a
    pull request left closed by it is the next read's: no open pull request ALERTS the operator at once)."""
    if not re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", head or ""):
        return False, (f"the head {head!r} is not a full commit id, and `gh run list --commit` lists nothing for a "
                       "shortened one, so its runs cannot be read (kb/Work PB4052): nothing closed or re-queued")
    step = "the merge queue's state (ruleset.py check)"
    try:
        st, detail = state()
        if st != ruleset.ACTIVE:
            return False, f"the merge queue is not ACTIVE (ruleset: {st} — {detail}): nothing closed or re-queued"
        step = f"gh run list --commit {head[:12]}"
        rc, out, err = gh(["run", "list", "--commit", head, "--json", "databaseId,status", "--limit", "100", "-R", repo])
        try:
            runs = json.loads(out) if rc == 0 else None
        except ValueError:
            runs = None
        if not isinstance(runs, list):
            return False, (f"{step}: the head's workflow runs could not be read (exit {rc}: {(out + err).strip()[:120]}): "
                           "nothing closed or re-queued")
        live = [f"{r.get('databaseId')} {r.get('status')}" for r in runs
                if not isinstance(r, dict) or r.get("status") != "completed"]
        if live:
            return False, (f"workflow run(s) on the head {head[:12]} not completed ({', '.join(live)}): a close and reopen "
                           "would cancel them (kb/Work PB4052): nothing closed or re-queued")
        for verb in ("close", "reopen"):
            step = f"gh pr {verb} #{number}"
            rc, out, err = gh(["pr", verb, str(number), "-R", repo])
            if rc != 0:
                return False, f"gh pr {verb} #{number} failed (exit {rc}): {(out + err).strip()}"
        step = f"gh pr merge --auto #{number}"
        rc, out, err = gh(["pr", "merge", str(number), "--auto", "-R", repo])
    except ruleset.Unobserved as exc:
        return False, f"{step}: GitHub gave no answer ({exc})"
    if rc != 0 and "already" not in (out + err).lower():
        return False, f"#{number} reopened but gh pr merge --auto failed (exit {rc}): {(out + err).strip()}"
    return True, f"#{number} closed, reopened and queued again with auto-merge"


# ── land: the whole step for one branch ─────────────────────────────────────────────────────────────────────────
def worktree_of(repo: pathlib.Path, branch: str) -> pathlib.Path | None:
    """The worktree that has `branch` checked out, or None."""
    path = None
    for line in git.run("worktree", "list", "--porcelain", cwd=repo, check=False).stdout.splitlines():
        if line.startswith("worktree "):
            path = pathlib.Path(line[len("worktree "):])
        elif line == f"branch refs/heads/{branch}" and path is not None:
            return path
    return None


def land_lock_path(wt: pathlib.Path) -> pathlib.Path:
    """The worktree's land lock (LAND_LOCK_NAME): in its own git directory, like the gate driver's gate lock. OSError
    when git cannot name that directory."""
    gd = git.run("rev-parse", "--absolute-git-dir", cwd=wt, check=False)
    if gd.returncode != 0 or not gd.stdout.strip():
        raise OSError(f"git cannot name the git directory of {wt}: {gd.stderr.strip()}")
    return pathlib.Path(gd.stdout.strip()) / LAND_LOCK_NAME


@dataclasses.dataclass(frozen=True)
class WorktreeState:
    branch: str        # the checked-out branch, '' when HEAD is detached
    head: str          # HEAD's commit id, '' before the first commit
    dirty: list[str]   # the uncommitted paths that are work (coord.NEVER_WORK aside), as `git status --porcelain` lines


def worktree_state(wt: pathlib.Path) -> WorktreeState:
    """The worktree's branch, HEAD and uncommitted work from ONE `git status --porcelain=v2 --branch -z` (kb/Work
    it was a `branch --show-current`, a `status --porcelain` and a `rev-parse HEAD`). Each entry is given back
    in the v1 line form (`XY path`, `?? path`) the dirty readers print and coord.porcelain_work reads."""
    out = git.run("--no-optional-locks", "status", "--porcelain=v2", "--branch", "--no-renames", "-z", cwd=wt,
                  check=False).stdout
    branch = head = ""
    lines = []
    for e in out.split(chr(0)):
        if e.startswith("# branch.head "):
            branch = "" if e.endswith("(detached)") else e[len("# branch.head "):]
        elif e.startswith("# branch.oid "):
            head = "" if e.endswith("(initial)") else e[len("# branch.oid "):]
        elif e.startswith("1 "):
            f = e.split(" ", 8)
            lines.append(f"{f[1].replace('.', ' ')} {f[8]}")
        elif e.startswith("u "):
            f = e.split(" ", 10)
            lines.append(f"{f[1]} {f[10]}")
        elif e.startswith("? "):
            lines.append(f"?? {e[2:]}")
    return WorktreeState(branch, head, coord.porcelain_work(lines))


def dirty_paths(wt: pathlib.Path) -> list[str]:
    """The worktree's uncommitted paths that are work (worktree_state)."""
    return worktree_state(wt).dirty


def record_blocked(branch: str, wt: pathlib.Path, line: str, say: Say,
                   reports_dir: pathlib.Path | None = None) -> None:
    """Append `line` to the branch's newest fix-lane report (reports.newest_report, the survey's reader), so the
    finisher and the next survey see why the landing stopped. A branch with no report is said so; nothing is invented."""
    from reports import newest_report, report_index  # noqa: PLC0415  (THE fleet-report reader, the survey's index)
    import coord  # noqa: PLC0415
    rdir = reports_dir or coord.reports_dir()
    rep = newest_report(report_index(rdir, lambda n: False), branch, str(wt))
    if rep is None:
        say(f"enqueue: no fix-lane report under {rdir} names {branch}; recorded nowhere but here: {line}")
        return
    with detached.open_shared_text(rdir / rep.name) as f:
        f.write(f"\n{line}\n")
    say(f"enqueue: recorded in {rep.name}: {line}")


def review_gate(branch: str, wt: pathlib.Path, base: str, reports_dir: pathlib.Path | None = None) -> str | None:
    """THE REVIEW BEFORE THE LANDING (MANDATORY-PRACTICES I10, L9; kb/Work PB3027; DESIGN-test-build-ci.md section
    3.17.2 step 2): None when the branch may land, else why not. Its newest fix-lane report (reports.newest_report,
    the survey's reader) must carry `**Review:** CLEAN <reviewer> <head>` naming a commit of the branch, and every commit of the branch after
    that head must be main's or mechanical (`prune_worktrees.unreviewed_since`, the one coverage rule the survey's
    WAITING TO LAND reads too): a finisher's fix, a hand-resolved conflict, any later commit is unreviewed work, and the
    new tip is reviewed before it lands."""
    import prune_worktrees  # noqa: PLC0415  (scripts/: the review's coverage rule, unreviewed_since)
    from reports import newest_report, report_index  # noqa: PLC0415  (THE fleet-report reader, the survey's index)
    import coord  # noqa: PLC0415
    rdir = reports_dir or coord.reports_dir()
    rep = newest_report(report_index(rdir, lambda n: False), branch, str(wt))
    if rep is None:
        return (f"no fix-lane report under {rdir} names {branch}, so no review stamp does (a lane I10 does not review "
                f"names itself: --lane {'|'.join(UNREVIEWED_LANES)})")
    rv = rep.review
    if rv is None or rv.verdict != "CLEAN":
        return (f"{rep.name} carries {'a FINDINGS' if rv else 'no'} review stamp: a cobol-reviewer reviews the branch "
                "(and a finisher answers its findings) before it lands")
    extra = prune_worktrees.unreviewed_since(rv.sha, git.run("rev-parse", "HEAD", cwd=wt,
                                                             check=False).stdout.strip(), repo=wt, base=base)
    if extra is None:
        return f"{rep.name}'s CLEAN stamp names {rv.sha}, which is not a commit of {branch}"
    if extra:
        return (f"{len(extra)} commit(s) after the CLEAN review at {rv.sha[:12]} (newest {extra[0][:12]}) are neither "
                "main's nor a clean merge of it nor register-only (DEVLOG and kb/Work notes): the new tip is "
                "reviewed before it lands")
    return None


#: The most GitHub takes as a pull request's body: `gh pr create` is refused past it ("Body is too long (maximum is
#: 65536 characters)"), counted here by `body_size`.
BODY_LIMIT = 65536


def body_size(text: str) -> int:
    """No fewer than GitHub can count of `text`: its UTF-8 bytes, each line end as two (a body posted with CRLF line
    ends), which is never under its characters or its UTF-16 units."""
    return len(text.encode("utf-8")) + text.count("\n")


def bounded_body(entry: str, entry_path: str, branch: str, commits: str, closing: str = "",
                 limit: int = BODY_LIMIT) -> str:
    """The pull request's body within GitHub's limit (`body_size`). The entry, the branch, the commit list and the
    landing's `closing` lines when they fit. Else the commit list is its count: the pull request's own page lists the
    commits. Else the entry too is cut, after the last whole paragraph that fits, and a line names the file that holds
    all of it, which the pull request adds. The branch and the closing lines are in every shape. A landing whose entry
    is longer than the limit is queued like any other, never refused at `gh pr create`."""
    listed = f"\n\nBranch: `{branch}`\n\nCommits:\n{commits}\n{closing}"
    if body_size(entry + listed) <= limit:
        return entry + listed
    counted = (f"\n\nBranch: `{branch}`\n\nCommits: {len(commits.splitlines())}, listed on the pull request's own page.\n"
               f"{closing}")
    if body_size(entry + counted) <= limit:
        return entry + counted
    more = f"\n\nThe entry continues in `{entry_path}`, which this pull request adds."
    room = limit - body_size(more + counted)
    kept: list[str] = []
    used = 0
    for paragraph in entry.split("\n\n"):
        need = body_size(paragraph) + (body_size("\n\n") if kept else 0)
        if used + need > room:
            break
        kept.append(paragraph)
        used += need
    return "\n\n".join(kept) + more + counted


def pull_request_text(wt: pathlib.Path, base: str, branch: str, closing: str = "") -> tuple[str, str]:
    """(title, body) of the branch's pull request: the title of the ONE DEVLOG entry the landing adds — the landing
    rule's own definition, `devlog.landing_entries` (kb/Work PB3023 a file-name test read the migrating
    landing, which adds the whole history as files, as ~1,940 entries) — and as the body that entry, the branch's
    commit list and the landing's `closing` lines, within GitHub's limit (`bounded_body`). ("", "") when the landing
    adds no single entry or the range cannot be read."""
    try:
        files, new = devlog.landing_entries(wt, base, "HEAD")
    except devlog.RangeError:
        return "", ""
    if len(new) != 1:
        return "", ""
    header, _, body = files[new[0]].partition("\n")
    m = re.match(r"^## Entry (\d+) \S+ \S+ \S+ \S+ \S+ (.+)$", header)
    title = f"DEVLOG {m.group(1)}: {m.group(2).strip()}" if m else header.lstrip("# ").strip()
    commits = git.run("log", "--no-merges", "--format=- %h %s", f"{base}..HEAD", cwd=wt, check=False).stdout.strip()
    return title, bounded_body(body.strip(), f"{devlog.DIR}/{new[0]}", branch, commits, closing)


#: What `open_predecessors` asks GitHub for: each open pull request's CURRENT head and the files it changes (GitHub lists
#: the first FILES_LISTED of them, so a longer list may be cut off).
PR_LIST_FIELDS = "number,headRefName,headRefOid,files"
FILES_LISTED = 100


def open_pull_requests(branch: str, *, gh: Gh) -> tuple[list[tuple[int, str, set[str]]], str]:
    """THE ONE LISTING of the open pull requests into main (`open_predecessors`): ((number, current
    head, the files GitHub lists for that head) of each one but `branch`'s own, "") or ([], why GitHub could not be
    read). A list of FILES_LISTED files or more may have been cut off."""
    try:
        rc, out, err = gh(["pr", "list", "--base", "main", "--state", "open", "--limit", "200", "--json", PR_LIST_FIELDS])
    except ruleset.Unobserved as exc:
        return [], f"GitHub gave no answer ({exc})"
    if rc != 0:
        return [], f"gh could not list the open pull requests (exit {rc}): {(out + err).strip()}"
    try:
        return [(int(pr["number"]), str(pr["headRefOid"]), {str(f["path"]) for f in pr.get("files") or []})
                for pr in json.loads(out or "[]") if pr.get("headRefName") != branch], ""
    except (ValueError, KeyError, TypeError, AttributeError) as exc:
        return [], f"the open pull request list is not the JSON asked for ({exc})"


def open_predecessors(wt: pathlib.Path, base: str, branch: str, *, gh: Gh) -> tuple[dict[int, list[str]], str]:
    """THE ONE READER of "which still-open pull requests own a DEVLOG entry this branch carries": (the
    open pull requests into main that add a stamped DEVLOG entry the branch carries and `base` does not have yet, each
    mapped to those entries, "" | why GitHub or the range could not be read). A pull request owns an entry when its
    CURRENT head adds it (its `files`), or adds a stamped entry of the title of a PENDING entry the branch carries beside
    its own (the predecessor's, not yet stamped here; the names it maps are `pending-<slug>.md`), or, for
    a file list GitHub cut off, when the branch CONTAINS its head: the head
    moves after the branch merged it (a bounce re-landed with newer main, a catch-up merge) and the entry stays its own
. The branch's own pull request (a bounce's, reused by `queue`) is none of its predecessors. `land`
    asks it to tell a wait from a stop; the landing lane's `predecessor_free` asks it to know when the wait is over."""
    listed, problem = open_pull_requests(branch, gh=gh)
    if problem:
        return {}, problem
    try:
        carried = devlog.landing_entries(wt, base, "HEAD")[1]   # the entries main does not have yet
    except devlog.RangeError as exc:
        return {}, f"the landing's DEVLOG entries could not be read ({exc})"
    # THE PENDING ARM: a branch that carries MORE THAN ONE pending entry carries a predecessor's, which
    # the predecessor's own landing stamps on the predecessor's branch, so the pull request holds the STAMPED entry of the
    # same title (the stamp's file name is `NNNN-<slug of the title>.md`). That pull request owns the pending entry.
    titles = devlog.pending_titles(wt)
    pending = {devlog.slugify(t): n for n, t in titles.items()} if len(titles) > 1 else {}
    found: dict[int, list[str]] = {}
    for number, oid, paths in listed:
        stamped_slugs = {m.group("slug") for p in paths if (m := devlog.ENTRY_NAME.match(p.rsplit("/", 1)[-1]))
                         and p.startswith(f"{devlog.DIR}/")}
        if owned := [n for n in carried if f"{devlog.DIR}/{n}" in paths] + [n for s, n in pending.items() if s in stamped_slugs]:
            found[number] = owned
        elif len(paths) >= FILES_LISTED and git.run("merge-base", "--is-ancestor", oid, "HEAD", cwd=wt,
                                                    check=False).returncode == 0 \
                and git.run("merge-base", "--is-ancestor", oid, base, cwd=wt, check=False).returncode != 0:
            try:   # a file list cut off: the entries the contained head adds, read from the head itself
                if owned := [n for n in devlog.landing_entries(wt, base, oid)[1] if n in carried]:
                    found[number] = owned
            except devlog.RangeError as exc:
                return {}, f"pull request #{number}'s DEVLOG entries could not be read ({exc})"
    return found, ""


def awaited_predecessors(wt: pathlib.Path, base: str, branch: str, *, gh: Gh) -> tuple[list[int], str]:
    """The open pull requests `land` waits for when the branch adds no single stamped entry: (their
    numbers, "") when the landing's new entries, less those the open predecessors own (`open_predecessors`), leave
    EXACTLY ONE — the branch's own, which main will then add alone —; ([], "") when waiting would not help (no such
    pull request, or a residue other than one: a real NO ENTRY); ([], why) when GitHub or the range was unreadable."""
    queued, problem = open_predecessors(wt, base, branch, gh=gh)
    if problem or not queued:
        return [], problem
    try:
        new = devlog.landing_entries(wt, base, "HEAD")[1]
    except devlog.RangeError as exc:
        return [], f"the landing's DEVLOG entries could not be read ({exc})"
    owned = {name for names in queued.values() for name in names}
    return (sorted(queued), "") if len([n for n in new if n not in owned]) == 1 else ([], "")


def fetch_main(wt: pathlib.Path) -> str | None:
    """Fetch origin's main into refs/remotes/origin/main: None, or why it failed (a usage/state stop, never a pass)."""
    f = git.run("fetch", "--quiet", "origin", "+refs/heads/main:refs/remotes/origin/main", cwd=wt, check=False)
    return None if f.returncode == 0 else f"git fetch origin main failed: {f.stderr.strip()}"


def merge_main(wt: pathlib.Path, branch: str, base: str) -> git_merge.Merged:
    """MERGE the fetched main into the branch when the branch does not already contain it (steps 2 and 4), with plain git
    (git_merge.merge, kb/Work PB5110). `clean` when the branch now contains main; else the conflicted files, or why git
    refused, with the merge aborted and the branch unchanged."""
    if git.run("merge-base", "--is-ancestor", base, "HEAD", cwd=wt, check=False).returncode == 0:
        return git_merge.Merged()
    return git_merge.merge(wt, base, f"Merge origin/main into {branch} (enqueue.py)")


def one_line(text: str, limit: int) -> str:
    """`text` on one line of at most `limit` characters (a report line and a verdict line are one line each)."""
    flat = " ".join(text.split())
    return flat if len(flat) <= limit else flat[:limit - 1] + "…"


#: What a finisher does about an UNTESTED tip (the BLOCKED line's remedy): gate the tip, or, when its record
#: was written by a gate older than this lander, merge main in first and gate the merged head.
REMEDY_GATE_TIP = "A finisher runs `pwsh scripts/build-local.ps1 -Priority BelowNormal` on the tip"
REMEDY_OLD_GATE = ("The branch's own gate driver is older than this lander's reading, so gating the tip again writes the "
                   "same record: a finisher merges origin/main into the branch first (`git merge "
                   "origin/main`), then runs `pwsh scripts/build-local.ps1 -Priority BelowNormal` on the merged head")
#: What is done about a tip no Linux run covers (`linux_tested`): the run, at the committed tip; when the record is of
#: a RED run at this tip, its red first.
REMEDY_LINUX = (f"Run `{linux_gate_record.COMMAND}` in the worktree at the committed tip, to its verdict, and land the "
                "tip again: the run writes the record, and no new commit is needed. The landing lane's own landing "
                "makes this run first; a landing by hand runs it by hand")
REMEDY_LINUX_RED = ("The run is RED: a finisher fixes it at its root from the legs' logs in the worktree's "
                    f"`{linux_gate_record.LINUX_GATE_RESULTS.as_posix()}/`, commits and gates the new tip, and the "
                    f"landing lane's landing runs `{linux_gate_record.COMMAND}` at it")


class Tested(NamedTuple):
    """Whether a branch's tip has a recorded local gate (`tested_locally`), and what to say about it. EVIDENCE ONLY: a gate
    that runs now is the gate lock's question, asked before the record is read (`gate_busy`)."""
    ok: bool
    text: str
    gated: str = ""   # the head the covering run measured; "" = the tip itself (a planted record in the self-test)
    stale: bool = False  # the newest GREEN run was written by a gate older than this lander (`gate_runs.predates_landing`)
    run: pathlib.Path | None = None   # the covering run's directory (the landing lane reads its cases)
    red: bool = False    # `linux_tested`: the worktree's Linux run AT this tip ended RED (it is not made again there)


def gate_busy(wt: pathlib.Path) -> str:
    """THE GATE LOCK, THE ONE QUESTION A LANDING ASKS BEFORE IT WRITES A WORKTREE (module doc,
    step 3): "" when no gate of the worktree runs, else what runs, for the GATE BUSY line. A gate runs while it holds the
    worktree's gate lock (`gate_runs.live_gate`, an OS lock freed when its holder dies, never a process id), and a gate
    is coming when one of its runs has no verdict file and is STARTING (`gate_runs.gate_phase`, spawned moments ago,
    its child alive, the lock not yet taken). The answer never depends on which records exist: an older GREEN record that
    covers the tip does not make a running gate's worktree free to write."""
    import gate_host  # noqa: PLC0415  (scripts/: the gate's host owns the lock's path, its run store the runs' phases)
    import gate_runs  # noqa: PLC0415
    live = gate_runs.live_gate(gate_host.Host(wt).lock_path())
    if live is not None:
        return f"{live.what} of this worktree is running"
    starting = [run for run in gate_runs.run_dirs(wt / gate_runs.RUN_ROOT)
                if gate_runs.read_record(run) is None and gate_runs.gate_phase(run, None) == gate_runs.STARTING]
    return f"the gate run {starting[-1].name} of this worktree is starting" if starting else ""


def tested_locally(wt: pathlib.Path, head: str, base: str = git_batch.BASE) -> Tested:
    """THE EVIDENCE A LANDING READS INSTEAD OF A GATE (kb/Work PB3612; module doc, step 3): the worktree's gate
    runs (`TestResults/build-local/*/verdict.json`, newest first, written by gate.py) must hold one that
      * read GREEN, by the gate driver's one reader, with exit 0;
      * measured the COMMITTED head's own tree (`tree` equals `head_tree`: an implementer who gated with uncommitted
        edits tested something no commit carries);
      * has a head that COVERS `head`: it IS `head`, or every later commit is main's, a clean merge of main or
        register-only (DEVLOG and kb/Work notes; `prune_worktrees.unreviewed_since`, the one coverage rule the review gate reads too).
    `base` is what "main's" means, the base the coverage rule reads: origin/main (`git_batch.BASE`, the rule's own
    default), so a reader that holds only a branch's tip (the rule of evidence, `prune_worktrees.green_at_tip`; the
    lane's close, `jobs.RealClose.gate`) passes none. A caller passes another only for a branch built on another commit
    of main, which it names (a train's base). Never the tip itself: no commit of a tip lies beyond the tip, so every
    GREEN record of an ancestor would cover it.
    The newest run is not special: a REUSED answer is a run too, and a later RED does not unrecord an earlier GREEN of
    the same head. A run with no verdict file is no record (`gate_busy`, asked first, has told a gate still running or
    starting from one that died). The gate has no Linux half to require: CI's merge group runs the whole Linux
    population. The Linux run a change that touches a script owes is a record of its own (`linux_tested`)."""
    import gate_verdict  # noqa: PLC0415  (scripts/: the gate's run store owns the record, its verdict module the vocabulary)
    import gate_runs  # noqa: PLC0415
    import prune_worktrees  # noqa: PLC0415  (scripts/: it imports coord and the report reader back)
    root = wt / gate_runs.RUN_ROOT
    runs = gate_runs.run_dirs(root)[::-1]
    if not runs:
        return Tested(False, f"{root} holds no gate run: nobody gated this worktree (`pwsh scripts/build-local.ps1`)")
    why: list[str] = []
    newest_green_is_old: bool | None = None   # decided by the newest run that READ GREEN: the only one a remedy is about
    for run in runs:
        rec = gate_runs.read_record(run)
        if rec is None:
            why.append(f"{run.name}: no verdict file (its gate died without one)")
            continue
        tree, head_tree = rec.get("tree"), rec.get("head_tree")
        gated = rec.get("head")
        reads_green = gate_verdict.read_verdict(str(rec.get("verdict", ""))) == gate_verdict.GREEN_READING
        old = gate_runs.predates_landing(rec) if reads_green else None
        if reads_green and newest_green_is_old is None:
            newest_green_is_old = old is not None
        if not reads_green or (old is None and rec.get("exit_code") != 0):
            problem = f"it read {str(rec.get('verdict', '?'))[:40]}"
        elif old:
            # A record the branch's own (older) driver wrote lacks the fields below; that is its age, not a dirty tree, and
            # gating the tip again with that driver writes the same record.
            problem = old
        elif not head_tree or tree != head_tree:
            problem = "it measured a working tree that was not the committed head's (uncommitted changes)"
        elif not gated:
            problem = "it records no head"
        elif gated != head and prune_worktrees.unreviewed_since(gated, head, repo=wt, base=base) != []:
            problem = (f"it gated {gated[:12]}, and the commits since are not all main's, a clean merge of main or "
                       "register-only (DEVLOG and kb/Work notes)")
        else:
            return Tested(True, f"{head[:12]} is covered by the GREEN local gate run {run.name} at {gated[:12]}", str(gated),
                          run=run)
        why.append(f"{run.name}: {problem}")
    return Tested(False, f"no gate run in {root} covers {head[:12]} GREEN — " + "; ".join(why[:3]),
                  stale=bool(newest_green_is_old))


def linux_tested(wt: pathlib.Path, head: str, base: str = git_batch.BASE) -> Tested | None:
    """THE LINUX EVIDENCE OF A CHANGE THAT TOUCHES A SCRIPT (DESIGN-test-build-ci.md section 3.15; module doc, step 3):
    None when the change `head` makes against its merge base with `base` touches no path under `scripts/`
    (linux_gate_record.SCRIPTS): such a change owes no Linux run. Else whether the worktree's Linux run record
    (linux_gate_record.read: the newest run of the tool there) is proof of it: the run read GREEN with every leg a
    landing asks for GREEN (`Record.problem`), at a head that COVERS `head` by the gate record's own rule
    (`tested_locally`: it IS `head`, or every later commit is main's, a clean merge of main or register-only).
    A BRANCH THAT NEVER CARRIED THE RECORD'S WRITER (linux_gate_record.WRITER is neither in `head` nor in the merge
    base) owes none either, and the answer says so: its own tool can leave no record, and it is held to the rule from
    its first merge of main. A change whose paths cannot be read is held to the record: the refusal stands on a failed
    read. EVIDENCE ONLY: the landing starts no run. `red`: the record is of a run AT `head` that ended RED, a
    finisher's, and the same run of the same commit is never made again."""
    import lane_classification  # noqa: PLC0415  (scripts/: the one reader of a change's paths)
    import prune_worktrees  # noqa: PLC0415  (scripts/: the one coverage rule)
    mb = git.run("merge-base", base, head, cwd=wt, check=False)
    fork = mb.stdout.strip()
    try:
        if mb.returncode != 0 or not fork:
            raise OSError(mb.stderr.strip() or f"no merge base of {base} and {head[:12]}")
        touched = [p for p in lane_classification.changed(wt, fork, head) if p.startswith(linux_gate_record.SCRIPTS)]
    except (OSError, subprocess.SubprocessError) as e:
        what = (f"whether the change touches {linux_gate_record.SCRIPTS} could not be read "
                f"({one_line(str(e), 160)}), so it is held to the record")
    else:
        if not touched:
            return None
        if not any(git.run("cat-file", "-e", f"{rev}:{linux_gate_record.WRITER}", cwd=wt,
                           check=False).returncode == 0 for rev in (head, fork)):
            return Tested(True, f"{head[:12]} was cut before the Linux tool wrote a record (neither it nor its merge base "
                                f"{fork[:12]} carries {linux_gate_record.WRITER}), so no Linux run is asked of it")
        what = (f"the change touches {len(touched)} path(s) under {linux_gate_record.SCRIPTS} ({touched[0]}"
                + (", …)" if len(touched) > 1 else ")"))
    try:
        rec = linux_gate_record.read(wt)
    except linux_gate_record.Unreadable as e:
        return Tested(False, f"{what}, and {e}")
    if rec is None:
        return Tested(False, f"{what}, and no Linux run of the worktree ended with a verdict of its legs "
                             f"({linux_gate_record.record_path(wt)} is absent)")
    if why := rec.problem():
        return Tested(False, f"{what}, and its Linux run at {rec.head[:12]} is no proof: {why}",
                      red=rec.red and rec.head == head)
    if rec.head != head and prune_worktrees.unreviewed_since(rec.head, head, repo=wt, base=base) != []:
        return Tested(False, f"{what}, and its Linux run tested {rec.head[:12]}: the commits since are not all main's, "
                             "a clean merge of main or register-only (DEVLOG and kb/Work notes)")
    return Tested(True, f"{head[:12]} is covered by the GREEN Linux run at {rec.head[:12]} ({what})", rec.head)


def land(repo: pathlib.Path, branch: str, worktree: pathlib.Path | None, *, gh: Gh,
         state: Callable[[], tuple[str, str]], checks: Callable[[pathlib.Path, str, str], int],
         stamp: Callable[[pathlib.Path, str], int] | None = None,
         blocked: Callable[[str, pathlib.Path, str], None] | None = None,
         review: Callable[[str, pathlib.Path, str], str | None] = review_gate,
         busy: Callable[[pathlib.Path], str] = gate_busy,
         tested: Callable[[pathlib.Path, str, str], Tested] = tested_locally,
         linux: Callable[[pathlib.Path, str, str], Tested | None] = linux_tested,
         merge: Callable[[pathlib.Path, str, str], git_merge.Merged] = merge_main,
         measure: Callable[[pathlib.Path, str, int, dict | None], None] | None = None,
         lane: str | None = None, dry_run: bool = False, fix_first: str | None = None, say: Say = print,
         solo: str | None = None,
         waiting: Callable[[str, pathlib.Path], tuple[list[str], bool]] | None = None,
         inert: Callable[[pathlib.Path, str, str], bool] | None = None,
         retried: Callable[[str], bool] | None = None, lease: str | None = None,
         settle: Callable[[pathlib.Path], object] | None = None) -> int:
    """THE landing step (module doc); the collaborators are parameters so the self-test drives every exit arm.
    `lease`: the id of the worktree lease the landing runs under (`--lease`; else WISEOWL_COBOL_LEASE), which its own
    lease nests over (worktree_lease.hold). `settle(worktree)` runs the settlers after a merge of main git completed
    clean (settle.run): their one mechanical commit rides the landing.
    `waiting(branch, worktree)` is the READY branches waiting for a train that `branch` does not contain, and whether
    `branch` is itself a train (`train.waiting_for`); `solo` is the owner's stated exemption of a solo landing (step 0b);
    `inert(worktree, base, head)` whether the branch's change is inert, which lands alone (`train.inert_change`),
    and `retried(branch)` whether the landing lane retries an exit 18 (`train.lane_retries`).
    `measure(worktree, branch, pr, fix_first)` writes the queued pull request's landing record (kb/Work PB3028; `queue`
    step 5). `fix_first`: the stated cause of a FIX FIRST landing (kb/Work PB5483), checked before anything is touched;
    every other guard and step is the same, and only the queueing jumps.
    `busy(worktree)` is the gate lock, asked before every write of the worktree (`gate_busy`).
    `tested(worktree, head, base)` is the evidence a landing reads instead of a gate (`tested_locally`), and
    `linux(worktree, head, base)` the Linux run a change that touches a script owes (`linux_tested`; None: it owes none).
    `merge(worktree, branch, base)` brings main in (`merge_main`, steps 2 and 4): what it answers (a conflict, or a clean
    merge that could not be completed) decides the exit, so the self-test plants each."""
    import gate_verdict  # noqa: PLC0415  (scripts/: the gate's one NOT RUN classification)

    land_lock: list[capacity.ExclusiveLock | worktree_lease.Held] = []   # the land lock and the lease once taken;
    # every outcome releases them, the lease first

    def end(rc: int, outcome: str) -> int:
        for held in reversed(land_lock):
            held.release()
        land_lock.clear()
        say(verdict_line.render(outcome, branch))
        return rc

    def conflicted(files: list[str], when: str) -> int:
        blocked(branch, wt, f"BLOCKED: enqueue — bringing origin/main in {when} conflicted in {', '.join(files)} "
                            f"(kb/Work PB3023, PB3103): a finisher merges origin/main, resolves and re-gates; the new tip is "
                            f"reviewed, then the landing lane lands it")
        return end(EXIT_CONFLICT, verdict_line.conflict_outcome(files))   # the one writer; the lane reads it back

    def incomplete(failure: abi_pin.Failure, when: str) -> int:
        """A clean merge of main that could not be completed: never a CONFLICT, which a finisher resolves
        in files that are not there. The class is the one classification of a cause (gate_verdict.NOT_RUN_CAUSES, read
        here, never re-derived). ENVIRONMENT (a build output another process holds, a full disk, git's refusal): exit 2,
        no report line, the lane retries it once and a second at this head is the operator's. BRANCH (the merged tree's own
        ABI pin, build or measuring test): it blocks like a red gate, exit 5, a finisher's."""
        cause = gate_verdict.NOT_RUN_CAUSES[failure.cause]
        if cause.carried == gate_verdict.ENVIRONMENT:
            return end(2, f"MERGE NOT COMPLETED ({when}) — bringing origin/main in was clean, but it could not be completed "
                          f"for a cause outside the merged tree ([{cause.tag}]: no finisher fixes it): "
                          f"{one_line(failure.why, 300)}")
        blocked(branch, wt, f"BLOCKED: enqueue — bringing origin/main in {when} was clean, but it could not be completed "
                            f"because of the merged tree itself ([{cause.tag}]: {cause.what}; kb/Work PB3673): "
                            f"{one_line(failure.why, 600)}. A finisher runs `git merge origin/main` (the merge stays "
                            f"in progress), removes the cause the line names, commits and re-gates")
        return end(EXIT_MERGE_INCOMPLETE, f"MERGE NOT COMPLETED, BRANCH-CARRIED ({when}) — [{cause.tag}]: {one_line(failure.why, 300)}")

    def stopped(merged: git_merge.Merged, when: str) -> int:
        """The landing's end for a merge of main that did not come out clean: its conflicts, or why it was not completed."""
        return incomplete(merged.incomplete, when) if merged.incomplete else conflicted(list(merged.conflicts), when)
    blocked = blocked or (lambda b, w, line: record_blocked(b, w, line, say))
    wt = worktree or worktree_of(repo, branch)

    def settled(before: str) -> None:
        """After a merge of main git completed clean and moved the head, the settlers (DESIGN-landing-pipeline.md section 5.3): what the merged
        tree alone determines is recomputed and committed; a settler that cannot run leaves the tree as merged, which
        the merge queue's gate judges."""
        if git.run("rev-parse", "HEAD", cwd=wt, check=False).stdout.strip() == before:
            return
        try:
            (settle or (lambda w: settlers.run(w, say=say)))(wt)
        except settlers.SettleError as e:
            say(f"enqueue: settle: not settled ({e})")
    if branch == "main":
        return end(2, "REFUSED — main is not a branch to land")
    if wt is None or not wt.is_dir():
        return end(2, f"REFUSED — no worktree has {branch} checked out (pass --worktree)")
    # A FIX FIRST landing states the red it removes (kb/Work PB5483), refused before the lock, the merge or the stamp.
    first: FixFirst | None = None
    if fix_first is not None:
        first, why = fix_first_cause(fix_first, wt)
        if first is None:
            return end(2, f"REFUSED — {why}: nothing ran")
    # 0. THE LAND LOCK, before the first read of the worktree: a second run on the branch would find the
    # first one's merge half done ("dirty") and race it on the stamp, the push and the gates. It is its own outcome, exit
    # 13: nothing ran, nothing is red, so no report line and no finisher; the landing lane retries it once the lock is
    # free. A dry run changes nothing and takes none.
    if not dry_run:
        try:
            lock_file = land_lock_path(wt)
            lock = capacity.ExclusiveLock.try_take(
                lock_file, f"enqueue.py land {branch} (pid {os.getpid()}, started "
                           f"{dt.datetime.now().isoformat(timespec='seconds')})")
        except (OSError, subprocess.SubprocessError) as e:
            return end(2, f"REFUSED — the land lock of {wt} could not be taken ({e}): nothing ran")
        if lock is None:
            holder = capacity.ExclusiveLock.holder(lock_file) or "its holder wrote no label"
            return end(EXIT_LAND_BUSY, f"REFUSED — another land of {branch} runs ({holder}): nothing ran and nothing is "
                                       "red; landed again once its lock is free")
        land_lock.append(lock)
        # 0a. THE WORKTREE LEASE (DESIGN-landing-pipeline.md section 9.1): the landing holds it while it merges, stamps and pushes, so no other
        # agent's commit races its merge (the commit guard refuses one) and no starter takes the worktree under it. Its
        # own merge and stamp commits present it (worktree_lease.Held sets WISEOWL_COBOL_LEASE). Another holder's live
        # lease is exit 13 like the land lock: nothing ran and nothing is red.
        try:
            leased = worktree_lease.hold(wt, "land", f"enqueue.py land {branch} (pid {os.getpid()})", "a landing",
                                         present=lease)
        except worktree_lease.LeaseHeld as e:
            return end(EXIT_LAND_BUSY, f"REFUSED — the worktree is leased to another holder ({e}): nothing ran and "
                                       "nothing is red; landed again once it ends")
        if leased is not None:
            land_lock.append(leased)
    here = worktree_state(wt)
    if here is None or here.branch != branch:
        return end(2, f"REFUSED — no worktree has {branch} checked out (pass --worktree)")
    # An interrupted stamp (the entry written, the pending file gone, nothing committed) is dirty on purpose: step 4's
    # stamp completes it (devlog.half_stamp_paths), so its paths are no refusal.
    interrupted = devlog.half_stamp_paths(wt) if here.dirty else set()
    if dirty := [d for d in here.dirty if d[3:].strip() not in interrupted]:
        return end(2, f"REFUSED — the worktree {wt} has {len(dirty)} uncommitted path(s) ({dirty[0].strip()}): commit "
                      "or remove them; a landing carries only commits")
    if failed := fetch_main(wt):
        return end(2, f"REFUSED — {failed}")
    base = "refs/remotes/origin/main"
    # THE ONE RULE OF NOTHING TO LAND (subject.nothing_to_land): a tip on main (the queue already merged its pull request,
    # so the merge commit has it as a parent), or one whose merge into main changes nothing but DEVLOG entries main
    # carries (its work reached main through another branch), has nothing to merge, gate, stamp or queue, and would
    # fall through to exit 6 NO ENTRY, which the lane reads as a stop.
    if (nothing := subject.nothing_to_land(here.head, wt, main=base)) is not None:
        return end(0, f"NOTHING TO LAND — {nothing or 'merging the branch into origin/main changes nothing'}")
    # 0b. NO SOLO LANDING WHILE A TRAIN WAITS (kb/Work PB6357 item 3): refused before anything is merged or queued
    ready, is_train = (waiting or train.waiting_for)(branch, wt)
    refusable = bool(ready) and not (is_train or solo or lane or first)   # the inert and retry reads only when they decide
    if why := train.solo_refusal(branch, ready, is_train, solo, bool(lane or first),
                                 inert=refusable and (inert or train.inert_change)(wt, base, here.head),
                                 retried=not refusable or (retried or train.lane_retries)(branch)):
        return end(EXIT_TRAIN_WAITING, f"REFUSED — {why}")   # a wait, no report line: it clears once no READY branch waits
    # 1. THE QUEUE GUARD, before anything is merged: the queue is the only way onto main (module doc).
    st, detail = state()
    if st != ruleset.ACTIVE:
        return end(EXIT_QUEUE_NOT_ACTIVE, f"QUEUE NOT ACTIVE (ruleset: {st} — {detail}) — nothing merged; "
                                          "re-run once `python scripts/orchestrator/ruleset.py check` reports ACTIVE")
    # 1b. The branch review (MANDATORY-PRACTICES I10): only a tip its CLEAN stamp covers lands.
    if lane:
        say(f"enqueue: the {lane} lane, which MANDATORY-PRACTICES I10 does not review; no review stamp read")
    elif why := review(branch, wt, base):
        blocked(branch, wt, f"BLOCKED: enqueue — not reviewed at its tip (kb/Work PB3027, MANDATORY-PRACTICES I10): {why}")
        return end(EXIT_UNREVIEWED, f"UNREVIEWED — {why}")

    def gate_running() -> int | None:
        """THE GATE LOCK(module doc, step 3): None when no gate of the worktree runs, else the landing's
        end, exit 12 GATE BUSY: nothing written, nothing red, no report line, and the lane lands this head again once the
        gate lock is free (land_lane.gate_lock_free). Asked before every write of the worktree, whatever record exists."""
        if not (running := busy(wt)):
            return None
        head = git.run("rev-parse", "HEAD", cwd=wt, check=False).stdout.strip()
        return end(EXIT_GATE_BUSY, f"GATE BUSY — {running} on {head[:12]}: nothing written and nothing is red; landed "
                                   "again once the gate ends")
    # 1c. The gate lock, then the evidence the branch was tested locally, once, at its tip (kb/Work PB3612): a
    # landing reads the record and gates nothing.
    if (rc := gate_running()) is not None:
        return rc
    proof = tested(wt, here.head, base)
    if not proof.ok:
        # The remedy follows the cause: a tip whose newest GREEN record was written by a gate older than
        # this lander is gated again by that same older driver to the same record, so it merges main in FIRST (bringing
        # the driver that writes the record this lander reads) and gates the merged head. A lane I10 does not review
        # gates its own tip like any branch: it writes no report to send a finisher by, so the line says so.
        remedy = (REMEDY_OLD_GATE if proof.stale else REMEDY_GATE_TIP)
        blocked(branch, wt, f"BLOCKED: enqueue — no local gate is recorded GREEN at this tip (kb/Work PB3612, owner "
                            f"2026-10-23: a branch is gated locally once, at its head, by its implementer): {proof.text}. "
                            + (f"The {lane} lane gates its own tip (`pwsh scripts/build-local.ps1 -Priority BelowNormal`) "
                               "and lands it again" if lane else
                               f"{remedy} (a reviewed, unchanged tip needs no second review) and the lane lands it"))
        return end(EXIT_UNTESTED, f"UNTESTED — {proof.text}")
    say(f"enqueue: {proof.text}; the merge with main is the merge queue's to test (the landing gates nothing, kb/Work "
        "PB4331)")
    # 1d. The Linux run of a change that touches a script: its record, read as the gate's is. The landing starts no run.
    on_linux = linux(wt, here.head, base)
    if on_linux is not None and not on_linux.ok:
        blocked(branch, wt, "BLOCKED: enqueue — no Linux run is recorded GREEN at this tip, and a change that touches "
                            f"{linux_gate_record.SCRIPTS} lands only with one (DESIGN-test-build-ci.md section 3.15): "
                            f"{on_linux.text}. {REMEDY_LINUX_RED if on_linux.red else REMEDY_LINUX}")
        return end(EXIT_UNTESTED, f"UNTESTED ON LINUX — {on_linux.text}")
    if on_linux is not None:
        say(f"enqueue: {on_linux.text}")
    # 2. Main in, by merge.
    if dry_run:
        behind = git.run("merge-base", "--is-ancestor", base, "HEAD", cwd=wt, check=False).returncode != 0
        return end(0, f"DRY RUN — would {'merge origin/main into ' + branch + ', ' if behind else ''}stamp and queue it")
    before = git.run("rev-parse", "HEAD", cwd=wt, check=False).stdout.strip()
    if not (merged := merge(wt, branch, base)).clean:
        return stopped(merged, "before the queue")
    settled(before)
    # 4. Main again (it moves while a branch waits), the DEVLOG stamp, the queue. Another open pull request that
    # changes the same file never holds the branch: git merges the two, and a merge group that
    # does conflict bounces, and is fixed then.
    for attempt in range(1, CATCH_UP + 1):
        if failed := fetch_main(wt):
            return end(2, f"NOT QUEUED — {failed}")
        if (rc := gate_running()) is not None:   # the catch-up merge and the stamp write the worktree too
            return rc
        before = git.run("rev-parse", "HEAD", cwd=wt, check=False).stdout.strip()
        if not (merged := merge(wt, branch, base)).clean:
            return stopped(merged, "while the pull request was being queued")
        settled(before)
        # A predecessor landing on its own is never folded into this branch's entry: wait for its pull
        # request before anything is stamped. One pending entry is the branch's own and asks GitHub nothing.
        if len(list((wt / "DEVLOG").glob("pending-*.md"))) > 1:
            queued, problem = open_predecessors(wt, base, branch, gh=gh)
            if problem:
                return end(EXIT_GITHUB, f"NOT QUEUED — whether an open pull request already lands a pending DEVLOG entry "
                                        f"the branch carries could not be read: {problem}")
            if queued:
                return end(EXIT_PREDECESSOR_QUEUED,
                           f"PREDECESSOR QUEUED — the branch carries the pending DEVLOG entry of the open pull "
                           f"request(s) {', '.join('#' + str(n) for n in sorted(queued))}, which lands it on its own: "
                           "nothing stamped or queued; landed again once they merge (kb/Work PB3693)")
        if (rc := gate_running()) is not None:
            return rc
        stamp_rc = (stamp or _stamp)(wt, branch)
        if stamp_rc == devlog.EXIT_GIT:
            return end(2, "DEVLOG STAMP FAILED — a git call of the stamp failed (its stderr is above) and was rolled "
                          "back, the pending entry as it was; nothing is stamped or queued, and the lane retries it once")
        if stamp_rc != 0:
            return end(EXIT_REFUSED, "DEVLOG STAMP FAILED (above): the branch needs one `DEVLOG/pending-<slug>.md` "
                          "(first line `## <Title>`) that the stamp can number")
        title, body = pull_request_text(
            wt, base, branch, f"\nFix first (kb/Work PB5483): {first.cause}\n" if first is not None else "")
        if not title:
            # A merged predecessor's stamped entry rides beside this branch's own until ITS pull request merges
            #: a wait, with nothing queued and no report line; the lane lands this head again once no
            # open pull request owns an entry the branch carries (land_lane.predecessor_free).
            waiting, problem = awaited_predecessors(wt, base, branch, gh=gh)
            if problem:
                return end(EXIT_GITHUB, f"NOT QUEUED — the branch adds no single stamped DEVLOG entry and whether an open "
                                        f"predecessor owns the others could not be read: {problem}")
            if waiting:
                return end(EXIT_PREDECESSOR_QUEUED,
                           f"PREDECESSOR QUEUED — the branch carries the stamped DEVLOG entries of the open pull "
                           f"request(s) {', '.join('#' + str(n) for n in waiting)} beside its own: nothing queued; landed "
                           "again once they merge")
            return end(EXIT_REFUSED, "NO ENTRY — the branch adds no single stamped DEVLOG entry to title its pull request")
        body_file = pathlib.Path(git.run("rev-parse", "--absolute-git-dir", cwd=wt,
                                         check=False).stdout.strip()) / "enqueue-pr-body.md"
        body_file.write_text(body, encoding="utf-8", newline="\n")
        rc = queue(wt, title, str(body_file), gh=gh, state=state,
                   checks=lambda sha, b: checks(wt, sha, b),
                   measure=(lambda b, n, f: measure(wt, b, n, f)) if measure else None, fix_first=first, say=say)
        if rc != 2 or git.run("merge-base", "--is-ancestor", base, "HEAD", cwd=wt, check=False).returncode == 0:
            if rc == 0:
                return end(0, f"ENQUEUED — fix first, at the FRONT of the merge queue ({first.cause})" if first
                           else "ENQUEUED")
            if rc == EXIT_NOT_JUMPED:
                return end(rc, f"ENQUEUED, NOT JUMPED — fix first refused by GitHub (above): queued at the BACK with "
                               f"auto-merge; re-run with --fix-first once GitHub takes it ({first.cause})")
            return end(rc, f"NOT QUEUED (exit {rc}, above)")
        say(f"enqueue: main moved again before the queue took the branch; bringing it in (attempt {attempt + 1} of "
            f"{CATCH_UP})" if attempt < CATCH_UP else "enqueue: main kept moving")
    return end(2, f"NOT QUEUED — main moved under every one of {CATCH_UP} catch-up merges; re-run")


def _stamp(wt: pathlib.Path, branch: str) -> int:
    """`devlog.py stamp` when the branch has a stamp to do (`devlog.stamp_due`: a pending entry, or a stamp that was
    interrupted before its commit); 0 when it has none. A stamped entry keeps its number on every later run, a re-run
    after a bounce included (number order is stamp order, and the landing checks hold it to the tree it
    was stamped on), so there is nothing to re-stamp. Returns the stamp's exit (`devlog.EXIT_GIT` is a git failure it
    rolled back)."""
    if not devlog.stamp_due(wt):
        return 0
    return subprocess.run([sys.executable, str(HERE.parent / "devlog.py"), "stamp", branch, "--repo", str(wt)],
                          cwd=wt).returncode


# ── self-test ────────────────────────────────────────────────────────────────────────────────────────────────────
def self_test() -> int:
    import gate  # noqa: PLC0415  (scripts/: the gate driver's one verdict reader and its Readings)
    import gate_verdict  # noqa: PLC0415
    import gate_host  # noqa: PLC0415
    import gate_runs  # noqa: PLC0415
    from scratch_repo import ScratchRepo, remove_tree, scratch_dir  # noqa: PLC0415  (scripts/: the one scratch fixture)
    failures: list[str] = []

    def expect(label: str, ok: bool, detail: str = "") -> None:
        print(f"  {'PASS' if ok else 'FAIL'}  {label}" + (f"  ({detail})" if detail and not ok else ""))
        if not ok:
            failures.append(label)

    root = scratch_dir("enqueue-selftest-")
    try:
        scratch = ScratchRepo.init(root / "wt")
        wt = scratch.path
        (wt / "a.txt").write_text("one", encoding="utf-8", newline="\n")
        scratch.git("add", "a.txt")
        scratch.git("commit", "--quiet", "-m", "base")
        scratch.origin(root / "origin.git")
        scratch.git("push", "--quiet", "origin", "main")
        scratch.git("switch", "--quiet", "-c", "land-train")
        (wt / "a.txt").write_text("two", encoding="utf-8", newline="\n")
        scratch.git("commit", "--quiet", "-am", "the landing")
        body = root / "body.txt"
        body.write_text("forensic message", encoding="utf-8", newline="\n")

        def fake_gh(open_prs: list[str], log: list[list[str]], fail: str = "") -> Gh:
            def gh(args: list[str]) -> tuple[int, str, str]:
                log.append(list(args))
                if fail and args[:2] == ["pr", fail]:
                    return 1, "", f"GraphQL: refused ({fail})"
                if args[:2] == ["pr", "list"]:
                    return 0, (open_prs[0] + "\n") if open_prs else "", ""
                if args[:2] == ["pr", "create"]:
                    open_prs.append("17 https://github.com/o/r/pull/17")
                    return 0, "https://github.com/o/r/pull/17\n", ""
                if args[:2] == ["pr", "merge"]:
                    return 0, "", ""
                return 1, "", "unrouted"
            return gh

        active = lambda: (ruleset.ACTIVE, "live")   # noqa: E731
        passing = lambda sha, base: 0             # noqa: E731
        lines: list[str] = []

        refused_all, touched = True, []
        for st in (ruleset.ABSENT, ruleset.DRIFT, ruleset.SKIPPED):
            log: list[list[str]] = []
            ran_checks: list[str] = []
            rc = queue(wt, "T", str(body), gh=fake_gh([], log), state=lambda st=st: (st, "x"),
                       checks=lambda s, b: ran_checks.append(s) or 0, say=lines.append)
            refused_all &= rc == EXIT_QUEUE_NOT_ACTIVE and not log and not ran_checks
            touched += log
        remote_branches = scratch.git("ls-remote", "--heads", "origin")
        expect("the queue not ACTIVE (ABSENT, DRIFT or SKIPPED) refuses with exit 8 before anything is checked, pushed "
               "or opened", refused_all and "land-train" not in remote_branches, f"{touched} {remote_branches}")

        codes = []
        for code in (6, 7, 3):
            log = []
            codes.append((queue(wt, "T", str(body), gh=fake_gh([], log), state=active,
                                checks=lambda s, b, code=code: code, say=lines.append), log))
        expect("a landing check's refusal stops the queue with its own exit code and opens nothing",
               [c for c, _ in codes] == [6, 7, 3] and all(not log for _, log in codes)
               and "land-train" not in scratch.git("ls-remote", "--heads", "origin"), str(codes))

        at_limit, past_limit = root / "body-at-the-limit.txt", root / "body-past-the-limit.txt"
        at_limit.write_text("x" * BODY_LIMIT, encoding="utf-8", newline="\n")
        past_limit.write_text("x" * (BODY_LIMIT + 1), encoding="utf-8", newline="\n")
        log, ran_checks = [], []
        rc_past = queue(wt, "T", str(past_limit), gh=fake_gh([], log), state=active,
                        checks=lambda s, b: ran_checks.append(s) or 0, say=lines.append)
        past_line, checked_past = lines[-1], list(ran_checks)
        rc_at = queue(wt, "T", str(at_limit), gh=fake_gh([], log), state=active,
                      checks=lambda s, b: ran_checks.append(s) or 6, say=lines.append)
        expect("a body past GitHub's limit is refused, exit 2, naming its size and the limit, before anything is "
               "checked, pushed or opened; the control, a body at the limit goes on to the landing checks",
               rc_past == 2 and not checked_past and f"is {BODY_LIMIT + 1} long and GitHub takes {BODY_LIMIT}" in past_line
               and rc_at == 6 and len(ran_checks) == 1 and not log
               and "land-train" not in scratch.git("ls-remote", "--heads", "origin"),
               f"rc={rc_past} {checked_past} {past_line!r} rc_at={rc_at} {ran_checks} {log}")

        def broken_publish(cwd: pathlib.Path, say: Say) -> None:
            raise RuntimeError("the lease was lost 3 times")
        log = []
        rc_unpublished = queue(wt, "T", str(body), gh=fake_gh([], log), state=active, checks=passing,
                               publish=broken_publish, say=lines.append)
        expect("a publish of the passes that fails is exit 16, STORE NOT PUBLISHED, naming its cause, with the branch "
               "pushed and no pull request listed, opened or queued (kb/Work PB5235)",
               rc_unpublished == EXIT_STORE_UNPUBLISHED and log == []
               and "STORE NOT PUBLISHED" in lines[-1] and "the lease was lost 3 times" in lines[-1]
               and scratch.git("ls-remote", "origin", "refs/heads/land-train").split()[:1] == [scratch.git("rev-parse", "HEAD")],
               f"rc={rc_unpublished} log={log} last={lines[-1:]}")

        planted_key = "5" * 64
        buildgraph.Store.for_repo(wt).record("unit", planted_key, {
            "assembly": "Unit", "facets": {"platform": "windows"}, "run": "000001", "head": "a" * 40, "tree": "b" * 40,
            "when": f"{dt.datetime.now(dt.timezone.utc):%Y-%m-%dT%H:%M:%SZ}", "counts": {"ran": 1}})
        prs: list[str] = []
        log = []
        rc = queue(wt, "Train 9: subject", str(body), gh=fake_gh(prs, log), state=active, checks=passing,
                   say=lines.append)
        head = scratch.git("rev-parse", "HEAD")
        pushed = scratch.git("ls-remote", "origin", "refs/heads/land-train").split()[:1]
        verbs = [a[:2] for a in log]
        published_ref = buildgraph.fetch_published(wt, "origin")
        expect("an ACTIVE queue pushes the branch, opens one pull request and queues it with --auto, having published "
               "this host's passes to origin's store ref between the push and the pull request (kb/Work PB5235)",
               rc == 0 and pushed == [head] and verbs == [["pr", "list"], ["pr", "create"], ["pr", "merge"]]
               and log[2] == ["pr", "merge", "17", "--auto"] and lines[-1].startswith("ENQUEUED pr=17 sha=" + head)
               and published_ref.lookup("unit", planted_key) is not None,
               f"rc={rc} pushed={pushed} log={log} last={lines[-1:]} published={sorted(published_ref.records)}")

        (wt / "a.txt").write_text("three", encoding="utf-8", newline="\n")
        scratch.git("commit", "--quiet", "--amend", "-am", "the landing, rebased")   # the branch moves: a forced push
        log = []
        rc = queue(wt, "Train 9: subject", str(body), gh=fake_gh(prs, log), state=active, checks=passing,
                   say=lines.append)
        head = scratch.git("rev-parse", "HEAD")
        expect("a re-run reuses the branch's open pull request, moves its head and queues it again",
               rc == 0 and [a[:2] for a in log] == [["pr", "list"], ["pr", "merge"]]
               and scratch.git("ls-remote", "origin", "refs/heads/land-train").split()[:1] == [head], f"rc={rc} {log}")

        fails9 = []
        for verb in ("list", "create", "merge"):
            log = []
            fails9.append(queue(wt, "T", str(body), gh=fake_gh([], log, fail=verb), state=active, checks=passing,
                                say=lines.append))
        expect("GitHub's refusal of the pull request list, the pull request or the queue is exit 9, never 0",
               fails9 == [EXIT_GITHUB] * 3, str(fails9))

        # The queue watch's remedies: a re-run of the stuck check's workflow run, then close, reopen and
        # auto-merge again, behind queue's own ACTIVE guard; every call names the repository.
        def remedy_gh(log: list[list[str]], fail: str = "", merge_says: str = "", runs: str = "[]",
                      runs_rc: int = 0) -> Gh:
            def gh(args: list[str]) -> tuple[int, str, str]:
                log.append(list(args))
                if args[:2] == ["run", "list"]:
                    return (0, runs, "") if runs_rc == 0 else (runs_rc, "", "HTTP 502")
                if fail and args[:2] == ["pr", fail]:
                    return 1, "", f"refused ({fail})"
                if args[:2] == ["pr", "merge"] and merge_says:
                    return 1, "", merge_says
                return 0, "", ""
            return gh
        rlog: list[list[str]] = []
        ok_rerun = rerun_check("o/r", 39834070835, gh=remedy_gh(rlog))
        qlog: list[list[str]] = []
        head385 = "3b1e7d6406af" + "0" * 28
        ok_requeue = requeue("o/r", 385, head385, gh=remedy_gh(qlog, runs='[{"databaseId": 1, "status": "completed"}]'),
                             state=active)
        idle: list[list[str]] = []
        refused = requeue("o/r", 385, head385, gh=remedy_gh(idle), state=lambda: (ruleset.DRIFT, "x"))
        closefail: list[list[str]] = []
        stopped = requeue("o/r", 385, head385, gh=remedy_gh(closefail, fail="close"), state=active)
        already = requeue("o/r", 385, head385, gh=remedy_gh([], merge_says="pull request is already queued"), state=active)
        expect("the queue watch's remedies: a re-run of the stuck check's run, then (no run on the head still in "
               "progress) close, reopen and auto-merge again (in that order, each naming the repository); refused "
               "touching nothing while the queue is not ACTIVE; a failed close stops before anything else (kb/Work PB3527)",
               ok_rerun[0] and rlog == [["run", "rerun", "39834070835", "-R", "o/r"]]
               and ok_requeue[0] and qlog[0][:4] == ["run", "list", "--commit", head385]
               and [a[:3] for a in qlog[1:]] == [["pr", "close", "385"], ["pr", "reopen", "385"], ["pr", "merge", "385"]]
               and qlog[3][3] == "--auto" and all(a[-2:] == ["-R", "o/r"] for a in qlog)
               and not refused[0] and not idle and not stopped[0] and len(closefail) == 2 and already[0],
               f"{ok_rerun} {rlog} {ok_requeue} {qlog} {refused} {idle} {stopped} {closefail} {already}")
        inflight: list[list[str]] = []
        running = requeue("o/r", 777, head385, state=active, gh=remedy_gh(
            inflight, runs='[{"databaseId": 40967509020, "status": "completed"}, {"databaseId": 40969292151, "status": "in_progress"}]'))
        unreadable: list[list[str]] = []
        blind = requeue("o/r", 777, head385, gh=remedy_gh(unreadable, runs_rc=1), state=active)
        shortened: list[list[str]] = []
        short = requeue("o/r", 777, head385[:12], gh=remedy_gh(shortened), state=active)
        expect("the requeue refuses, touching nothing, while a workflow run on the head has not completed (the reopen's "
               "new run would cancel it and its ci-gate would read as a bounce, kb/Work PB4052, PR #777), naming the run, "
               "and when the head's runs cannot be read or the head is not a full commit id (gh lists no run for a "
               "shortened one: review R1-2)",
               not running[0] and "40969292151 in_progress" in running[1] and "nothing closed" in running[1]
               and [a[:2] for a in inflight] == [["run", "list"]]
               and not blind[0] and "could not be read" in blind[1] and [a[:2] for a in unreadable] == [["run", "list"]]
               and not short[0] and "not a full commit id" in short[1] and not shortened,
               f"{running} {inflight} {blind} {unreadable} {short} {shortened}")

        def silent_gh(log: list[list[str]], at: str) -> Gh:
            """gh that answers until the call `at` (its first two words), which gives no answer (real_gh's timeout); the
            head's workflow runs are all completed."""
            def gh(args: list[str]) -> tuple[int, str, str]:
                log.append(list(args))
                if " ".join(args[:2]) == at:
                    raise ruleset.Unobserved(f"`gh {at}` gave no answer in 120 s")
                return (0, "[]", "") if args[:2] == ["run", "list"] else (0, "", "")
            return gh

        def silent_state() -> tuple[str, str]:
            raise ruleset.Unobserved("`gh api` gave no answer in 120 s")
        hung_rerun = rerun_check("o/r", 39834070835, gh=silent_gh([], "run rerun"))
        reopen_log: list[list[str]] = []
        hung_reopen = requeue("o/r", 385, head385, gh=silent_gh(reopen_log, "pr reopen"), state=active)
        unread: list[list[str]] = []
        hung_state = requeue("o/r", 385, head385, gh=silent_gh(unread, ""), state=silent_state)
        hung_runs = requeue("o/r", 385, head385, gh=silent_gh([], "run list"), state=active)
        expect("the queue watch's remedies ANSWER when GitHub gives none (gh's timeout: ruleset.Unobserved), never "
               "raise: (False, the step that went unanswered), so the tick that runs them still launches its landings "
               "(kb/Work PB3527 review R1-4); a queue state that cannot be read touches nothing",
               hung_rerun[0] is False and "gh run rerun 39834070835: GitHub gave no answer" in hung_rerun[1]
               and hung_reopen[0] is False and hung_reopen[1].startswith("gh pr reopen #385: GitHub gave no answer")
               and [a[:2] for a in reopen_log] == [["run", "list"], ["pr", "close"], ["pr", "reopen"]]
               and hung_state[0] is False and "merge queue's state" in hung_state[1] and not unread
               and hung_runs[0] is False and hung_runs[1].startswith("gh run list --commit 3b1e7d6406af: GitHub gave no answer"),
               f"{hung_rerun} {hung_reopen} {reopen_log} {hung_state} {unread} {hung_runs}")
        m = QUEUED_LINE.match(QUEUED.format(number=17, sha="ab12", branch="fix", url="https://github.com/o/r/pull/17"))
        expect("the queued line `queue` prints is the one its reader parses (the lane records the pull request's number)",
               bool(m) and m.group("pr") == "17" and m.group("branch") == "fix"
               and any(QUEUED_LINE.match(ln) for ln in lines), str(m))

        # ── FIX FIRST (kb/Work PB5483): the jump to the front of the merge queue ─────────────────────────────────────
        def queue_gh(merge_queue: list[str], log: list[list[str]], open_prs: list[str], head: str) -> Gh:
            """GitHub with a MERGE QUEUE: `merge_queue` lists the queued pull-request numbers, first in front. `gh pr merge
            --auto` joins the BACK; `enqueuePullRequest` joins the FRONT only when the request carries `jump` true, and is
            refused when its `expectedHeadOid` is not `head` (the pull request's head as GitHub has it); every other call
            is fake_gh's."""
            plain = fake_gh(open_prs, log)

            def entry(n: str) -> dict | None:
                return ({"position": merge_queue.index(n) + 1, "jump": False, "headCommit": {"oid": head}}
                        if n in merge_queue else None)

            def gh(args: list[str]) -> tuple[int, str, str]:
                if args[:2] == ["pr", "view"]:
                    log.append(list(args))
                    return 0, f"PR_node_{args[2]}\n", ""
                if args[:2] == ["api", "graphql"]:
                    log.append(list(args))
                    var = dict(a.split("=", 1) for a in args[3::2])
                    n = var["id"].removeprefix("PR_node_")
                    if var["query"] == ENTRY_QUERY:
                        return 0, json.dumps({"data": {"node": {"headRefOid": head, "mergeQueueEntry": entry(n)}}}), ""
                    if var["query"] == DEQUEUE_MUTATION:
                        merge_queue.remove(n)
                        return 0, json.dumps({"data": {"dequeuePullRequest": {"mergeQueueEntry": {"id": "E"}}}}), ""
                    if var["query"] == ENQUEUE_MUTATION:
                        if var.get("oid") != head:
                            return 1, json.dumps({"errors": [{"message": "expected head oid does not match"}]}), ""
                        jump = var.get("jump") == "true" and args[args.index("jump=true") - 1] == "-F"
                        merge_queue.insert(0, n) if jump else merge_queue.append(n)
                        return 0, json.dumps({"data": {"enqueuePullRequest": {"mergeQueueEntry": {
                            **entry(n), "jump": jump}}}}), ""
                    return 1, "", "unrouted query"
                rc, out, err = plain(args)
                if args[:2] == ["pr", "merge"] and rc == 0:
                    merge_queue.append(args[2])
                return rc, out, err
            return gh
        run_cause = FixFirst("the flake of run 19283746501", (), (19283746501,))
        head_now = scratch.git("rev-parse", "HEAD")
        mq, jlog, jmeasured = ["30", "31"], [], []
        rc_jump = queue(wt, "T", str(body), gh=queue_gh(mq, jlog, [], head_now), state=active, checks=passing,
                        fix_first=run_cause, measure=lambda b, n, f: jmeasured.append((n, f)), say=lines.append)
        enq = next((a for a in jlog if a[:2] == ["api", "graphql"] and f"query={ENQUEUE_MUTATION}" in a), [])
        expect("fix first: the pull request is enqueued at the FRONT of the merge queue (enqueuePullRequest with jump true "
               "and expectedHeadOid the pushed head), never with --auto, and the record holds the jump and its cause "
               "(kb/Work PB5483)",
               rc_jump == 0 and mq == ["17", "30", "31"] and "-F" in enq and "jump=true" in enq
               and f"oid={head_now}" in enq and not [a for a in jlog if a[:2] == ["pr", "merge"]]
               and any(ln.startswith("ENQUEUED pr=17") for ln in lines[-3:])
               and len(jmeasured) == 1 and jmeasured[0][1]["jumped"] is True
               and jmeasured[0][1]["cause"] == run_cause.cause and jmeasured[0][1]["runs"] == [19283746501],
               f"rc={rc_jump} queue={mq} enqueue={enq} log={jlog} measured={jmeasured}")
        mq, jlog = ["30", "31", "17"], []
        rc_requeued = queue(wt, "T", str(body), gh=queue_gh(mq, jlog, ["17 https://github.com/o/r/pull/17"], head_now),
                            state=active, checks=passing, fix_first=run_cause, say=lines.append)
        queries = [a[3][len("query="):] for a in jlog if a[:2] == ["api", "graphql"]]
        mq_first, flog = ["17", "30"], []
        rc_first = queue(wt, "T", str(body), gh=queue_gh(mq_first, flog, ["17 https://github.com/o/r/pull/17"], head_now),
                         state=active, checks=passing, fix_first=run_cause, say=lines.append)
        expect("fix first: a pull request already QUEUED behind others is dequeued and then enqueued with the jump (an "
               "enqueue of a queued pull request does not move it); one already first at the pushed head is left as it "
               "is (kb/Work PB5483)",
               rc_requeued == 0 and mq == ["17", "30", "31"]
               and queries == [ENTRY_QUERY, DEQUEUE_MUTATION, ENQUEUE_MUTATION]
               and rc_first == 0 and mq_first == ["17", "30"]
               and [a[3][len("query="):] for a in flog if a[:2] == ["api", "graphql"]] == [ENTRY_QUERY],
               f"{rc_requeued} {mq} {queries} {rc_first} {mq_first} {flog}")
        mq, jlog, jmeasured = ["30"], [], []
        rc_moved_head = queue(wt, "T", str(body), gh=queue_gh(mq, jlog, [], "f" * 40), state=active, checks=passing,
                              fix_first=run_cause, measure=lambda b, n, f: jmeasured.append((n, f)), say=lines.append)
        expect("fix first: GitHub refusing the jump (expectedHeadOid is not the head it has) is exit 17, the pull request "
               "queued at the BACK with gh pr merge --auto like any landing, never lost, and recorded NOT jumped",
               rc_moved_head == EXIT_NOT_JUMPED and mq == ["30", "17"]
               and [a[:4] for a in jlog if a[:2] == ["pr", "merge"]] == [["pr", "merge", "17", "--auto"]]
               and len(jmeasured) == 1 and jmeasured[0][1]["jumped"] is False
               and "expected head oid" in jmeasured[0][1]["detail"],
               f"rc={rc_moved_head} queue={mq} log={jlog} measured={jmeasured}")
        never: list[list[str]] = []
        rc_drift_first = queue(wt, "T", str(body), gh=queue_gh(["30"], never, [], head_now),
                               state=lambda: (ruleset.DRIFT, "x"), checks=passing, fix_first=run_cause, say=lines.append)
        notes_dir = root / "cause-wt"
        (notes_dir / "kb" / "Work").mkdir(parents=True)
        (notes_dir / "kb" / "Work" / "PB7.md").write_text("a note\n", encoding="utf-8", newline="\n")
        unstated = [fix_first_cause(t, notes_dir) for t in ("", "  ", "CI is slow, land me first", "PB999999 is the red")]
        stated = [fix_first_cause(t, notes_dir) for t in (
            "PB7: the flaky test", "https://github.com/o/r/actions/runs/19283746501", "PB7, run 19283746501")]
        expect("fix first: a cause that names no red (no kb/Work note id, no failed run) or a note the worktree does not "
               "carry is refused; a stated one parses to its notes and runs; a queue that is not ACTIVE refuses a "
               "fix-first landing with exit 8 before GitHub is asked anything (kb/Work PB5483)",
               all(f is None and why for f, why in unstated) and "names no red" in unstated[2][1]
               and "PB999999" in unstated[3][1]
               and [(f.notes, f.runs) for f, _ in stated] == [(("PB7",), ()), ((), (19283746501,)),
                                                               (("PB7",), (19283746501,))]
               and rc_drift_first == EXIT_QUEUE_NOT_ACTIVE and not never,
               f"{unstated} {stated} {rc_drift_first} {never}")

        seen_m: list[tuple[str, int]] = []

        def broken(branch: str, number: int, fix: dict | None) -> None:
            raise OSError("disk full")
        warn: list[str] = []
        rc_ok = queue(wt, "T", str(body), gh=fake_gh([], []), state=active, checks=passing,
                      measure=lambda b, n, f: seen_m.append((b, n)), say=lines.append)
        rc_broken = queue(wt, "T", str(body), gh=fake_gh([], []), state=active, checks=passing, measure=broken,
                          say=warn.append)
        rc_refused = queue(wt, "T", str(body), gh=fake_gh([], []), state=lambda: (ruleset.ABSENT, "x"),
                           checks=passing, measure=lambda b, n, f: seen_m.append(("refused", n)), say=lines.append)
        expect("a queued pull request is measured once; a record that cannot be written warns loudly and the landing "
               "still succeeds; a refused landing is never measured",
               rc_ok == 0 and seen_m == [("land-train", 17)] and rc_broken == 0
               and any("landing record was NOT written (disk full)" in w for w in warn)
               and rc_refused == EXIT_QUEUE_NOT_ACTIVE, f"{rc_ok} {seen_m} {rc_broken} {warn} {rc_refused}")

        scratch.git("switch", "--quiet", "main")
        (wt / "b.txt").write_text("main moved", encoding="utf-8", newline="\n")
        scratch.git("add", "b.txt")
        scratch.git("commit", "--quiet", "-m", "main moves")
        scratch.git("push", "--quiet", "origin", "main")
        rc_at_main = queue(wt, "T", str(body), gh=fake_gh([], []), state=active, checks=passing, say=lines.append)
        scratch.git("switch", "--quiet", "land-train")
        log = []
        rc_beside = queue(wt, "T", str(body), gh=fake_gh([], log), state=active, checks=passing, say=lines.append)
        expect("HEAD beside origin/main is refused (main brought in first), and HEAD on main is refused before any "
               "check",
               rc_beside == 2 and not log and rc_at_main == 2, f"beside={rc_beside} at_main={rc_at_main}")

        scratch.git("switch", "--quiet", "-c", "at-main", "origin/main")
        rc_nothing = queue(wt, "T", str(body), gh=fake_gh([], []), state=active, checks=passing, say=lines.append)
        rc_title = queue(wt, " ", str(body), gh=fake_gh([], []), state=active, checks=passing, say=lines.append)
        expect("HEAD at origin/main has nothing to land; an empty title or body is a usage error",
               rc_nothing == 0 and any("nothing to land" in ln for ln in lines) and rc_title == 2,
               f"{rc_nothing} {rc_title}")

        devlog_check, partition, register, prefix, retired, code_reads, edges, comments, points_record = (c.command for c in CHECKS)

        def runner(results: dict[tuple[str, ...], int], seen: list[tuple[tuple[str, ...], list[str]]]):
            def run(check: Check, args: list[str]) -> int:
                seen.append((check.command, args))
                return results.get(check.command, 0)
            return run
        mapped = []
        for results in ({devlog_check: 1}, {partition: 1}, {devlog_check: 2}, {partition: 2}, {register: 1},
                        {register: 2}, {prefix: 1}, {prefix: 2}, {retired: 1}, {retired: 2}, {code_reads: 1}, {code_reads: 2}, {edges: 1}, {edges: 2}, {comments: 1}, {comments: 2}, {points_record: 1}, {points_record: 2}, {}):
            seen: list[tuple[tuple[str, ...], list[str]]] = []
            mapped.append(run_checks("S", "B", runner(results, seen), say=lines.append))
        seen = []
        lines.clear()
        run_checks("S", "B", runner({}, seen), say=lines.append)
        expect("each landing check is announced by its CHECK_MARK line before it runs (the boundary `refusing_output` "
               "reads, branch review R1-1 of PB6401's train)",
               lines == [f"{CHECK_MARK}{c.name}" for c in CHECKS], f"{lines}")
        missing = [c.command[0] for c in CHECKS if not (HERE.parent / c.command[0]).is_file()]
        expect("checks runs the nine landing scripts in order, the range only to the five that read one, and maps each "
               "refusal to its own code: DEVLOG 6, landing check 3, register 6, diagnostic prefix 6, retired names 6, "
               "code reads 6, edges 6, comment history 6, points record 6, unreadable 2",
               mapped == [6, 3, 2, 3, 6, 2, 6, 2, 6, 2, 6, 2, 6, 2, 6, 2, 6, 2, 0] and not missing
               and seen == [(devlog_check, ["--rev", "S", "--base", "B"]), (partition, ["--rev", "S", "--base", "B"]),
                            (register, []), (prefix, []), (retired, []), (code_reads, ["--rev", "S", "--base", "B"]),
                            (edges, ["--rev", "S", "--base", "B"]),
                            (comments, ["--rev", "S", "--base", "B"]), (points_record, [])],
               f"{mapped} {seen} missing={missing}")

        # The register check, the two rename audits, the code-read and edges checks run the merged head's OWN scripts from the worktree's tree;
        # the other two this lane's: a worktree whose copies
        # refuse is exit 1, one whose copies pass is exit 0.
        for code in (1, 0):
            tree = root / f"register-{code}"
            (tree / "scripts" / "spec").mkdir(parents=True)
            for in_tree in CHECKS[2:]:
                (tree / "scripts" / in_tree.command[0]).parent.mkdir(parents=True, exist_ok=True)
                (tree / "scripts" / in_tree.command[0]).write_text(f"import sys; sys.exit({code})", encoding="utf-8",
                                                                   newline=chr(10))
            expect(f"the register check, the two rename audits, the code-read and edges checks run the worktree's own scripts (exit {code})",
                   all(_script_runner(tree)(c, []) == code and c.in_tree for c in CHECKS[2:])
                   and not CHECKS[0].in_tree and not CHECKS[1].in_tree,
                   f"code {code}")

        # The migrating landing (kb/Work PB3023): the base holds the monolithic DEVLOG.md, the branch adds
        # the whole history as files plus its own one entry; the pull request is titled from that one (devlog.check's).
        migr = ScratchRepo.init(root / "mig")
        mig = migr.path
        hist = {10: "## Entry 10 — 2026-03-01 — oldest\n\nold body\n\n", 11: "## Entry 11 — 2026-03-02 — older\n\nb\n\n"}
        (mig / "DEVLOG.md").write_text("# Log\n\n" + hist[11] + hist[10], encoding="utf-8", newline="\n")
        migr.git("add", "DEVLOG.md")
        migr.git("commit", "--quiet", "-m", "the monolith")
        migr.git("switch", "--quiet", "-c", "migrating")
        migr.git("rm", "--quiet", "DEVLOG.md")
        (mig / "DEVLOG").mkdir()
        (mig / "DEVLOG" / "0010-oldest.md").write_text(hist[10], encoding="utf-8", newline="\n")
        (mig / "DEVLOG" / "0011-older.md").write_text(hist[11], encoding="utf-8", newline="\n")
        (mig / "DEVLOG" / "0012-pb7-the-migration.md").write_text(
            "## Entry 12 — 2026-10-12 09:00 PDT — PB7: the migration\n\nWhy it moved.\n", encoding="utf-8", newline="\n")
        migr.git("add", "DEVLOG")
        migr.git("commit", "--quiet", "-m", "split the log")
        mig_title, mig_body = pull_request_text(mig, "main", "migrating")
        expect("land: the migrating landing (the whole history added as files) titles its pull request from its ONE new "
               "entry, the landing rule's own (devlog.landing_entries)",
               mig_title == "DEVLOG 12: PB7: the migration" and "Why it moved." in mig_body, f"{mig_title!r}")

        # THE BODY'S LIMIT: GitHub refuses a pull request body past BODY_LIMIT, and the body is the landing's whole entry
        # and commit list. The replay: a landing whose one entry is longer than the limit.
        expect("body: an entry and a commit list that fit are the body as they stand",
               bounded_body("Why.", "DEVLOG/0001-x.md", "fix", "- 1 a\n- 2 b")
               == "Why.\n\nBranch: `fix`\n\nCommits:\n- 1 a\n- 2 b\n")
        many = "\n".join(f"- {n:07x} a commit whose subject is as long as subjects are, give or take a few words"
                         for n in range(900))
        counted = bounded_body("Why.", "DEVLOG/0001-x.md", "fix", many)
        expect("body: a commit list that does not fit beside the entry is its count, the entry whole",
               body_size("Why." + many) > BODY_LIMIT and body_size(counted) <= BODY_LIMIT
               and counted == "Why.\n\nBranch: `fix`\n\nCommits: 900, listed on the pull request's own page.\n",
               counted[-120:])
        paragraphs = [f"Paragraph {n}: " + "the landing's own words, " * 9 for n in range(400)]
        long_body = "\n\n".join(paragraphs)
        migr.git("switch", "--quiet", "-c", "long")
        (mig / "DEVLOG" / "0013-pb8-a-long-entry.md").write_text(
            "## Entry 13 — 2026-10-13 09:00 PDT — PB8: a long entry\n\n" + long_body + "\n", encoding="utf-8",
            newline="\n")
        migr.git("add", "DEVLOG")
        migr.git("commit", "--quiet", "-m", "a long entry")
        long_title, cut = pull_request_text(mig, "migrating", "long")
        more = "\n\nThe entry continues in `DEVLOG/0013-pb8-a-long-entry.md`, which this pull request adds."
        tail = more + "\n\nBranch: `long`\n\nCommits: 1, listed on the pull request's own page.\n"
        kept = cut[:-len(tail)].split("\n\n") if cut.endswith(tail) else []
        expect("REPLAY, THE ENTRY LONGER THAN GITHUB'S LIMIT: the control, the entry alone is past the limit; the body is "
               "within it, cut after the last whole paragraph that fits, and names the entry's file, the branch and "
               "the commits' count",
               long_title == "DEVLOG 13: PB8: a long entry" and body_size(long_body) > BODY_LIMIT
               and body_size(cut) <= BODY_LIMIT and 0 < len(kept) < len(paragraphs) and kept == paragraphs[:len(kept)]
               and body_size("\n\n".join(paragraphs[:len(kept) + 1]) + tail) > BODY_LIMIT,
               f"{long_title!r} {body_size(long_body)} {body_size(cut)} {len(kept)} of {len(paragraphs)} {cut[-200:]!r}")
        closing = "\nFix first: the cause\n"
        _, cut_closed = pull_request_text(mig, "migrating", "long", closing)
        kept_closed = cut_closed[:-len(tail + closing)].split("\n\n") if cut_closed.endswith(tail + closing) else []
        expect("body: the landing's closing lines end the body in every shape and are inside the limit: the entry that "
               "fits, and the cut one, which keeps no more paragraphs than it does without them",
               bounded_body("Why.", "DEVLOG/0001-x.md", "fix", "- 1 a", closing)
               == "Why.\n\nBranch: `fix`\n\nCommits:\n- 1 a\n" + closing
               and bounded_body("Why.", "DEVLOG/0001-x.md", "fix", many, closing) == counted + closing
               and body_size(cut_closed) <= BODY_LIMIT and 0 < len(kept_closed) <= len(kept)
               and kept_closed == paragraphs[:len(kept_closed)],
               f"{body_size(cut_closed)} {len(kept_closed)} of {len(kept)} {cut_closed[-160:]!r}")

        # ── land (kb/Work PB3023): a branch `fix` in its own worktree, cut before main moved twice ──────────────────
        scratch.git("switch", "--quiet", "main")
        scratch.git("reset", "--quiet", "--hard", "origin/main")
        fix = scratch.worktree(root / "fix-wt", branch="fix", start="main")
        lw = fix.path
        (lw / "c.txt").write_text("the fix", encoding="utf-8", newline="\n")
        fix.git("add", "c.txt")
        fix.git("commit", "--quiet", "-m", "the fix")
        (wt / "d.txt").write_text("main moves again", encoding="utf-8", newline="\n")
        scratch.git("add", "d.txt")
        scratch.git("commit", "--quiet", "-m", "main moves again")
        scratch.git("push", "--quiet", "origin", "main")
        fix_tip = fix.git("rev-parse", "HEAD")

        def stamper(calls: list[str]):
            def stamp(w: pathlib.Path, b: str) -> int:
                calls.append(b)
                if not (w / "DEVLOG" / "0042-pb1-the-fix.md").is_file():
                    (w / "DEVLOG").mkdir(exist_ok=True)
                    for pending in (w / "DEVLOG").glob("pending-*.md"):
                        pending.unlink()
                    (w / "DEVLOG" / "0042-pb1-the-fix.md").write_text(
                        "## Entry 42 — 2026-10-11 14:00 PDT — PB1: the fix\n\nWhy it was wrong.\n", encoding="utf-8", newline="\n")
                    ScratchRepo(w).git("add", "DEVLOG")
                    ScratchRepo(w).git("commit", "--quiet", "-m", "DEVLOG 42: stamp the entry")
                return 0
            return stamp

        absent = lambda: (ruleset.ABSENT, "no ruleset")   # noqa: E731
        notes: list[str] = []
        record = lambda b, w, line: notes.append(line)    # noqa: E731
        reviewed = lambda b, w, base: None                # noqa: E731  (the review arms below drive review_gate)
        proved = lambda w, head, base: Tested(True, "planted: a recorded GREEN gate")             # noqa: E731
        unproved = lambda w, head, base: Tested(False, "planted: no gate run covers this tip")    # noqa: E731

        settled_in: list[pathlib.Path] = []   # the worktrees the landing settled after a merge of main moved the head

        def run_land(state=active, checks=lambda w, s, b: 0, gh: Gh | None = None,
                     stamped: list[str] | None = None, branch: str = "fix", wtree: pathlib.Path = lw, **kw) -> int:
            """`land` with planted collaborators; the gate lock is the REAL one (`gate_busy` on the scratch worktree)."""
            return land(root, branch, wtree, review=kw.pop("review", reviewed), tested=kw.pop("tested", proved),
                        linux=kw.pop("linux", lambda w, head, base: None),
                        settle=kw.pop("settle", lambda w: settled_in.append(w)),
                        waiting=kw.pop("waiting", lambda b, w: ([], False)),
                        gh=gh or fake_gh([], []), state=state, checks=checks,
                        stamp=stamper([] if stamped is None else stamped), blocked=record, say=lines.append, **kw)

        def main_moves(name: str, text: str) -> None:
            """Another landing reaches main (the queue merged it): a commit on origin's main."""
            (wt / name).write_text(text, encoding="utf-8", newline="\n")
            scratch.git("add", name)
            scratch.git("commit", "--quiet", "-m", f"main moves: {name}")
            scratch.git("push", "--quiet", "origin", "main")

        def own_commit(name: str) -> str:
            (lw / name).write_text(f"the branch's {name}", encoding="utf-8", newline="\n")
            fix.git("add", name)
            fix.git("commit", "--quiet", "-m", f"the branch's {name}")
            return fix.git("rev-parse", "HEAD")

        (lw / "stray.txt").write_text("uncommitted", encoding="utf-8", newline="\n")
        rc_dirty = run_land()
        (lw / "stray.txt").unlink()
        expect("land: a dirty worktree is refused (exit 2) before anything is fetched, merged or gated",
               rc_dirty == 2 and fix.git("rev-parse", "HEAD") == fix_tip
               and lines[-1].startswith(verdict_line.PREFIX + "REFUSED"), f"{rc_dirty} {lines[-1:]}")

        # step 0b refuses a branch while READY branches wait, names who retries it, and lets an INERT
        # change (notes only, its gate the audits alone) land alone: `notes-pb6486-hang` was refused twice with no report,
        # and nothing retried it
        waits = lambda b, w: (["b-ready"], False)   # noqa: E731
        rc_wait = run_land(waiting=waits, inert=lambda w, b, h: False, retried=lambda b: False)
        wait_line = lines[-1]
        rc_reported = run_land(waiting=waits, inert=lambda w, b, h: False, retried=lambda b: True)
        reported_line = lines[-1]
        seen_inert: list[str] = []
        rc_inert = run_land(state=absent, waiting=waits, inert=lambda w, b, h: seen_inert.append(h) or True,
                            retried=lambda b: False)   # the queue guard after 0b stops it: nothing merged or queued
        expect("land: step 0b refuses a branch no report names while READY branches wait (exit 18), says NOTHING retries "
               "it and gives the command; one a report names is retried by the landing lane; an INERT change passes 0b",
               rc_wait == EXIT_TRAIN_WAITING and "NOTHING retries this landing" in wait_line
               and "enqueue.py land fix" in wait_line and rc_reported == EXIT_TRAIN_WAITING
               and "retried by the landing lane once none waits" in reported_line and rc_inert == EXIT_QUEUE_NOT_ACTIVE
               and seen_inert == [fix_tip] and "wait for a train" not in lines[-1],
               f"{rc_wait} {wait_line} / {rc_reported} {reported_line} / {rc_inert} {lines[-1]} {seen_inert}")
        fix.git("reset", "--quiet", "--hard", fix_tip)

        (lw / "d.txt").write_text("the branch's own d", encoding="utf-8", newline="\n")       # main added d.txt too: a conflict
        fix.git("add", "d.txt")
        fix.git("commit", "--quiet", "-m", "a clash")
        clash_tip = fix.git("rev-parse", "HEAD")
        rc_conflict = run_land()
        expect("land: a conflict bringing main in is exit 4: the merge is aborted, the branch unchanged, the report "
               "told which files, and nothing gated",
               rc_conflict == EXIT_CONFLICT and fix.git("rev-parse", "HEAD") == clash_tip
               and not dirty_paths(lw) and notes and "d.txt" in notes[-1] and notes[-1].startswith("BLOCKED:"),
               f"{rc_conflict} {notes[-1:]}")
        fix.git("reset", "--quiet", "--hard", fix_tip)

        # a merge that could not be completed is no conflict. The merge is planted (git_merge has its own
        # arms for the git side): a refusal the host made (an ENVIRONMENT cause) and one the merged tree made (a BRANCH
        # cause), each by the class gate_verdict.NOT_RUN_CAUSES gives its tag.
        host_blocked = abi_pin.Failure(abi_pin.MERGE_BLOCKED, "the measuring run exited 1:" + chr(10)
                                       + "error MSB3027: Could not copy SourceGen.dll. The file is locked by: csharp-ls (1)")
        tree_failed = abi_pin.Failure(abi_pin.MERGE_FAILED, "the measuring run exited 1:" + chr(10)
                                      + "error CS0103: The name 'x' does not exist in the current context")
        planted = lambda failure: (lambda w, b, base: git_merge.Merged(incomplete=failure))   # noqa: E731
        stamped, notes[:] = [], []
        rc_env = run_land(stamped=stamped, merge=planted(host_blocked))
        env_line = lines[-1]
        rc_tree = run_land(stamped=stamped, merge=planted(tree_failed))
        expect("land: a clean merge of main that could not be completed for a cause in the ENVIRONMENT (a pin settle whose "
               "build met a locked DLL) is exit 2, MERGE NOT COMPLETED, with NO report line and nothing stamped or gated: "
               "the lane retries it once and a second is the operator's, never a finisher's CONFLICT (kb/Work PB3673)",
               rc_env == 2 and env_line.startswith(verdict_line.PREFIX + "MERGE NOT COMPLETED (before the queue)")
               and "[merge-blocked]" in env_line and "MSB3027" in env_line and "CONFLICT" not in env_line
               and verdict_line.outcome_files(verdict_line.parse(env_line).outcome) == []
               and not stamped and fix.git("rev-parse", "HEAD") == fix_tip, f"{rc_env} {env_line!r} {notes}")
        expect("land: a clean merge of main that could not be completed because of the merged tree itself (its pin, build or "
               "measuring test) blocks like a red: exit 5, the report told on ONE line and why, a finisher's; still no "
               "CONFLICT and nothing stamped or gated (kb/Work PB3673)",
               rc_tree == EXIT_MERGE_INCOMPLETE and len(notes) == 1 and notes[0].startswith("BLOCKED: enqueue — bringing origin/main in before "
               "the queue was clean, but it could not be completed because of the merged tree itself ([merge-failed]")
               and "CS0103" in notes[0] and "\n" not in notes[0]
               and lines[-1].startswith(verdict_line.PREFIX + "MERGE NOT COMPLETED, BRANCH-CARRIED (before the queue)")
               and verdict_line.outcome_files(verdict_line.parse(lines[-1]).outcome) == [] and not stamped,
               f"{rc_tree} {notes} {lines[-1:]}")
        expect("land: the class of a merge that could not be completed is the gate's ONE classification: every tag "
               "abi_pin can answer with is a NOT_RUN_CAUSES row, the host's an ENVIRONMENT one and the tree's a BRANCH one",
               gate_verdict.NOT_RUN_CAUSES[abi_pin.MERGE_BLOCKED].carried == gate_verdict.ENVIRONMENT
               and gate_verdict.NOT_RUN_CAUSES[abi_pin.MERGE_FAILED].carried == gate_verdict.BRANCH)
        calls: list[int] = []

        def late_environment(w: pathlib.Path, b: str, base: str) -> git_merge.Merged:   # the catch-up merge (step 4) is the second
            calls.append(1)
            return git_merge.Merged(incomplete=host_blocked) if len(calls) == 2 else merge_main(w, b, base)
        log, notes[:] = [], []
        rc_late_env = run_land(gh=fake_gh([], log), stamped=stamped, merge=late_environment)
        expect("land: the same arm at the catch-up merge while the landing queues: exit 2, MERGE NOT COMPLETED (while the "
               "pull request was being queued), nothing queued",
               rc_late_env == 2 and lines[-1].startswith(verdict_line.PREFIX + "MERGE NOT COMPLETED (while the pull request "
               "was being queued)") and not [a for a in log if a[:2] == ["pr", "merge"]] and not notes,
               f"{rc_late_env} {log} {lines[-1:]}")
        fix.git("reset", "--quiet", "--hard", fix_tip)

        # kb/Work PB5110: two landings that each ADD an entry to a registry add two FILES (one file per entry), which plain
        # git merges: main gains one entry, the branch merges it in and adds a second, then main adds a third.
        main_moves("entry-a.json", "{}" + chr(10))
        assert fetch_main(lw) is None
        rc_in = merge_main(lw, "fix", "refs/remotes/origin/main")
        (lw / "entry-ours.json").write_text("{}" + chr(10), encoding="utf-8", newline="\n")
        fix.git("add", "entry-ours.json")
        fix.git("commit", "--quiet", "-m", "the branch adds an entry")
        main_moves("entry-theirs.json", "{}" + chr(10))
        assert fetch_main(lw) is None
        plain = fix.run("merge", "--no-commit", "--no-ff", "refs/remotes/origin/main")
        fix.run("merge", "--abort")
        rc_files = merge_main(lw, "fix", "refs/remotes/origin/main")
        got = sorted(p.name for p in lw.glob("entry-*.json"))
        expect("land: both sides adding an entry to a registry is no conflict, in plain git and in merge_main (one file "
               "per entry; kb/Work PB5110)",
               rc_in.clean and plain.returncode == 0 and rc_files.clean
               and got == ["entry-a.json", "entry-ours.json", "entry-theirs.json"] and not dirty_paths(lw),
               f"{rc_in} {plain.returncode} {rc_files} {got}")
        fix.git("reset", "--quiet", "--hard", fix_tip)

        stamped = []
        rc_inactive =[run_land(state=st, stamped=stamped)
                       for st in (absent, lambda: (ruleset.DRIFT, "x"), lambda: (ruleset.SKIPPED, "offline"))]
        expect("land: the queue not ACTIVE (ABSENT, DRIFT or SKIPPED) is exit 8 before anything is merged, gated, "
               "stamped or pushed: main takes only queued pull requests (kb/Work PB3023 review R1-1)",
               rc_inactive == [EXIT_QUEUE_NOT_ACTIVE] * 3 and not stamped
               and fix.git("rev-parse", "HEAD") == fix_tip and "fix" not in scratch.git("ls-remote", "--heads", "origin")
               and lines[-1].startswith(verdict_line.PREFIX + "QUEUE NOT ACTIVE"), f"{rc_inactive} {lines[-1:]}")

        # kb/Work PB3612: the landing does not gate; it reads the record of the implementer's gate.
        stamped, notes[:] = [], []
        rc_untested = run_land(tested=unproved, stamped=stamped)
        expect("land: a tip no recorded GREEN local gate covers is exit 14, UNTESTED, before anything is merged: the "
               "report is told to send a finisher to gate it, the landing runs no gate, stamps nothing, and the branch "
               "is unchanged (kb/Work PB3612)",
               rc_untested == EXIT_UNTESTED and not stamped and fix.git("rev-parse", "HEAD") == fix_tip
               and len(notes) == 1 and notes[0].startswith("BLOCKED: enqueue — no local gate is recorded GREEN")
               and "build-local.ps1" in notes[0] and lines[-1].startswith(verdict_line.PREFIX + "UNTESTED"),
               f"{rc_untested} {notes} {lines[-1:]}")

        # THE EVIDENCE ITSELF (tested_locally), on planted verdict files in the branch's worktree.
        results_dir = lw / "TestResults" / "build-local"
        base_ref = "refs/remotes/origin/main"

        def gate_run(n: int, drop: tuple[str, ...] = (), **rec) -> None:
            """A planted gate run `n` with a verdict file: GREEN, the working tree equal to the head's tree, head = HEAD.
            `drop` names the fields an OLDER gate driver's record lacks."""
            d = results_dir / f"{n:06d}-20261029T000000Z"
            d.mkdir(parents=True, exist_ok=True)
            head_now = fix.git("rev-parse", "HEAD")
            record_ = {"schema": gate_runs.RECORD_SCHEMA, "verdict": "GREEN",
                       "line": "=== planted ===", "exit_code": 0, "head": head_now,
                       "tree": "T", "head_tree": "T", "lane": "full"}
            record_.update(rec)
            for key in drop:
                del record_[key]
            (d / "verdict.json").write_text(json.dumps(record_), encoding="utf-8", newline="\n")

        def seen() -> Tested:
            return tested_locally(lw, fix.git("rev-parse", "HEAD"), base_ref)
        none_yet = seen()
        gate_run(1)
        covered = seen()
        gate_run(2, verdict="RED")
        red_after = seen()          # a later RED does not unrecord an earlier GREEN of the same head
        shutil.rmtree(results_dir)
        gate_run(1, tree="T-dirty")
        dirty_run = seen()
        shutil.rmtree(results_dir)
        gate_run(1, lane="inert")
        inert_run = seen()
        gate_run(1)
        no_linux_record = seen()   # the record carries no `linux` key
        shutil.rmtree(results_dir)
        gate_run(1, exit_code=1)
        lying = seen()
        shutil.rmtree(results_dir)
        gate_run(1, head="0" * 40)
        elsewhere = seen()
        expect("tested_locally: a GREEN gate run of the committed head's own tree covers the tip (the inert lane's too, and "
               "a record that carries no Linux half: there is none to require, kb/Work PB4327), an earlier one survives a "
               "later RED; no run, a tree that was not the head's, a non-zero exit and a head the tip does not descend "
               "from are none (kb/Work PB3612)",
               not none_yet.ok and "no gate run" in none_yet.text and covered.ok and "GREEN local gate run" in covered.text
               and red_after.ok and not dirty_run.ok and "uncommitted" in dirty_run.text
               and inert_run.ok and not lying.ok and not elsewhere.ok and no_linux_record.ok,
               f"{none_yet} {covered} {red_after} {dirty_run} {inert_run} {no_linux_record} {lying} {elsewhere}")

        # a gate whose reds were the host running out (NOT RUN [host-exhausted]) judged nothing it left
        # unjudged, so it covers no tip: the landing refuses it exactly as it refuses a tip with no GREEN record.
        import gate_verdict  # noqa: PLC0415  (scripts/: the cause's one spelling)
        shutil.rmtree(results_dir)
        gate_run(1, verdict=gate_verdict.NOT_RUN_CAUSES["host-exhausted"].verdict, exit_code=2,
                 unjudged={"Conformance": ["N.Conf.A"]}, exhausted=["commit"])
        exhausted_run = seen()
        stamped, notes[:] = [], []
        rc_exhausted = run_land(tested=tested_locally, stamped=stamped)
        expect("tested_locally and land: a NOT RUN [host-exhausted] record is no GREEN record: the tip is UNTESTED, exit 14, "
               "before anything is merged or stamped (kb/Work PB5697)",
               not exhausted_run.ok and "host-exhausted" in exhausted_run.text and rc_exhausted == EXIT_UNTESTED
               and not stamped and fix.git("rev-parse", "HEAD") == fix_tip and lines[-1].startswith(verdict_line.PREFIX + "UNTESTED"),
               f"{exhausted_run} {rc_exhausted} {lines[-1:]}")

        # a record the BRANCH's older driver wrote (an older schema: no head_tree) is that
        # gate's AGE, never "uncommitted changes", and its remedy is merge-then-gate (gating the tip again with the same
        # driver writes the same record). A schema-3 record that DOES carry the fields (a gate that kept the
        # number) is current evidence; a dirty tree stays "uncommitted"; a RED is never "old".
        old_gate = {"schema": 3, "drop": ("head_tree",)}
        shutil.rmtree(results_dir)
        gate_run(1, **old_gate)
        pre_pb3612 = seen()
        shutil.rmtree(results_dir)
        gate_run(1, schema=3)
        schema3_current = seen()
        shutil.rmtree(results_dir)
        gate_run(1, schema=2)
        schema2 = seen()
        shutil.rmtree(results_dir)
        gate_run(1, tree="T-dirty")
        still_dirty = seen()
        gate_run(2, verdict="RED", **old_gate)
        red_not_old = seen()      # the newest run read RED: the remedy is about the newest GREEN one, which is dirty here
        shutil.rmtree(results_dir)
        # The remedy rides the BLOCKED line: an old driver's record -> merge first; a dirty tree -> gate the tip.
        stamped, notes[:] = [], []
        gate_run(1, **old_gate)
        rc_old = run_land(tested=tested_locally, stamped=stamped)
        old_notes = list(notes)
        shutil.rmtree(results_dir)
        notes[:] = []
        gate_run(1, tree="T-dirty")
        rc_dirty_land = run_land(tested=tested_locally, stamped=stamped)
        dirty_notes = list(notes)      # (the next block clears the run directory first)
        expect("tested_locally: a record written by a gate older than the lander (schema below the landable one, or no "
               "head_tree) is its own reason (the gate's age, never 'uncommitted changes') and stale; a schema-3 record "
               "that carries the fields is evidence; a dirty tree stays 'uncommitted' and not stale; a RED is never "
               "'old'; the BLOCKED line prescribes merge-then-gate for an old record and gate-the-tip for the others "
               "(kb/Work PB3660)",
               not pre_pb3612.ok and pre_pb3612.stale and "older than this lander" in pre_pb3612.text
               and "uncommitted" not in pre_pb3612.text and "head_tree" in pre_pb3612.text
               and schema3_current.ok and not schema3_current.stale
               and not schema2.ok and schema2.stale and "schema 2" in schema2.text
               and not still_dirty.ok and not still_dirty.stale and "uncommitted" in still_dirty.text
               and not red_not_old.ok and not red_not_old.stale and "uncommitted" in red_not_old.text
               and rc_old == EXIT_UNTESTED and len(old_notes) == 1 and "git merge origin/main" in old_notes[0]
               and "older than this lander" in old_notes[0] and "uncommitted" not in old_notes[0]
               and rc_dirty_land == EXIT_UNTESTED and len(dirty_notes) == 1 and REMEDY_GATE_TIP in dirty_notes[0]
               and "git merge" not in dirty_notes[0],
               f"{pre_pb3612} {schema3_current} {schema2} {still_dirty} {red_not_old} "
               f"{old_notes} {dirty_notes}")

        # a gate that is RUNNING (its worktree gate lock is held) is the gate lock's answer, asked
        # before the record is read, so it holds the landing WHATEVER record exists: an older GREEN record
        # can cover the tip and the landing would merge main into the worktree under the running gate, which then reads RED. The
        # reader is the lock, never the run's gate.pid (Windows reuses a dead gate's process id).
        shutil.rmtree(results_dir)
        tip_before = fix.git("rev-parse", "HEAD")
        owed = results_dir / "000002-20261029T000000Z"
        gate_run(1)                                       # an OLDER GREEN record that covers the tip ...
        owed.mkdir(parents=True)
        gate_runs.write_pid(owed, os.getpid())                 # ... and a newer run: this very process, alive, no verdict yet
        died = seen()                                     # ... but no gate lock is held: a gate that died
        died_busy = gate_busy(lw)
        notes[:] = []
        gate_lock = gate_host.Host(lw).lock_path()
        with capacity.ExclusiveLock.try_take(gate_lock, f"gate {lw} (pid 4243, since T{gate_runs.RUN_LABEL}{owed})"):
            running_now = gate_busy(lw)
            stamped = []
            rc_owed = run_land(tested=tested_locally, stamped=stamped)
            owed_line, owed_notes, owed_stamped = lines[-1], list(notes), list(stamped)
            owed_tip, owed_dirty = fix.git("rev-parse", "HEAD"), dirty_paths(lw)
            behind = fix.run("merge-base", "--is-ancestor", "origin/main", "HEAD").returncode != 0
        expect("land: a gate of the worktree RUNNING (its gate lock is held) is exit 12, GATE BUSY, even with an older "
               "GREEN record covering the tip: nothing merged, stamped, queued or reported, the branch unchanged, the "
               "line naming the run that runs; a run with no verdict whose gate.pid names a live process but whose gate "
               "lock is free is a gate that died, never busy (the older record still covers the tip) (kb/Work PB3662, "
               "PB4204)",
               running_now == f"the gate run {owed.name} of this worktree is running" and rc_owed == EXIT_GATE_BUSY
               and not owed_stamped and not owed_notes and owed_tip == tip_before and not owed_dirty and behind
               and owed_line.startswith(verdict_line.PREFIX + f"GATE BUSY — the gate run {owed.name} of this worktree is running")
               and died_busy == "" and died.ok and "gate run 000001" in died.text,
               f"{running_now!r} {rc_owed} {owed_line} {died_busy!r} {died} {owed_notes}")
        # the window between `build-local` making the run directory and its child taking the gate lock. The
        # lock is free there, yet a gate is coming: the launcher's spawn record names the live child, so the landing waits
        # for it (exit 12, GATE BUSY) instead of dispatching a finisher to gate a tip whose gate is about to run.
        shutil.rmtree(results_dir)
        young = results_dir / f"000001-{dt.datetime.now(dt.timezone.utc):%Y%m%dT%H%M%SZ}"
        young.mkdir(parents=True)
        gate_runs.write_spawn(young, os.getpid())              # the child the launcher spawned: alive
        starting_now = gate_busy(lw)
        notes[:] = []
        rc_starting = run_land(tested=tested_locally, stamped=[])
        starting_notes = list(notes)
        child = subprocess.Popen([sys.executable, "-c", "pass"])
        child.wait()
        gate_runs.write_spawn(young, child.pid)                # ... and the child that died before its lock
        gone_early = gate_busy(lw)
        gone_seen = seen()
        expect("land: a gate run that is STARTING (spawned moments ago, its child alive, the gate lock not yet taken) is "
               "exit 12, GATE BUSY, never exit 14 (no finisher gates a tip whose gate is about to run); the same run "
               "whose spawned child is gone is a gate that died (no gate is busy, and the run is no record) (kb/Work "
               "PB3707)",
               starting_now == f"the gate run {young.name} of this worktree is starting" and rc_starting == EXIT_GATE_BUSY
               and not starting_notes and gone_early == "" and not gone_seen.ok and "died without one" in gone_seen.text,
               f"{starting_now!r} {rc_starting} {starting_notes} {gone_early!r} {gone_seen}")
        shutil.rmtree(results_dir)
        gate_run(1)
        gated_head = fix.git("rev-parse", "HEAD")
        main_moves("m1.txt", "main moves after the branch was gated")
        assert fetch_main(lw) is None
        merge_main(lw, "fix", base_ref)
        (lw / "DEVLOG").mkdir(exist_ok=True)
        (lw / "DEVLOG" / "pending-fix.md").write_text("## PB1: the fix\n\nWhy the fix.\n", encoding="utf-8", newline="\n")
        fix.git("add", "DEVLOG")
        fix.git("commit", "--quiet", "-m", "the entry")
        after_main = seen()
        # a commit that changes only a register note (the work.py check and the audits the landing runs
        # read it) is mechanical like the DEVLOG entry; the same note with a source file beside it is the branch's own
        (lw / "kb" / "Work").mkdir(parents=True)
        (lw / "kb" / "Work" / "PB1.md").write_text("a note\n", encoding="utf-8", newline="\n")
        fix.git("add", "kb")
        fix.git("commit", "--quiet", "-m", "a note, nothing else")
        after_note = seen()
        (lw / "kb" / "Work" / "PB1.md").write_text("a note, changed\n", encoding="utf-8", newline="\n")
        fix.git("add", "kb")
        (lw / "with-note.txt").write_text("a source file", encoding="utf-8", newline="\n")
        fix.git("add", "with-note.txt")
        fix.git("commit", "--quiet", "-m", "a note and a file")
        after_note_and_file = seen()
        fix.git("reset", "--quiet", "--hard", "HEAD~1")
        own_commit("after-gate.txt")
        after_commit = seen()
        expect("tested_locally: the gated head still covers the tip after main's commits, a clean merge of main, a "
               "DEVLOG-only commit and a register-note-only commit (the review's coverage rule), and no longer after a "
               "commit of the branch's own, a note with a source file among them",
               after_main.ok and gated_head[:12] in after_main.text and after_note.ok
               and gated_head[:12] in after_note.text and not after_note_and_file.ok
               and "not all main's" in after_note_and_file.text and not after_commit.ok
               and "not all main's" in after_commit.text, f"{after_main} {after_note} {after_note_and_file} {after_commit}")
        shutil.rmtree(results_dir)
        fix.git("reset", "--quiet", "--hard", fix_tip)

        # THE LANDING GATES NOTHING, a lane's tip included. A lane MANDATORY-PRACTICES I10 does not review
        # (`--lane registrar`) gates its own tip like any branch; with no record it is exit 14, before anything is merged.
        stamped, notes[:] = [], []
        rc_lane_untested = run_land(lane="registrar", tested=unproved, stamped=stamped)
        expect("land: a lane no one reviews, with no recorded gate, is exit 14 UNTESTED like any branch (the landing gates "
               "nothing, kb/Work PB4331): nothing merged or stamped, the report told the lane gates its own tip",
               rc_lane_untested == EXIT_UNTESTED and not stamped and fix.git("rev-parse", "HEAD") == fix_tip
               and len(notes) == 1 and "The registrar lane gates its own tip" in notes[0]
               and lines[-1].startswith(verdict_line.PREFIX + "UNTESTED"), f"{rc_lane_untested} {notes} {lines[-1:]}")

        # THE LINUX EVIDENCE OF A CHANGE THAT TOUCHES A SCRIPT (`linux_tested`, step 1d), on branches of its own: `lin`
        # adds a script and carries the record's writer. The gate's evidence is planted GREEN and the Linux record is
        # the real reader's, over record files planted where the tool writes them. Each landing here is a dry run: it
        # ends at the evidence, and a refusal is the same refusal.
        lin = scratch.worktree(root / "lin-wt", branch="lin", start="origin/main")
        lin.commit("the branch touches a script", {"scripts/tool.py": "x = 1\n", linux_gate_record.WRITER: "# planted\n"})
        lin_tip = lin.git("rev-parse", "HEAD")
        lin_results = lin.path / linux_gate_record.LINUX_GATE_RESULTS
        green_legs = {"selftests": "GREEN", "repo-drift": "GREEN", "inert-watch": "GREEN"}

        def linux_run(head: str, verdict: str = "GREEN (legs selftests repo-drift inert-watch; HEAD 0)",
                      legs: dict[str, str] = green_legs) -> None:
            """The record a Linux run of `lin`'s worktree left: the head it tested, its verdict, its legs' statuses."""
            lin_results.mkdir(parents=True, exist_ok=True)
            for old in lin_results.iterdir():
                old.unlink()
            for leg, status in legs.items():
                (lin_results / f"{leg}{linux_gate_record.STATUS_SUFFIX}").write_text(status + "\n", encoding="utf-8",
                                                                                    newline="\n")
            linux_gate_record.write(lin_results, head, f"{linux_gate_record.PREFIX}{verdict} ===")

        def land_lin(of: ScratchRepo = lin, name: str = "lin") -> tuple[int, list[str], list[str]]:
            """A dry-run landing of the branch -> (its exit, the report lines it wrote, its last two lines said)."""
            notes[:] = []
            rc = run_land(branch=name, wtree=of.path, dry_run=True, linux=linux_tested)
            return rc, list(notes), lines[-2:]

        def lin_commits(message: str, path: str, text: str) -> str:
            """One commit of `lin` that changes `path` alone (the worktree's planted results stay untracked) -> the tip."""
            lin.write({path: text})
            lin.git("add", path)
            lin.git("commit", "--quiet", "-m", message)
            return lin.git("rev-parse", "HEAD")

        rc_no_linux, no_linux_notes, no_linux_said = land_lin()
        expect("land: a change that touches a script, with no Linux run recorded, is exit 14 UNTESTED ON LINUX before "
               "anything is merged, the report naming the run",
               rc_no_linux == EXIT_UNTESTED and lin.git("rev-parse", "HEAD") == lin_tip and len(no_linux_notes) == 1
               and no_linux_notes[0].startswith("BLOCKED: enqueue — no Linux run is recorded GREEN at this tip")
               and "scripts/linux_gate_record.py" in no_linux_notes[0]
               and f"Run `{linux_gate_record.COMMAND}`" in no_linux_notes[0]
               and no_linux_said[-1].startswith(verdict_line.PREFIX + "UNTESTED ON LINUX"),
               f"{rc_no_linux} {no_linux_notes} {no_linux_said}")
        linux_run(lin_tip)
        rc_linux, linux_notes, linux_said = land_lin()
        expect("land: a change that touches a script lands on the GREEN Linux run recorded at its tip",
               rc_linux == 0 and not linux_notes
               and f"{lin_tip[:12]} is covered by the GREEN Linux run at {lin_tip[:12]}" in linux_said[0]
               and linux_said[-1].startswith(verdict_line.PREFIX + "DRY RUN"), f"{rc_linux} {linux_notes} {linux_said}")
        plain = scratch.worktree(root / "plain-wt", branch="plain", start="origin/main")
        plain.commit("the branch touches no script", {"notes.txt": "a note\n"})
        rc_plain, plain_notes, plain_said = land_lin(plain, "plain")
        expect("land: a change that touches no script owes no Linux run and lands with none",
               rc_plain == 0 and not plain_notes and linux_tested(plain.path, plain.git("rev-parse", "HEAD")) is None
               and not any("Linux" in s for s in plain_said), f"{rc_plain} {plain_notes} {plain_said}")
        linux_run(lin_tip, "RED (failed or not run: selftests; HEAD 0; logs in TestResults/linux-gate/)",
                  {**green_legs, "selftests": "RED"})
        rc_linux_red, linux_red_notes, _ = land_lin()
        red_reading = linux_tested(lin.path, lin_tip)
        expect("land: a Linux run recorded RED at the tip is exit 14, a finisher's: the report says the run is red and "
               "names the legs' logs, never the run to make again",
               rc_linux_red == EXIT_UNTESTED and red_reading.red and "The run is RED" in linux_red_notes[0]
               and "it read RED (failed or not run: selftests" in linux_red_notes[0]
               and f"Run `{linux_gate_record.COMMAND}`" not in linux_red_notes[0], f"{rc_linux_red} {linux_red_notes}")
        linux_run(lin_tip, "GREEN (legs unit inert-watch; HEAD 0)", {"unit": "GREEN", "inert-watch": "GREEN"})
        rc_other_legs, other_legs_notes, _ = land_lin()
        expect("land: a GREEN Linux run of other legs is no proof: it did not run what a landing asks for",
               rc_other_legs == EXIT_UNTESTED and "it did not run selftests, repo-drift GREEN" in other_legs_notes[0]
               and f"Run `{linux_gate_record.COMMAND}`" in other_legs_notes[0], f"{rc_other_legs} {other_legs_notes}")
        linux_gate_record.record_path(lin.path).write_text("{", encoding="utf-8", newline="\n")
        rc_torn, torn_notes, _ = land_lin()
        expect("land: a record file that is no record is said, never read as a run",
               rc_torn == EXIT_UNTESTED and "is no record of a Linux run" in torn_notes[0], f"{rc_torn} {torn_notes}")
        # The coverage rule is the gate record's own: a register-only commit after the run is covered, a commit that
        # changes the script is not.
        linux_run(lin_tip)
        noted_tip = lin_commits("a note of the register", "kb/Work/PB1.md", "---\nid: PB1\n---\n")
        rc_noted, noted_notes, noted_said = land_lin()
        lin_commits("the script changes", "scripts/tool.py", "x = 2\n")
        rc_moved_on, moved_on_notes, _ = land_lin()
        expect("land: the GREEN Linux run at an older head covers a tip whose later commits are register-only, and "
               "does not cover a later change of the script",
               rc_noted == 0 and f"{noted_tip[:12]} is covered by the GREEN Linux run at {lin_tip[:12]}" in noted_said[0]
               and rc_moved_on == EXIT_UNTESTED and f"its Linux run tested {lin_tip[:12]}" in moved_on_notes[0],
               f"{rc_noted} {noted_notes} {noted_said} {rc_moved_on} {moved_on_notes}")
        # A branch that never carried the record's writer owes no run: its own tool can leave no record. One whose
        # merge base carries the writer is held to the record, the writer deleted from its tip or not.
        early = scratch.worktree(root / "early-wt", branch="early", start="origin/main")
        early.commit("a branch cut before the tool wrote a record touches a script", {"scripts/tool.py": "x = 1\n"})
        rc_early, early_notes, early_said = land_lin(early, "early")
        expect("land: a branch that carries the record's writer neither at its tip nor at its merge base owes no Linux "
               "run, and the landing says so",
               rc_early == 0 and not early_notes and "was cut before the Linux tool wrote a record" in early_said[0]
               and early_said[-1].startswith(verdict_line.PREFIX + "DRY RUN"), f"{rc_early} {early_notes} {early_said}")
        carried = ScratchRepo.init(root / "carried")
        carried.commit("main carries the record's writer", {linux_gate_record.WRITER: "# planted\n"})
        carried.git("update-ref", git_batch.BASE, "HEAD")
        carried.commit("the branch deletes the writer and touches a script",
                       {linux_gate_record.WRITER: None, "scripts/tool.py": "x = 1\n"})
        dropped = linux_tested(carried.path, carried.git("rev-parse", "HEAD"))
        expect("linux_tested: a branch whose merge base carries the record's writer is held to the record, though its "
               "tip deleted the writer",
               dropped is not None and not dropped.ok and "no Linux run of the worktree" in dropped.text, f"{dropped}")
        rc_planted = run_land(branch="lin", wtree=lin.path, dry_run=True)
        expect("land: the Linux evidence is a collaborator like the gate's (a planted reader decides)",
               rc_planted == 0, f"{rc_planted} {lines[-1:]}")
        notes[:] = []

        # a second `land` of a branch whose first still runs is REFUSED at the land lock (exit 13): it
        # touches nothing (no gate, no stamp, no report line), a dry run takes no lock, and every outcome releases it.
        stamped, notes[:] = [], []
        first = capacity.ExclusiveLock.try_take(land_lock_path(lw), "enqueue.py land fix (pid 4242, started 2026-10-24T11:00:00)")
        try:
            rc_second = run_land(stamped=stamped)
            second_line = lines[-1]
            rc_dry_beside = run_land(dry_run=True)
        finally:
            first.release()
        (lw / "stray.txt").write_text("uncommitted", encoding="utf-8", newline="\n")
        rc_early = run_land()      # ends early, REFUSED (dirty): its lock must be released
        (lw / "stray.txt").unlink()
        again = capacity.ExclusiveLock.try_take(land_lock_path(lw), "probe")
        free_after = again is not None
        if again is not None:
            again.release()
        expect("land: a second land of a branch whose first still runs is REFUSED at the land lock, exit 13, naming the "
               "holder: nothing gated, stamped or reported (kb/Work PB3310); a dry run takes no lock; an early outcome "
               "releases it",
               rc_second == EXIT_LAND_BUSY and not stamped and not notes
               and second_line.startswith(verdict_line.PREFIX + "REFUSED — another land of fix runs (enqueue.py land fix (pid 4242")
               and rc_dry_beside == 0 and rc_early == 2 and free_after,
               f"{rc_second} {second_line} {rc_dry_beside} {rc_early} {free_after} {notes}")

        # THE WORKTREE LEASE (DESIGN-landing-pipeline.md section 9.1): a landing in a worktree another holder's live lease holds (a lane's
        # finisher at work) is exit 13 and touches nothing; handed that lease, it nests over it and gives it back.
        stamped, notes[:] = [], []
        job = worktree_lease.take(lw, "job", "review-lane F1", "conflict finisher",
                                  worktree_lease.heartbeat_file(lw, "F1"), coord_dir=root / "lease-coord")
        try:
            rc_leased = run_land(stamped=stamped)
            leased_line = lines[-1]
            kept = worktree_lease.Lease.parse(worktree_lease.read_reason(lw)) == job
            rc_dry_leased = run_land(dry_run=True, lease=job.id)
            back = worktree_lease.Lease.parse(worktree_lease.read_reason(lw)) == job
        finally:
            worktree_lease.release(lw, job.id)
        expect("land: a worktree leased to another holder is REFUSED, exit 13, naming the holder, and the lease is left as "
               "it was; a landing handed the lease writes it back when it ends",
               rc_leased == EXIT_LAND_BUSY and not stamped and not notes and kept and back
               and "leased to another holder" in leased_line and "review-lane F1" in leased_line
               and rc_dry_leased == 0, f"{rc_leased} {leased_line} {kept} {rc_dry_leased} {back}")

        prs, log = [], []
        measured: list[tuple[pathlib.Path, str, int]] = []
        rc_q = run_land(gh=fake_gh(prs, log), measure=lambda w, b, n, f: measured.append((w, b, n)))
        create = next((a for a in log if a[:2] == ["pr", "create"]), [])
        expect("land: a tested tip opens one pull request titled from the DEVLOG entry, whose body carries the entry "
               "and the commits, and queues it, with no gate run by the landing (kb/Work PB3612)",
               rc_q == 0 and create and create[create.index("--title") + 1] == "DEVLOG 42: PB1: the fix"
               and "Why it was wrong." in pathlib.Path(create[create.index("--body-file") + 1]).read_text(encoding="utf-8")
               and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED"), f"{rc_q} {create} {lines[-3:]}")
        expect("land: the queued pull request is measured once, in the branch's worktree (kb/Work PB3028)",
               len(measured) == 1 and measured[0][0] == lw and measured[0][1] == "fix",
               str(measured))
        # FIX FIRST through `land` (kb/Work PB5483): an unstated cause is refused before the land lock, the merge or the
        # stamp; a non-ACTIVE queue still refuses (exit 8); a stated one keeps every guard and jumps.
        stamped, notes[:] = [], []
        tip_before_first = fix.git("rev-parse", "HEAD")
        rc_no_cause = run_land(stamped=stamped, fix_first="please hurry")
        no_cause_line = lines[-1]
        rc_first_inactive = run_land(state=absent, stamped=stamped, fix_first="run 19283746501")
        land_q, land_log, land_measured = ["40"], [], []
        rc_land_first = run_land(gh=queue_gh(land_q, land_log, prs, fix.git("rev-parse", "HEAD")),
                                 fix_first="run 19283746501", measure=lambda w, b, n, f: land_measured.append(f))
        expect("land --fix-first: an unstated cause is exit 2 REFUSED before anything is merged, stamped or queued; the "
               "queue not ACTIVE is still exit 8; a stated cause lands through every guard and is enqueued at the FRONT, "
               "its verdict line and its record saying so (kb/Work PB5483)",
               rc_no_cause == 2 and "names no red" in no_cause_line and not stamped and not notes
               and fix.git("rev-parse", "HEAD") == tip_before_first and rc_first_inactive == EXIT_QUEUE_NOT_ACTIVE
               and rc_land_first == 0 and land_q[0] == "17"
               and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED — fix first, at the FRONT")
               and len(land_measured) == 1 and land_measured[0]["jumped"] is True,
               f"{rc_no_cause} {no_cause_line} {rc_first_inactive} {rc_land_first} {land_q} {lines[-1:]} {land_measured}")
        rc_again = run_land(gh=fake_gh(prs, []), checks=lambda w, s, b: 6)
        expect("land: a landing check's refusal keeps its own code",
               rc_again == 6, f"{rc_again}")

        # kb/Work PB3023 the queue merges another pull request while the landing stamps and queues.
        moved_tip, log = own_commit("f.txt"), []
        stamper_inner = stamper([])
        moved: list[int] = []

        def stamp_while_main_moves(w: pathlib.Path, b: str) -> int:
            if not moved:
                moved.append(1)
                main_moves("g.txt", "g")
            return stamper_inner(w, b)
        rc_moved = land(root, "fix", lw, review=reviewed, tested=proved, gh=fake_gh(prs, log), state=active,
                        checks=lambda w, s, b: 0, stamp=stamp_while_main_moves, blocked=record,
                        say=lines.append)
        head = fix.git("rev-parse", "HEAD")
        expect("land: main moving while the landing queues is merged in again WITHOUT any gate and the branch is queued "
               "on the new main (kb/Work PB3023 review R1-2)",
               rc_moved == 0 and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED")
               and fix.run("merge-base", "--is-ancestor", "refs/remotes/origin/main", head).returncode == 0
               and fix.run("merge-base", "--is-ancestor", moved_tip, head).returncode == 0
               and scratch.git("ls-remote", "origin", "refs/heads/fix").split()[:1] == [head]
               and [a[:2] for a in log] == [["pr", "list"], ["pr", "merge"]], f"{rc_moved} {log}")

        clash_after, log, notes[:] = own_commit("h.txt"), [], []
        moved.clear()
        stamper_late = stamper([])

        def stamp_while_main_clashes(w: pathlib.Path, b: str) -> int:
            if not moved:
                moved.append(1)
                main_moves("h.txt", "main's h")
            return stamper_late(w, b)
        rc_late = land(root, "fix", lw, review=reviewed, tested=proved, gh=fake_gh(prs, log), state=active,
                       checks=lambda w, s, b: 0, stamp=stamp_while_main_clashes,
                       blocked=record, say=lines.append)
        expect("land: a conflict bringing the moved main in while the landing queues is exit 4: the merge is aborted, the "
               "branch unchanged, the report told, and nothing queued",
               rc_late == EXIT_CONFLICT and not [a for a in log if a[:2] == ["pr", "merge"]]
               and not dirty_paths(lw) and notes and "while the pull request was being queued" in notes[-1]
               and "h.txt" in notes[-1], f"{rc_late} {log} {notes[-1:]}")
        fix.git("reset", "--quiet", "--hard", head)

        # A merge of main that changed a file the branch also changes (a true textual merge
        # in a shared file) is not re-gated: the merge group is the first run of
        # the merged tree (the rule of CLAUDE.md Testing), so the landing merges, stamps and queues it like any other.
        main_moves("shared.txt", chr(10).join(f"line {i}" for i in range(1, 10)) + chr(10))
        assert fetch_main(lw) is None
        merge_main(lw, "fix", base_ref)
        (lw / "shared.txt").write_text(chr(10).join(["the branch's line 1", *(f"line {i}" for i in range(2, 10))]) + chr(10),
                                       encoding="utf-8", newline="\n")
        fix.git("commit", "--quiet", "-am", "the branch edits the top of shared.txt")
        main_moves("shared.txt", chr(10).join([*(f"line {i}" for i in range(1, 9)), "main's line 9"]) + chr(10))
        assert fetch_main(lw) is None
        before_merge, log, said_before = fix.git("rev-parse", "HEAD"), [], len(lines)
        rc_overlap = run_land(gh=fake_gh(prs, log))
        merged_tip = fix.git("rev-parse", "HEAD")
        expect("land: bringing main in over a file the branch also changes (a clean textual merge in shared.txt) runs no "
               "gate: the merged head is merged, stamped and queued, the merge group its first run (kb/Work PB4331)",
               rc_overlap == 0 and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED")
               and fix.run("merge-base", "--is-ancestor", before_merge, merged_tip).returncode == 0
               and fix.run("merge-base", "--is-ancestor", "refs/remotes/origin/main", merged_tip).returncode == 0
               and "main's line 9" in (lw / "shared.txt").read_text(encoding="utf-8")
               and not [ln for ln in lines[said_before:] if "gating" in ln or "GATE" in ln.split("ENQUEUE:")[-1]],
               f"{rc_overlap} {lines[said_before:]}")

        # ── the review before the landing (MANDATORY-PRACTICES I10; kb/Work PB3023) ───────────────────
        scratch.git("fetch", "--quiet", "origin")
        rev = scratch.worktree(root / "rev-wt", branch="rev", start="origin/main")
        rw = rev.path
        (rw / "r.txt").write_text("the reviewed work", encoding="utf-8", newline="\n")
        rev.git("add", "r.txt")
        rev.git("commit", "--quiet", "-m", "the reviewed work")
        rdir = root / "reports"
        rdir.mkdir()
        report = rdir / "w9a-PB1-report.md"

        def stamp_report(verdict: str) -> None:
            tail = " 1 w9a-review-r1 {} f.jsonl" if verdict == "FINDINGS" else " w9a-review-r1 {}"
            report.write_text(f"Status: DONE\n**Review:** {verdict}{tail.format(rev.git('rev-parse', 'HEAD'))}\n"
                              f"Branch: rev\n\n## Rows\n", encoding="utf-8", newline="\n")
        stamp_report("CLEAN")
        base_ref = "refs/remotes/origin/main"
        at_review = review_gate("rev", rw, base_ref, rdir)
        (wt / "m.txt").write_text("main moves after the review", encoding="utf-8", newline="\n")
        scratch.git("switch", "--quiet", "main")
        scratch.git("add", "m.txt")
        scratch.git("commit", "--quiet", "-m", "main moves after the review")
        scratch.git("push", "--quiet", "origin", "main")
        rev.git("fetch", "--quiet", "origin")
        rev.git("merge", "--quiet", "--no-edit", base_ref)
        (rw / "DEVLOG").mkdir()
        (rw / "DEVLOG" / "pending-rev.md").write_text("## PB1: rev\n\nWhy rev.\n", encoding="utf-8", newline="\n")
        rev.git("add", "DEVLOG")
        rev.git("commit", "--quiet", "-m", "the entry")
        mechanical_only = review_gate("rev", rw, base_ref, rdir)
        (rw / "kb" / "Work").mkdir(parents=True)
        (rw / "kb" / "Work" / "PB1.md").write_text("a note\n", encoding="utf-8", newline="\n")
        rev.git("add", "kb")
        rev.git("commit", "--quiet", "-m", "a note, nothing else")
        note_only = review_gate("rev", rw, base_ref, rdir)
        expect("review: a tip that moved after its CLEAN review only by main's commits, a clean merge of main, a "
               "DEVLOG-only commit and a register-note-only commit (kb/Work PB3849) is still covered by it",
               at_review is None and mechanical_only is None and note_only is None,
               f"{at_review} / {mechanical_only} / {note_only}")

        (wt / "m2.txt").write_text("main moves again", encoding="utf-8", newline="\n")
        scratch.git("add", "m2.txt")
        scratch.git("commit", "--quiet", "-m", "main moves again")
        scratch.git("push", "--quiet", "origin", "main")
        rev.git("fetch", "--quiet", "origin")
        rev.git("merge", "--quiet", "--no-commit", base_ref)
        (rw / "r.txt").write_text("a hand edit inside the merge", encoding="utf-8", newline="\n")
        rev.git("add", "r.txt")
        rev.git("commit", "--quiet", "--no-edit")
        hand_merge = review_gate("rev", rw, base_ref, rdir) or ""
        rev.git("reset", "--quiet", "--hard", "HEAD~1")
        (rw / "fix.txt").write_text("a finisher's fix", encoding="utf-8", newline="\n")
        rev.git("add", "fix.txt")
        rev.git("commit", "--quiet", "-m", "a finisher's fix")
        notes[:] = []
        rc_unreviewed = run_land(branch="rev", wtree=rw, review=lambda b, w, base: review_gate(b, w, base, rdir),
                                 )
        expect("review: a commit after the CLEAN review that is not mechanical (a finisher's fix, a hand-resolved "
               "merge) is exit 11 before anything is merged or gated, the report told why",
               "after the CLEAN review" in hand_merge and rc_unreviewed == EXIT_UNREVIEWED
               and notes and notes[-1].startswith("BLOCKED:") and lines[-1].startswith(verdict_line.PREFIX + "UNREVIEWED"),
               f"{hand_merge!r} {rc_unreviewed} {notes[-1:]} {lines[-1:]}")

        stamp_report("FINDINGS")
        findings = review_gate("rev", rw, base_ref, rdir) or ""
        report.unlink()
        no_report = review_gate("rev", rw, base_ref, rdir) or ""
        rc_lane = run_land(branch="rev", wtree=rw, review=lambda b, w, base: review_gate(b, w, base, rdir),
                           lane="registrar")
        expect("review: a FINDINGS stamp or no report is unreviewed; only a lane I10 does not review, named with "
               "--lane, lands without a stamp",
               "FINDINGS" in findings and "--lane" in no_report and rc_lane == 0,
               f"{findings!r} {no_report!r} {rc_lane}")

        # ── a merged predecessor's open pull request ──────────────────────────────────────────────
        # `succ` merged `pred`, whose entry 0050 was stamped when its pull request #701 was queued; #701 is still open,
        # so `succ` adds two stamped entries (0050 and its own 0051) and has no single one to title its pull request.
        assert fetch_main(wt) is None
        pred = scratch.worktree(root / "pred-wt", branch="pred", start="origin/main")
        (pred.path / "DEVLOG").mkdir()
        (pred.path / "DEVLOG" / "0050-pb9-the-predecessor.md").write_text(
            "## Entry 50 — 2026-10-24 10:00 PDT — PB9: the predecessor\n\nWhy the predecessor.\n", encoding="utf-8", newline="\n")
        pred.git("add", "DEVLOG")
        pred.git("commit", "--quiet", "-m", "the predecessor, stamped and queued as #701")
        pred_tip = pred.git("rev-parse", "HEAD")
        succ = scratch.worktree(root / "succ-wt", branch="succ", start="origin/main")
        succ.git("merge", "--quiet", "--no-edit", "pred")
        own_before_stamp = succ.git("rev-parse", "HEAD")
        (succ.path / "DEVLOG" / "pending-successor.md").write_text("## PB9: the successor\n\nWhy the successor.\n",
                                                                    encoding="utf-8", newline="\n")
        succ.git("add", "DEVLOG")
        succ.git("commit", "--quiet", "-m", "the successor's entry")

        def stamp_successor(w: pathlib.Path, b: str) -> int:
            if not (w / "DEVLOG" / "0051-pb9-the-successor.md").is_file():
                for pending in (w / "DEVLOG").glob("pending-*.md"):
                    pending.unlink()
                (w / "DEVLOG" / "0051-pb9-the-successor.md").write_text(
                    "## Entry 51 — 2026-10-24 10:30 PDT — PB9: the successor\n\nWhy the successor.\n", encoding="utf-8", newline="\n")
                ScratchRepo(w).git("add", "DEVLOG")
                ScratchRepo(w).git("commit", "--quiet", "-m", "DEVLOG 51: stamp the entry")
            return 0

        def listing_gh(listed: list[tuple[int, str, str, list[str]]], log: list[list[str]], fail: bool = False) -> Gh:
            """GitHub as `open_predecessors` reads it: `pr list --json PR_LIST_FIELDS`, each pull
            request's number, branch, current head and the files it changes, and queue_facts.read's two calls (the
            repository and the one GraphQL query: every listed pull request has auto-merge on, as the queueing leaves it).
            Any other call is the queue's: answered like fake_gh."""
            def gh(args: list[str]) -> tuple[int, str, str]:
                log.append(list(args))
                if args[:2] == ["pr", "list"] and PR_LIST_FIELDS in args:
                    return (1, "", "GraphQL: rate limited") if fail else (0, json.dumps(
                        [{"number": n, "headRefName": h, "headRefOid": o, "files": [{"path": f} for f in files]}
                         for n, h, o, files in listed]), "")
                if args[:2] in (["repo", "view"], ["api", "graphql"]):
                    return queue_facts.fake([queue_facts.node(n, h, o, auto="2026-10-25T10:00:00Z")
                                             for n, h, o, _files in listed])(args)
                return fake_gh([], log)(args)
            return gh
        pred_files = ["DEVLOG/0050-pb9-the-predecessor.md"]
        own_pr = (702, "succ", own_before_stamp, pred_files)   # a bounce's pull request: the branch's own, never a predecessor
        succ_land = lambda gh, **kw: land(   # noqa: E731
            root, "succ", succ.path, review=reviewed, tested=proved, gh=gh, state=active, checks=lambda w, s, b: 0,
            stamp=stamp_successor, blocked=record, say=lines.append, **kw)
        notes[:] = []
        log_wait: list[list[str]] = []
        rc_wait = succ_land(listing_gh([(701, "pred", pred_tip, pred_files), own_pr], log_wait))
        wait_line, tip_wait = lines[-1], succ.git("rev-parse", "HEAD")
        asked, problem_wait = open_predecessors(succ.path, base_ref, "succ", gh=listing_gh([(701, "pred", pred_tip, pred_files), own_pr], []))
        expect("land: a branch carrying the stamped entry of a merged predecessor whose pull request is still OPEN into "
               "main (and the branch's own pull request, which is none) waits: exit 15, PREDECESSOR QUEUED naming the "
               "pull request, with nothing pushed, opened or queued and no report line (kb/Work PB3145)",
               rc_wait == EXIT_PREDECESSOR_QUEUED and wait_line.startswith(verdict_line.PREFIX + "PREDECESSOR QUEUED")
               and "#701" in wait_line and "#702" not in wait_line and not notes
               and not [a for a in log_wait if a[:2] in (["pr", "create"], ["pr", "merge"])]
               and "succ" not in scratch.git("ls-remote", "--heads", "origin")
               and asked == {701: ["0050-pb9-the-predecessor.md"]} and not problem_wait,
               f"{rc_wait} {wait_line} {notes} {log_wait} {asked} {problem_wait}")
        # Review #701's head MOVED after the successor merged it (a bounce re-landed with newer main): the new head
        # is no ancestor of the successor, and the entry the successor carries is still #701's. The files GitHub lists
        # for its current head say so; a pull request that lists no such file owns nothing.
        pred.git("commit", "--quiet", "--allow-empty", "-m", "the predecessor's bounce re-landed with newer main")
        pred_moved = pred.git("rev-parse", "HEAD")
        moved, problem_moved = open_predecessors(succ.path, base_ref, "succ",
                                                 gh=listing_gh([(701, "pred", pred_moved, pred_files)], []))
        stranger, _ = open_predecessors(succ.path, base_ref, "succ",
                                        gh=listing_gh([(703, "other", pred_moved, ["README.md"])], []))
        rc_moved = succ_land(listing_gh([(701, "pred", pred_moved, pred_files), own_pr], []))
        moved_line = lines[-1]
        expect("land: a predecessor whose pull request head MOVED after the branch merged it (no ancestor of the branch "
               "now) still owns the entry it carried, by the files GitHub lists for its current head: exit 15, not "
               "exit 6; a pull request that lists no such file owns nothing (review R1-2)",
               pred_moved != pred_tip and moved == {701: ["0050-pb9-the-predecessor.md"]} and not problem_moved
               and stranger == {} and rc_moved == EXIT_PREDECESSOR_QUEUED
               and moved_line.startswith(verdict_line.PREFIX + "PREDECESSOR QUEUED"),
               f"{moved} {problem_moved} {stranger} {rc_moved} {moved_line}")
        rc_unread = succ_land(listing_gh([], [], fail=True))
        unread_line = lines[-1]
        rc_closed = succ_land(listing_gh([own_pr], []))
        closed_line = lines[-1]
        expect("land: GitHub that cannot list the open pull requests is exit 9 (retried once by the lane), never a wait; a "
               "predecessor whose pull request is no longer open (closed unmerged) leaves two stamped entries and no "
               "pull request to wait for: exit 6, NO ENTRY, as before (kb/Work PB3145)",
               rc_unread == EXIT_GITHUB and "could not be read" in unread_line and rc_closed == 6
               and closed_line.startswith(verdict_line.PREFIX + "NO ENTRY") and succ.git("rev-parse", "HEAD") == tip_wait,
               f"{rc_unread} {unread_line} {rc_closed} {closed_line}")
        scratch.git("merge", "--quiet", "--no-edit", "pred")      # #701 reaches main: the queue merged it
        scratch.git("push", "--quiet", "origin", "main")
        log_after: list[list[str]] = []
        measured_after: list[int] = []
        rc_after = succ_land(listing_gh([own_pr], log_after), measure=lambda w, b, n, f: measured_after.append(n))
        create_after = next((a for a in log_after if a[:2] == ["pr", "create"]), [])
        expect("land: once the predecessor's pull request has merged the same head lands: main brought in, ONE new entry "
               "left, the pull request titled from it and queued (kb/Work PB3145)",
               rc_after == 0 and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED") and create_after
               and create_after[create_after.index("--title") + 1] == "DEVLOG 51: PB9: the successor",
               f"{rc_after} {lines[-2:]} {log_after}")
        # ── a predecessor that lands on its own is never folded into the carrier's entry ──────────────
        # `carr` merged `pre`, whose PENDING entry it carries beside its own; `pre`, reviewed CLEAN, was landed alone and
        # its pull request #801 (still open) adds the stamped entry of the same title. Stamping `carr` now would fold
        # `pre`'s title into `carr`'s entry: main would get the work through two pull requests.
        assert fetch_main(wt) is None
        pre = scratch.worktree(root / "pre-wt", branch="pre", start="origin/main")
        (pre.path / "DEVLOG").mkdir(exist_ok=True)
        (pre.path / "DEVLOG" / "pending-pre.md").write_text("## PB8: the predecessor that lands alone\n\nWhy the predecessor lands alone.\n",
                                                            encoding="utf-8", newline="\n")
        pre.git("add", "DEVLOG")
        pre.git("commit", "--quiet", "-m", "the predecessor's checkpoint")
        carr = scratch.worktree(root / "carr-wt", branch="carr", start="origin/main")
        carr.git("merge", "--quiet", "--no-edit", "pre")
        (carr.path / "DEVLOG" / "pending-carr.md").write_text("## PB8: the carrier's own\n\nWhy the carrier.\n",
                                                              encoding="utf-8", newline="\n")
        carr.git("add", "DEVLOG")
        carr.git("commit", "--quiet", "-m", "the carrier's entry")
        carr_tip = carr.git("rev-parse", "HEAD")
        pre_files = ["DEVLOG/0070-pb8-the-predecessor-that-lands-alone.md", "scripts/x.py"]
        stamped_calls: list[str] = []

        def counting_stamp(rc: int) -> Callable[[pathlib.Path, str], int]:
            def run(w: pathlib.Path, b: str) -> int:
                stamped_calls.append(b)
                return rc
            return run
        carr_land = lambda gh, st, **kw: land(   # noqa: E731
            root, "carr", carr.path, review=reviewed, tested=proved, gh=gh, state=active, checks=lambda w, s, b: 0,
            stamp=st, blocked=record, say=lines.append, **kw)
        carr_log: list[list[str]] = []
        carr_asked, carr_problem = open_predecessors(carr.path, base_ref, "carr",
                                                     gh=listing_gh([(801, "pre", pre.git("rev-parse", "HEAD"), pre_files)], []))
        rc_carr = carr_land(listing_gh([(801, "pre", pre.git("rev-parse", "HEAD"), pre_files)], carr_log),
                            counting_stamp(0))
        carr_line = lines[-1]
        expect("land: a branch carrying a merged predecessor's PENDING entry whose own pull request is open (it adds the "
               "stamped entry of that title) waits BEFORE it stamps: exit 15 PREDECESSOR QUEUED naming the pull request, "
               "nothing stamped, pushed or queued, the pending files untouched (kb/Work PB3693)",
               rc_carr == EXIT_PREDECESSOR_QUEUED and carr_line.startswith(verdict_line.PREFIX + "PREDECESSOR QUEUED")
               and "#801" in carr_line and not stamped_calls and carr.git("rev-parse", "HEAD") == carr_tip
               and sorted(p.name for p in (carr.path / "DEVLOG").glob("pending-*.md")) == ["pending-carr.md", "pending-pre.md"]
               and carr_asked == {801: ["pending-pre.md"]} and not carr_problem
               and not [a for a in carr_log if a[:2] in (["pr", "create"], ["pr", "merge"])],
               f"{rc_carr} {carr_line} {stamped_calls} {carr_asked} {carr_problem}")
        rc_carr_other = carr_land(listing_gh([(802, "other", "0" * 40, ["DEVLOG/0071-pb1-something-else.md"])], []),
                                  counting_stamp(0))
        rc_carr_gone = carr_land(listing_gh([], []), counting_stamp(0))
        rc_carr_unread = carr_land(listing_gh([], [], fail=True), counting_stamp(0))
        unread_carr = lines[-1]
        expect("land: an open pull request that adds no entry of a carried pending title is no predecessor, and once the "
               "predecessor's pull request has merged (none is open) the stamp runs; GitHub unreadable is exit 9, not a "
               "wait and not a stamp (kb/Work PB3693)",
               len(stamped_calls) == 2 and rc_carr_unread == EXIT_GITHUB and "could not be read" in unread_carr
               and rc_carr_other != EXIT_PREDECESSOR_QUEUED and rc_carr_gone != EXIT_PREDECESSOR_QUEUED,
               f"{stamped_calls} {rc_carr_other} {rc_carr_gone} {rc_carr_unread} {unread_carr}")
        # An INTERRUPTED stamp (entry written, pending file gone, nothing committed) is no "uncommitted path" refusal: the
        # stamp completes it; a stray edit beside it still is one.
        cut = scratch.worktree(root / "cut-wt", branch="cut", start="origin/main")
        (cut.path / "DEVLOG" / "pending-cut.md").write_text("## PB8: cut\n\nWhy cut.\n", encoding="utf-8", newline="\n")
        cut.git("add", "DEVLOG")
        cut.git("commit", "--quiet", "-m", "the entry")
        (cut.path / "DEVLOG" / "0099-pb8-cut.md").write_text(
            "## Entry 99 — 2026-10-24 10:00 PDT — PB8: cut\n\nWhy cut.\n", encoding="utf-8", newline="\n")
        (cut.path / "DEVLOG" / "pending-cut.md").unlink()
        stamped_calls.clear()
        cut_land = lambda gh, st, **kw: land(   # noqa: E731
            root, "cut", cut.path, review=reviewed, tested=proved, gh=gh, state=active, checks=lambda w, s, b: 0,
            stamp=st, blocked=record, say=lines.append, **kw)
        cut_land(listing_gh([], []), counting_stamp(0))
        interrupted_line = lines[-1]
        (cut.path / "stray.txt").write_text("an edit", encoding="utf-8", newline="\n")
        rc_stray = cut_land(listing_gh([], []), counting_stamp(0))
        expect("land: an interrupted stamp's uncommitted paths do not stop the landing before its stamp step, a stray edit "
               "beside them still does (exit 2, REFUSED)",
               stamped_calls == ["cut"] and "REFUSED" not in interrupted_line and rc_stray == 2
               and "REFUSED" in lines[-1] and "stray.txt" in lines[-1], f"{stamped_calls} {interrupted_line} {lines[-1]}")
        # ── the stamp's exits: a rolled-back git failure is exit 2, a refusal is exit 6 ────────────────
        rc_git = carr_land(listing_gh([], []), counting_stamp(devlog.EXIT_GIT))
        git_line = lines[-1]
        rc_refused = carr_land(listing_gh([], []), counting_stamp(1))
        refused_line = lines[-1]
        expect("land: a stamp that failed on a git call (devlog.EXIT_GIT, rolled back) ends exit 2 so the lane retries "
               "it once, naming the rollback; any other stamp failure is exit 6 and says the branch needs a stampable "
               "pending entry, not that git failed (kb/Work PB3367)",
               rc_git == 2 and git_line.startswith(verdict_line.PREFIX + "DEVLOG STAMP FAILED") and "rolled back" in git_line
               and rc_refused == 6 and refused_line.startswith(verdict_line.PREFIX + "DEVLOG STAMP FAILED")
               and "pending" in refused_line, f"{rc_git} {git_line} {rc_refused} {refused_line}")
        # ── a branch the queue already merged ──────────────────────────────────────────────────────────
        # The first run queued the branch and the queue merged it (a merge commit: the branch's tip is a parent of main's).
        # A second run of the landing on it has nothing left to do, and would end exit 6 NO ENTRY (a stop to the lane).
        gone = scratch.worktree(root / "merged-wt", branch="merged", start="main")
        (gone.path / "merged.txt").write_text("merged by the queue", encoding="utf-8", newline="\n")
        gone.git("add", "merged.txt")
        gone.git("commit", "--quiet", "-m", "the branch the queue merges")
        scratch.git("merge", "--quiet", "--no-ff", "-m", "Merge pull request #17 from merged", "merged")
        scratch.git("push", "--quiet", "origin", "main")
        stamped_merged, log_merged = [], []
        rc_merged = run_land(branch="merged", wtree=gone.path, stamped=stamped_merged,
                             gh=fake_gh([], log_merged))
        expect("land: a branch whose pull request the queue already merged (its tip is inside origin/main) is NOTHING TO "
               "LAND, exit 0: nothing gated, stamped or queued, never exit 6 NO ENTRY (kb/Work PB3157)",
               rc_merged == 0 and lines[-1].startswith(verdict_line.PREFIX + "NOTHING TO LAND")
               and not stamped_merged and not log_merged, f"{rc_merged} {lines[-1:]} {stamped_merged} {log_merged}")
        # ── a branch whose work main received by other commits ──────────────────────────────────────────
        # Its finisher merged main and found main's tree: no ancestor of main, so the ancestry test this landing once
        # read called it work to land, and a train gated its empty diff. The one rule (subject.nothing_to_land) reads it.
        carried_wt = scratch.worktree(root / "carried-wt", branch="carried", start="main")
        carried_wt.commit("the fix", {"carried.txt": "the fix\n"})
        scratch.commit("a successor lands the same fix", {"carried.txt": "the fix\n"})
        scratch.git("push", "--quiet", "origin", "main")
        carried_wt.git("fetch", "--quiet", "origin")
        carried_wt.git("merge", "--quiet", "--no-edit", "origin/main")
        ancestry = carried_wt.run("merge-base", "--is-ancestor", "HEAD", "refs/remotes/origin/main").returncode
        stamped_carried, log_carried = [], []
        rc_carried = run_land(branch="carried", wtree=carried_wt.path, stamped=stamped_carried, gh=fake_gh([], log_carried))
        expect("land: a branch whose merge into main leaves main's tree as it is (its work came by other commits; no "
               "ancestor of main, the control) is NOTHING TO LAND, exit 0: nothing gated, stamped or queued",
               ancestry != 0 and rc_carried == 0 and lines[-1].startswith(verdict_line.PREFIX + "NOTHING TO LAND")
               and not stamped_carried and not log_carried,
               f"{ancestry} {rc_carried} {lines[-1:]} {stamped_carried} {log_carried}")
        # ── a shared file never holds a branch (owner) ─────────────────────────────────────────────────
        # A branch that changes the files two landings most often both edit (a work note, a public-API baseline, the
        # runtime ABI pin), while another open pull request IN the queue changes the same files, is stamped and queued like
        # any other: git merges the two, and a merge group that does conflict bounces the pull request, which a finisher
        # fixes then. Nothing here asks GitHub which files it lists.
        samples = {"note": "kb/Work/PB9999.md", "api": "src/Lib/PublicAPI.Unshipped.txt",
                   "pin": "src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin"}
        drv = scratch.worktree(root / "drv-wt", branch="drv", start="main")
        for rel in samples.values():
            (drv.path / rel).parent.mkdir(parents=True, exist_ok=True)
            (drv.path / rel).write_text(f"the branch's {rel}", encoding="utf-8", newline="\n")
        drv.git("add", "-A")
        drv.git("commit", "--quiet", "-m", "the branch changes the commonly shared files")
        drv_tip = drv.git("rev-parse", "HEAD")

        def stamp_drv(w: pathlib.Path, b: str) -> int:
            (w / "DEVLOG").mkdir(exist_ok=True)
            (w / "DEVLOG" / "0060-pb9-the-driver-files.md").write_text(
                "## Entry 60 — 2026-10-25 10:00 PDT — PB9: the driver files\n\nWhy the driver files.\n", encoding="utf-8", newline="\n")
            ScratchRepo(w).git("add", "DEVLOG")
            ScratchRepo(w).git("commit", "--quiet", "-m", "DEVLOG 60: stamp the entry")
            return 0
        drv_land = lambda gh, **kw: land(   # noqa: E731
            root, "drv", drv.path, review=reviewed, tested=proved, gh=gh, state=active, checks=lambda w, s, b: 0,
            stamp=kw.pop("stamp", stamp_drv), blocked=record, say=lines.append, **kw)
        log_shared: list[list[str]] = []
        rc_shared = drv_land(listing_gh([(920, "other", "o", list(samples.values()))], log_shared), measure=lambda w, b, n, f: None)
        expect("land: a branch whose shared files an open pull request IN the queue changes too is stamped and "
               "queued (exit 0, ENQUEUED): a shared file is never a hold, and no file list is asked for (kb/Work PB5109)",
               rc_shared == 0 and lines[-1].startswith(verdict_line.PREFIX + "ENQUEUED")
               and any(a[:2] == ["pr", "create"] for a in log_shared)
               and not [a for a in log_shared if a[:2] == ["pr", "list"] and "files" in " ".join(a)]
               and drv.git("rev-parse", "HEAD") != drv_tip,
               f"{rc_shared} {lines[-2:]} {log_shared}")
        # A BOUNCED BRANCH KEEPS ITS NUMBER: its entry is already stamped
        # and main has since taken a higher one, and `_stamp` must leave it alone: no pending file, no devlog.py run.
        bounced = root / "bounced"
        (bounced / "DEVLOG").mkdir(parents=True)
        kept = bounced / "DEVLOG" / "1994-kept.md"
        kept.write_text("## Entry 1994 — 2026-10-13 07:00 UTC — Kept\n\nbody\n", encoding="utf-8", newline="\n")
        before = kept.read_text(encoding="utf-8")
        rc = _stamp(bounced, "worktree-bounced")
        expect("_stamp: a branch whose entry is already stamped (a bounce main overtook) is not re-stamped: exit 0, the "
               "entry file unchanged, no pending file made (kb/Work PB3123)",
               rc == 0 and kept.read_text(encoding="utf-8") == before
               and sorted(p.name for p in (bounced / "DEVLOG").iterdir()) == ["1994-kept.md"],
               f"rc={rc} files={sorted(p.name for p in (bounced / 'DEVLOG').iterdir())}")
    finally:
        remove_tree(root)

    # THE SHAPE OF THIS FILE'S OWN CODE (kb/Work PB3024): the guards come before
    # the steps they guard, and the landing goes through the one merge, the one verdict writer and the one record. Read
    # from this file's code outside this self-test, which spells the strings it looks for.
    source = pathlib.Path(__file__).read_text(encoding="utf-8").replace("\r\n", "\n")
    at = source.index("\ndef self_test(")
    code = source[:at] + source[source.index("\ndef ", at + 1):]

    def function(name: str) -> str:
        start = code.index(f"\ndef {name}(")
        return code[start:code.index("\ndef ", start + 1)]

    def after(body: str, guard: str, steps: tuple[str, ...]) -> list[str]:
        """Each of `steps` that is missing from `body` or comes before `guard` there."""
        g = body.find(guard)
        return [s for s in steps if g < 0 or body.find(s) <= g]

    early = after(function("queue"), "if st != ruleset.ACTIVE:",
                  ("checks(sha, base)", '"push"', '"pr", "create"', "jump_to_front(number", '"pr", "merge"'))
    expect("shape: queue() tests the merge queue for ACTIVE before the landing checks, the push and both pull-request "
           "calls (kb/Work PB3024)", not early, f"missing or before the guard: {early}")
    land_body = function("land")
    early = after(land_body, "if st != ruleset.ACTIVE:",
                  ("(rc := gate_running())", "tested(wt", "merge(wt, branch, base)", "(stamp or _stamp)", "queue(wt"))
    expect("shape: land() asks for an ACTIVE queue before it reads the record, merges main in or stamps, and has no "
           "direct-push path onto main (kb/Work PB3023 review R1-1)",
           not early and "push-main" not in land_body, f"missing or before the guard: {early}")
    early = after(land_body, "capacity.ExclusiveLock.try_take(",
                  ("worktree_state(wt)", "fetch_main(wt)", "busy(wt)", "merge(wt, branch, base)", "(stamp or _stamp)",
                   "queue(wt"))
    expect("shape: land() takes the worktree's land lock before it reads the worktree and before anything is merged, "
           "gated, stamped or pushed, and a second land is EXIT_LAND_BUSY (kb/Work PB3310)",
           not early and "EXIT_LAND_BUSY" in land_body, f"missing or before the lock: {early}")
    expect("shape: the queue step writes the landing record itself, on both entry points, so no brief has to remember "
           "to (kb/Work PB3028)",
           "measure=lambda branch, pr, f: measure_landing(cwd, branch, pr, a.changes, None, f)" in code
           and "measure=lambda wt, branch, pr, f: measure_landing(wt, branch, pr, None, 0, f)" in code
           and "landing_measure.record_enqueued(" in code)
    expect("shape: main is merged in through git_merge.merge, never a bare merge, and the CONFLICT outcome has its "
           "one writer (verdict_line.conflict_outcome; kb/Work PB3610, PB3714, PB5110)",
           "git_merge.merge(wt, base," in code and '"merge", "--no-edit"' not in code
           and "verdict_line.conflict_outcome(files)" in code)
    holds = [w for w in ("covered_by_driver(", "queue_facts.read(", "FILES_LISTED else", "queue-entry")
             if w in code]
    expect("shape: land never holds a branch because another open pull request changes the same file: no file-overlap "
           "reader, no queue-entry lock (owner, kb/Work PB5109)", not holds, f"present: {holds}")
    print(f"=== enqueue.py self-test: {'FAIL' if failures else 'PASS'} ({len(failures)} failure(s)) ===")
    return 1 if failures else 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split(chr(10))[0])
    ap.add_argument("--self-test", action="store_true")
    sub = ap.add_subparsers(dest="verb")
    q = sub.add_parser("queue", help="the landing: guard, checks, push, open or reuse the pull request, queue it")
    q.add_argument("--title", required=True)
    q.add_argument("--body-file", required=True)
    q.add_argument("--dry-run", action="store_true")
    q.add_argument("--changes", type=int, default=None,
                   help="changes this pull request lands, for the measurement (a lander's train is several)")
    fix_help = ("FIX FIRST (kb/Work PB5483): enqueue at the FRONT of the merge queue (jump), for a fix main is waiting "
                "on. The cause is required and names the red: a kb/Work note id the worktree carries and/or a failed "
                "run id (`run 19283746501`)")
    q.add_argument("--fix-first", metavar="CAUSE", help=fix_help)
    c = sub.add_parser("checks", help="the landing checks on base..rev")
    c.add_argument("--rev", default="HEAD")
    c.add_argument("--base", default="origin/main")
    lnd = sub.add_parser("land", help="THE landing step: the local-gate evidence, main in, the DEVLOG stamp, the checks, the queue")
    lnd.add_argument("branch")
    lnd.add_argument("--worktree", type=pathlib.Path, help="the branch's worktree (default: found by git worktree list)")
    lnd.add_argument("--lane", choices=UNREVIEWED_LANES,
                     help="a lane MANDATORY-PRACTICES I10 does not review (its brief says so); every other branch "
                          "lands only under a CLEAN review stamp at its tip")
    lnd.add_argument("--dry-run", action="store_true", help="say what it would do; change nothing")
    lnd.add_argument("--lease", metavar="ID", help="the worktree lease this landing runs under (a job's or an "
                     "implementer's; default $WISEOWL_COBOL_LEASE): without it another holder's live lease refuses it")
    lnd.add_argument("--fix-first", metavar="CAUSE", help=fix_help)
    lnd.add_argument("--solo", metavar="WORDS", help="the OWNER's exemption of a solo landing while READY branches wait for "
                     "a train (kb/Work PB6357): his words, recorded in the landing's output")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    top = git.run("rev-parse", "--show-toplevel", cwd=pathlib.Path.cwd(), check=False)
    if top.returncode != 0:
        print(f"⛔ enqueue: not in a git worktree: {top.stderr.strip()}")
        return 2
    cwd = pathlib.Path(top.stdout.strip())
    if a.verb == "checks":
        return run_checks(a.rev, a.base, _script_runner(cwd))
    if a.verb == "queue":
        first = None
        if a.fix_first is not None:
            first, why = fix_first_cause(a.fix_first, cwd)
            if first is None:
                print(f"⛔ enqueue: {why}")
                return 2
        return queue(cwd, a.title, a.body_file, gh=ruleset.real_gh, state=queue_state,
                     checks=lambda sha, base: run_checks(sha, base, _script_runner(cwd)),
                     measure=lambda branch, pr, f: measure_landing(cwd, branch, pr, a.changes, None, f),
                     dry_run=a.dry_run, fix_first=first)
    if a.verb == "land":
        return land(cwd, a.branch, a.worktree, gh=ruleset.real_gh, state=queue_state,
                    checks=lambda wt, sha, base: run_checks(sha, base, _script_runner(wt)), lane=a.lane,
                    measure=lambda wt, branch, pr, f: measure_landing(wt, branch, pr, None, 0, f), dry_run=a.dry_run,
                    fix_first=a.fix_first, solo=a.solo, lease=a.lease)
    ap.print_help()
    return 2


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(main())
