## One general format per closed figure, and one home for the parse layer's grammar facts (PB6452, PB6454, PB6458)

Wave 20262205 group A: three R2 unify findings of the PB1754 review, two mechanisms.

**PB6452: the closed formats' three tables named one format three ways.** `ClauseCardinalities.ByClauseContext`,
`ClosedFormats.ByContext` and `ParagraphPeriods.ByContext` each carried their own copy of a closed general format's 2023
subclause, its 1985 locator and its subject. Re-probed on this tree through the §4 oracle's own cases: at `--std 85` a
repeated FD clause (pb917-fd-block-contains-twice) cited "ANSI X3.23-1985's general format", while the unrecognized clause
of the same entry cites §1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2; the identification division was
"identification division" in one table and "IDENTIFICATION DIVISION" in the other. Fix: `Frontend/Cst/GeneralFormat.cs`,
a sealed class with a private constructor and one member per figure (13), carrying the 2023 subclause, the 1985 subclauses
(one per I-O module where each prints its own), subject, noun and format label, and the one citation `CitationIn(edition)`.
`ClauseList` became `(Format, Figure, Earlier)` with the per-edition counts and order in `ClauseFigure`, so an earlier
figure cannot name another format; `ClosedFormat` is `(Format, Diagnostic)`; `ParagraphPeriod` is `(Format, Printed,
OwnSentence, Printed1985)`. `ClosedFormatPass` reads the noun from the format instead of reaching into `ClosedFormats`.
`GeneralFormatDriftTests` holds every row to `GeneralFormat.All`, every key two tables share to one format, each format to
its shape and its citation per edition. Oracle (`compare_oracle.py --diff`, base a14a9e360221): `=== ARCH-ORACLE:
DIFFERENT — 17 of 23858 cases differ`, every one this note's target: a COBOL2423/2987/3407/3408 message at 85 now cites
the format's own 1985 subclause (§1985:VI.3.2.1, §1985:VI.4.4.2, §1985:VI.4.5.2, the FD's and file control entry's module
subclauses, all four I-O-CONTROL modules), and the identification division's subject is IDENTIFICATION DIVISION at every
edition (the pb6009 golden follows). Codes, severities and positions are unchanged.

**PB6454 and PB6458: the parse layer's grammar facts.** Eighteen statics of `CobolErrorStrategy` and `AdmittedKinds`
held facts read from the ATN in four memo idioms (ConcurrentDictionary, Lazy, `??=` under a benign race, an sbyte[]),
some from a recognizer argument, walked by ten hand-written closures with their own edge rules and three ways of listing
a rule's states. Fix: `Frontend/Parsing/ParserGrammarFacts.cs` holds every one, over `CobolParserCore._ATN` alone, memoized
as a `Lazy<T>` (whole-grammar facts) or a `PerIndex<T>` (an array per rule or state, value before flag, so the
every-Sync `ReachesErrorProduction` stays an array read). FIRST sets read the ATN's own memo (`FirstOf`), so three caches
went. `StatesOf(rule)` is the one listing; `Closure(state, ClosureEdges)` is the one epsilon closure, its flags (`Calls`,
`Predicates`, `RuleEnds`) carrying exactly the five walks' rules; `RulesReachedFrom` the rule-level walks. Sibling sweep
(grep of `CobolParserCore._ATN`, `atn.states` scans and static token-set caches over `src/WiseOwl.Cobol.Frontend`):
`CobolParserCoreBase.StatementOpeners` (a second copy of the statement starts) and `FollowSet` (a full ATN scan per rule,
now the `CallsTo` index), `ClosedFormats.EntryNameOnlyWords`, `LiteralTokens.Whole` (now `WholeLiterals`), the
`ReservationGateRewriter.RuleSpells` scan (now `StatesOf`) and `TokenRetypes.IntrinsicKeywordNameTokens` moved too.
`ParserGrammarFactsDriftTests` refuses the three shapes anywhere else in the front end. Oracles: the diagnostics oracle
shows PB6452's 17 cases and nothing else; `=== PARSE-ORACLE: IDENTICAL — 23858 cases`.

**Self-review.** Architecture: one type per job (the format, the facts), the tables keep only their deltas. Full code:
each closure's edge rules re-derived from its old body before it was replaced (the FirstTokenEdges and HeaderWords walks
expand a rule's stop state, the call-entering walks do not; kept, and named by `RuleEnds`). Performance: the Sync-path
memo stays an array; `ReachesABlock` no longer scans every ATN state per rule. Duplication: the statement openers had two
copies, now one. A latent oddity is kept, not changed (behavior-neutral wave): `FirstTokenEdges` leaves a nullable rule
through its stop state into every caller's follow, reported as a lead.

**Tests.** Unit (whole project) and the conformance refusals; see the group's report for the verdict lines.

**Replay (wave 20262219).** Train 20261130T002329Z's gate was RED on its audits: `drift_rules.py --check` named `ParserGrammarFactsDriftTests` a tree-wide sweep without `[Trait("Sweep", "tree")]`; the trait is added. The two commits were cherry-picked onto main d7fc6cf60f; main's PB6207 had meanwhile added a hand-rolled `RelationalOperators` cache to `AdmittedKinds` (the sibling the drift test now refuses), which became `ParserGrammarFacts.RelationalOperators`, FIRST of `comparisonOperator` read through `FirstOf` (the ATN memoizes it). `TwoArmCiteRatchetDriftTests`'s baseline drops 669 to 667. Verdicts: Unit `Passed!  - Failed: 0, Passed: 43619`; RepoDrift 269 passed plus the ratchet after its baseline; Conformance `Passed!  - Failed: 0, Passed: 29753`.
