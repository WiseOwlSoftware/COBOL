## One ODO walk, one offset walk per record, the record-geometry law on RecordLayout, and the FILE STATUS flag reads the binder's inserted subject (PB6658, PB6686, PB6661 in part, PB6679 in part)

Wave 20262274, group C, four R2 findings of the PB1754 review around the occurs-depending and record-layout model. All four are
behavior-neutral restructurings; the oracle is the witness.

**PB6658, one walk to the OCCURS DEPENDING table beneath a group.** Re-probe: five walks answered it (`OdoModel.TableUnder`,
`FileModel.HasVaryingTableBeneath`, `DataItem.OdoTableOnOrBeneath`, `DataItem.HasOdoBeneath` with `HasOdoOnOrBeneath`, and
`DataItem.HasOdoTableOfVariableLengthElements`), plus an inline copy in the last arm of `CurrentExtentComposes`. `TableUnder` stepped
into a REDEFINES subtree and the others did not. §2023:13.18.44.3 SR5 refuses an occurs-depending table in either definition
(COBOL0855, an error at every edition), so the difference reached only refused programs. `DataItem.OdoTableBeneath` is now the walk,
REDEFINES aside, and every other question reads it; `TableUnder` and `HasVaryingTableBeneath` are deleted and their twelve callers
moved. `OdoTableWalkDriftTests` pins the answers and refuses a `.Children` scan for `DependingOperand` outside `DataItem.cs` (the scan
matched both deleted walks on the base tree).

**PB6686, the per-item offset walk.** `SymbolTableFinish.DataAttributesOf` and `RecordPlans.CollectOne` asked
`RecordLayout.OffsetInRootWithEveryIndexOne` once per item, a walk of the whole record each time. The new `RecordOffsets` memo reads
each record's offsets from PB6667's one walk (`OffsetsInRootWithEveryIndexOne`), and both answers share
`RecordLayout.PlacedSubject` (a level-66 alias at data-name-2) and `RecordOf`. Measured in process on a 6000-item record: 2626 ms
per-item against 2 ms per record, with equal sums. `RecordOffsetWalkDriftTests.TheRecordMemo_IsTheOneItemAnswer` pins them equal.

**PB6661, in part: the variable-length extent law is record geometry.** `IsVariableLengthRecord`, `MaxDynamicExtent`, the
dynamic-leaf walk, `StructureOf`, `LayoutCodeOf`, `StructureOverhead` and `CarriesStructure` moved from `FileModel` to `RecordLayout`.
`FileModel` asks them, and `RecordLayout` no longer calls `FileModel` (`RecordGeometryHomeDriftTests`). The file-key half (a
`FileKeyMatching` type) is not moved. Thirteen stored 1985 code reads name those members, and `code_read_landing.py` refuses moving
a named member. `KeyIndexOfKeyItem` and `IsInRecordOfFile` changed since their reads' pins, so `code_reads.py resite` cannot carry
them. The note records the rows owed a re-read.

**PB6679, in part: the FILE STATUS scan's abbreviation subject.** The condition binder's carry now holds the subject node it was
bound from, and it records that node against every object it is inserted before (`ResolvedOperands.RecordInsertedSubject`,
§2023:8.8.4.12.4 GR1, the EVALUATE splice of §2023:14.9.13.3 SR8). `FlagConformancePass.FileStatus` reads it and carries none of its
own. `FlagPopulationTests` gains four abbreviation cases, and `FlagPassResolutionDriftTests` refuses a carried subject. The
data-description half is not neutral. A probe of `05 A TYPE NE-T VALUE ZERO` under `>>FLAG-14 VALUE-ZERO ON` and
`VALUE-FIG-CON-LENGTH ON` showed it: the written-clause detectors flag VALUE-FIG-CON-LENGTH on an item whose length the type
specifies, and miss VALUE-ZERO on a numeric-edited one (§2023:13.18.57.4 GR1). Reading the binder's item fixes both and changes
the output, so it goes to the fix lane as a defect.

**Self-review.** Architecture: the model keeps its layering (no `Binding` type is called from `Binding.Model`; the key half's
placement is noted for whoever moves it). Full code: each moved body is token-identical apart from its type prefix. The new walk is
the old `OdoTableOnOrBeneath` recursion, and the carry records only where the binder inserts. Performance: the memo removes the
quadratic walk. `MinExtent` asks `OdoTableBeneath` twice on its bit arm, which is linear. Duplication: the sweep found the fifth
and sixth ODO walks and folded them.

**Verdicts.** Unit `Passed! - Failed: 0, Passed: 44063`. Drift and flag filters passed. Oracle
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 5b8cd5d0684e, new 65de3f1b566c) ===` before the PB6679 change. The report of
wave 20262274 C quotes the final run and the audits.
