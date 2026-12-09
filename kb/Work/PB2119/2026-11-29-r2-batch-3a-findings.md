## R2 batch 3a (pin 9e65164eb3a9): 2 findings on this note

### `preprocessor-1--architecture--f2#7` (finding, delete, votes upheld/upheld/upheld)

**Finding:** FixedFormLine.SequenceAreaLength is unreferenced

**Rule:** dead and obsolete code is removed (kb/Work R69 DESIGN-architecture-review §3); reachability is measured (census R0-0186)

**Scenario:** FixedFormLine.cs:20 declares SequenceAreaLength = 6; no file of the solution reads it (the sequence area is derived from IndicatorColumn through CharacterPositions), so the constant states the layout twice and could drift from IndicatorColumn without any test noticing.

**Target:** delete the constant (the census target); the PB2119 delete wave may instead define IndicatorColumn from it, but only if a reader then uses it.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/FixedFormLine.cs:20 (FixedFormLine.SequenceAreaLength)

### `preprocessor-2--architecture--f1#4` (finding, delete, votes upheld/upheld/upheld)

**Finding:** Three product members only tests use or nobody uses (TextInclusion.Holds, PhysicalLineSet indexer, NormalizeToFreeForm(string, InitialReferenceFormat)) are dead code kept alive

**Rule:** DESIGN-architecture-review §8.7 test-only rule (c): the rest is dead product code a test keeps alive; kb/Work R69 DESIGN-architecture-review §3 dead and obsolete code is removed

**Scenario:** TextInclusion.Holds has no caller (only a cref in ListingLineIndex.cs:11), PhysicalLineSet.this[int] is read once, by PhysicalLinesTests.cs:76, while every product reader uses .Lines, and the two-line NormalizeToFreeForm(string, InitialReferenceFormat) overload forwards to the gates/path overload for seven test calls: three public members reviewed and kept compiling for no product path, and the overload is a forwarder CLAUDE.md rule 4 forbids

**Target:** Delete TextInclusion.Holds and the PhysicalLineSet indexer (the test reads .Lines[0]); delete the string overload and have its tests call the mapped overload (or one test helper) with .Text

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/TextStageTrace.cs:40 (TextInclusion.Holds); src/WiseOwl.Cobol.Frontend/Preprocessor/PhysicalLines.cs:126 (PhysicalLineSet.this[int]); src/WiseOwl.Cobol.Frontend/Preprocessor/ReferenceFormatProcessor.cs:82-83 (NormalizeToFreeForm(string, InitialReferenceFormat))

Both findings are dead code at the pin for this note's delete program: FixedFormLine.SequenceAreaLength is referenced nowhere, and TextInclusion.Holds, the PhysicalLineSet indexer and NormalizeToFreeForm(string, InitialReferenceFormat) are used by tests only. This note names no member by name; the findings are recorded here and not filed apart, as the same mechanism (a measured deletion) found by the R2 review rather than the census. Of the 4 members the findings name, 2 are declared in the files the sites name on the tree after the pin; not found there: WiseOwl.Cobol.Frontend.Preprocessor.PhysicalLineSet.Item, WiseOwl.Cobol.Frontend.Preprocessor.ReferenceFormatProcessor.NormalizeToFreeForm. The sites are the pin's. Tree since the pin: the string overload of NormalizeToFreeForm is gone (only `LogicalLineConverter.NormalizeToFreeFormMapped` remains, after PB2328's split), so that third of the second finding is moot; `FixedFormLine.SequenceAreaLength` and the PhysicalLineSet indexer (`this[int]`, which the member check cannot find by name) are still declared.
