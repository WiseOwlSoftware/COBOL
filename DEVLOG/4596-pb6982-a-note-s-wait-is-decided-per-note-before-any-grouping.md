## Entry 4596 — 2026-12-09 16:54 PST — PB6982: a note's wait is decided per note before any grouping, and a hold expires with its holder's activity

The owner's rule (a shared FILE never holds work, only a shared MEMBER does; PB4452, PB6517) had been restated five times and
broken five times, because the planner decided a hold on the group, after grouping by file: a free note joined to a held one
by a shared file was parked with it. Every patch (PB6357 item 2, PB6915, the PB6971 draft) closed one path. This change
removes the composition. `inflight.waits(claim, running, note)` is the one producer of a collision wait. `clusters.without_held`
asks it of each note's OWN claim (the primary file and the note's declared claim, `clusters.declared_by_note`) before
`pack_by_cost` or the campaign lane groups anything, and rebuilds a cluster that loses notes from the notes it keeps. Grouping
therefore sees only free notes and cannot return a waiting one. A note with no site block claims its primary file whole, and a
whole file never meets a member, so an unknown claim waits for nothing. A finisher's unit, one branch's work, still waits on
the claim of the whole unit through the same function in `plan_partition`.

Deleted: `held=` in `pack_by_cost`, the held and free cut and the packing check, PB6915's binning in `_split_by_member`, the
PB6971 guard and its `own_claims`, the fresh-note parking loop in `plan_partition`, the nested `lands_through` (now
`inflight.lands_through`, with `landing_view`, so the cut and the partition read one view of running work), and
`inflight.collision_hits`, which only the loop used. The PB6971 draft on this branch is retired (kb/Work PB6971).

Change 3 of the tooling review: an owner whose branch the survey reads DECISION (a SPLIT report's, a review finding's, an idle
one) or BOUNCED holds nothing (`inflight.IDLE_STATES`, `InFlight.active`); another account's, a dispatch's and an in-flight
branch still hold.

Same coordination state, `plan_wave.py --dry-run --from-budget`: before, 1 group of 1 note planned and 26 notes parked on
collisions (19 on `FileControlBinder.BindFileControl`, 18 on `ValidateBinder`); after, 6 groups of 21 notes planned and 6 notes
parked, each on a member its own claim shares. Pinned by `scripts/selftests/orchestrator/inflight/test_waits.py`: cases over named
claims, and a property over 400 random claim sets (every parked note's own claim meets its holder at a member, no free note is
parked, nothing is lost, no packed group waits), against an oracle written from the rule. A mutation of `waits` to the file-level
rule turns it red. `test_planner.py` case 199 now pins that a DECISION or BOUNCED branch holds nothing. The design doc states
the rule once (DESIGN-orchestrator-loop.md section 9.2); PB6982 records the adoption of the review's changes, their order and
its process rule.

