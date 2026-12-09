# PB6669, 2026-12-02: this note is step 1 of the ReportSectionBinder decomposition

The design is DESIGN-architecture-review §8.3 (12). This file stands beside the note (CLAUDE.md rule 8); the note's body is
unchanged. Its three folded findings (PB6670, PB6671 and its own) each proposed the whole split; the design takes their parts as
thirteen steps, and this note claims only the first. The other steps are their own notes, each blocked by the step before it:
PB6672 (2), PB6673 (3), PB6695 (4), PB6696 (5), PB6697 (6), PB6698 (7), PB6674 (8), PB6699 (9), PB6700 (10), PB6701 (11),
PB6702 (12), PB6703 (13).

- **Wave kind:** extract (step 1 of 13). **Blocked by:** nothing (the first step).
- **Sites** (read at main 53149179a4, 2026-12-02; the fix-lane branches live that day that touch the file land first):
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:35-55` (`ReportSectionBinder`, `ReportSectionBinder._d`, `ReportSectionBinder._scope`, `ReportSectionBinder.Edition`, `ReportSectionBinder.Since2002`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:328-339` (`ReportSectionBinder.ExceedsThreeSignificantDigits85`, `ReportSectionBinder.MaxThreeSignificantDigits85`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:4083-4084` (`ReportSectionBinder.NotInCobol85`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:1021-1285` (`ReportSectionBinder.MinimumLastLine`, `ReportSectionBinder.RelativeGroupLowerLimit`, `ReportSectionBinder.Cobol85FinalLineCounter`, `ReportSectionBinder.GroupLimits`, `ReportSectionBinder.RelativeFirstLineFloor`)
  - `src/WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs:3999-4082` (`ReportSectionBinder.NominalPlacement`, `ReportSectionBinder.NominalPlacements`, `ReportSectionBinder.PresentWhenClausesOf`, `ReportSectionBinder.DifferentPresentWhen`, `ReportSectionBinder.EachDifferentPresentWhen`)
  - `docs/rearchitecture/architecture-edges.json` (the `compiler.binding` layer's namespaces)
  - `tests/_shared/TestRepo.cs` (`TestRepo`: the one helper that lists the report section's sources)
  - the twelve tests that read `ReportSectionBinder.cs` by path (`ClauseOperandCaptureDriftTests`, `ControlClauseCitationDriftTests`, `OccursOperandCaptureDriftTests`, `ReferenceIdentificationDriftTests`, `ReportGroupResolutionDriftTests`, `ReportItemOperandDriftTests`, `ReportItemReferenceTests`, `ReportRepeatingEntryDriftTests`, `ReportScopeBoundaryDriftTests`, `ReportSumOperandCaptureDriftTests`, `ReportValueOperandDriftTests`, `StrongGroupClassScreenDriftTests`, each under `tests/WiseOwl.Cobol.Tests.Unit/`): their path literal becomes the helper; `ReportItemOperandDriftTests.RawCallers` is keyed by a file, so its `Binding/ReportSectionBinder.cs` key becomes the helper's set (any file of the report section may call the raw refusal through its one wrapper), and steps 2 and 13, which move a caller of `ReportEntryReferenceRefused` to a new file, need no edit of it
  - `scripts/spec/data/cite-resolve-baseline.json` (whole: its 2 entries in `RelativeFirstLineFloor` and `DifferentPresentWhen` are re-keyed to the new file by hand, the count unchanged; `audit_code_citations.py` matches an entry on file, citation and kind)
- **Moves or changes:** `ReportSectionBinder._d`, `ReportSectionBinder._scope`, `ReportSectionBinder.Edition`, `ReportSectionBinder.Since2002`, `ReportSectionBinder.NotInCobol85`, `ReportSectionBinder.ExceedsThreeSignificantDigits85`, `ReportSectionBinder.MinimumLastLine`, `ReportSectionBinder.RelativeGroupLowerLimit`, `ReportSectionBinder.Cobol85FinalLineCounter`, `ReportSectionBinder.GroupLimits`, `ReportSectionBinder.RelativeFirstLineFloor`, `ReportSectionBinder.NominalPlacements`, `ReportSectionBinder.PresentWhenClausesOf`, `ReportSectionBinder.DifferentPresentWhen`, `ReportSectionBinder.EachDifferentPresentWhen`.
- **Target:** the folder `Binding/ReportSection/` and its namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`, which joins
  `compiler.binding` in `architecture-edges.json`. `ReportSectionPart` (abstract, the folder): the data binder `_d`, the report
  scope `_scope`, `Edition`, `Since2002`, `NotInCobol85` and `ExceedsThreeSignificantDigits85` with its constant, each with its
  text unchanged; `ReportSectionBinder` derives from it and keeps its file, `Binding/ReportSectionBinder.cs`. `ReportPageGeometry`
  (static, the folder): the geometry members above, `NominalPlacement` its nested record; the binder imports it with
  `using static`, so no caller's text changes. Every test that reads `ReportSectionBinder.cs` by path reads the report section's
  sources (the driver's file and every file of the folder) through one `TestRepo` helper, so a later step edits a test only where
  it names a member or a type, never to follow a path. No other member moves.
- **Seam:** `ReportSectionPart` (what every instance part derives from), `ReportPageGeometry`'s static members (what the NEXT GROUP
  binder and the layout screens read from step 7).
- **Pinning test:** the new `ReportSectionDecompositionDriftTests`: every type of the namespace is in a file of its name;
  `ReportPageGeometry` is static and names no `EditionContext`; and a ratchet over the members `ReportSectionBinder` declares (read
  by reflection from the built type) that every later step lowers and none may raise; a count below its constant is red too, so the
  step that lowers it records the new count. Each rule is seen red on a plant before it is trusted. `ArchitectureEdgesDriftTests`
  for the namespace's layer.
- **Code reads:** every member this step moves keeps its text, so the 10 stored 1985 reads that name a
  moved member in their `code-location` (re-sites applied, as `code_reads.moved_by` reads it) at main 53149179a4
  (1985-GR-XIII.3.10.10-2, 1985-GR-XIII.3.10.6-1, 1985-GR-XIII.3.10.6-4, 1985-GR-XIII.3.10.7-1, 1985-GR-XIII.3.10.7-2, 1985-GR-XIII.3.10.9-1, 1985-GR-XIII.3.10.9-2, 1985-GR-XIII.3.10.9-4, 1985-GR-XIII.3.8.4-2, 1985-GR-XIII.3.8.4-4; re-list them with `code_read_landing.py` at the wave's base) are kept with
  `code_reads.py resite`; the inventory rows that cite a moved member re-site with `record_verdicts`.
- **Oracle requirement:** `python scripts/arch/compare_oracle.py` prints `ARCH-ORACLE: IDENTICAL` against the wave's base: the
  emitted C# byte-identical and the diagnostics identical in content and order. A change in either is a `kind: defect` lead, never
  part of the wave.
