## R2 batch 3b (pin 9e65164eb3a9): 4 findings on this note

### `parser-tree-1--architecture--f2#3` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The comparison-operator reading is string munging of GetText() in two layers (clone family R0-0085); a typed operator kind belongs beside the relational gate

**Rule:** One rule in one place (DESIGN-architecture-review section 5.2); clone family R0-0085

**Scenario:** CompileTimeExpressionEvaluator.MapOperator and ConditionBinder.MapOperator (11 lines each) decide the operator by Replace of IS, THAN and TO and by substring Contains over the concatenated token text of a comparisonOperator node, returning operator strings. A spelling the grammar adds (the 2014 not-equal symbol was one, kb/Work PB3604) is recognized by whichever copy is edited, and a substring test cannot fail loudly: an unclassified spelling falls through to the equal arm. The grammar already has typed tokens (RelationalOperatorGate asks comparisonOperator().NOTEQUAL()).

**Target:** One ComparisonOperatorKind enum (Equal, NotEqual, Less, LessOrEqual, Greater, GreaterOrEqual) and ComparisonOperatorKind.Of(Core.ComparisonOperatorContext) read from the node tokens, in Frontend.Expressions; both consumers call it, the switch throws on an unclassified shape, and the string encoding and NegateOp are deleted.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:666-676 (CompileTimeExpressionEvaluator.MapOperator); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs:2083-2093 (ConditionBinder.MapOperator)

### `parser-tree-1--duplication--f2#1` (finding, unify, votes upheld/upheld/upheld)

**Finding:** Relational-operator fold (MapOperator/NegateOp) written twice across the Frontend/Compiler boundary

**Rule:** DESIGN-architecture-review §5.2 / dimensions.md 4: one rule in one place; CLAUDE.md rule 4 (no parallel copies)

**Scenario:** CompileTimeExpressionEvaluator.MapOperator is a hand-copied, string-Replace based fold of ConditionBinder.MapOperator (its own doc says duplicated across the layer boundary). The copies already diverge: Frontend NegateOp falls back to == for an unknown operator, the Compiler copy throws. A spelling change (e.g. a new comparisonOperator alternative or a fix to the Replace(TO/IS) text stripping) must be made twice, and a directive >>IF can silently disagree with the runtime IF.

**Target:** One fold over the comparisonOperator parse node (token-based, in Frontend, next to RelationalOperatorGate); ConditionBinder, KeyedIoBinder, VersionConformancePass and the evaluator call it; both private copies deleted.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:665-680 (MapOperator, NegateOp); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs:2082-2105 (MapOperator, NegateOperator)

### `parser-tree-1--code--f1#1` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The relational-operator fold MapOperator/NegateOp is written twice, and the copies have already drifted

**Rule:** one rule in one place (engineering-standards; design DESIGN-architecture-review §5; the overlay review lens: sibling and paired functions agreeing); ConditionBinder.MapOperator is documented as the ONE relational-operator fold and VersionConformancePass/KeyedIoBinder already consume it

**Scenario:** CompileTimeExpressionEvaluator.MapOperator (Frontend) is a byte-for-byte copy of ConditionBinder.MapOperator (Compiler): it re-derives the operator from the concatenated token text with Replace("IS"/"THAN"/"TO") and Contains(">"/"GREATER"/"OREQUAL"). Its NegateOp has already drifted from the binder NegateOperator: the binder throws ArgumentOutOfRangeException on a non-canonical operator, the evaluator answers "==" for it. A new comparisonOperator alternative or a fix to the fold in one copy leaves a >>IF constant-conditional relation (COBOL1619 lane) deciding differently from the runtime relation of the same text, and a defect found in the text-munging (which no test of the Frontend copy pins separately) has to be fixed twice.

**Target:** one fold in the Frontend (a RelationalOperators type under Expressions, derived from the comparisonOperator context or its tokens, not from GetText munging), called by CompileTimeExpressionEvaluator.CceRelation and by ConditionBinder, VersionConformancePass and KeyedIoBinder; the copies and the drifted NegateOp deleted in the same change (CLAUDE.md rule 4: no forwarder)

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:665-679 (CompileTimeExpressionEvaluator.MapOperator, NegateOp); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs:2082-2102 (ConditionBinder.MapOperator, NegateOperator)

### `parser-tree-1--duplication--f1#1` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The relational-operator fold (MapOperator + NegateOp) is written twice, verbatim, across the Frontend/Compiler boundary

**Rule:** one rule in one place (DESIGN-architecture-review §5.2; dimensions.md 4); the Compiler reads the generated parse contexts through frontend.parse (DESIGN-architecture-review §8.1), so a fold of a comparisonOperator context belongs beside the contexts

**Scenario:** CompileTimeExpressionEvaluator.MapOperator (private) is a character-for-character copy of ConditionBinder.MapOperator (public static, also called by KeyedIoBinder and VersionConformancePass): both uppercase the operator text, strip IS/THAN/TO by string Replace, and test substrings (OREQUAL, GREATER, LESS, <>). The evaluator comment admits it is duplicated across the layer boundary. The copies already diverge: the evaluator NegateOp falls back to == for an unknown operator while ConditionBinder.NegateOperator throws ArgumentOutOfRangeException, so a grammar change adding a comparison spelling is a loud failure in the runtime lane and a silent wrong fold (equality) in the directive lane (>>IF / >>EVALUATE / CONSTANT).

**Target:** One extension on Core.ComparisonOperatorContext in Frontend/Cst (for example CanonicalOperator) read by the evaluator, ConditionBinder, KeyedIoBinder and VersionConformancePass, reading the context tokens (NOTEQUAL, NOT, GREATER, LESS, EQUAL) instead of re-parsing GetText; the private copy and its NegateOp are deleted and the throwing default kept.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:660-681 (CompileTimeExpressionEvaluator.MapOperator, NegateOp); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ConditionBinder.cs:2078-2100 (ConditionBinder.MapOperator, NegateOperator)

All four findings are the mechanism of this note: the relational-operator fold (MapOperator and NegateOp) is written twice across the Frontend/Compiler boundary as a text scrape of the closed comparisonOperator token set (CompileTimeExpressionEvaluator and ConditionBinder), and the copies have already drifted. The collector put the first two on this note and left the last two (`parser-tree-1--code--f1#1` and `parser-tree-1--duplication--f1#1`, both upheld and merged into one mechanism) with no note, because its upheld bucket does not match against the register; they name this note's members and target, so they are recorded here and not filed as a note. The first finding's target is a typed ComparisonOperatorKind in Frontend.Expressions that both consumers read. Of the 10 members the findings name, 10 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
