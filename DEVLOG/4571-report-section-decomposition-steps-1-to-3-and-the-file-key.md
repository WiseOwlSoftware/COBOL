## Entry 4571 — 2026-12-09 06:33 PST — Report section decomposition steps 1 to 3 and the file-key matching type (PB6669, PB6673, PB6672 first half, PB6661)

Wave 20262310 group A. All four changes are behavior-neutral restructurings from the PB1754 architecture review (R2). The arch
oracle compared the branch head with base ba0674e7fb and printed `=== ARCH-ORACLE: IDENTICAL — 24124 cases`.

**PB6669 (step 1, whole).** The four-member vertical-limit chain of `ReportSectionBinder` moved into
`Binding/ReportSection/ReportPageGeometry` (static), each with its text unchanged. The PB6720 re-reads made the nine stored 1985
code reads that name the chain re-sitable with `code_reads.py resite`. `DriverMembers` went from 123 to 119.

**PB6673.** Four walks descended the sole-operand chain of an arithmetic expression: the report binder's `BareReferenceOf` and
`IsParenthesized`, SET's amount screen, SEARCH ALL's arithmetic `SoleDataReference`, and the 1985 subscript form check. The
one descent is now `SoleOperand.Unary`, and `Primary` and `NumericLiteral` ask it. The two report-binder helpers and the
SEARCH ALL overload are deleted. `ReportValueOperandDriftTests.NoFileWalksTheExpressionTiersButSoleOperand` replaces the old
pinning test: it scans Compiler and Frontend for any tier walk (`multiplicativeExpression()`, `powerExpression()`,
`unaryExpression()` tested for one child) outside `SoleOperand` and the 1985 operand forms.

**PB6672, first half.** `Binding/ReportSection/ReportGroupRules` (static) took fourteen report rule facts and words.
`ReportEntriesInTierOf` became `SymbolTable.ReportEntriesInTier`, so the name table no longer calls the report binder.
`ReportWriterBinder` and `DataBinder.ScreenReportSignClauses` name `ReportGroupRules`, never the binder. The new
`OnlyTheListedTypes_OutsideTheFolder_NameTheDriver` pins the binder's outside callers. It went red on a plant.
`DriverMembers` is now 102. The reporters (`ReportItemOperandRefused`, `SumCounterOperand85`, `ReportEntryReferenceRefused`)
stay in the binder because three stored 1985 reads name them at pins whose text differs from main's (1985-GR-XIII.3.12.4-1,
1985-GR-XIII.3.19.4-5, 1985-SR-VII.2.5.3-2). A pure move cannot keep those reads; the 1985 lane re-reads them first.

**PB6661, the file-key half.** The §2023 file-key matching rules (`KeyWindowOf`, `KeyWindowInFile`, `KeyIndexOfKeyItem`,
`GenericKeyIndex`, `IsInRecordOfFile`, and the helpers they use) moved from `RecordLayout` (geometry) to
`Binding/Model/FileKeyMatching`. `RecordLayout`'s code now names no `FileModel`, and
`RecordGeometryHomeDriftTests.TheFileKeyRules_AreFileKeyMatchings_AndRecordLayoutNamesNoFile` pins that; it went red on a plant.
All 13 stored 1985 reads were re-sited, because PB6720 had re-read them. Two tolerated `architecture-edges.json` pairs
(`RecordLayout -> CobolClass`, `RecordLayout -> IntrinsicArgumentRules`) moved with their members to `FileKeyMatching`. The
count did not change.

**Register.** Every inventory witness was re-sited by `record_verdicts` batches, and GAP is unchanged in every edition. The site
blocks of PB6036, PB6664 and PB6672 now follow the moved members. `code_read_landing.py` refuses nothing.

**Self-review.** Architecture: each moved type has one job, there are no forwarders, and only callers changed. Full code: each
body is unchanged, except PB6673's three call sites, which now ask `SoleOperand`. Performance: no allocation changed.
Duplication: PB6673 removed three copies of the descent.

**Not done in this wave.** PB6316 (the sole-identifier ladder), PB6679 (the data-description half, a behavior change) and
PB6523 (virtual I/O verbs). PB6523 deletes members that seven re-read 1985 reads still name, so a deletion would need those reads
re-read again.

Targeted tests: `Passed! - Failed: 0, Passed: 708` (unit, report section and name tables); `Passed! - Failed: 0, Passed: 47`
(unit, file keys and record layout); `Passed! - Failed: 0, Passed: 19` (RepoDrift architecture).

