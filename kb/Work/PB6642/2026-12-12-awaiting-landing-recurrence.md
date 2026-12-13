# PB6642 recurrence: campaign "ready" counts notes the planner excludes as awaiting landing

At main `4af1ed9ec2` on 2026-12-12 the loop ran campaign units for PB3160 at 18:01 and 18:07, then this wave unit,
each with the reason `campaign PB3160: 13 ready note(s): PB7024, PB7025, PB7026, PB7027, PB7028, PB7029`
(`E:/COBOL-coord/units.jsonl`). Each ran `plan_wave.py --from-budget --borrow-days 0 --cluster PB3160` and got
`0 groups, 0.00 of 9.67 weekly points`. The planner lists those notes under "awaiting landing (excluded; an
`enqueue` unit first)": PB7024 to PB7034 sit on `worktree-wf_b3be9427-3a1-1`, PB7027 on `worktree-wf_b3be9427-3a1-6`,
PB7071 on `worktree-wf_b3be9427-3a1-4`. The rest wait on PB3159, PB4690's re-review and PB4685's EXAMINE.

This is the same disagreement the note names, through a second exclusion: `next_unit.py`'s campaign "ready" ignores
the awaiting-landing exclusion as well as the same-member collisions. The fix the note calls for (one "plannable"
predicate shared by `next_unit.py` and `plan_wave.py`) covers both; a replay test should carry this case, a cluster
whose every ready note sits on an unlanded branch.
