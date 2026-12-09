## Entry 4569 — 2026-12-09 05:48 PST — PB6815: every regex of the product is a [GeneratedRegex], and SYSLIB1045 is a build error under src/

kb/Work PB6815. The compiler built its regexes at run time: a `RegexOptions.Compiled` pattern in FrontendDriver's type
initializer (Reflection.Emit on every process start), about twenty `new Regex` per NIST program in NistPreprocessor, compiled
patterns in IntrinsicCitations, and ListingCitation properties that built a new regex on every call.

Every `Regex` of `src/` is now a `[GeneratedRegex]` partial method, its pattern and options unchanged and `Compiled` dropped:
FrontendDriver.EndPerformWord, the NistPreprocessor patterns (its literal search an ordinal `IndexOf` loop, `RewriteOrdinal`),
IntegerOperandConstants.ParenthesizedRun (the PICTURE repetition expansion, which main moved out of ConstantEntryBinder while
the branch waited; the merge converted the moved copy), WrittenSource.LineBreakRun, IntrinsicCitations and ListingCitation.
`src/.editorconfig` sets `SYSLIB1045` to error, so a regex built from a constant pattern fails the build (proved with a probe
`new Regex("a+")` in WiseOwl.Cobol.Listing). `WiseOwl.Cobol.Analyzers` (netstandard2.0, no generator) keeps its one regex;
`tests/_shared` is test-only and unchanged.

Measured CPU per cobol.exe (Debug, 5 runs each): g85_f34_03 and NC101A `--nist` show no change above the shared host's noise;
the 2 to 10 ms a compile the note estimated lies below it. The work is removed structurally and the analyzer keeps it removed.

