# PB7120 — the BOUNCED row's finisher: a merge-group red that ends a queue watch is the review lane's

**Measured (read only, the coordination directory of account 1).** The BOUNCED row of DESIGN-landing-pipeline.md 7.4
read "INFRA requeues once; any other class is a finisher job", and no code started that finisher once the landing
lane's queue watch ended: `land_lane.agent_work` offered the row to an enqueue unit, and account 1 runs none.
Pull request #2765 of `train-20261213T083925Z` (attempt 001667-20261213T095818Z, ENQUEUED at 598d178d493f, exit 0,
uncollected) bounced twice: merge-group run 49096111159 (failed_checks at 10:17:53Z), INFRA, re-queued by the lane at
10:21:58Z (lanes-loop.log line 61373: "re-queued once by the landing lane, no agent woken"); run 49097895286
(failed_checks at 10:38:34Z), INFRA, the watch ended `left` at 10:41:25Z (line 63103: "the second red of a landing the
lane already re-queued: the enqueue unit's finisher"). Nothing in the log acted on it after that line; the survey of
10:46:54Z read it BOUNCED with `finisher: false`, its failed run's results already in the train's
`TestResults/ci-bounce` (SOURCE.txt: run 49097895286). The briefing session read both runs' failed job as `audits
(selftests)`, `scripts/selftests/orchestrator/train_lane/test_train_lane.py` red on Linux. Across every recorded
attempt (`land-lane/attempts/`): 38 queue watches ended at a red, every one recorded act `finisher` (23 UNCLASSIFIED,
10 INFRA, 4 RUNNER, 1 MERGE); 31 were followed by a later attempt (a finisher's new head, or an enqueue unit's re-arm),
and 7 never were: 000597 #1045, 000635 #1101, 000709 #1237, 000845 #1465, 001039 #1763, 001250 #2094 and 001667 #2765.
No recorded red was held for its cause's fix.

**Built (branch pb7120-refused-train-stays, on top of the REFUSAL arm).** A BOUNCE stop is the review lane's
finisher, like CONFLICT and REFUSAL. `land_lane.bounce_stop` is the one rule: the survey reads the branch BOUNCED, not
DIRTY and with no foreseen conflict (the conflict finisher's), the branch's latest landing attempt queued it at the
head it still stands at, and that attempt's watch ended `left` at the red it recorded last (every LEFT outcome of
`bounce_step` but HOLD_BOUNCE). The review lane starts ONE `cobol-finisher` per head (`bounce_cause`, `plan_stop`), a
train's branch as any other's and fixed on the train's own branch, its prompt the bounce's own record verbatim
(`bounce_brief`: the attempt, the watch's last reading, each red's run, removal, class, why and act, the results
directory and the run its marker names), and collects nothing: the ENQUEUED attempt's leads and landing record stay
the unit's. Its recovery is the refusal finisher's (`plan_refusal` is now `plan_stop(kind, ...)`, the one recovery of
both): a second run where the first ended with the head unchanged, then a BOUNCE hold, which parks no train. A red
HELD for its cause's fix (act hold-for-fix) is the operator's alert: no finisher, no path in flight, no unit work.
`land_lane.agent_work` offers the enqueue unit no BOUNCE stop; what is left to it is a BOUNCED row whose watch ended at
no red (a required check that failed before the queue took the pull request) or a pull request the lane did not queue
at that head. `landing_driver.paths` reads a due bounce finisher as a path in flight and a held or spent one as none.

**Sites:** `scripts/orchestrator/land_lane.py` (`BounceStop`, `bounce_stop`, `agent_work`),
`scripts/orchestrator/review_lane.py` (`BOUNCE`, `ROLE`, `CEILING_MIN`, `FINISHERS`, `bounce_cause`, `stop_cause`,
`plan_stop`, `bounce_brief`, `STOP_BRIEF`, `finisher_prompt`, `hold`, `moved_unpublished`, `unpublished_note`,
`agent_work`, `tick`), `scripts/orchestrator/landing_driver.py` (`paths`, `PATH_STATES`, `STEP_OF`),
`scripts/orchestrator/landing_states.py` (`STATES`: BOUNCED, STOPPED), `scripts/orchestrator/units/enqueue.md`,
`.claude/skills/workstream/templates/finisher-brief.md` (the BOUNCED bullet), MANDATORY-PRACTICES L12,
`scripts/orchestrator/next_unit.py` (rule 4), `scripts/prune_worktrees.py` (the BOUNCED state's doc),
DESIGN-landing-pipeline.md 7.4 and 8.2, DESIGN-orchestrator-loop.md (rule 4, 4.9, 4.9.1, 4.9.2, 16.7).

**Test.** `scripts/selftests/orchestrator/land_lane/test_bounced_train.py` (7 cases, 33 expectations) replays #2765 from
its attempt record: at the first red no stop, a merge-watch path, no finisher and no unit work; at the second ONE
bounce finisher on the train's branch at 598d178d49, its prompt carrying each red's line and the marker's run, nothing
collected, none on the next tick; two unchanged heads are a BOUNCE hold that parks nothing; a held red starts none; a
DIRTY or foreseen bounce starts the conflict finisher only; a stop file or the quota line starts none; a moved head is
published and reviewed. On the lane modules of 2e09dff306 the file is red (7 cases, 13 expectations, 7 failed), and the
planted second red reads: no finisher, the enqueue unit offered `bounced: train-20261213T083925Z`, and the driver
polling a `finish` path that nothing advances. `test_queue_watch.py` case_020 and case_021 read each LEFT outcome of
the watch as a BOUNCE stop at its red and a held RUNNER red as a held one.

**Left.** The queue watch's own words for these ends still say "the enqueue unit's finisher" (`bounce_step`'s LEFT
texts, in `land_lane.py`'s classification section, which kb/Work PB7123's branch is changing): the record's why
reaches the finisher verbatim, and the owner is read from `bounce_stop`, never from that text.
