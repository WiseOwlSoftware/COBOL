## PB6679: the FLAG-14 data-description detectors read the bound item, not the written clauses

**Mechanism.** `FlagConformancePass.VisitDataDescriptionEntry` (FLAG-14 g, j, k, l; §2023:7.3.15.4 GR4) worked out the PICTURE
category, the length, group-ness and the level a second time from the entry's written clauses, after the data binder had already
worked them out. PB6715 had moved the TYPE arm onto the bound item. The untyped arm still called `PictureAnalyzer` a second time
with a discard edition and kept a usage-keyword test (`UsageGivesNoLength`), a level test and a next-sibling walk
(`HasSubordinates`/`NextEntry`). The FILE STATUS half of the note (the inserted abbreviation subject) landed earlier
(w20262274c); the re-probe confirmed it on this tree (`InsertedSubjectOf` is the pass's only subject source).

**Re-probe** (`E:/COBOL-coord/scratch/acct1-pre/w20262476/w20262476d/probes/flagdd.cob`, `flagdd2.cob`, `--std 2023`).
Before the change: TYPE and PICTURE numeric-edited items flagged g/l, a picture-less item and an `ALL "AB"` 77 flagged k, and a BWZ
numeric item flagged j. After the change the output was the same, with one difference: `01 N1 USAGE NATIONAL VALUE SPACE.` now
draws k. The written-clause reader counted every usage except DISPLAY as fixing a length. §2023:13.16.3 SR8 lets a PICTURE
be left out only for the usages that fix a length, and NATIONAL is not one of them, so N1 is "a data item with no specified
length".

**Fix.** The pass reads the written VALUE clause, the syntax it flags and the line it anchors to (`WrittenValue`), and asks
every description fact of the entry's item (`DescriptionDemand.ItemOf`): g/l/j read `Pic.Category`; k reads
`HasNoSpecifiedLength`, true when the item has no subordinates and either no PICTURE or only the one the VALUE implies
(§2023:13.16.3 SR9). Deleted: `TypedItem`, `Clauses`, `IsNumericEditedPicture`, `UsageGivesNoLength`, `IsRealDataLevel`, `Level`,
`HasSubordinates`, `NextEntry` and the discard `EditionContext`. `FlagPassResolutionDriftTests` now refuses a clause read
(`pictureClause()`, `usageClause()`, `blankWhenZeroClause()`, `levelNumber()`) or a `PictureAnalyzer.` call in the pass's
files. DESIGN-flag-directives.md increments 1a/1b and the g/j/k table rows now describe the bound read.

**Goldens.** `7.3.15-FLAG-14/pb6679-flag14-national-no-picture` (accept 2023, warn-at 2023 VALUE-FIG-CON-LENGTH, prints `[ ]`)
and `pb6679-flag14-national-no-picture-before-2023` (refuse-at 2014, COBOL0900). `FlagPopulationTests.ValueFigConLength_ReadsTheBoundDescriptionsLength`
has seven cases: picture-less, DISPLAY, NATIONAL (flagged); PICTURE, BINARY-LONG, COMP-1, group (not flagged).

**Inventory.** Row GR-7.3.15.4-4 (CONFORMS) re-sited by a `record_verdicts` batch: `#IsNumericEditedPicture` retired,
`#VisitDataDescriptionEntry` and `#HasNoSpecifiedLength` added with the new unit test and golden as witnesses; GAP 0 → 0. The
first preflight was RED on `SpecTraceabilityInventoryDriftTests.EveryCodeLocation_ResolvesInTheTree` for exactly that row.

**Sweep.** `grep PictureAnalyzer.Analyze(` outside `src/WiseOwl.Cobol.Compiler/Binding/` finds nothing, so no other pass
works out a picture category again after binding.

**Found, not fixed (lead).** `01 G USAGE BINARY-LONG. 05 H VALUE ZERO.` is refused with COBOL0870 (and under COMP-1 with
COBOL1521). `SynthesizeImpliedPicturesPass` implies an SR9 PICTURE for a leaf whose effective usage, which it inherits from the
group, is one SR8 forbids a PICTURE for.

**Tests.** Unit: `Passed!  - Failed: 0, Passed: 262` (FlagPopulation, FlagPassResolutionDrift, FlagDirective,
DiagnosticPosition, ImpliedPicture, ExtractBoundaryDrift). Conformance: `Passed!  - Failed: 0, Passed: 8` (pb6679, pb6715,
pb1374).
