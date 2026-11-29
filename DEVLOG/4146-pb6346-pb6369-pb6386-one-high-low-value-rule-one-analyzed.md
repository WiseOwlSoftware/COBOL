## Entry 4146 — 2026-11-29 14:07 PST — PB6346, PB6369, PB6386: one HIGH-/LOW-VALUE rule, one analyzed-profile member list, one indexed-GIVING switch; PB6334: one token-typed relational-operator fold replaces the two text scrapes; CompilationUnitStart reads text-words, not a literal prefix (PB6439)

### PB6346, PB6369, PB6386: one HIGH-/LOW-VALUE rule, one analyzed-profile member list, one indexed-GIVING switch

Wave 20262195 group A. These are three small binder changes that do not change behavior. They share one branch to save cost (PB6357).

**PB6346.** `LiteralEnvironment.HighValue` and `LowValue` repeated the class dispatch that `FigurativeConstants.FillChar`
already computes for §2023:8.3.3.6.4 GR6/GR7: the national table, else the alphanumeric program collating sequence, else
the native extreme. The two copies were also spelled differently: `LowValue` fell back to a NUL literal. Outside SPECIAL-NAMES
both methods now call `FillChar('H'|'L', ...)`. Inside SPECIAL-NAMES they keep the native extremes (§2023:12.3.7.4 GR10).
`FigurativeConstants` stays where it is, because PB2395 moves it. The new type pair joins the tolerated Binding -> CodeGen.Roslyn row
of `architecture-edges.json` (walkUses 2 -> 3, removedBy PB2395).

**PB6369.** `EssentialCharacteristicsKey` keyed the analyzed profile by the synthesized `ToString` of a `PicInfo` copy.
The copy nulled six hand-listed members, and `SameAnalyzedProfile` compared a second copy that nulled five. As a result, a property
added to `PicInfo` for any purpose joined every emitted type-identity key without notice. The new `StrongTypeModel.ProfileMember` is one
list, in key-slot order. `ProfileMemberOf` gives each member's compare mode (value, own arm, not compared), its key slot (value,
empty, none) and its value. The relation compares the by-value members, and `AnalyzedProfileKey` renders the slots. The slots
spell the old record text exactly: the computed properties are included, and the elided members keep their empty `Name = ` slots.
A first shape held a `Func` per entry, and `BackendContractDriftTests` refused it, because the backend input carries no delegate
field. The enum plus one switch keeps the input data-only. `AnalyzedProfileMembersDriftTests` classifies every `PicInfo`
member: a public property or stored field must appear in the list or in the test's not-essential list. The test also checks that
no computed property is compared and that each entry reads the member it names. Lead found: the relation compares the stored
`WrittenDigitPositions` while the key renders `DigitPositions`.

**PB6386.** `ScreenIndexedGivingKey` called `PrimeKeyBytes` twice for each GIVING file. Its else-if chain left `why` null on
the conforming arm, so CA1508 misread `if (why is null) continue;` as dead code. One switch over
`(first.Descending, PrimeKeyBytes(prime))` now decides the reason. Its conforming arm is an explicit `continue`, so `why` is
always assigned. Re-probe: a `-p:AnalysisLevel=latest-all -p:AnalysisModeMaintainability=All` build of the compiler
reports no CA1508 anywhere at this tree, so the analyzer half of the finding could not be reproduced. The structural target is what
landed. Sibling sweep: of the two other `if (why is null) continue;` sites, `ScreenSameClauses` gets its null from an explicit
`_ => null` switch arm and `DataBinder.ClausePlacement` is held by the loop this week. For PB6346, a grep of `.HighValue`/`.LowValue` in the compiler finds
no other class dispatch. The per-sequence extremes in `CollatingModel` belong to a different rule.

**Self-review.** Architecture: one list for both readers, and no delegate on the backend input. Code: each entry reads the
member it names, which the drift test checks. Performance: `ProfileMemberOf` boxes all 51 values for each compared pair.
That cost falls at compile time, only on strong-type comparisons. Duplication: no `with` elision list remains.

