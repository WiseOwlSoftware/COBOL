## 2026-12-08 - S5b is Stage 5 and waits on Stage 4 (PB4696); the register lost that edge (wave 20262400, group A)

**Finding.** PB4685 was dispatched as unblocked (its only `blocked_by`, PB4684, landed) and has now been routed four
times without its slice starting. The design orders it last: `docs/rearchitecture/DESIGN-conformance-suite.md` section 8 lists
"5. **The shipped shape**: case files (decision 17, S5b, PB4685) over the 85 folders" after Stage 4 (NIST-85 subsumed,
PB4696), and section 12.1 says "revision 3's whole-tree migrations (S5b, S7) move after the suite they package".

**Why the register disagreed.** Before 2026-11-22 the chain PB4685 -> PB4684 -> PB4683 carried the wait. The suite85
replan's review answer (788e574a5e, R1-2) moved PB4684 onto the pilot (PB3178) and PB4683 onto PB4696 ("after the 85
suite's last content stage"), which cut PB4685's transitive edge to Stage 4 without adding a direct one.

**The 85 suite today** (`python conformance-suite/harness/suite_status.py --edition 85`, main a4baa10f9f):
`=== SUITE 85: INCOMPLETE — rows 777 · points 1006 · NIST 6341 · second compiler 0 · transcription 0 ===`.
Stages 2-4 still edit per-test files across the 85 folders; a migration of the 11,764 tests into case files now would
rewrite every file those lanes write and package a suite that is not finished.

**Change.** `blocked_by` gains PB4696, the edge PB4683 already carries for the same reason, and design section 13's slice list
names it. No cycle: PB4696 waits on PB6049 and PB3178 only.

**Open for the planner.** Section 8 puts Stage 3 (authoring, PB4697) before Stage 5, but PB4697 waits on PB4686 (S6), which
waits on PB4685: the register runs S5b before the authoring lane, section 8 after it, and section 6 step 4 has authoring write into
case files. Which order holds is a design decision for the campaign's planner, not this slice.
