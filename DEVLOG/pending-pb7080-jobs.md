## Jobs, the lane's head, and a driver that observes while the loop is stopped (PB7080, PB7081)

The landing-pipeline redesign's W9 and W11 (DESIGN-landing-pipeline.md sections 8 and 9.2, rules 6 and 7), each part
built against a recorded incident replayed as a self-test that fails on the code before this change (each replay carries
a CONTROL arm that shows the old reading).

**Jobs (8.1, 8.2).** `scripts/orchestrator/jobs.py` is the one job record, `<coord>/jobs/<id>.json`: subject, role,
worktree and branch, scratch, brief, start head, pid, session, heartbeat, resumes, outcome. A job binds its agent by
REGISTRATION: `make_dispatch_specs.py` registers an implementer job per group naming its scratch directory, and
`progress.py` reads that directory's acts as the group's. Re-probe: wave 20262477's three hand-dispatched groups had
prompts naming no `msg-w<wave>-<letter>.txt` and scratch two levels under `scratch/` (`acct1-pre/w20262477/a`), so
`group_agents` and `group_activity` both found nothing and the 12:34 and 14:36 mails said NOT STARTED, "release it".
The replay (`hand-dispatch-no-spec-20261212.json`) reads 3 NOT STARTED with no registration and 3 RUNNING with it. A dead
job that carries its agent's command (`register`'s `argv` and `cwd`) is resumed by `jobs.recover` under the lane's
preamble (the commits since its start, the tree's state), at most twice, then PARKED. Only the lane's own gate finisher
jobs carry one today: the design's dead conflict finisher after its merge commit is resumed only once the review lane's
runs are job records, which is left (below), so W9 reads PARTLY BUILT and PB7080 `half`.

**The lane writes the head (8.3).** `jobs.close_tip` runs as the landing tick's step 5 for every finished report whose
pushed tip is past its head: it reads `origin/<branch>` and fast-forwards a clean lanes' worktree to it (the w20262483a
finisher pushed from its own worktree), reads a finished job's own worktree and branch (w20262482a cut
`worktree-wf_2327fab6-89e-1`), publishes, gates when no GREEN record covers the tip (read against main), starts ONE gate
finisher job per RED tip (a `cobol-finisher` session through `jobs.py run`, resumable, its brief `jobs.gate_brief`) and
HOLDS the subject once that job ended with the tip still RED, and writes the report through `reports.write_lane_head`: `DONE`, a `**Lane:** head` line the report reader reads before
any agent-written head, `## Commits since` from git and the job's prose.

**States and evidence (7.4, 7.5).** `scripts/orchestrator/landing_states.py`: `STATES`, held by a drift test against
every state `prune_worktrees.lifecycle` can return, and `prefer`, which `prune_worktrees.py --abandon` now asks: the
a8a2e744f9 abandon (a CLEAN, GREEN branch abandoned for one with no report and no gate) is refused without `--owner`.
Account 2's two DECISION-class defects: `next_unit.pending_keys` reads a decide unit's enqueued, unmerged pull request
(#2743) as its answer, so the row is PENDING, not "its answer changed nothing"; a report's `**Lead:**` field wins over
its file name, so `pb6321-resite-anchors` is not "superseded" by the landed PB6321 its report was named for.

**OBSERVE (9.2).** `landing_driver.mode` reads ACT or OBSERVE each cycle; OBSERVE (a stop, no supervisor of its own,
the quota above the line) runs `land_lane.py tick --observe <why>` alone, which starts nothing. `ensure` starts a driver
with no supervisor (bound to none; the first supervisor ends it), and the session-start hook calls it.
`land_lane.journal_bounces` journals every removal GitHub reports as `bounced` in `<coord>/landing/<branch>.jsonl`, and
`lane_health.py` prints each open one with its age and the driver's mode. Replay: #2746's removals at 02:29Z and 02:47Z
on 2026-12-13 while the loop was stopped journal `bounced`, `cleared`, `bounced` and print `bounce open ... 15 min`.
The driver self-test's stop, supervisor-exit and ensure cases changed with the rule (they asserted the old "ends, starts
nothing" behaviour); the quota case is new.

**Left** (addenda kb/Work/PB7080/2026-12-13-left.md and PB7081/2026-12-13-left.md): the review lane's runs as job
records, the held loser of 7.5, the finisher brief and the `decide` unit; the train lane's gate read-back in OBSERVE.

**Joined with the train and PB7120's stop finishers.** The branch merged `train-20261213T083925Z`, which it conflicts
with, so it is ready when the train lands. Three things PB7120 left for this branch are done on the merged tree
(kb/Work/PB7120/2026-12-13-joined-the-jobs-branch.md): the STOPPED and BOUNCED rows of `STATES` and of section 7.4 name
the stop finishers' owners and `review_lane.plan_stop`'s recovery; `test_refused_train.py` checks that the driver in
OBSERVE runs the observing landing tick alone; and `train.path_offenders`' docstring names its real callers.

**Review round 1 (three findings, all fixed).** R1-1: `prune_worktrees.green_at_tip` passed the tip as the coverage
base, so a GREEN gate at any ancestor read as one at the tip and `prefer` ranked on it; it and `RealClose.gate` (whose
fallback did the same when `merge-base` failed) now read against `git_batch.BASE`. R1-2: the RED arm only registered a
job with no command, which nothing started and which read alive for 30 minutes; it now starts the gate finisher job
above. R1-3: the design said a dead conflict finisher is resumed within one tick, which no code could do; section 8.2,
the W9 row and the note now say what is built. Cases 110 and 120 of `test_jobs.py` replay them (110's CONTROL arm shows
the old reading).

**Self-review.** Architecture: one job record, one rule of evidence (`prefer`), one bounce writer, one mode reader; the
review lane keeps its own recovery until its runs move (no second recovery of one run). Duplication: `close_tip` reuses
`review_lane.push_tip`, `enqueue.tested_locally`, `enqueue.gate_busy` and `train_lane.launch_detached_gate`; the quota is
the review lane's `budget_decision`. Performance: the bounce journal reads one small file per bounced pull request per
tick; `scratch_act` walks at most 5000 entries of one registered directory.
