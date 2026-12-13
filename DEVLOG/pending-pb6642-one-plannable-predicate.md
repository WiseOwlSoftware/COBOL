## One plannable predicate: the campaign rule asks the planner

The loop started campaign units for PB3160 at 18:01 and 18:07 on 2026-12-12 and a wave unit after them, each planning 0
groups: `next_unit.py` read a lead's notes as ready from the register alone, while `plan_wave.py` refuses notes that
await landing on an unlanded branch, collide on a member with running work or are held. kb/Work PB6642 (filed 12-01 for
the same-member collisions, recurred 12-02 and 12-12).

Fix: `plan_wave.plannability` is the one predicate (a plan that places a group is plannable; one that places none names
what holds the notes) and `plan_wave.plannable_cluster` runs the planner's own dry-run plan for a lead.
`next_unit.campaign_choice` takes a `planner`, asks each register-ready lead in turn order, runs the first plannable
one and sets the others `waiting` with the planner's reason, so `units.jsonl` records them waiting and no starvation is
measured for them. A planner that cannot read the work is said on stderr and in the reason (the register decides that
lead); `--work` fixtures ask no planner. The dry-run plan costs minutes of git reads on a busy tree and runs only when
a campaign unit could start. The fix lane's own wave choice is not asked yet. `test_plannable.py` in both self-test
folders replays the awaiting-landing and collision shapes and fails on the old code; the design doc's campaign rule is
corrected.
