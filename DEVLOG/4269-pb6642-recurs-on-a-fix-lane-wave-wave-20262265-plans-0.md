## Entry 4269 — 2026-12-02 04:00 PST — PB6642 recurs on a fix-lane wave: wave 20262265 plans 0 groups

The wave unit at main be8b678b3a ran `plan_wave.py --from-budget --borrow-days 0` and planned wave 20262265 with 0 groups
(0.00 of 6.64 points). Every candidate waited on a same-member collision with a DECISION branch: 96 rows on
pb6470-step1-on-5c6064908b-w20262256a, 26 on worktree-wf_dd592772-57f-1 and 2 on worktree-wf_dd592772-57f-2. So
next_unit.py's wave readiness ignores the planner's collision holds for the fix lane too, not only for campaign units.
The finding is filed beside kb/Work PB6642, whose root fix stays open.

