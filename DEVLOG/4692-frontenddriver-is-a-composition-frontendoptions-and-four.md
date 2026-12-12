## Entry 4692 — 2026-12-11 21:11 PST — FrontendDriver is a composition: FrontendOptions and four extracted stages (PB6244 step 2)

PB6244's step 1 made `FrontendDriver.Parse` return one immutable `FrontendResult`. Step 2 splits what was left of the 745-line type into the
five concerns its DESIGN-architecture-review §8.3 row names, one commit each, with the §4 oracle (`compare_oracle.py`, 24698 cases against the
merge base) `IDENTICAL` after every one: the options record, `DebuggingLineSyntax` (the §1985:VI.7.3 both-ways debugging-line reporters), `GroupParse`
(lex and parse with the token and tree screens), `TextStages` (the normalizer, the preprocess stages, the comment-entry fixed point, `LeftDirectives`) and
`ImplicitOpFixedPoint` (the §2023:14.9.28.4 GR14 loop with `LocateEndPerform`). They went in dependency order, so no member of the driver ever
forwarded to a type that had left it.

**Options.** `FrontendOptions` replaces the six init properties and `AddCopySearchPath`; the copy search path is an init-only list, so
`CompilerDriver.NewFrontend` builds the NIST `copylib` entry before it constructs the driver, and the nine tests that added a directory
afterwards pass it in the options. The 66 test files that wrote `new FrontendDriver { ... }` were rewritten by one pattern.

**Drift tests and the inventory.** Eight source-reading drift tests that opened `FrontendDriver.cs` read the file that now holds the rule
(`CommentEntryResolutionOrderDriftTests`, `CobolSpaceDriftTests`, `LiteralScanDriftTests`, `LiteralScreenDriftTests`, `EditionReadDriftTests`,
`PhysicalLinesDriftTests`, `DirectiveLinesDriftTests`, `InlineEditionComparisonDriftTests`). Preflight's `EveryCodeLocation_ResolvesInTheTree` named 16
`code-location` entries of 12 inventory rows that cited a moved member; three `record_verdicts` batches (1985: 3 rows, 2002: 3, 2023: 6) retired each and
cited it in its new file (`audit_witness_loss.py --check`: 0 unexcused, 16 retired; no GAP change).

The three stored 1985 code reads of `LexAndParse` (1985-SR-IV.4.2.1-1, 1985-SR-IV.4.2.1-3, 1985-GR-VI.5.9.5-5) were re-read, not re-sited: an independent reader and a separate refuter read each rule against `GroupParse.cs` at 8db73c12aa (all CONFORMS, all UPHELD), imported unedited with `code_reads.py import --replace` (3 confirmed, 0 contradicted).

**Self-review.** Architecture: one mechanism per type, no C# text in a bound node, `TextStages` is public only because the tests read
`LeftDirectives`. Code: bodies moved verbatim (the oracle proves it); `ParseCopyOf` and the two screens became static since they read no
state. Duplication: none added. Performance: the driver now constructs three small objects per `Parse`.

