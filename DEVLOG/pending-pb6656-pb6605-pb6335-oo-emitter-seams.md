## PB6656, PB6605, PB6335: the record geometry, the EXTERNAL descriptor and the emitted element's facts each get one home

Wave 20262284, group C (cluster PB1754, R2 restructures). Three behavior-neutral restructures land; the fourth note of the
group, PB6337 (one GR9 argument-crossing decision for CALL and INVOKE), is handed on unstarted.

**PB6656: FileModel's record sizes are RecordLayout's.** PB6661 had already moved most of the record-geometry statics; the
re-read found four left on FileModel: `MaxRecordSize`, `MinRecordSize`, the `MinExtent` walk and `IsOutOfLineRecord`. They
moved to `RecordLayout`, and all 13 code callers, one test and four docs now call `RecordLayout`. `IsOutOfLineRecord` went to
`RecordLayout` rather than `DynamicLengthStructure` as the note suggested: `DynamicLengthStructure` is one SPECIAL-NAMES
declaration record, and the predicate is a fact of the record's layout. `RecordGeometryHomeDriftTests` now lists the four
names. The §8.3 FileModel row records the landing and names the next seam: the area-sharing queries and the nested key and
clause types.

**PB6605: ExternalDescriptor is a closed family.** The runtime's one `ExternalDescriptor(string Kind, …)` record carried the
record facts and the file facts side by side, keyed by a string. It is now the C# 15 `closed record ExternalDescriptor` with
two sealed members. `ExternalRecordDescriptor` owns `Disagreement(other, compared)`, which is the record agreement rule.
`ExternalFileDescriptor` owns `ControlItemsDisagree`, `EntriesDisagree` and `RecordDelimitersAgree`. `ExternalRecordFacts`
names the compared facts. The rule now has one writer: the bind-time `ExternalRecordDescriptionRules.Difference` asks the same
`Disagreement` with only its edition's facts (Size, and ValueClause from 2002), and `FileEntryIdentity` asks
`ExternalFileDescriptor.RecordDelimitersAgree`. The emitted `ExternalStore.Describe` calls construct the two members by name
through `RuntimeApi.Access`. The PublicAPI baseline was re-written: 59 added, 27 removed.

**PB6335: the emitted element's facts are one immutable ElementEmissionScope.** Twenty facts of the source element being
emitted were settable properties of the run-unit `DispatchState`, `EcState` and `CallUnitState`, among them its
declaratives, F3 handler base, RESUME landing, GLOBAL declarative slots, dispatch name, debugging subjects, F3 and F4
selection, automatic propagation, header RAISING census, self path, RETURNING place and formals. Four writers set them field
by field: `ProgramClassEmitter`, `DispatchEmitter.EmitDispatcher`, `OoEmitter.EmitTypeHalf`, which cleared only some of them,
and `OoEmitter.EmitMethod`, with four hand save/restore blocks. They are now one record, made by `OfProgram`, `OfClassHalf`,
`OfClassMembers` and `OfMethod`. `ProgramEmitter.BeginUnit` takes a unit's scope as the root of its `EmitContext`. A
method's scope, and the class members' scope, are pushed by `EmitContext.EnterElement` and restored by their `using` blocks.
`CallUnitState` is deleted, and `EcState.ComposeSizeChecking` is a `Scoped<bool>`. `ElementEmissionScopeDriftTests` keeps the
facts off the run-unit states and allows a scope to be made only by its factories.

**Neutrality.** `python scripts/arch/compare_oracle.py` against the base aade19d7fa printed
`=== ARCH-ORACLE: DIFFERENT — 10 of 24095 cases differ (baseline aade19d7fa56, new 7d289c1b20d9) ===`. All 76 changed lines
are the EXTERNAL `Describe` constructor renamed by PB6605 (`new ExternalDescriptor("record", …)` became
`new ExternalRecordDescriptor(…)`). The run counted 0 other lines.

**Tests.** The Debug build had 0 errors and 0 warnings. The Unit project returned 44111 passed and 1 failed. The failure was
`ProcedureRangeEmptinessDriftTests`: its exemption keys still named the old receivers. With the keys fixed, the filtered
re-run passed 11/11. The PB6656 filter passed 101/101 and the PB6605 filter passed 147/147.

**Also corrected.** DESIGN-architecture-review §8.6 still said the external-repository slices PB2097–PB2104 "are open".
All eight have landed, and so has PB2110, which releases PB6337's precondition. The PB5761 and PB6661 site lines now
point at `RecordLayout`.
