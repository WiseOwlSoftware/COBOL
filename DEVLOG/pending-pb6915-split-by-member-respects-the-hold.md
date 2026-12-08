## The planner's oversize split no longer bins a free member unit beside a held one (PB6915)

`clusters._split_by_member`, step 1 of `pack_by_cost`, filled bins first-fit with no hold check, so a free member unit could
share a group with a unit that running work holds, and the planner parked both. Step 2 already kept them apart (branch
review R1-3). Now the split takes the same hold predicate, and a held unit and a free one never share a bin. Self-test
`test_pack.py` case 036 is RED on the old code and GREEN on the fix.

Found by the 2026-12-08 wave unit, whose plans (campaign PB3160 and the fix lane, wave 20262384) both came back with
0 groups. The fix does not change that outcome. 23 of the 30 candidates are held on their own by running work, and the
other 7 are linked to held clusters through whole-file claims, so the planner correctly parks them. The printed hold
reasons named one group-level hit for every note; that is PB6916.
