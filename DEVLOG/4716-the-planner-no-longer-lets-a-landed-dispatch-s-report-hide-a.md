## Entry 4716 — 2026-12-12 12:58 PST — The planner no longer lets a landed dispatch's report hide a note a live branch carries

Wave 20262473 planned PB4683 and PB4689 as a fresh cluster while two in-flight branches carried them (PB7069). Replaying
the 00:34 state (a clone at main 303681b1c5, both branches at their then tips, the reports older than 00:34) reproduced the
plan. Cause: the newest report naming each note was the PB4696 dispatch's report (its group listed both), on a branch that
is gone. It took no arm in `plan_held`, yet its presence in `newest` exempted the notes from every unlanded-branch arm
(`i not in s.newest`), so the branches' own commit subjects were never read as ownership. `plan_held` now drops from
`newest` each note whose newest report took no arm. The identity arm stays as PB6982 left it; the account field is not read.
`test_planner.py` case_241 replays the shape with and without an account field, unlocked (finishers, no cluster) and locked
(held by no one); it fails without the fix. Targeted run: plan_wave self-test GREEN. Doc: DESIGN-orchestrator-loop item 2(c).

Same change, PB7067: `plan_partition` joined a group that waits on a blocker into the blocker's group when they shared only a
file (`needs == {id(t)}`), so a step chain PB7040-PB7043 folded into one group. The file-only join now belongs to a group with no
blocker; a blocked group is the blocker group's `after:` successor unless their claims share a member. case_242 plans a three-step
one-file chain as three groups; PB4452's and PB6952's expectations, which pinned the old join, state the successor shape.

