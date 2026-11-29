## PB6334: one token-typed relational-operator fold replaces the two text scrapes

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
