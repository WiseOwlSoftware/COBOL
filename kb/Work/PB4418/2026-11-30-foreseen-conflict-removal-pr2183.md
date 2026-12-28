## 2026-11-30 - PB4418 recurs for the PB3723 foreseen-conflict removal (merge 4015656306); the siblings to sweep (id PB6508 folded here)

A second pull request now carries PB4418's mechanism, through the PB3723 foreseen-conflict path rather than a queue
conflict removal. A finisher's fix reaches the branch while the pull request is queued, and GitHub drops the queue entry
with no failed merge-group run. The finisher names the bounce by hand
(`landing_measure.py record --pr <n> --bounces 1 --bounce-causes conflict`). `complete()` (`scripts/orchestrator/landing_measure.py`
about lines 838-900) then recounts the failed merge-group runs of the pull request as 0, and `record()`'s validation (about
line 210) refuses "1 bounce cause(s) name more than the 0 bounce(s)". The record never gains its merge time or CI wall by itself.

**Evidence.** merge 4015656306 (branch `train-20261130T052148Z-b2`): its record in `E:\COBOL-coord\landing-measurements.jsonl`
carries `bounces` 1 and `bounce_causes` ["conflict"]. GitHub shows 0 failed merge-group runs for it. The 2026-11-30
enqueue unit recorded `merged` 2026-11-30T07:04:27Z and `ci_wall_s` 926 by hand.

**Fix direction (extends PB4418's).** The record's model has no place for a removal without a failed run. Either count
queue removals (from the pull request timeline, as `queue_facts` reads them) as bounces in `complete`, or keep removals as
their own field beside `bounces` so a cause can name a removal. Either way `complete` must never discard or refuse a
hand-named cause. Sweep the siblings: every reader of `bounces` / `bounce_causes` (the summary at about line 415,
`land_lane`'s bounce handling) and the module doc lines 32-48, which define a bounce as a failed merge-group run. Not the
same mechanism as PB6505 (`prune_worktrees` reading BOUNCED from `queue_facts.pushed_since_removal`).
