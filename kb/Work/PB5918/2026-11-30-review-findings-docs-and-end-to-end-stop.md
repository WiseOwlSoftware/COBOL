## 2026-11-30 - review findings R1-1 and R1-2 (review w20262216a round 1; the R1-3 and R1-1 of review-train-20261129T021542Z)

**R1-1 (docs):** two implementor determinations still described the pre-PB5918 readers. `docs/conformance/3/D-SWK.md` (a) said a
`WISEOWL_COBOL_SORT_MEMORY` that is not a size gives 128 MiB and is read once per run unit; it now says unset or blank gives
128 MiB, a value that is not a size stops the run unit naming the variable, its value and what it accepts, and the read happens
at the run unit's first SORT or MERGE (`SortFileTable.Memory`) inside the activation boundary. `docs/conformance/7/DOC-A.1-129.md`
said `WISEOWL_COBOL_KEYCHECK` is read in `FileRegistry`'s constructor; it now says at the first keyed file's registration
(`FileRegistry.KeyCheck`), and that a value outside the on/off vocabulary stops the run. `SortMemory`'s class summary said the
same stale "when RunUnit.SortFiles is built" and was corrected. Swept: `docs/FILES_DESIGN.md` and
`docs/rearchitecture/DESIGN-runtime-library.md` already carried the lazy read and the stop; `D-DEBUG-SWITCH-85` and the clock
docs already said "stops the run".

**R1-2 (test):** `tests/WiseOwl.Cobol.Tests.Conformance/UnreadableSettingStopsTheRunTests.cs` runs a compiled program as its own
process with each moved setting unreadable (`WISEOWL_COBOL_SORT_MEMORY`, `WISEOWL_COBOL_KEYCHECK`, and the collation layer's
`COBOL_COLLATION_CACHE`, `COBOL_COLLATION_CACHE_EVICTION`, `COBOL_COLLATION_WARMUP`) and asserts termination status 1
(§2023:14.6.12), the `abnormal run-unit termination: ` report with the exact message, and no `Unhandled exception`; the SORT case
also asserts the DISPLAY before the SORT ran. Mutation: an eager `SortMemory.FromEnvironment()` in `SortFileTable`'s field
initializer fails the SORT case (exit -532462766, an unhandled CLR exception). The debug switch and the clock pin already had
end-to-end stops (`DebugSwitchTests.SwitchUnreadable_StopsTheRun_NamingTheVariable`, `CurrentDateOffsetPinTests`).
