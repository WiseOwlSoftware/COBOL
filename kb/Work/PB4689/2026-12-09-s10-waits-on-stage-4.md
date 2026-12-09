## 2026-12-09 - S10 is a cross-edition slice; it waits on Stage 4 (PB4696) like S5 (wave 20262409, group A)

**Finding.** PB4689 has been routed in three waves (20262148, 20262394, 20262409) and never started, because its only
`blocked_by` (PB4688) landed and the register shows it unblocked. The design orders it after the 85 suite:
`docs/rearchitecture/DESIGN-conformance-suite.md` section 8 ends "The 2002, 2014 and 2023 suites, and the slices only they
need (S5, S10-S13, S20), are planned after the 85 suite, each from its own edition's catalog", and section 12.1 says "a 1985
row's test runs at 85 alone, which takes the cross-edition slices (S5, S10-S13) off the 85 path". A facility window places a
test at 2002, 2014 and 2023; an 85 test of a 1985 row has its band from its own catalog and needs none.

**Change.** `blocked_by` gains PB4696, the edge S5 (PB4683) already carries for the same reason ("after the 85 suite's last
content stage"), and design section 13 names it. S11 to S13 (PB4690 to PB4692) wait on S10 and follow it. No cycle: PB4696
waits on PB6049 and PB3178, both landed.

**Open for the planner (unchanged).** PB4697 (S18, the 85 authoring lane) lists PB4689 and PB4691 among its blockers
(`kb/Work/PB4697/2026-12-08-blocked-on-dossier-slices.md`): the dossier's facility window and `variants` fields. At 85 a 1985
row's band is its own catalog's, so the 85 lane may not need them; whether S18 is cut to 85 without S10 and S12 is the
campaign planner's decision, not this slice's.
