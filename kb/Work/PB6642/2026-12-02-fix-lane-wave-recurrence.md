# PB6642 addendum, 2026-12-02: recurrence on a fix-lane wave unit

Recurrence on a plain fix-lane `wave` unit (not a campaign): the unit after the PB6561 campaign unit that planned 0 groups
ran `plan_wave.py --from-budget --borrow-days 0` at be8b678b3a and planned wave 20262265 with 0 groups (0.00 of 6.64
points). Every candidate waits on a same-member collision with a DECISION branch: 96 rows on
`pb6470-step1-on-5c6064908b-w20262256a`, 26 on `worktree-wf_dd592772-57f-1`, 2 on `worktree-wf_dd592772-57f-2`
(236 `[DECISION]` marks in the log). `worktree-wf_dd592772-57f-1` is "awaiting landing (an `enqueue` unit first)".
So next_unit.py's wave readiness ignores the planner's collision holds for the fix lane too, not only for campaign
units. Log: E:\COBOL-coord\scratch\plan_wave-20261202-w.log (not committed).