**Neutrality.** `compare_oracle.py` against the base e14f118296a5: `=== ARCH-ORACLE: IDENTICAL — 23835 cases`.
**Targeted tests.** Unit: 156 passed, 0 failed. RepoDrift (BackendContract, ArchitectureEdges, ArchCensus): 25 passed.
Conformance (pb480 universal match, pb994 SORT/MERGE random GIVING, pb1406 concatenation): 27 passed.

### PB6334: one token-typed relational-operator fold replaces the two text scrapes

**Mechanism.** A written relational operator (`comparisonOperator`, the printed alternative set of §2023:8.8.4.2.2) was
folded twice, by `ConditionBinder.MapOperator` in the compiler and `CompileTimeExpressionEvaluator.MapOperator` in the
frontend. Both stripped IS/THAN/TO from `GetText()` and searched what was left for NOT, GREATER and OREQUAL, and each had
its own negation table: the frontend's answered `==` for an unknown input, the binder's threw. The PB2624 landing record
said the frontend copy was gone. It was not.

**Re-probe (ebfb09be34).** `git grep -n "MapOperator(string" -- src` named `ConditionBinder.cs:2111` and
`CompileTimeExpressionEvaluator.cs:664`. The sibling sweep (`grep -rn "comparisonOperator()\|ComparisonOperatorContext"
src`) found a third reading of the same token set: `SearchAllFormat2Rules.IsEqualTo`, which was token-typed but listed by
hand every token it excluded.

**Fix.** `RelationalOperators.Of` (src/WiseOwl.Cobol.Frontend/Parsing/RelationalOperator.cs) folds the operator's token
types to a closed `RelationalOperator` enum. It is total over the grammar's alternatives and throws on a node with no
relation token. `Negated` is now the only negation table. All the consumers call it: ConditionBinder's three relation
sites, `KeyedIoBinder.BindStart`, `VersionConformancePass.VisitStartKeyPhrase`, `SearchAllFormat2Rules.IsEqualTo` and
the `>>IF` evaluator's `CceRelation`, which now switches on the enum. The bound tree still carries a comparison string;
`ConditionBinder.BoundOperatorOf` is the one place that string is spelled. `ControlFlowBinder.IsIntegerLiteralText` now passes
`StringComparison.Ordinal` (CA1307). Design docs: CONDITIONS_EXCEPTIONS_DESIGN's operator-mapping sentence and the
switch-expression example in DESIGN.md and PROJECT_ORG_DESIGN.md now name the fold.

**Tests.** `RelationalOperatorFoldTests` checks each grammar alternative's spellings against the relation that
§2023:8.7.5.2 SR3-SR11 and §2002:8.7.5.2 SR1 name. It also checks that negation gives the complement, that the bound
spelling is one-to-one, and that no `src/` file folds an operator from its text. The first draft of the fold tested EQUAL
before LESS/GREATER, so `LESS OR EQUAL` folded to Equal; the new test caught it.

**Rows.** None were re-verdicted. 19 inventory rows (13 at 2023, 4 at 2002, 2 at 1985) retire their `#MapOperator`
witnesses, take `RelationalOperator.cs#Of`, and have the prose that named the text scrape rewritten (GAP unchanged).

### CompilationUnitStart reads text-words, not a literal prefix (PB6439)

Re-probe: `IDENTIFICATION  DIVISION.` (two spaces) before a `>>COBOL-WORDS` line drew no COBOL2652, because `CompilationUnitStart.IsAt` was a `StartsWith("IDENTIFICATION DIVISION")` test (single literal space, no word boundary; `PROGRAM-IDX` also counted).

Fix: `IsAt` now reads the first text-word (separator spaces skipped, word characters per `CobolCharacterRepertoire`) and accepts IDENTIFICATION/ID followed by the whole word DIVISION, or a whole-word unit paragraph name. The synonym overload rebuilds the line and reuses it, so it inherits the rule. Goldens: `pb6439-cobol-words-after-spaced-header` (refused, COBOL2652 at 2023) and `pb6439-cobol-words-before-spaced-header` (accepted from 2023). Targeted: Conformance pb6439 2/2 passed; Unit preprocessor filter 288/288 passed.

