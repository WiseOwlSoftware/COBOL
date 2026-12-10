## Entry 4612 — 2026-12-10 01:47 PST — PB6985: one meeting rule, a shared member; one step per file becomes a packing preference

The tooling review of 2026-12-09 (change 2, adopted by PB6982) found the planner holding and fusing work on shared FILES
through `inflight.collision`, a second meeting predicate beside `inflight.hold`, and through `pack_by_cost`'s "hard
invariant" that clusters sharing a file are one group. An unsited note claimed its primary file whole, and a whole claim
met everything on the file, so unknown claims chained notes into one unit (PB6915, PB6971).

**Mechanism.** Every decision that two pieces of work are one now reads `inflight.hold` (a shared member, never prose):
`waits`, `clusters.member_units` (new), `plan_wave.plan_partition`'s family and its finished-branch continuation, and
check_practices O2. Sharing a file is a packing preference: `pack_by_cost` packs member units by shared file, then by
area, within the caps; `plan_partition` joins a group that meets nothing into the first placed group sharing a file with
room, and otherwise runs it beside. A claim with no member list meets nothing, and `Claim.__or__` keeps the members
either side names, so an unknown claim never erases known ones.

**Deleted.** `inflight.collision`, `inflight.unit_meet`, `Claim.sited` (and member_index's `sited` key),
`clusters._split_by_member` with its union-find, and `pack_by_cost`'s file union-find.

**Group size.** At the coordinator's request the pack cap is sized from measurement: `turns_by_group_size.py` over 678
reports gives a SPLIT rate of 15% for groups of 1 to 3 notes and 44% for 4 to 5; wave 20262435 group B (16 notes) split
with half its notes unstarted. `wave.pack_notes_cap` goes from 8 to 3 and now bounds fix_clusters' clusters and the
planner's join by a shared file too. Review finding R1-1 caught that join first using the group size (11 notes) instead,
so pack_by_cost's groups of 3 were joined back into one of 4; `plan(pack_cap=)` now carries the pack cap into the join,
test_planner case 167 pins groups of 3 and 1, and case 169b checks over generated clusters that no group joined only by a
shared file exceeds the pack cap.

**Watch.** `landing_measure.py summary` prints conflicts per 100 landings; `train.record_built` records the members
dropped on a merge conflict (`conflicted`). Revert PB6985 if the rate doubles.

**Dry run.** `plan_wave.py --dry-run --from-budget` at the same tree, before and after: 0 groups either way; 27 notes
waiting either way (21 examine, 5 same-member holds, 1 review finding), the same notes for the same reasons: the live
queue holds no free note, so the change shows in the property tests instead.

**Tests.** test_pack.py rewritten (cases 010 to 050, case 050 a property over generated claims), test_waits.py,
test_planner.py (cases 114 to 116, 166 to 169a, 180, 181, 187, 189 rewritten or added, 169a a property), landing_measure
self-test arm 14. Self-tests GREEN.

