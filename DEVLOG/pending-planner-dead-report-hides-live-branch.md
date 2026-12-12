## The planner no longer lets a landed dispatch's report hide a note a live branch carries

Wave 20262473 planned PB4683 and PB4689 as a fresh cluster while two in-flight branches carried them (PB7069). Replaying
the 00:34 state (a clone at main 303681b1c5, both branches at their then tips, the reports older than 00:34) reproduced the
plan. Cause: the newest report naming each note was the PB4696 dispatch's report (its group listed both), on a branch that
is gone. It took no arm in `plan_held`, yet its presence in `newest` exempted the notes from every unlanded-branch arm
(`i not in s.newest`), so the branches' own commit subjects were never read as ownership. `plan_held` now drops from
`newest` each note whose newest report took no arm. The identity arm stays as PB6982 left it; the account field is not read.
`test_planner.py` case_241 replays the shape with and without an account field, unlocked (finishers, no cluster) and locked
(held by no one); it fails without the fix. Targeted run: plan_wave self-test GREEN. Doc: DESIGN-orchestrator-loop item 2(c).
