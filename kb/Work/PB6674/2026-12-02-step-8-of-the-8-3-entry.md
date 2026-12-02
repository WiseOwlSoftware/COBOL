# PB6674, 2026-12-02: this note is step 8 of the ReportSectionBinder decomposition

The design is DESIGN-architecture-review §8.3 (12). This file stands beside the note (CLAUDE.md rule 8); the note's body is
unchanged. **Step 8 of 14; blocked by PB6698 (step 7).** The note's frontmatter `blocked_by: []` predates the design; the
dispatcher reads this addendum's blocker. The chain spans the walk (`BindReportEntry`, step 10) and the operand recorder
(`RecordSourceOccurrences`, step 9), so it is unified here, while both still stand in the binder and are edited where they stand,
before either moves.

The note's Target ("one `ReportGroupBuild.PresenceOf(ownCond, fromDepth)` returning an immutable Presence") is refined to what
keeps the emitter untouched: the four model types already carry the three facts as members the emitter reads, so the builder
writes them through one interface instead of returning a value each caller copies.

- **Wave kind:** unify (with the move of the walk's two nested types to the folder).
- **Sites** (read at main 53149179a4, 2026-12-02):
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:1898-1996` (`ReportSectionBinder.ReportGroupBuild`, `ReportSectionBinder.ReportRepetitionFrame`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:2380-2874` (`ReportSectionBinder.BindReportEntry`: the line at 2607-2613, the SUM counter at 2636-2642, the printable field at 2835-2844, edited where it stands)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:3457-3518` (`ReportSectionBinder.RecordSourceOccurrences`, edited where it stands; `ReportSectionBinder.PresentCountersOf`, `ReportSectionBinder.VaryingUsesOf`, which move)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportModel.cs` (`ReportLineModel`, `ReportFieldModel`, `ReportSumModel`, `ReportItemOccurrence`: each implements the interface with the members it has)
- **Target:** `ReportGroupBuild` and `ReportRepetitionFrame` become top-level types of the folder (`Binding/ReportSection/`).
  `IReportPresence` (public, `Binding/IReportPresence.cs`, beside the model it types: `PresentWhenCtxs`, `PresentCounters`,
  `RepetitionGuards`) is implemented by the four model types, unchanged in shape. `ReportGroupBuild.Present(IReportPresence target,
  int fromDepth, ConditionContext? own, IReadOnlyList<ReportVaryingUse> inScope)` is the one writer of the recipe: the chain's
  conditions from `fromDepth` outermost first, then `own`, then the counters those conditions name in `inScope`
  (`PresentCountersOf`, moved here), then the DEPENDING guards (`GuardsHere`). The four callers pass what differs: the line and the
  sum counter `fromDepth` 0; the field the line's depth and `own` only when it opened no line; the sum its per-column `inScope`;
  the occurrence `st.Chain` whole. `VaryingUsesOf` moves beside it. PB2416, which later cuts the parse contexts out of the model,
  then has one writer to change, not four.
- **Seam:** `ReportGroupBuild.Present` over `IReportPresence`.
- **Pinning test:** `ReportSectionDecompositionDriftTests` gains the rule that no file but `ReportGroupBuild.cs` adds to
  `PresentWhenCtxs` or `RepetitionGuards` or assigns `PresentCounters` of a report model type (the emitter and `ReportWriterBinder`
  read them), seen red on a planted fifth writer; its ratchet loses the two nested types.
- **Invariant kept:** §2023:13.18.41.4 GR2b ("all its subordinate data items are also declared to" be absent) and
  §2023:13.18.38.4 GR13 ("the value of data-name-1 is evaluated just before the processing for the first LINE clause"): the
  order of each list is today's, so the AND the emitter composes is the same expression.
- **Code reads:** no stored 1985 read names a member this step moves (`ReportGroupBuild`, `ReportRepetitionFrame`,
  `PresentCountersOf`, `VaryingUsesOf`); `BindReportEntry` and `RecordSourceOccurrences` are edited where they stand and still
  resolve, so the 7 reads naming `BindReportEntry` are untouched.
- **Oracle requirement:** `python scripts/arch/compare_oracle.py` prints `ARCH-ORACLE: IDENTICAL` against the wave's base: the
  emitted C# byte-identical (the presence tests the emitter writes are the evidence) and the diagnostics identical in content and
  order. A difference is a `kind: defect` lead, never part of the wave.
