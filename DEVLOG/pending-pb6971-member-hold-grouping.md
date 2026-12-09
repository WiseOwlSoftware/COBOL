## PB6971: the fix lane stops parking free notes beside a held one

The owner's member rule (PB4452, PB6517) held in `inflight.hold` but not in the grouping before it: `clusters.pack_by_cost`
united clusters by a shared file, then the planner parked a whole group when one cluster in it shared a member with running
work. A note with no site block claims its primary file whole, which chained it to everything on that file. Account 2's
dry run planned 1 group and parked about 25 notes, PB6937 among them, on three members none of them edit.

Step 1 now separates held clusters from free ones (each judged on its own claim) before sizing or splitting, and
`plan_wave` refuses a plan that would park a note whose own claim shares no member with the work holding its group, so a
future grouping path cannot bring the file-level hold back silently. Same in-flight state, after: 4 groups, 16 notes
planned; 12 wait, each on a member it shares. Pinned by `test_pack.py` case 037.
