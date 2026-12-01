## PB6453, PB6455, PB6456, PB6457, PB6461, PB6422: the error strategy decomposed, its diagnosis typed, one parser of a recorded >>COBOL-WORDS map

Wave 20262246 group F, six R2 findings of the PB1754 review on one root, `CobolErrorStrategy` (3,552 lines, 12 nested
types, one private state bag), and the `>>COBOL-WORDS` carrier beside it. Behaviour-neutral: every step was checked with
`python scripts/arch/compare_oracle.py` against the base capture c612a10548b3, IDENTICAL 24062 cases each time.

**Re-probe.** Each note re-read on this tree: the strategy still held the walk, the position, the left-statement
bookkeeping, the unit-tail discard and the hint chain (GrammarFacts had left already, PB6454); the listener still parsed a
`[COBOLnnnn]` prefix; `CobolWordsMap.FromDirectiveText` still re-split the directive with `Split('"')`, and
`CobolWordsOp.Withdrew`/`WithdrawnSyntax` still built sentences in the data carrier.

**PB6422.** `CobolWordsDirectiveProcessor.ReadRecorded` reads a skeleton's recorded map with the one directive parser
(`OoExpansion` and four tests call it; `FromDirectiveText` is deleted). The withdrawn-word sentence is
`Editions.Diagnostics.WithdrawnWordNote` (`Cause`, `OfSyntax`), called by the listener's note and the DECIMAL-POINT and
CURRENCY SIGN binders; it is a type beside `DiagnosticCatalog`, whose rows DESIGN-architecture-review §8.3 (2) means to generate.

**PB6461.** `ParseError(Code, Message)` is the strategy's report; `CobolParserCoreBase.NotifyParseError` counts it (its own
count in `NumberOfSyntaxErrors`, reset by `Reset`) and hands it typed to an `IParseErrorSink` (`CobolErrorListener`), with
the message to every other listener. No source writes or parses a code prefix (`ScreenReportingDriftTests`). The margin-R,
withdrawn-word and directing-statement notes are `SyntaxErrorCauseNotes`: one ordered reader list, one location mapping,
one once-per-cause set.

**PB6453, PB6455, PB6457.** Top-level internal types, each its own file: `ResimulationWalk` (with `Admitted`,
`ResidueProbe`, and the `MaxResimulatedTokens` bound), `OffendingPosition`, `UnitTailDiscard`, `RecoveryLedger` (the
statements the recovery left, its suppressed terminator; the strategy consumes the terminator it says is due), and the
shared `StatementNames` and `ParseTreeTail`. `CobolKeywordTokens.IsReservedWord` and
`ParseErrorDiagnoses.UnownedScopeTerminator` take the two helpers other files reached into the strategy for. The four
per-fault facts are one record, `ReportedFault`. The strategy class is about 1,000 lines of overrides and the report path.
DESIGN-architecture-review §8.3 gains entry (11).

**PB6456.** `ParseErrorDiagnoses` holds the catalogue, declared in `CobolErrorStrategy.cs` beside the strategy: eight
stored 1985 code reads name `GuessCobolIntent`, `ClosedFormatResidue`, `FigurativeSpellingMessage` and
`UnownedScopeTerminator` at that file, and `code_read_landing.py` refuses a branch that moves them without their re-read,
which an implementer cannot run (PB6510). Its file move is a lead. The catalogue: 24 arm methods of `(Fault, List<DiagnosticHint>)` in the ordered
`Arms` table, each row saying whether the arm yields to a structural hint; `GuessCobolIntent` reads the fault once and
applies that rule once. `HintRank` replaces the integer priority with the six values the arms used. The note's
"one descriptor, one arm" drift test is not true of the design (COBOL2269, COBOL2072 and COBOL5506 each have several arms);
`ErrorStrategyDecompositionDriftTests` pins the strategy's nesting, one row per arm, the runner as the one structural-rule
site, and every rank a `HintRank`.

**Self-review.** Architecture: one concern per type, no type reaches back into the strategy. Full code: every early return
of `Report` keeps its flag semantics (the reset the PB6457 scenario wants would change behaviour, so it is a lead). The
paren test the mnemonic arm shared with the strategy is inlined with both twins (ParenTokenTwinDriftTests). Performance:
the arm table is static, and the runner allocates one `Fault` per report, on the error path only. Duplication:
`StatementNames` replaces the walk's second copy of the rule-name split.

**Tests.** Targeted unit filters (the CobolWords, parse-recovery, screen-reporting, edition-read and decomposition sets)
green; the whole unit suite's verdict is in the wave report.
