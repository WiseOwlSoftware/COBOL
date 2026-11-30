## Entry 4194 — 2026-11-30 12:32 PST — The CALL graph names a method as its source unit; the data map's dynamic table is no runtime class; "not listed" counts every unprinted line

PB6148: `CrossReferenceBuilder.Calls` mapped only Program symbols to a FROM, so a CALL or CANCEL inside a method (or function) printed `-`.
A method is no cross-reference symbol, so `ListingEdge` gained `FromUnit` (the unit's `ListingProgram.Name`) used when no program
symbol stands for the line's unit; text and HTML print it. Re-probe (oocall.cob, --std 2023 xref): before `-  26  CALL  MAINQ`, after `M1  26  CALL  MAINQ`.

PB6354: the data map printed `.NET T1 : CobolDynTable<string>`. `DataItem.ListedFieldType` spells a dynamic table as `dynamic table of <element>`;
`FieldType` stays the emitters'. The PB6226 review lead R1-1 is folded in: `ListingDynamicCapacity.CapacityRegister` and
`ListingDataItem.CapacityOf` link the table and its CAPACITY IN register by entry id (rows print `CAPACITY IN #n` and `CAPACITY OF #n`).
JSON schema regenerated (new `fromUnit`, `capacityRegister`, `capacityOf`).

Tests: ListingCallGraphTests (method/factory-method CALL and CANCEL FROM), ListingDataMapTests (links, no runtime class name); Listing filters green
in Conformance (100), Unit (1084).

Two train gates (20261129T034344Z and its bisection -b1) went RED on three Conformance listing tests
(`ListingDataMapTests.ATableOfDynamicCapacity_IsDataMapped_AsDynamic_WithThePhrasesItWrites`,
`ACapacityRegister_IsInTheDataMap_MarkedImplicit_AtItsTablesLevel`, `ListingCallGraphTests.AMethodsLiteral_ReachesAnOutermostProgramOfTheGroup`):
the JSON contract check (`ListingJsonContract.AssertHolds`, `JsonSchemaSubset`) refuses the schema keyword `default`, which the
generator wrote because `ListingEdge.FromUnit` and `ListingDataItem.CapacityOf` were optional constructor parameters (`= null`).
The root is the optional parameter itself, a compatibility default the project forbids (CLAUDE.md rule 4): every new member is now a
required positional parameter (`ListingEdge.FromUnit`, `ListingDataItem.CapacityOf`, `DataAttributes.CapacityOf`, and the renderers'
`CrossReferenceText.EndText` and `HtmlListingRenderer.SymbolLink` unit arguments), every constructor states it, and the regenerated schema
carries no `default`. `CrossReferenceBuilder.Calls` reads a unit's name from a dictionary built once instead of a linear scan per edge.
The JSON writer's round-trip fixture now carries a `fromUnit`, a `capacityRegister` and a `capacityOf` value, so the three members are
written and read back by `JsonListingWriterTests`.

PB6404 (wave 20262224 A): the statistics' "not listed" count read `Printing == NotListed`, so a further comment-entry line of a
replaced DATE-COMPILED paragraph, which the source section does not print, was counted as listed. Decided in DESIGN-listing.md
sections 4.5 and 6.8: "not listed" is every line the source section does not print (`Printing != Printed`), the reader's view.
Re-probe at `--std 85` of a DATE-COMPILED paragraph with one further comment-entry line: `not listed 0` before, `not listed 1` and
JSON `"unlisted": 1` after. The schema description was regenerated. Tests: `ListingSectionRenderingTests.TheNotListedCount_IsEveryLineTheSourceSectionDoesNotPrint`
(unit) and the 1985 DATE-COMPILED conformance case's new `Unlisted == 1` assertion; Unit (Listing, the process-boundary, process-observation and
backend-contract filters) Passed 1153 Failed 0; Conformance `.Listing.` Passed 98 Failed 0.

Train 20261130T181415Z's gate went RED on three Unit cases (`RunUnitProcessBoundaryTests.ARefusedDeleteFile_…`,
`ProcessObservationDriftTests.AChildThatJoinsAJobOfItsOwnFirst_IsStillInTheHostsJob`, `ListingCliTests.ToStandardOutput_…(html)`).
Each was a harness non-observation, 2 m 9 s to 2 m 22 s with no stdout under the whole-population load, or a capture file another
process still held after such a stall. None reads anything this branch changes, and all three pass on this tree (in the 1153 above).
They are host-load non-observations (the PB3108/PB4398/PB4681 family), not a defect of this branch.

