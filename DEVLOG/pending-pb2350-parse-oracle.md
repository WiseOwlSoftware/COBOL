## The token-stream and parse-tree oracle: every grammar wave now has its differential (PB2350)

DESIGN-architecture-review §4 item 3 asks that every grammar or lexer wave prove it changed no token and no tree. It
was the one unbuilt part of the behavior-neutrality contract, and §8.4 and §8.7 kept every grammar wave behind it
(PB2143, PB2145, PB2146, PB2333, PB2410). This landing builds it as the second observation of the §4.1 population.
That population is the same enumerator, the same compiles and the same scratch directories.

**The mechanism.** Every reading of COBOL text gets its lexer, its prepared stream and its parser from `CobolTokenStream`
(PB2735's one place, held by `TokenStreamPreparationDriftTests`). So the observer sits there:
`IReadingObserver` (Frontend, internal, an `AsyncLocal` only the observing compile sets) is told of each lexer, so it can
hear that lexer's errors, of each stream `Prepare` returns, and of each parser, so it can attach a parse listener. A
product compile reads one null per lexer, stream and parser. The test side, `ParseReadings` (Conformance), writes each
stream when it is prepared: index, type, channel, offsets, line, column, quoted text, then the last lexer's errors and
its final mode and mode stack, which is PB1715's replay form. It writes each tree when its outermost rule exits: the
rule and its syntax-error count, then the shape one node a line, or `SLL bailed at @n` for the speculative pass. The
host's new `parse` verb gzips the blobs. `capture_oracle.py --parse` writes `TestResults/arch-oracle-parse/<commit12>/`
with a manifest of kind `parse`, and `compare_oracle.py --parse` prints `TOKENS`/`TREES` per case and
`=== PARSE-ORACLE: IDENTICAL|DIFFERENT`. A manifest that names no kind is an emit capture, so every older baseline
still compares. Nothing is committed (PB3107).

**What the first capture found.** One reading was order-dependent. The keyword probe (`CobolKeywordTokens.LexProbe`) is
memoized for the process, so only the first case to ask about a word would have carried its stream. It now runs
`IReadingObserver.Unobserved`. A plant that removed the suspension turned `AMemoizedProbe_IsNoReadingOfTheCompile` red
(1 failed, 4 passed).

**Measured.** The full population was 23,833 cases, 26,061 streams, 11,803,003 tokens and 27,454 parses (26,394
`compilationUnit`, 614 `compileTimeOperandFragment`, 405 `constantConditionalExpressionFragment`, 25
`displayDirectiveFragment`, 15 `classDefinition`, 1 `interfaceDefinition`), with 1,146 SLL bails, 1,184 parses with
syntax errors and zero lexer errors, as `LexerTotalityDriftTests` requires. It took 98 s at 12 jobs. A second capture
at 5 jobs gave `=== PARSE-ORACLE: IDENTICAL — 23833 cases`. A planted grammar node (`PROGRAM_ID DOT` →
`PROGRAM_ID pb2350PlantDot`) gave `=== PARSE-ORACLE: DIFFERENT — 8 of 8 cases differ`, every one `TREES` and none
`TOKENS`, and each `--diff` showed the new node.

**Pins.** `ParseOracleDriftTests` (Conformance, 5 cases) checks five things. A directive's fragment reading is observed
beside the whole-group parse. A memoized probe is no reading. Observations are repeatable and portable over a golden,
a refusal, a NIST program and a matrix cell. Sections are well formed. A lexer error is observed with its stream.
`scripts/selftests/arch/compare_oracle/` covers both kinds' comparison and the kind-mismatch refusal. Docs:
DESIGN-architecture-review §4.2 (new) and §8.4/§8.7, plus DESIGN-listing (the front end now grants
`InternalsVisibleTo` to Conformance too), DOC_INDEX and README.

The product hook is neutral: `compare_oracle.py` (emit) against the base 8cd20505f2 gave `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 8cd20505f259, new 46fa22d887e7)`, the base's manifest naming no kind. No inventory row moved. PB2350 lands with `closes_rows: []`, as an instrument note.
