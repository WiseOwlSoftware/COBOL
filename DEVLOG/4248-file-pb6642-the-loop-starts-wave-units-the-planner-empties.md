## Entry 4248 — 2026-12-01 14:02 PST — File PB6642: the loop starts wave units the planner empties

The seventh consecutive campaign unit for PB6561 at main fd7fb9f2e1 planned 0 groups. `next_unit.py` counts PB6581
ready from the register alone, while `plan_wave.py` refuses it for same-member collisions with in-flight trains and
a DECISION branch. Filed as kb/Work PB6642 (process-only, MINOR) with the fix shape: one plannability predicate,
owned by the planner and read by the chooser.

The resume unit that followed decided the six DECISION rows that had no decision note. `worktree-wf_31376f43-8da-4`,
its replay `train-20261201T130543Z` and `worktree-wf_3c08b65c-051-2` are ABANDONED as superseded by
`worktree-wf_af12e80d-f4b-1`, which carries their commits conflict-resolved (PB6385, PB6521 addenda). The SPLIT branches
`worktree-wf_31376f43-8da-1`, `-8da-2`, `-8da-3`, `worktree-wf_769de4ce-022-1` and `worktree-wf_af12e80d-f4b-1` are to
finish (PB2622, PB6331, PB6312, PB6598, PB6385 addenda).

A later resume unit decided the one new DECISION row: `worktree-wf_af12e80d-f4b-3` is ABANDONED, superseded by the PB6475
finisher `worktree-wf_b1c3551b-824-1` (both its commits patch-equivalent there; PB6475 addendum). The finisher's harness
lead, `TheWorkflow_DryRunDrivesEveryArm` killed at 120 s with 0.2 s of processor time on a saturated host, is filed as
PB6644, a sibling of PB6641.

