## PB6346, PB6369, PB6386: one HIGH-/LOW-VALUE rule, one analyzed-profile member list, one indexed-GIVING switch

Wave 20262195 group A. These are three small binder changes that do not change behavior. They share one branch to save cost (PB6357).

**PB6346.** `LiteralEnvironment.HighValue` and `LowValue` repeated the class dispatch that `FigurativeConstants.FillChar`
already computes for §2023:8.3.3.6.4 GR6/GR7: the national table, else the alphanumeric program collating sequence, else
the native extreme. The two copies were also spelled differently: `LowValue` fell back to a NUL literal. Outside SPECIAL-NAMES
both methods now call `FillChar('H'|'L', ...)`. Inside SPECIAL-NAMES they keep the native extremes (§2023:12.3.7.4 GR10).
`FigurativeConstants` stays where it is, because PB2395 moves it. The new type pair joins the tolerated Binding -> CodeGen.Roslyn row
of `architecture-edges.json` (walkUses 2 -> 3, removedBy PB2395).

**PB6369.** `EssentialCharacteristicsKey` keyed the analyzed profile by the synthesized `ToString` of a `PicInfo` copy.
The copy nulled six hand-listed members, and `SameAnalyzedProfile` compared a second copy that nulled five. As a result, a property
added to `PicInfo` for any purpose joined every emitted type-identity key without notice. The new `StrongTypeModel.ProfileMember` is one
list, in key-slot order. `ProfileMemberOf` gives each member's compare mode (value, own arm, not compared), its key slot (value,
empty, none) and its value. The relation compares the by-value members, and `AnalyzedProfileKey` renders the slots. The slots
spell the old record text exactly: the computed properties are included, and the elided members keep their empty `Name = ` slots.
A first shape held a `Func` per entry, and `BackendContractDriftTests` refused it, because the backend input carries no delegate
field. The enum plus one switch keeps the input data-only. `AnalyzedProfileMembersDriftTests` classifies every `PicInfo`
member: a public property or stored field must appear in the list or in the test's not-essential list. The test also checks that
no computed property is compared and that each entry reads the member it names. Lead found: the relation compares the stored
`WrittenDigitPositions` while the key renders `DigitPositions`.

**PB6386.** `ScreenIndexedGivingKey` called `PrimeKeyBytes` twice for each GIVING file. Its else-if chain left `why` null on
the conforming arm, so CA1508 misread `if (why is null) continue;` as dead code. One switch over
`(first.Descending, PrimeKeyBytes(prime))` now decides the reason. Its conforming arm is an explicit `continue`, so `why` is
always assigned. Re-probe: a `-p:AnalysisLevel=latest-all -p:AnalysisModeMaintainability=All` build of the compiler
reports no CA1508 anywhere at this tree, so the analyzer half of the finding could not be reproduced. The structural target is what
landed. Sibling sweep: of the two other `if (why is null) continue;` sites, `ScreenSameClauses` gets its null from an explicit
`_ => null` switch arm and `DataBinder.ClausePlacement` is held by the loop this week. For PB6346, a grep of `.HighValue`/`.LowValue` in the compiler finds
no other class dispatch. The per-sequence extremes in `CollatingModel` belong to a different rule.

**Self-review.** Architecture: one list for both readers, and no delegate on the backend input. Code: each entry reads the
member it names, which the drift test checks. Performance: `ProfileMemberOf` boxes all 51 values for each compared pair.
That cost falls at compile time, only on strong-type comparisons. Duplication: no `with` elision list remains.

**Neutrality.** `compare_oracle.py` against the base e14f118296a5: `=== ARCH-ORACLE: IDENTICAL — 23835 cases`.
**Targeted tests.** Unit: 156 passed, 0 failed. RepoDrift (BackendContract, ArchitectureEdges, ArchCensus): 25 passed.
Conformance (pb480 universal match, pb994 SORT/MERGE random GIVING, pb1406 concatenation): 27 passed.
