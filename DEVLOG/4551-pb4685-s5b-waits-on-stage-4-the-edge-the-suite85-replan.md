## Entry 4551 — 2026-12-08 22:16 PST — PB4685: S5b waits on Stage 4, the edge the suite85 replan dropped

PB4685 (conformance suite slice S5b: case files, `casefile.py`, `group.py` and the whole-tree migration) was dispatched
as unblocked four times and never started. The design orders it last: section 8's Stage 5 "case files ... over the 85 folders"
follows Stage 4 (NIST-85 subsumed, PB4696), and section 12.1 moves the whole-tree migrations after the suite they package.
The 2026-11-22 replan (788e574a5e, R1-2) moved PB4684 onto the pilot and PB4683 onto PB4696, which cut PB4685's
transitive wait on Stage 4 without a direct edge.

The re-probe on main a4baa10f9f: `suite_status.py --edition 85` prints
`=== SUITE 85: INCOMPLETE — rows 777 · points 1006 · NIST 6341 · second compiler 0 · transcription 0 ===`, so Stages
2-4 still edit the per-test files a migration would rewrite.

The change: PB4685's `blocked_by` gains PB4696 (the edge PB4683 carries for the same reason), design section 13's slice list
says so, and the addendum `kb/Work/PB4685/2026-12-08-stage-5-waits-on-stage-4.md` records the evidence and one open
ordering question for the planner: the register runs S5b before the authoring lane (PB4697 -> PB4686 -> PB4685), section 8
runs authoring (Stage 3) first. No code, test or inventory row changed.

