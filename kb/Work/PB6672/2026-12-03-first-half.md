# PB6672, 2026-12-03: the first half landed; the report-item reporters wait on three 1985 re-reads (wave 20262310 A)

**Landed.** `Binding/ReportSection/ReportGroupRules.cs` (static) took the report rule facts and words, each with its text
unchanged; only `private` became `internal`, except `SourceControlRelation` and `IsAncestorOf`, which stay `private` because
no other type reads them. The members are `ControlDataReferenceOf`, `ControlDataRuleWords`, `SourceControlRelation`,
`IsAncestorOf`, `AbsoluteLineClauseIn`, `AbsoluteColumnClauseIn`, `IsReportGroupEntry`, `SubordinateToLineClause`, `HasWord`,
`GroupKindOf`, `WrittenGroupKind`, `WrittenGroupType`, `GroupCombinationPermitted` and `ReportGroupTypeWords`. The binder
imports the type with `using static`. `ReportWriterBinder` and `DataBinder.ScreenReportSignClauses` name `ReportGroupRules`, so
the procedure division's report binder no longer names the declaration binder's type. `ReportEntriesInTierOf` became
`SymbolTable.ReportEntriesInTier`, an answer that reports nothing, which `DataNameCandidates` and
`NameResolution.ReportUnidentified` ask. The table no longer calls `_data.ReportSection`.

**Code reads and rows.** Seven 1985 reads were re-sited (`code_reads.py resite`): 1985-SR-XIII.3.11.3-1, -3.13.3-1,
-3.15.3-7, -3.15.3-8, -3.20.3-1, -3.20.3-2 and -3.20.3-3. Fourteen inventory rows were re-sited with `record_verdicts`
(2023: 6, 1985: 5, 2002: 3). GAP is unchanged.

**Why only half.** `ReportItemOperandRefused`, `SumCounterOperand85` and `ReportEntryReferenceRefused` (with
`EntryDataNameRule1985`) were moved into `ReportItemReferences` and then put back. Three stored 1985 reads name them at pins
whose member text differs from main's: 1985-GR-XIII.3.12.4-1 (pin 1df234fa72), 1985-GR-XIII.3.19.4-5 (pin 1df234fa72) and
1985-SR-VII.2.5.3-2 (pin 3fd4a31c0d). For each, `code_reads.py resite` answers "no member of the files the change touched has
the text the read saw". A pure move cannot keep these reads. Once the 1985 lane re-reads them at a current pin, the second half
is the design's step 2 as written. It adds `ReportItemReferences : ReportSectionPart`, held by `DataBinder.ReportReferences`.
Its six askers call it there. It lowers `DriverMembers` by 4, removes the four askers from the decomposition test's
`OutsideCallers`, moves the `QualifiedNameClasses` row and the `string-parameter-members.json` keys, and `ReportItemReferenceTests`
names the one reporter file.

**Pinning test.** `ReportSectionDecompositionDriftTests.OnlyTheListedTypes_OutsideTheFolder_NameTheDriver` went red on a
planted `ReportSectionBinder` in `NameResolution.cs`. `DriverMembers` is now 102.

**Sites added by this landing:** `src/WiseOwl.Cobol.Compiler/Binding/ReportSection/ReportGroupRules.cs` (whole: new),
`src/WiseOwl.Cobol.Compiler/Binding/NameTables/SymbolTable.cs` (`ReportEntriesInTier`),
`tests/WiseOwl.Cobol.Tests.Unit/ReportSectionDecompositionDriftTests.cs` (`OutsideCallers`, `DriverMembers`),
`docs/rearchitecture/DESIGN-architecture-review.md` (§8.3 (12) step 2).
