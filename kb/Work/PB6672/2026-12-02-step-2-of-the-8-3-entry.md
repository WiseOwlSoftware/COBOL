# PB6672, 2026-12-02: this note is step 2 of the ReportSectionBinder decomposition

The design is DESIGN-architecture-review §8.3 (12). This file stands beside the note (CLAUDE.md rule 8); the note's body is
unchanged. **Step 2 of 13; blocked by PB6669 (step 1)**, which makes the folder, `ReportSectionPart` and the tests' helper this
step moves into (the note's frontmatter `blocked_by` says so).

The design narrows the note's Target in one place. The note moves the four lookup answers to `SymbolTable.Reports`
(`ReportNames`); three of them REPORT (`ReportEntryReferenceRefused` and `ReportItemOperandRefused` call `Edition.Error`,
`SumCounterOperand85` reports through `DataBinder.UniqueOrReportAmbiguous`), and since (10) step 7 (PB6479) no member of the
`NameTables` namespace calls a diagnostic sink (`NameTablesReportNothingDriftTests`). So only the answer that reports nothing
goes to the table; the reporters become their own type outside the namespace:

- **Wave kind:** move and rename.
- **Sites** (read at main 53149179a4, 2026-12-02):
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:4794-4929` (`ReportSectionBinder.ReportEntriesInTierOf`, `ReportSectionBinder.ReportItemOperandRefused`, `ReportSectionBinder.SumCounterOperand85`, `ReportSectionBinder.ReportEntryReferenceRefused`, `ReportSectionBinder.EntryDataNameRule1985`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:470-526` (`ReportSectionBinder.ControlDataReferenceOf`, `ReportSectionBinder.ControlDataRuleWords`, `ReportSectionBinder.SourceControlRelation`, `ReportSectionBinder.IsAncestorOf`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:2976-3103` (`ReportSectionBinder.AbsoluteLineClauseIn`, `ReportSectionBinder.AbsoluteColumnClauseIn`, `ReportSectionBinder.IsReportGroupEntry`, `ReportSectionBinder.SubordinateToLineClause`, `ReportSectionBinder.HasWord`, `ReportSectionBinder.GroupKindOf`, `ReportSectionBinder.WrittenGroupKind`, `ReportSectionBinder.WrittenGroupType`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:4475-4490` (`ReportSectionBinder.GroupCombinationPermitted`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:4588-4606` (`ReportSectionBinder.ReportGroupTypeWords`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:588-651` (`ReportSectionBinder.ResolveReportCode`: its call of the refusal is edited where it stands)
  - `src/WiseOwl.Cobol.Compiler/Binding/NameTables/SymbolTable.cs:531-562` (`SymbolTable.DataNameCandidates`; `SymbolTable.ReportEntriesInTier` is added beside it)
  - `src/WiseOwl.Cobol.Compiler/Binding/NameResolution.cs:55-160` (`NameResolution.ReportUnidentified`)
  - `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs:2050` (`ConditionBinder.ReportMisqualifiedCondition`)
  - `src/WiseOwl.Cobol.Compiler/Binding/Passes/OdoResolvePass.cs:133-137` (`OdoResolvePass.Run`)
  - `src/WiseOwl.Cobol.Compiler/Binding/FileControlBinder.IoControl.cs:497` (`FileControlBinder.ScreenEnclosingFileOperand`)
  - `src/WiseOwl.Cobol.Compiler/Binding/DataBinder.cs:1377` (`DataBinder.ResolveClauseOperand`; `DataBinder.ReportSection` gains its sibling property)
  - `src/WiseOwl.Cobol.Compiler/Binding/DataBinder.SignClause.cs:69` (`DataBinder.ScreenReportSignClauses`)
  - `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ReportWriterBinder.cs:55-699` (`ReportWriterBinder.BindReportGroupClauses`, `ReportWriterBinder.CheckControlDataReferences`)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/string-parameter-members.json` (whole: its two keys naming `ReportSectionBinder` follow the members)
  - `tests/WiseOwl.Cobol.Tests.Unit/Listing/name-comparisons.json` (whole: its `HasWord` key follows the member)
  - `tests/WiseOwl.Cobol.Tests.Unit/Architecture/binder-member-readers.json` (whole: the moved members' readers)
  - `src/WiseOwl.Cobol.Compiler/Binding/QualifiedNameClasses.cs:52` (`QualifiedNameClasses.All`: the owner of the SumCounterOperand85 row becomes ReportItemReferences, which QualifiedNameClassDriftTests requires to declare it; the ScreenRolledAddend row beside it follows its member in step 12)
  - the doc comments that name a moved member through `ReportSectionBinder` (`FileControlBinder.IoControl.cs:464`, `NameTables/Declarations.cs:35`, `:174-175`, `ReportWriterBinder.cs:679`): each `cref` names the member's new type
- **Target:** `ReportGroupRules` (static, `Binding/ReportSection/ReportGroupRules.cs`): the static rule facts and words of the
  list above, imported by the binder with `using static`, so no call inside the binder changes text; `ReportWriterBinder` and
  `DataBinder.ScreenReportSignClauses` name `ReportGroupRules`, and the procedure phase no longer names the declaration binder's
  type. `ReportItemReferences` (sealed, `Binding/ReportSection/ReportItemReferences.cs`, derives from `ReportSectionPart`): the
  one reporter of §2023:13.8.6.2.3 ("Report items shall not be accessed or referred to by any clauses in any other section") and
  §2023:13.15.3 SR7 ("The data-name shall not be referenced in any other way"), with the COBOL-85 sum-counter arm and
  `EntryDataNameRule1985`; `DataBinder` holds it as `ReportReferences`, and its six askers call it there.
  `SymbolTable.ReportEntriesInTier`: the §2023:8.4.2.2.3 SR1 count ("uniqueness shall be established through a sequence of
  qualifiers") of the report entries in the data items' tier, an answer that reports nothing, beside its asker
  `DataNameCandidates`; `NameResolution.ReportUnidentified` asks it there, and the table no longer calls `_data.ReportSection`.
  No forwarder is left on `ReportSectionBinder`.
- **Seam:** `DataBinder.ReportReferences` (`ReportItemOperandRefused`, `ReportEntryReferenceRefused`, `SumCounterOperand85`);
  `SymbolTable.ReportEntriesInTier`; `ReportGroupRules`' static members.
- **Pinning test:** `ReportSectionDecompositionDriftTests` (step 1) gains the rule that the code outside the folder that names
  `ReportSectionBinder` or a member of it (a `cref` is a comment, kept true by each step's sites) is an explicit list, each entry
  with the step that deletes it: `DataBinder` (stays), `QualifiedNameClasses` (the `ScreenRolledAddend` row, step 12) and
  `ResolveReportsPass` (step 13); its ratchet is lowered; `QualifiedNameClassDriftTests` (the row's owner declares the member); `ReportItemReferenceTests` (the one reporter is
  `ReportItemReferences.cs`); `NameTableOwnershipDriftTests` and `NameTablesReportNothingDriftTests` (the table's new member is a
  count and calls no sink); `BinderMemberReadersDriftTests` (owners gain `ReportItemReferences`).
- **Code reads:** the moved members keep their text (the reporters through `ReportSectionPart`, the static facts as they are), so
  the 11 stored 1985 reads that name one in their `code-location` (re-sites applied) at main 53149179a4
  (1985-GR-XIII.3.12.4-1, 1985-GR-XIII.3.19.4-5, 1985-SR-VII.2.5.3-2, 1985-SR-XIII.3.11.3-1, 1985-SR-XIII.3.13.3-1, 1985-SR-XIII.3.15.3-7, 1985-SR-XIII.3.15.3-8, 1985-SR-XIII.3.20.3-1, 1985-SR-XIII.3.20.3-2, 1985-SR-XIII.3.20.3-3, 1985-SR-XIII.3.9.3-7) are kept with `code_reads.py resite`. `ReportEntriesInTierOf` changes text as it
  moves (it reads the scope and the forest through the table), and no stored read names it.
- **Oracle requirement:** `python scripts/arch/compare_oracle.py` prints `ARCH-ORACLE: IDENTICAL` against the wave's base: the
  emitted C# byte-identical and the diagnostics identical in content and order. A change in either is a `kind: defect` lead.
