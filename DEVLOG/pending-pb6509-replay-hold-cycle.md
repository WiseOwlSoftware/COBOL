## kb/Work: file PB6509, replayed-train holds deadlock the SPLIT carriers' finishers

Wave unit 20262215 planned 0 groups at main `f59bdca6d6` with the budget at go. 133 notes waited on train worktrees
that the survey reads IN FLIGHT only because a SPLIT carrier replays them. Two carriers' finishers wait on each other's
replayed trains (PB6148 on wf_532ad453-91f-1, PB6295 on wf_399fd4fa-38d-1). PB6509 records the cycle, the mechanism in
`inflight.classify_inflight` and the fix shape. Nothing launched.

The resume unit that followed recorded each of the 20 replayed branches ABANDONED in favour of its carrier
(`kb/Work/PB6509/2026-11-30-replayed-trains-abandoned.md`), so the prune removes them and their holds clear. This
landing also carries the five superseded 2026-11-30 trains' ABANDONED records (cherry-picked from
`notes-abandon-trains-20261130`), and records that branch and `notes-resume-abandon-20261130b` superseded.
