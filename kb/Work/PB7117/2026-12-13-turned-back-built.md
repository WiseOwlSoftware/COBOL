# PB7117 — built on branch pb7080-decision-owners: TURNED BACK and its finisher job; the shelved train branch is left

**Built** (with PB7080; the record is `kb/Work/PB7080/2026-12-13-decision-owners.md`). A READY report a lane turned
SPLIT under one of the four turn-back headings (`reports.TURN_BACKS`: a train's merge conflict, a train's gate RED, its
audits RED, a refusal at enqueue) reads TURNED BACK (`prune_worktrees.lifecycle`; `landing_states.STATES` holds its
owner, its 240 minute deadline and its recovery), never DECISION; an implementer's own SPLIT stays the planner's. Its
owner step is `jobs.turn_back`: the review lane starts one finisher job per turn-back from the report's own turn-back
section (and, for a merge conflict, the conflict brief), in ACT only, under the stops, the quota line and the account;
the lane closes the job's DONE at the tip READY, ungated, so the next train carries it; past its deadline the job's
recovery, then PARKED. The planner neither plans nor counts it (`plan_wave.plan_held`, `reports.unfinished`), and
DECISION keeps one meaning: `prune_worktrees.parked`, the only rows a `decide` unit is given.

**Witness.** `scripts/selftests/orchestrator/jobs/test_turn_back.py` replays train 20261213T005509Z's member dropped
at the build and train 20261213T013219Z's named red member; every case fails on the code before it.

**Left.** The fix's last sentence, a train branch whose report is shelved closed by the lane and never surveyed as
DECISION, and its replay (a shelved train's branch) were not this branch's part: the note stays open for them.
