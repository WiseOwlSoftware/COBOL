## Entry 4168 — 2026-11-30 02:00 PST — kb/Work: file PB6509, PB6507 and PB6510, record the replayed trains ABANDONED and PB6502 blocked

Wave unit 20262215 planned 0 groups at main `f59bdca6d6` with the budget at go. 133 notes waited on train worktrees
that the survey reads IN FLIGHT only because a SPLIT carrier replays them. Two carriers' finishers wait on each other's
replayed trains (PB6148 on wf_532ad453-91f-1, PB6295 on wf_399fd4fa-38d-1). PB6509 records the cycle, the mechanism in
`inflight.classify_inflight` and the fix shape. Nothing launched.

The resume unit that followed recorded each of the 20 replayed branches ABANDONED in favour of its carrier
(`kb/Work/PB6509/2026-11-30-replayed-trains-abandoned.md`), so the prune removes them and their holds clear. This
landing also carries the five superseded 2026-11-30 trains' ABANDONED records (cherry-picked from
`notes-abandon-trains-20261130`), and records that branch and `notes-resume-abandon-20261130b` superseded.

The same landing files PB6507:

The train lane failed twice on `worktree-wf_e315fb24-39e-1` with "no member merged: nothing to build" (trains
20261130T061855Z and 20261130T085810Z). The cause was an add/add conflict on kb/Work PB6500 and PB6501, both filed on
main by #2182. `train.build` drops the reason and nothing hands the member to a finisher, so the lane would re-plan it
every 60 minutes for ever. The operator merged main into the branch by hand (`0adcb11534`). PB6507 records the
mechanism and the fix shape.

It also records account 2's 2026-11-30 skill review keeping all five flagged entries (kb/Work PB2598).

It also carries the PB6502 addendum and files PB6510:

Wave 20262215 (campaign PB1754) planned one group, PB6502, and its implementer returned BLOCKED without making a
change. The extraction moves members that 15 stored 1985 code reads name, and `code_read_landing.py` refuses that move
until an independent reader and refuter redo each read. An implementer cannot dispatch either one. The addendum
`kb/Work/PB6502/2026-11-30-w20262215-blocked.md` records what unblocks the note. The new defect PB6510 records the
planner gap: `plan_wave.py` does not check a group's members against the stored code reads.

