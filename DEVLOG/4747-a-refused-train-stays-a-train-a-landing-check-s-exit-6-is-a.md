## Entry 4747 — 2026-12-13 04:38 PST — A refused train stays a train: a landing check's exit 6 is a STOPPED row the review lane finishes (PB7120)

Three GREEN trains, each reviewed CLEAN, were dissolved when `enqueue.py land` refused them exit 6 (attempts 001657 and
001658, the conformance suite's `coverage.py --check`; 001666, NO ENTRY): the landing runner called `train.refuse`,
which shelved each released report and released every member, so their GREEN gates (305.3 minutes and the third
train's own) and 9 review rounds were thrown away and 8 members waited for new trains. The STOPPED row of
DESIGN-landing-pipeline.md 7.4 named the review lane as the refusal's owner; the review lane took only exit 4, and three
enqueue units (882 s) read two of the stops and dispatched no finisher (kb/Work PB7104/2026-12-13-dissolved-green-trains.md).

**The mechanism.** `train.refuse`, `Refusal`, the `## Refused at enqueue` turn and `land_lane.refuse_train` are deleted:
the runner records the stop and touches no report. Every exit-6 stop is the review lane's (`REFUSAL`, beside
`CONFLICT`): one refusal finisher per head on the stopped branch, a train's own branch for a train, its prompt the
attempt's verdict line and the refusing check's own lines (`refusal_brief` over `enqueue.refusing_output`), the attempt
collected when it starts. A finisher that ends with the head unchanged runs once more, the second is a REFUSAL hold, and
a released train's hold parks it (`train.park_released`: the report shelved under `## Parked`), so the planner offers its
members to the next train. The guards are the review lane's: a stop file and the quota line start nothing.
`landing_driver.paths` reads a due refusal finisher as a path in flight.

**Replays.** `scripts/selftests/orchestrator/land_lane/test_refused_train.py` replays the three attempts from their
records and logs (6 cases, red on the base): the train's and its members' reports stand, one finisher on the train's
branch briefed by exactly the refusing lines, none on the next tick, none under a stop or above the quota
line, the park and the planner's offer, a finisher's moved head published and reviewed.

**The BOUNCED row's finisher.** A merge-group red that ends the landing lane's queue watch (a class it does not
re-queue, a second red, a re-queue that failed or did not take) is a BOUNCE stop (`land_lane.bounce_stop`), the review
lane's like CONFLICT and REFUSAL: ONE finisher per head, a train's branch as any other's, briefed by the watch's own
record (`bounce_brief`), collecting nothing; `plan_stop` is the one recovery of REFUSAL and BOUNCE, and a BOUNCE hold
parks no train. The enqueue unit is offered no BOUNCE stop, and a red held for its cause's fix stays the operator's
alert. `test_bounced_train.py` replays pull request #2765 (`train-20261213T083925Z`, bounced twice, left BOUNCED with
no finisher on an account with no enqueue unit; 7 of 38 recorded watches that ended at a red were never followed);
kb/Work PB7120/2026-12-13-bounce-finisher.md.

**Found on the way:** the attempt logs' first lines are overwritten by the runner's own lines on Windows (a handle
inherited by another process carries no append mode), kb/Work PB7122.

**Landed from main, ahead of the train it was built on.** The two finishers were built on a base that held the unlanded
train `train-20261213T083925Z` and the unlanded `w20262486c-jobs`; that train is the bounce the finisher replays, left
BOUNCED with no owner, so the commits are carried onto `origin/main` as `pb7120-stop-finishers` (their own change
conflicted with main in two files). Three things wait on the stacked branch for the jobs branch and the train: the
states table's STOPPED and BOUNCED rows (`landing_states.py` is the jobs branch's), the replay's OBSERVE expectation
(`landing_driver.mode` likewise), and one sentence of `train.path_offenders`' doc, which the train rewrites: a second
edit of it on main would make #2765 conflict, and a bounced pull request that is also DIRTY gets the conflict
finisher, whose brief carries nothing of the red. Checked before the landing: this branch merged with the train's
head (trial commit d22b5f30c7), no conflict, `=== SELF-TESTS: GREEN — 279 ran in 836s`; merged with the jobs branch
(675b9a3cd4), no conflict, the lanes' and the jobs' self-tests `=== SELF-TESTS: GREEN — 11 ran in 26s`; on Linux (a
clone under WSL at ce5eacf607) the changed self-tests `=== SELF-TESTS: GREEN — 8 ran in 4s`; and, read only against
the live coordination directory, `review_lane.stop_cause` reads `train-20261213T083925Z` as a bounce stop whose plan
is "a bounce finisher". Account 1's lanes run from the main checkout, so the finisher starts at the first review-lane
tick after that checkout is fast-forwarded (kb/Work PB7120/2026-12-13-landed-from-main.md).

