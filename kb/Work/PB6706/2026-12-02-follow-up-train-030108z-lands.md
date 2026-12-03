# PB6706: `train-20261203T030108Z` carries an unlanded follow-up and is to land (resume unit, 2026-12-02)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

prune_worktrees reads `train-20261203T030108Z` as DECISION, "superseded", because PB6706's status is `landed`. It is not
superseded. Its member `pb6706-blockers-drain` (report w20262276o) adds 2142f6e2bc: the starvation witness in
StreamPumpDriftTests now waits for its 3,000 queued blockers before it disposes their event. Train 20261203T021901Z had
seen the RepoDrift test host crash with ObjectDisposedException, from a blocker that started after the event was disposed.
That commit is not on main. The train gated GREEN at 5226ca2c9c (local gate run 000001-20261203T030306Z, base d3347ab8d7).
`enqueue.py land` refused it as UNREVIEWED, which is correct: the report carries no review stamp.
**Decision: land** after a cobol-reviewer reviews the tip. The review lane will not pick a DECISION row, so the enqueue
unit's reviewer takes it.
