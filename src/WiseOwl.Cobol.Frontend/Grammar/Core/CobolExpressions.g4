// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// Literals, arithmetic expressions, conditions, and comparisons.
// Imported by CobolParserCore.g4. tokenVocab enables VSCode ANTLR4 extension token resolution.

parser grammar CobolExpressions;

options {
    tokenVocab = CobolLexer;
}

// ⛔ NOT A CLAUSE, AND NOT A VENDOR HOOK — the grammar's ERROR PRODUCTION, in the two forms below (kb/Work PB829,
// PB3390; the §2023:13.16.2 half landed first as kb/Work PB487).
//
// A word run matches ANY run of words, so wherever it sits in an alternative list it is a TOTAL SINK for everything
// the named alternatives missed. It used to be reached from SIX sites spanning EIGHT closed general formats — the
// data description entry (§2023:13.16.2), the file description entry (§2023:13.4.5.2), the sort-merge file description entry
// (§2023:13.4.6.2), the file control entry (§2023:12.4.5.1), the I-O-CONTROL paragraph (§2023:12.4.6.2), the SPECIAL-NAMES paragraph
// (§2023:12.3.7.2), the configuration section (§2023:12.3.2) and the identification division (§2023:11.2.1) — under the name of a
// "vendor/extension hook". It is not one: a vendor extension is admitted only under the dialect that owns it, never
// by a catch-all, and this compiler declares no vendor dialect. What it actually did was SWALLOW a word run the format
// does not define, at every edition and every strictness, with no diagnostic anywhere — §2023:4.2.2's warning obligation
// cannot be met for a construct the compiler never represents.
//
// Every one of those sites now spells `unrecognizedClause` or `unrecognizedDataClause`, and the run's pieces
// (residueOpening, residueItem, residueInteger) are referenced from NOWHERE ELSE (`ClosedFormatDriftTests` derives that
// from these .g4 files and fails the build otherwise). The alternative is still RECOGNIZED rather than deleted, because
// recognizing it keeps recovery local — the rest of the entry, the paragraph and the division still parse, so the user
// gets ONE named error instead of a cascade of "no viable alternative". `Validation/ClosedFormatPass.cs` refuses every
// instance BY NAME, naming the format and its §, and quotes the run's OPENING item as written (a word, or a literal
// of one or more tokens). It must be the LAST alternative at every site: ANTLR takes the first matching alternative.
//
// ⛔ TWO FORMS, BECAUSE ONE TOKEN'S READING DEPENDS ON WHAT FOLLOWS THE LIST (kb/Work PB3390). An unsigned integer can
// be the NEXT entry's level-number (ISO §2023:8.3.2.2.13: "A level-number, expressed as a one-digit or two-digit number"),
// and a level-numbered entry follows the period of only the data division's three lists: the data description entry
// (§2023:13.16.2), the file description entry (§2023:13.4.5.2) and the sort-merge file description entry (§2023:13.4.6.2), whose
// record descriptions follow. A run that held the integer there read `01 X PIC X FOO` then `05 Y PIC X.`, the period
// forgotten, as the ONE run `FOO 05 Y`, and Y's PICTURE as X's second (COBOL2423). Nothing that follows any other
// list begins with an integer, and there the run must hold one: `SOURCE-COMPUTER. XYZ 12.` (ISO §2023:12.3.5.2 prints
// `SOURCE-COMPUTER. [ computer-name-1 ] .`) had ONE viable parse while the run could not open at it, the name-less
// paragraph (§2023:12.3.5.3 SR1 lets its second period go) followed by `XYZ 12` as an unrecognized configuration
// paragraph, so XYZ was the refused word; `OBJECT-COMPUTER. XYZ 12.` read XYZ as an OBJECT-COMPUTER clause. With the
// integer admitted the computer-name's reading is viable too, and ANTLR resolves the tie toward the lower alternative,
// the name. The integer also continues the run: an IDENTIFIER-led `FOO 12` is one run, quoted by its opening (where a
// text-predicated clause is the sole survivor instead, the parse layer refuses the word; kb/Work PB3391, below).
// One production cannot hold a token in one list and refuse it in another, so the error production has two forms,
// and `ClosedFormatDriftTests` derives which list writes which from the generated parser: the data form exactly where
// a level-number may follow the list's period.
// ⚠ The data form leaves out the integer-led comma decimal (`1,5`) too, although it is never a level-number (a comma
// that no space follows is no separator, ISO §2023:8.3.5 SR2, so `1,5` is one character-string): every item that begins
// with INTEGERLIT must be out, because a predicated alternative that is the only one viable at its first token throws
// NoViableAlt there when its predicate fails — `FOO` then `05 Y` would draw a bare parse error at 05. The parse layer
// refuses the comma decimal by name instead (CobolErrorStrategy), and a bare integer there is the missing period's.

// The error production of every closed list that a level-number cannot follow: the environment and identification
// divisions' formats. Its run opens and continues at an unsigned integer.
unrecognizedClause
    : (residueOpening | residueInteger) (residueItem | residueInteger)*
    ;

// The error production of the data division's entries, whose period the next entry's level-number may follow. No item
// of its run begins with an unsigned integer.
unrecognizedDataClause
    : residueOpening residueItem*
    ;

// What a run opens with, in either form: a word or any literal but the reserved words (a figurative constant, NULL)
// and the shapes that begin with an unsigned integer (residueInteger).
// ⚠ It never begins at a RESERVED word: a run that could open with one would compete with every named alternative of
// its list (a malformed `RECORD` clause would be read as a foreign word) and, in the paragraph lists, with the
// headers that follow them. A reserved word the format does not print is refused BY NAME all the same — by
// `Parsing/CobolErrorStrategy` (its 0g hint and its Sync), which finds this production's position in the ATN and
// reports the SAME refusal from the SAME `ClosedFormats` row (kb/Work PB2533). A figurative constant (and NULL) is a
// reserved word too: with the whole `literal` rule in the run, `OBJECT-COMPUTER. XYZ ZERO.` read as one run `XYZ ZERO`.
// ⛔ A LITERAL OPENS THE RUN AS A WORD DOES (kb/Work PB3373). No alternative of a closed list begins with one, and
// nothing that follows a list does (but the data division's level-number, above), so admitting one at the left edge
// competes with no legal reading but a clause's own literal list, which keeps it (loop continuation is the lower
// alternative). Every multi-token literal shape is held, or the run would end inside a literal at a bare parse error
// with a false "a period may be missing" (`01 A PIC X FOO -1.`, `FOO "A" & "B"`): a sign-led numeric literal (ISO
// §2023:8.3.3.3.2 SR2, "If a sign is used, it shall appear as the leftmost character of the literal"; `-1` is MINUS INTEGERLIT
// outside the list and argument regions), the DECIMAL-POINT IS COMMA literals (the leading-comma `,5` here, kb/Work
// PB3390: `OBJECT-COMPUTER. XYZ ,5.` quoted XYZ while the run could not open at it) and a concatenation (§2023:8.8.3.3 GR3,
// "equivalent to a literal"), whose `&` continues the run (residueItem) with the operand after it.
// The leading-comma decimal is numericLiteralCore's alternative, with its contiguity predicate (kb/Work PB1446: `, 5`
// is a separator and an integer), and ClosedFormatDriftTests holds the split: residueOpening's numeric shapes and
// residueInteger's are numericLiteralCore's alternatives, each exactly once.
// ⚠ A RUN SHAPED LIKE A TEXT-PREDICATED CLAUSE (kb/Work PB3391). Where a clause of the same list is recognized by the
// TEXT of its word (`SEGMENT-LIMIT IS? integer`, `MEMORY SIZE …`, PICTURE's `LOCALE … SIZE …`, the SPECIAL-NAMES
// LOCALE clause) and the run cannot continue at the reserved word that clause takes next (`OBJECT-COMPUTER. XYZ FOO
// IS 12.`: the run FOO ends at IS), the clause is the prediction's sole survivor, and ANTLR throws NoViableAlt at the
// word when its predicate refuses it. The run cannot take that reserved word itself (no FIRST set of the run holds
// one, below), so CobolErrorStrategy refuses the word BY NAME in the same format (its 0g arm, predictionFailedAt) and
// consumes the run as one refusal.
residueOpening
    : IDENTIFIER
    | residueLiteral
    | {Lookahead.tokensAreContiguous(2)}? COMMA INTEGERLIT
    | (PLUS | MINUS) numericLiteralCore
    ;

// What continues a run, in either form: anything it opens with, or a concatenation's `& operand`. Reuse
// `concatOperand` only after AMPERSAND: its figuratives are reserved words, which no FIRST set of the run may hold
// (the parse layer's 0g arm must still see every one; a reserved word after `&` is the operand's).
residueItem
    : residueOpening
    | AMPERSAND refConcatOperand1=concatOperand
    ;

// The literal shapes that begin with an unsigned integer: the integer itself and the integer-led comma decimal
// (numericLiteralCore's two INTEGERLIT-led alternatives). Only `unrecognizedClause` holds them.
residueInteger
    : {Lookahead.tokensAreContiguous(3)}? INTEGERLIT COMMA INTEGERLIT
    | INTEGERLIT
    ;

// Every literal that is ONE token by itself except the unsigned integer: the quoted literals (quotedLiteral) and the
// single-token alternatives of numericLiteralCore. ClosedFormatDriftTests derives that set from the generated parser, so
// a literal token added to either rule fails the build until it is decided here. CobolErrorStrategy reads this rule
// (plus INTEGERLIT) as its one set of literal tokens.
residueLiteral
    : quotedLiteral
    | DECIMALLIT
    | FLOATLIT
    | COMMA_FLOATLIT
    | SIGNED_DECIMALLIT
    | SIGNED_INTEGERLIT
    ;

// =========================
// Value operands and ranges
// =========================

// A "value" in comparisons/EVALUATE: full arithmetic expression or literal.
valueOperand
    : arithmeticExpression
    | nonNumericLiteral
    ;

// A "value" in VALUE clauses: single value (no binary arithmetic).
// Uses unaryExpression to prevent "5 -9999" from being parsed as subtraction.
valueClauseOperand
    : unaryExpression
    | nonNumericLiteral
    ;

// Range form for EVALUATE WHEN (full arithmetic) — §2023:14.9.13.2's range-expression, INCLUDING the trailing
// `[ IN alphabet-name-1 ]` phrase, which is the only way a program can name the collating sequence that orders an
// alphanumeric / national range (§2023:14.7.8 GR2: "When the IN alphabet-name phrase is specified, the collating
// sequence used for range evaluation is the collating sequence defined by that alphabet"; with no phrase the
// ordering is "defined by the implementor"). MEASURED off the printed page (PDF p649 / folio 619): the bracket sits
// AFTER the right-hand operand brace, `IN` is NOT underlined (an optional word, §2023:5.2.3) and alphabet-name-1 is a
// required operand of the bracketed phrase. The phrase was simply absent, so §2023:14.9.13.3 SR3 — whose entire content
// is a constraint ON it — had no code site (kb/Work PB398).
// ⚠ `IN` IS ALSO THE QUALIFICATION CONNECTIVE (`qualification : (OF | IN) cobolWord`), so over an identifier-4 the
// two readings — `identifier-4 IN group` and `identifier-4` + the alphabet phrase — are BOTH complete parses and
// ANTLR's greedy `dataReferenceSuffix*` loop takes the qualifier. That is an ambiguity only the resolved SYMBOL can
// settle (§2023:8.3.2.2: "a given user-defined word may be used as only one type of user-defined word", so an
// alphabet-name is never a data-name, record-name or file-name qualifier), and it is NOT settled here: flipping the
// grammar's preference would make the opposite legal reading — a genuinely qualified identifier-4 — unreachable
// instead. WhenPhraseBinder.BindRangeHigh settles it by symbol (kb/Work PB843): a LAST `IN word` suffix that names a
// declared alphabet is the phrase, and the reference is bound without it (ReferenceResolver.WithoutTrailingSuffix).
// The LITERAL-operand spelling the printed figure shows never meets the ambiguity, since a literal takes no
// qualifier.
// ⛔ AND `IN` IS OPTIONAL (kb/Work PB983): the printed phrase underlines neither `IN` nor anything else in the
// bracket (PDF p649 / folio 619 — "[ IN alphabet-name-1 ]" is plain type), so §2023:5.2.3 makes `WHEN "M" THRU "A" AL`
// conforming. With IN omitted the word is unambiguous HERE: after a complete right-hand operand only ALSO, WHEN or
// the imperative statement's verb (all reserved) may follow a selection object, so a bare user-defined word can be
// nothing but alphabet-name-1 — whose TYPE the binder still checks (WhenPhraseBinder.RangeAlphabet). The VALUE
// clause's identical phrase cannot be decided by position (see CobolData.g4 valueClause); its binder peels it by
// symbol instead, and TrailingInPhraseDriftTests pins both formats together.
valueRange
    : valueOperand (THRU | THROUGH) valueOperand (IN? refCobolWord1=cobolWord)?
    ;

// Range form for VALUE clauses (no binary arithmetic).
valueClauseRange
    : valueClauseOperand (THRU | THROUGH) valueClauseOperand
    ;

// =========================
// Conditions (boolean)
// =========================

booleanLiteral
    : TRUE_
    | FALSE_
    ;

// signCondition has been merged into comparisonExpression to eliminate
// ANTLR prediction ambiguity — both rules started with valueOperand,
// causing exponential DFA growth on files with many figurative-constant comparisons.

condition
    : logicalOrExpression
    ;

// ── THE CONDITION TIERS (ISO §2023:8.8.4.9 / §2023:8.8.4.11; precedence NOT > AND > XOR > OR, §2023:8.8.4.11.3) ──
// Each tier is an iterative loop whose leftmost element is the tier below, so `a OR b XOR c` groups as
// `a OR (b XOR c)` and `a XOR b AND c` as `a XOR (b AND c)`. The tiers come in TWO spellings that differ in the
// LEADING element only:
//   * the LEADING tiers (logicalOrExpression / logicalXorExpression / logicalAndExpression) hold the FIRST
//     simple condition of the sequence — never abbreviated;
//   * the SUCCEEDING tiers (succeedingXorExpression / succeedingAndExpression / succeedingCondition) are the
//     operand of every connective, at every tier.
// ⛔ ONE TAIL, AT EVERY TIER (kb/Work PB1390). §2023:8.8.4.12.1: "any relation condition except the first may be
// abbreviated", and §2023:8.8.4.12.2's general format repeats ONE group — {AND | OR | EXCLUSIVE-OR | XOR} then
// {NOT | simple-relational-operator | extended-relational-operator} then object-1 — with any connective in any
// position. The abbreviated tail used to be spelled THREE different ways (OR admitted only an
// abbreviated-AND chain with no bare/NOT continuation and no XOR, AND admitted an abbreviated relation only after
// a leading one, XOR's right operand could not lead with one), so `A = B OR < C AND D`, `A = B XOR < C` and
// `A = B OR < C XOR = D` were COBOL0001 at every edition. Now every connective's operand is a succeeding tier,
// whose leftmost element is `succeedingCondition` — an abbreviated relation or an ordinary (NOT-)condition —
// and the binder's AbbrevCarry threads §2023:8.8.4.12.4 GR1's insertion through the sequence in source order.
// PartialExpressionSpineDriftTests re-derives the succeeding tiers' tails from the leading tiers' own text.
logicalOrExpression
    : logicalXorExpression ( OR succeedingXorExpression )*
    ;

// COBOL-2023 logical exclusive-or (ISO §2023:8.8.4.9; precedence NOT > AND > XOR > OR). XOR and EXCLUSIVE-OR are
// equivalent (§2023:8.8.4.11.1 NOTE). The OPERATOR is a 2023 addition (Annex E.2 item 25 reserves both words; VCR rows
// 32/41): it parses at every edition (superset — a user-word XOR is never valid in a connective slot) and is
// gated on RECOGNITION of the one `xorOperator` rule (ExpressionConstructGate.CheckXorOperator, and the
// conditional-compilation stage for a >>IF — the ONE LogicalOperatorGate body); below 2023 both words are
// USER-DEFINED words (cobolWord admits the tokens; the §2023:8.9 funnel enforces the 2023 reservation as 0901).
logicalXorExpression
    : logicalAndExpression ( xorOperator succeedingAndExpression )*
    ;

logicalAndExpression
    : unaryLogicalExpression ( AND succeedingCondition )*
    ;

succeedingXorExpression
    : succeedingAndExpression ( xorOperator succeedingAndExpression )*
    ;

succeedingAndExpression
    : succeedingCondition ( AND succeedingCondition )*
    ;

// A simple condition that is NOT the first of its sequence: §2023:8.8.4.12.1's abbreviated relation (subject, or
// subject and relational operator, omitted), a NOT before one (negatedAbbreviatedRelation, below: the logical NOT at
// 85, NOT as part of the operator for the one shape 2002 keeps), or an ordinary (NOT-)condition — a bare `object-1` is the latter's
// comparisonExpression with no operator, which the binder reads against the carried subject and operator.
succeedingCondition
    : abbreviatedRelation
    | {Lookahead.logicalNotBeforeRelationalOperator()}? negatedAbbreviatedRelation
    | unaryLogicalExpression
    ;

// The LOGICAL NOT of an abbreviated relation (kb/Work PB5123). §1985:VI.6.3.3 GRL2.1 reads NOT by the word after it:
// "If the word immediately following NOT is GREATER, >, LESS, <, EQUAL, =, then the NOT participates as part of the
// relational operator; otherwise," GRL2.2: "The NOT is interpreted as a logical operator and, therefore, the implied
// insertion of subject or relational operator results in a negated relation condition." So `A > B AND NOT >= C OR D`
// is ((A > B) AND (NOT (A >= C))) OR (A >= D): the stated >= is the operator carried on. The left-edge predicate IS
// GRL2.1 (the six words; a NOT after NOT is the relational operator's own, kb/Work PB5784), so this alternative never competes with the
// comparisonOperator alternatives that open on NOT. The grammar is the superset, and the node has two shapes with two
// edition histories, told apart by the one reader NegatedAbbreviationForms.Of: NOT before an IS-led simple relational
// operator with no NOT of its own (`NOT IS > C`), which 2002 keeps with the NOT read as part of the operator
// (§2002:8.8.4.2.4.3 GR2b; AbbreviatedConditionBinder.BindNegatedAbbreviatedRelation) and 2014 drops (construct
// abbreviated-not-is-simple-operator-removed-2014), and every other shape, which 2002 prohibits (§2002:F.1 item 22:
// "The word NOT is prohibited before the relational operators meaning"; §2002:8.8.4.2.4.2 SR3) (construct
// abbreviated-not-logical-removed-2002, COBOL0902). ExpressionConstructGate.CheckNegatedAbbreviatedRelation asks the
// reader and gates each.
negatedAbbreviatedRelation
    : NOT abbreviatedRelation
    ;

// The ONE spelling of the exclusive-or connective (§2023:8.8.4.9: "'EXCLUSIVE-OR' or 'XOR'"), shared by the condition
// tiers, the EVALUATE partial-expression spine and the constant-conditional-expression tiers, so the 2023
// introduction gate has one node to recognize.
xorOperator
    : XOR
    | EXCLUSIVE_OR
    ;

// Abbreviated combined relation condition (ISO §2023:8.8.4.12): the subject (and optionally the relational operator)
// elided from a succeeding relation — `IF A > B OR < C`, `IF A > B AND NOT < C` (NOT < is a comparisonOperator
// alternative). A bare object (`IF A = B OR C`) and NOT + bare object (`IF A = B AND NOT C`) are ordinary
// unaryLogicalExpressions whose comparisonExpression has no operator.
abbreviatedRelation
    : comparisonOperator comparisonOperand
    ;

// ── §2023:14.9.13.3 SR5 — partial-expression-1, the EVALUATE selection object whose LEFTMOST portion is elided.
// "A selection object is a partial-expression if the leftmost portion of the selection object is a relational
// operator, a class condition without the identifier, a sign condition without the identifier, or a sign condition
// without the arithmetic expression." SR8 then says what it MEANS: the object "is treated as though it were
// specified as condition-2, where condition-2 is the conditional expression that results from preceding
// partial-expression-1 by the selection subject".
// ⛔ IT IS A CONDITION WITH ITS LEFTMOST OPERAND MISSING, NOT A NEW CONDITION LANGUAGE — SR7 d) says so outright:
// "Partial-expression-1 shall be a sequence of COBOL words such that, were it preceded by the corresponding
// selection subject, a conditional expression would result". `WHEN > 5 AND < 10` and `WHEN NUMERIC OR = 0` are
// therefore conforming source. So the spine below MIRRORS the condition tiers and delegates every TAIL to the very
// same rules the condition's leading tiers use (succeedingXorExpression / succeedingAndExpression /
// succeedingCondition): only the LEADING element differs, which is the whole of SR5. Because each tier is an
// iterative loop whose leftmost element is the tier below, this spine yields the IDENTICAL grouping
// (OR ( XOR ( AND … ) ) ) that `condition` yields — and PartialExpressionSpineDriftTests re-derives that from the
// two rules' own text so the mirror cannot rot.
// The leading element is deliberately NOT folded into `comparisonExpression`: that rule is shared by every IF /
// PERFORM UNTIL / SEARCH in the corpus and the DEVLOG-621 regression (a booleanExpression alternative there broke
// subscripted comparisons at 2002+) is the recorded cost of widening it. Partial expressions are EVALUATE's rule,
// so they get EVALUATE's own entry, reached only from evaluateWhenItem.
// A user-defined class-name / alphabet-name written BARE (`WHEN MY-CLASS`) is indistinguishable from identifier-2
// here — `classConditionName`'s cobolWord alternative and `valueOperand` both match one word — so evaluateWhenItem keeps
// valueOperand FIRST and EvaluateBinder resolves that spelling by SYMBOL (the same doctrine that makes a bare
// level-88 object condition-2): ConditionBinder.BareClassWord names it, the classifier makes it Table 15's
// partial-expression row, and the SR8 rewrite binds it. The same word LEADING a longer object (`WHEN MY-CLASS AND
// WS-F = "Y"`) is claimed by evaluateWhenItem's `condition` alternative and is re-read the same way
// (ConditionBinder.LeadingBareClassWord; kb/Work PB843). The `IS`-led spelling reaches this rule unambiguously.
partialExpression
    : partialXorExpression ( OR succeedingXorExpression )*
    ;

partialXorExpression
    : partialAndExpression ( xorOperator succeedingAndExpression )*
    ;

partialAndExpression
    : refPartialComparison1=partialComparison ( AND succeedingCondition )*
    ;

// SR5's four shapes, in `comparisonExpression`'s own order and spelling with the leading comparisonOperand removed:
// a relational operator (which IS abbreviatedRelation, §2023:8.8.4.12's already-elided relation), a class condition
// without the identifier, and a sign condition without its identifier / arithmetic expression (one alternative —
// §2023:8.8.4.7.2's two operand forms occupy the same position).
partialComparison
    : IS? NOT? refClassConditionName1=classConditionName                              // class condition without the identifier
    | IS? NOT? (POSITIVE | NEGATIVE | ZERO)                    // sign condition without its operand (ZERO the keyword, §2023:8.8.4.7.2 — not ZEROS/ZEROES, PB510)
    | abbreviatedRelation                                      // leftmost portion is a relational operator
    ;

// §2023:8.8.4.10's negated condition. NOT is NOT self-recursive: Table 5 (§2023:8.8.4.11.3) admits after NOT only a
// simple-condition or '(' — "the pair 'NOT NOT' is not permissible". cceNot is spelled the same way
// (ConditionTierConnectiveDriftTests).
unaryLogicalExpression
    : NOT? primaryCondition
    ;

primaryCondition
    // COBOL-2002 boolean forms (ISO §2023:8.8.4.2.2 relation / §2023:8.8.4.3 simple condition) — gated by the
    // boolRelationAhead() predicate, so it fires ONLY when one of the relation's two operands, or the simple condition's
    // one, is a boolean expression by its own tokens: a boolean operator beside an operand at this nesting level, or a
    // parenthesized boolean literal (kb/Work PB1370, PB8050). A boolean operator in a function's argument or a subscript
    // is that argument's, so `FUNCTION INTEGER-OF-BOOLEAN(A B-OR B) = 7` is a normal comparison.
    // A normal comparison returns false and falls to comparisonExpression UNCHANGED (the shared rule is
    // untouched — the DEVLOG-621 regression lesson). booleanExpression's leaf is valueOperand, so the binder
    // unwraps the relation's operator-free operand back to a normal operand (BindPrimaryBoolean).
    : {Lookahead.boolRelationAhead()}? booleanExpression ( comparisonOperator booleanExpression )?
    | comparisonExpression
    | booleanLiteral
    | LPAREN condition RPAREN
    ;

// =========================
// Relational
// =========================

// ⛔ THE ADDRESS-IDENTIFIER IS A RELATION OPERAND (kb/Work PB1021). §2023:8.8.4.2.2 Format 3
// (message-tag-object-or-pointer-reference) prints `identifier-3 … identifier-4`, and §2023:8.4.3.1.2 identifier
// FORMAT 9 makes an address-identifier an identifier; §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 make each arm "a unique
// data item of class pointer", which is exactly what §2023:8.8.4.2.3 SR5 asks of identifier-3 and identifier-4. With
// only valueOperand here `IF P = ADDRESS OF X` was a bare COBOL0001 on conforming source. It is the ONE
// `addressIdentifier` rule PB239 gave the CALL argument (below, among the identifiers), so the §2023:8.4.3.11 storage forcing
// (PtrBindBasedAndAddressablesPass.PtrScanAddressOfTargets walks that rule's nodes) and the 2002 introduction gate
// (ExpressionConstructGate.CheckAddressIdentifier) reach this surface with no change of their own. ADDRESS is a
// reserved word that heads no valueOperand, so the new arm is unambiguous and every relation that parsed before
// parses identically — the shared comparison DFA (the DEVLOG-621 lesson) is not re-predicted on any old input.
// The abbreviated relation (§2023:8.8.4.12) reaches it through the same rule.
comparisonOperand
    : addressIdentifier   // §2023:8.8.4.2.2 Format 3 identifier-3 / identifier-4 (kb/Work PB1021)
    | valueOperand
    ;

// ── COBOL-2002 boolean expressions (ISO §2023:8.8.2; precedence B-NOT > B-AND > B-XOR > B-OR, rule 7b).
// Permissive-superset doctrine: the operand SHAPES (a boolean item / boolean literal / figurative ZERO /
// ALL B"…") are enforced at BIND (the boolean-expression constraint band); the tiers enforce the formation
// rules 1–3 and every Table 4 adjacency cell structurally EXCEPT TWO. ⛔ THE FIRST IS (B-NOT, B-NOT): this
// comment used to claim Table 4 was enforced structurally in full, and it was not — `booleanFactor : B_NOT
// booleanFactor` self-recurses, so `B-NOT B-NOT x` parsed with no diagnostic at any --std while the comment
// asserted otherwise (a green-looking claim holding a gap open, kb/Work PB158). ⛔ THE SECOND IS THE SHIFT ROW —
// only an identifier or literal may follow a shift operator, and booleanShiftSuffix parses a whole
// arithmeticExpression (kb/Work PB1413: the "but ONE" this comment then claimed was the same kind of false). Both
// are screened by ExpressionFormationPass / ArithmeticFormationRules (COBOL1719), alongside §2023:8.8.1.2 Table 3's
// (unary, unary) cell — one mechanism for both adjacency tables, run by the compile-time evaluator too. The tiers
// are SUPERSET-parsed (no edition predicate); they are reached ONLY through the boolRelationAhead()-gated
// primaryCondition ENTRY, the boolExprAhead()-gated operands and COMPUTE F2, so a condition with no B-operator and no parenthesized boolean literal
// never enters them (the shared comparisonExpression rule is untouched — the DEVLOG-621 lesson). The introduction
// gates (B-operators 2002, shifts 2023) are the ONE BooleanOperatorGate, asked per site by VersionConformancePass
// and per directive fragment by the conditional-compilation stage — residue migration #2, kb/Work PB1370. ──
booleanExpression : booleanXorTerm ( B_OR booleanXorTerm )* ;
booleanXorTerm    : booleanAndTerm ( B_XOR booleanAndTerm )* ;
booleanAndTerm    : booleanShiftTerm ( B_AND booleanShiftTerm )* ;
// Boolean shift tier (ISO §2023:8.8.2 GR8, COBOL-2023). The shift's SECOND operand is an INTEGER operand (rule 5 /
// Table 4 — after a shift operator ONLY an identifier-or-literal integer may appear), never a booleanFactor. The
// tiers fix only the operand/operator SEQUENCE: rule 7b's context-inherited shift precedence (a shift takes the
// precedence of the preceding operation — a B-NOT included) is re-derived by the ONE BooleanExpressionResolver.
booleanShiftTerm  : booleanFactor booleanShiftSuffix* ;
// The shift's second operand is an INTEGER operand (ISO §2023:8.8.2 SR5). Superset parse, NARROWED in both lanes
// (kb/Work PB1413): the arithmeticExpression is screened back to Table 4's single identifier or literal by
// ArithmeticFormationRules.ShiftCountNotSoleOperand (a grammar tier cannot do it — `-1` is an integer literal and
// `- 1` a unary operator, one token sequence in the default lexer mode), then held to §2023:5.5 SR2's INTEGER operand by
// each lane (ConditionBinder via IntrinsicResultType.IsIntegerOperand; the compile-time evaluator by literal form).
booleanShiftSuffix : (B_SHIFT_L | B_SHIFT_R | B_SHIFT_LC | B_SHIFT_RC) arithmeticExpression ;
booleanFactor     : B_NOT booleanFactor
                  | LPAREN booleanExpression RPAREN
                  | valueOperand
                  ;

comparisonExpression
    : comparisonOperand IS? NOT? OMITTED                           // omitted-argument condition (§2023:8.8.4.8; 2002+ - kb/Work PB133)
    | comparisonOperand IS? NOT? refClassConditionName1=classConditionName                // class condition
    | comparisonOperand IS? NOT? (POSITIVE | NEGATIVE | ZERO)      // sign condition (merged from signCondition); §2023:8.8.4.7.2 prints the keyword ZERO only — PB510
    | comparisonOperand ( comparisonOperator comparisonOperand )?  // existing relational + bare operand
    ;
    // The boolean relation (§2023:8.8.4.2.2 Format 2) and the simple boolean condition (§2023:8.8.4.3) are
    // primaryCondition's own alternative, never one here: a booleanExpression alternative in this shared rule disturbed
    // its prediction (`ELEM(I) = x` drew "no viable alternative").

// ⛔ THE ONE CLASS-CONDITION ALTERNATIVE LIST (ISO §2023:8.8.4.4.2), read off the PRINTED general format (PDF
// page 224 / printed 194, rendered): identifier-1 IS [NOT] followed by a brace group of FOURTEEN alternatives
// with no choice indicator — exactly one is selected. `IS` is NOT underlined there, so it is optional (IS?);
// every keyword alternative IS underlined, and alphabet-name-1 / class-name-1 are the two user-defined names,
// both served by the cobolWord alternative and told apart at bind (ClassConditionBinder.BindClassConditionOn).
//   It was written down TWICE (kb/Work PB590): a second rule `classCondition` served `evaluateSubject` with
// NUMERIC / ALPHABETIC / ALPHABETIC-LOWER / ALPHABETIC-UPPER / ALPHANUMERIC — an ALPHANUMERIC alternative the
// general format does not print at all, and no BOOLEAN, class-name-1 or alphabet-name-1 — so the same class
// test meant different things depending on whether it was written in an IF or as an EVALUATE subject. That
// rule is DELETED and evaluateSubject now names this one.
//   ALL FOURTEEN ARE OFFERED. Each keyword alternative is one line here plus one ClassConditionModel row plus
// one ClassConditionRenderer.RenderClass arm, and ClassConditionTableDriftTests fails if any of the three is missed
// (the seven COBOL-2014 numeric-content alternatives landed together — kb/Work PB225).
//   ⛔ BOOLEAN AND THE SEVEN 2014 WORDS ARE KEYWORDS HERE ONLY WHERE §2023:8.9 RESERVES THEM (kb/Work PB655). BOOLEAN
// is a COBOL-2002 reserved word (not reserved at 85), the seven numeric-content words are reserved from 2014, and
// below those editions each is an ordinary user-defined word: `CLASS BOOLEAN IS "01"` in SPECIAL-NAMES is
// conforming COBOL-85 and `IF X IS BOOLEAN` names that user class. The token-level reservation gate retypes such
// a DECLARED class to IDENTIFIER, so it arrives through cobolWord; a keyword token that still arrives below its
// edition is an UNDECLARED class-name-1, and ConditionBinder reads it as one (→ COBOL1639) instead of as the
// §2023:8.8.4.4.4 GR3 alternative. (Until PB655 the gate was a cobolWord predicate and the ORDER of these alternatives
// was the edition gate; a predicate past the left edge of an enclosing decision cannot be one.)
//   ⛔ ITS OWN NAME, NOT `className` (kb/Work PB2292). The rule used to be called className, as is the OO class-name
// rule of CobolOO.g4; ANTLR keeps the FIRST imported definition of a duplicated rule, so CLASS-ID, END CLASS, INHERITS
// and OBJECT REFERENCE took this keyword set and `CLASS-ID. NUMERIC.` parsed. GrammarRuleUniquenessDriftTests holds
// every rule name to one definition.
classConditionName
    : nnNumeric1=NUMERIC
    | nnAlphabetic1=ALPHABETIC
    | nnAlphabeticLower1=ALPHABETIC_LOWER
    | nnAlphabeticUpper1=ALPHABETIC_UPPER
    | nameCobolWord1=cobolWord                     // alphabet-name-1, or a user-defined CLASS from SPECIAL-NAMES
    | nnBoolean1=BOOLEAN                       // §2023:8.8.4.4.4 GR3e — reserved (and so reachable here) at 2002+ only
    | nnFarthestFromZero1=FARTHEST_FROM_ZERO            // GR3 g) — this and the six below reserved (reachable here) at 2014+ only
    | nnFloatInfinity1=FLOAT_INFINITY                // GR3 h)
    | nnFloatNotANumber1=FLOAT_NOT_A_NUMBER            // GR3 i)
    | nnFloatNotANumberQuiet1=FLOAT_NOT_A_NUMBER_QUIET      // GR3 j)
    | nnFloatNotANumberSignaling1=FLOAT_NOT_A_NUMBER_SIGNALING  // GR3 k)
    | nnInArithmeticRange1=IN_ARITHMETIC_RANGE           // GR3 l)
    | nnNearestToZero1=NEAREST_TO_ZERO               // GR3 m)
    ;

// ⛔ THE PRINTED OPERATOR SET OF §2023:8.8.4.2.2 FORMAT 1 (General-relation), NOT A SUPERSET OF IT (kb/Work PB1034),
// read off the RENDERED page (PDF p217, printed folio 187) because the diagram's brackets and underlining decide it.
// The brace group prints eleven alternatives, every one led by `IS` (not underlined, so optional) and with THAN / TO
// not underlined either (optional words):
//     IS [NOT] GREATER THAN · IS [NOT] > · IS [NOT] LESS THAN · IS [NOT] < · IS [NOT] EQUAL TO · IS [NOT] = · IS <>
//     IS GREATER THAN OR EQUAL TO · IS >= · IS LESS THAN OR EQUAL TO · IS <=
// `[NOT]` brackets the FIRST SIX ONLY, so NOT is not an alternative of the four OR-EQUAL operators (the standard's
// own spelling of "not greater than or equal" is IS LESS THAN, and of "not less than or equal" IS GREATER THAN), and
// EQUAL's optional word is TO, never THAN. §2023:8.7.5.1 prints the same set (Format 1 plus Format 2's NOT LESS / NOT
// GREATER / NOT EQUAL spellings). The rule used to admit five spellings no format prints — NOT >=, NOT <=, NOT
// GREATER [THAN] OR EQUAL [TO], NOT LESS [THAN] OR EQUAL [TO], and EQUAL / NOT EQUAL THAN — and MapOperator folded each
// into a valid operator, so `IF A NOT >= B` compiled and ran in every edition; the only screen was the START KEY
// phrase's (ConditionBinder.InGeneralRelationFormat, PB333). The rule is the ONE operator rule of every condition,
// the EVALUATE partial-expression and abbreviated tails, PERFORM UNTIL, SEARCH WHEN and the compile-time directive
// relation (cceRelationOrBoolean), so narrowing it is the one screen for all of them. RelationalOperatorFormatDriftTests
// pins the alternatives to the printed set.
comparisonOperator
    // Format 1's symbolic and word forms, [NOT] being part of the printed alternative
    : IS? EQUALS
    | IS? NOTEQUAL
    | IS? LTEQUAL
    | IS? GTEQUAL
    | IS? LT
    | IS? GT
    | IS? NOT EQUALS       // NOT =
    | IS? NOT GT           // NOT >
    | IS? NOT LT           // NOT <
    | IS? EQUAL TO?
    | IS? NOT EQUAL TO?
    | IS? GREATER THAN? OR EQUAL TO?
    | IS? LESS THAN? OR EQUAL TO?
    | IS? GREATER THAN?
    | IS? NOT GREATER THAN?
    | IS? LESS THAN?
    | IS? NOT LESS THAN?
    ;

// =========================
// Arithmetic
// =========================

arithmeticExpression
    : additiveExpression
    ;

additiveExpression
    : multiplicativeExpression ( addOp multiplicativeExpression )*
    ;

addOp
    : PLUS
    | MINUS
    ;

multiplicativeExpression
    : powerExpression ( mulOp powerExpression )*
    ;

mulOp
    : STAR
    | SLASH
    ;

powerExpression
    : unaryExpression ( POWER unaryExpression )*
    ;

// ⛔ THE SELF-RECURSION IS DELIBERATE AND MUST STAY (kb/Work PB158). §2023:8.8.1.2 Table 3 marks (unary, unary) an
// INVALID pair, and the obvious fix — `addOp primaryExpression`, the non-self-recursive shape §2023:8.8.4.11.3's
// Table 5 tier (unaryLogicalExpression) uses to exclude NOT NOT structurally — REJECTS LEGAL SOURCE here.
// §2023:8.3.3.3.2 SR2 makes a sign part of the numeric literal when the literal is one contiguous character-string,
// so `- -2` is the PERMISSIBLE (unary, literal) pair while `- - 2` is the invalid (unary, unary) one — and in the
// DEFAULT lexer mode both emit MINUS MINUS INTEGERLIT (the SIGNED_INTEGERLIT/SIGNED_DECIMALLIT twins that encode
// the adjacency exist only in the lexer's list regions — argument and subscript lists). No CFG tier can separate them; only
// the TOKEN POSITIONS can. The cell is therefore screened post-parse by ArithmeticFormationRules (COBOL1719),
// which reads that adjacency off the token stream. Precedence is unaffected and correct as written: powerExpression
// puts a full unaryExpression in its base position, so `- 2 ** 2` binds as (-2)**2 = 4 per Table 3 GR2's rank 1
// over rank 2 — COBOL's one inversion of the mainstream convention.
unaryExpression
    : addOp unaryExpression          // unary + or -
    | primaryExpression
    ;

// =========================
// Primaries
// =========================

// ⛔ `inlineMethodInvocation` SITS WHERE `functionCall` SITS, AND THAT PAIRING IS A RULE, NOT A HABIT
// (kb/Work PB428). §2023:8.4.3.1.2 makes a function-identifier (Format 1) and an inline method invocation
// (Format 4) two formats of ONE thing — an identifier — and their two exclusions are word-for-word twins:
// §2023:8.4.3.2.3 SR1 "A function-identifier shall not be specified as a receiving operand" and §2023:8.4.3.4.3 SR1
// "Inline method invocation shall not be specified as a receiving operand". So the SENDING positions that
// admit one admit the other, and the RECEIVING rules admit neither. InlineMethodInvocationOperandDriftTests
// enforces exactly that over the .g4 text, so the NEXT operand rule to gain functionCall cannot forget it.
// It precedes `dataReference` because its own first element IS a dataReference (ANTLR takes the first
// matching alternative — feedback_grammar_precedence).
//
// ⛔ THE OBJECT-VIEW AND SELF / SUPER ARE IDENTIFIERS HERE TOO (kb/Work PB1425, PB1782 step 2). §2023:8.4.3.1.3 SR1 makes
// every identifier slot "any of the formats for an identifier", and Formats 5 (object-view, §2023:8.4.3.5) and 6 (SELF
// and [object-class-name-1 OF] SUPER, §2023:8.4.3.8) are identifiers of class object: §2023:8.8.4.2.15 "An operand of class
// object may be compared with another operand of class object", and an argument or a SET sender may be one. They
// were reachable only through `objectReference` (INVOKE / SET / RAISE), so `IF O = SELF` and `USING D AS C` were
// parse errors. Their position rules are the BINDER's, asked of the bound identifier: §2023:8.4.3.8.3 SR1 (a method
// only), SR3 (SUPER only as an invocation's or a property's object) and §2023:8.4.3.5.3 SR1 (OoIdentifierBinder.OoBindOoIdentifier).
// ⛔ `dataReference` PRECEDES THE VIEW (kb/Work PB1425, Format 7): `P OF U AS C` reads both as a view of `P OF U` and
// as the property P of `U AS C`, and §2023:8.4.3.1.4 GR1 applies c) the view before d) OF, so the data reference (whose
// `propertyObject` suffix carries the view) wins the tie; a qualified DATA name `A OF G AS C` is re-read as the view of
// that item by the resolver (ReferenceResolver.ResolveObjectProperty). `U AS C` and `SELF AS C` are no data reference,
// so they still reach `objectView`. The qualified `K OF SUPER` is a data reference too (`selfAndSuper` is SELF | SUPER),
// and the resolver refuses it here by §2023:8.4.3.8.3 SR3 when K is a class-name. A receiving position never parses an
// expression, so §2023:8.4.3.8.3 SR2 / §2023:8.4.3.5.3 SR2 are not widened by this.
//
// ⛔ THE ARITHMETIC ZERO TAKES ITS OPTIONAL ALL (kb/Work PB3846). §2023:8.8.1.1 admits "the figurative constant ZERO (ZEROS,
// ZEROES)" as an operand, and §2023:8.3.3.6.2 Format 1 prints that figurative constant as `[ ALL ] ZERO`, so `1 + ALL ZERO`
// is an arithmetic expression whose operand is written with the word ALL. ZeroTokenRewriter reads the context that
// decides past the ALL (the ZERO's neighbour on the left is the ALL, not the operator), and the arm carries the ALL
// so the binder asks §2023:8.3.3.6.3 SR1a)'s edition gate of it (ArithmeticOperandScreen.ZeroOperand, the one numeric reading of
// the figurative ZERO, shared with `ADD ALL ZERO TO X`): accepted at 85, COBOL0902 from 2002. Before, the arm was the
// bare token, and `1 + ALL ZERO`, `ALL ZERO + 1`, `- ALL ZERO` and `(ALL ZERO)` were a bare COBOL0001.
primaryExpression
    : numericLiteral
    | ALL? ZERO_ARITH                  // figurative [ALL] ZERO the token rewriter marks arithmetic (kb/Work PB3846)
    | functionCall
    | inlineMethodInvocation           // §2023:8.4.3.1.2 Format 4 (§2023:8.4.3.4) — the Format-1 twin above
    | refDataReference1=dataReference
    | objectView                       // §2023:8.4.3.1.2 Format 5 (§2023:8.4.3.5)
    | selfAndSuper                     // §2023:8.4.3.1.2 Format 6's SELF / SUPER (§2023:8.4.3.8)
    | LPAREN arithmeticExpression RPAREN
    ;

// FUNCTION calls (1989 Amendment to COBOL-85 — intrinsic functions, ISO §15; function-identifier §2023:8.4.3.2).
// P7 Step 12: the argument-list '(' after "FUNCTION functionName" stays in DEFAULT lexer mode (the lexer's
// FUNCTION suppression — §2023:8.4.3.2.3 SR6: that '(' is ALWAYS the argument list), so each argument parses as a real
// arithmeticExpression through the ONE expression grammar (SR8: an argument is an identifier, literal, boolean
// expression, or arithmetic expression). Arguments are separated by separators only (§2023:8.3.5: space, or
// comma/semicolon followed by space — both skipped by the lexer), so the list is plain juxtaposition; the
// space-vs-adjacent sign distinction (MAX(A -4) = two args, MAX(A - 4) = one subtraction; §2023:8.7.1 operator
// spacing + §2023:8.3.3.3.2 literal-sign adjacency) is preserved by the lexer's argument-region SIGNED_* twins.
// A nested data-reference subscript inside an argument is a parsed subscriptPart like any other (kb/Work PB2113).
// The empty-parens form (FUNCTION RANDOM ()) is the §2023:8.4.3.2.3 SR6 NOTE's shape.
// The keyword-omitted form name(args) (§2023:8.4.3.2.3 SR2) has NO grammar alternative of its own (D2 — irreducible
// ambiguity with a subscripted dataReference): it parses as the dataReference's subscriptPart, whose items are
// functionArguments, and the binder binds them as the arguments once it proves the name is a function.
//
// ── REFERENCE-MODIFYING THE FUNCTION RESULT (fix-queue PB8, ISO §2023:8.4.3.3.3 SR2) ────────────────────────────
// §2023:8.4.3.1.2 Format 3 makes `identifier-1 reference-modifier-1` an IDENTIFIER, and §2023:8.4.3.3.3 SR2 admits a
// function-identifier as identifier-1 ("If identifier-1 is a function-identifier, it shall reference an
// alphanumeric, boolean, or national function"). §2023:8.4.3.1.4 GR1 fixes the order: (f) the argument list applies
// to the function-name on its left, THEN (g) "a reference modifier applies to the identifier on the left" — so
// the tail sits after the optional argument list, and BOTH of these are legal:
//     FUNCTION CURRENT-DATE (1:4)              -- zero-argument function, ref-modified
//     FUNCTION UPPER-CASE("abc") (1:2)         -- argument list, THEN ref-modified
// ⛔ NO LEXER CHANGE IS INVOLVED, and the fix-queue entry that said otherwise was wrong. A token dump of both
// shapes (pinned by CobolLexerModeDriftTests) shows the ref-mod paren is no reference paren in either case: after
// a function NAME the lexer's FUNCTION suppression makes it FNARG_LPAREN, and after the argument list's ')' the
// previous token is not a data-name so the reference-paren trigger never fires. Both therefore reach the
// refModPart that already exists for dataReference.
// ⚠ `refModPart*`, not `refModPart?`, and that is deliberate: §2023:8.4.3.3.3 SR3 ("identifier-1 shall not be a
// reference-modification format identifier") forbids ref-modifying a ref-mod, and making the ARITY carry that
// rule here would enforce SR3 in a SECOND place — the data-reference side already counts ref-mods in
// ReferenceResolver, because `dataReferenceSuffix*` cannot express the limit either. One rule belongs in one
// place, so both sides parse the extra modifier and the binder rejects it with COBOL1630, giving the same
// cited message for FUNCTION F(X) (1:4)(1:2) as for A (3:4)(2:2) instead of a raw parse error on one side only.
// ⚠ The two alternatives are disjoint on the COLON and need no predicate: a functionArgList can never contain a
// COLON at its own level (a nested data item's ref-mod inside an argument is that item's own refModPart). §2023:8.4.3.2
// SR6 — "if a function's definition permits arguments … the left parenthesis is ALWAYS … that function's
// arguments" — is a CATALOG question the grammar cannot answer, so the binder enforces it (IntrinsicBinder):
// a bare ref-mod directly after an argument-PERMITTING function name is an SR6/SR8 argument-list error.
// A parenthesis with no colon after a function that permits none begins the next item of the list around it, and the
// binder reads that list again (ListReading).
// ── THE KEYWORD-OMITTED FORM FOR A RESERVED INTRINSIC NAME (fix-queue PB9) ────────────────────────────────
// §2023:8.4.3.2.3 SR2 lets the word FUNCTION be omitted for any intrinsic the REPOSITORY declares. For an ordinary
// intrinsic name that omission is the D2 IRREDUCIBLE AMBIGUITY — `FOO(1)` is equally a subscripted data
// reference — so it has no grammar alternative and the binder re-routes a dataReference instead.
// ⛔ THAT ARGUMENT DOES NOT APPLY TO A RESERVED WORD, and that is the whole basis for this alternative: a
// reserved word can NEVER be a user-defined data name (§2023:8.3.2.4.1), so `SUM(1 2 3)` cannot be a subscripted
// data reference and there is nothing to be ambiguous with. §2023:8.9 ∩ §2023:8.11 is exactly four words — LENGTH,
// RANDOM, SIGN, SUM — the four §2023:8.3.2.1 SR5) bars from user-defined words, and all four arrive here. (LENGTH used to
// reach the binder through the cobolWord name slot, which made it a legal NAME in every slot at every edition:
// `INDEXED BY LENGTH` compiled. kb/Work PB845 took it out of cobolWord.)
// ⚠ WHY NOT JUST ADD THEM TO cobolWord — this was tried and NIST NC116A caught it. A word in the
// name slot is admissible as a VALUE-clause literal (a constant-name), so the greedy literal list swallows a
// FOLLOWING data-description clause keyword:
//     01 W PICTURE S99999 VALUE ZERO
//            SIGN LEADING SEPARATE.        ->  COBOL1585 "takes exactly one literal"
// SIGN and SUM both BEGIN a data-description clause (§2023:13.18.52 SIGN, §2023:13.18.54 report-writer SUM). This alternative is confined to expression/operand positions and
// cannot reach a data description at all, so that whole class is structurally out of reach.
// ⚠ THE ARGUMENT LIST IS A `subscriptPart`, NOT `FNARG_LPAREN functionArgList FNARG_RPAREN`, and a token dump is what
// says so: these words carry subscriptTrigger=true, so with no FUNCTION keyword before them the lexer types the '('
// REF_LPAREN —
//     COMPUTE N = SUM(1 2 3)  ==>  COMPUTE IDENTIFIER EQUALS SUM REF_LPAREN INTEGERLIT×3 REF_RPAREN
// which is exactly the D2 carrier the keyword-omitted form already uses, and whose items are functionArguments. The
// binder therefore binds it through the SAME IntrinsicBinder.ArgumentsOf as every other keyword-omitted reference,
// rather than growing a second argument grammar. (Pinned by CobolLexerModeDriftTests.)
// ⛔ THE ARGUMENT GROUP IS REQUIRED FOR LENGTH, SIGN AND SUM, AND THAT IS WHAT KEEPS THIS SAFE — it is derived from
// the functions' own general formats, not an ad-hoc guard. `FUNCTION LENGTH ( argument-1 [ PHYSICAL ] )`,
// `FUNCTION SIGN ( argument-1 )` and `FUNCTION SUM ( { argument-1 } … )`: none has a no-argument form, so a BARE
// `LENGTH`, `SIGN` or `SUM` is never a function reference (and the constant entry's `LENGTH OF data-name` keeps its
// own alternative: OF is no argument group). Requiring the group is what stops the collision NIST NC116A found:
//     01 W PICTURE S99999 VALUE ZERO
//            SIGN LEADING SEPARATE.
// A VALUE clause operand is a `unaryExpression`, which reaches functionCall, and the operand loop is greedy —
// so admitting a BARE SIGN made the loop swallow the SIGN CLAUSE of the NEXT line as a second VALUE literal
// (COBOL1585). With the group required, `SIGN LEADING` cannot match a functionCall at all and the loop stops
// where it should. The same applies to the report-writer `SUM OF` clause (§2023:13.18.54).
// RANDOM is different and needs no group: §2023:15.75.2 brackets the whole parenthesised part, so the bare form is
// legal — and RANDOM begins no data-description clause, so nothing can swallow it.
// ⛔ THE ARGUMENT-LIST PARENS ARE FNARG_LPAREN / FNARG_RPAREN, NOT LPAREN / RPAREN (fix-queue PB48). §2023:8.4.3.2.3
// SR6 makes the '(' immediately after an intrinsic-function-name ALWAYS the argument list, never a grouping
// paren, and the lexer retypes it from the _fnParenStack it already keeps. Writing the distinction into the
// token vocabulary is what stops the post-lex passes from having to re-derive it: ZeroTokenRewriter's "ZERO
// adjacent to a paren is arithmetic" rule was reading THIS paren and converting `FUNCTION LOWER-CASE(ZERO)`'s
// figurative into an arithmetic zero, so the §2023:15.3 class screen saw class numeric and rejected legal source.
// A grouping paren INSIDE the list (`FUNCTION MAX((A + B) 2)`) is an ordinary LPAREN and is unaffected.
// The keyword-omitted reserved form takes EITHER suffix group: `SUM (A B)` is the argument list, and `SUM (1:4)` is a
// group the lexer cannot type (REF_LPAREN opens both) and the COLON makes a refModPart. Parsing the second keeps
// §2023:8.4.3.2.3 SR6's verdict in IntrinsicBinder (`subscriptPart() is null` with a refModPart is the argument-list
// error) instead of a raw parse error (kb/Work PB2113).
functionCall
    : FUNCTION refFunctionName1=functionName (FNARG_LPAREN functionArgList? FNARG_RPAREN)? refModPart*
    | reservedIntrinsicArgFn (subscriptPart | refModPart) refModPart*
    | RANDOM subscriptPart? refModPart*
    ;

// The §2023:8.9-reserved words that are also §2023:8.11 intrinsic function names AND require arguments (RANDOM, the fourth
// member of §2023:8.9 ∩ §2023:8.11, takes its own arm above because its arguments are optional). Legal only when the
// REPOSITORY declares the function — a question the grammar cannot answer, so IntrinsicBinder enforces
// §2023:8.4.3.2.3 SR2.
reservedIntrinsicArgFn
    : LENGTH
    | SIGN
    | SUM
    ;

// Arguments separate by space (no token — plain juxtaposition) or by the §2023:8.3.5 comma/semicolon-plus-space
// separator, which inside an argument region survives as FNARG_SEPARATOR so a following '(' reads as a
// parenthesized ARGUMENT, never as a subscript of the previous argument's data-name.
functionArgList
    : functionArgument (FNARG_SEPARATOR? functionArgument)*
    ;

// One function argument (§2023:8.4.3.2.3 SR8 + the §15 per-function phrase words). The phrase-keyword alternative
// admits the RESERVED words that appear inside §15 argument lists (TRIM LEADING/TRAILING §2023:15.96; FIND-STRING
// LAST/START/AFTER §2023:15.37; SUBSTITUTE FIRST/LAST §2023:15.87; CONVERT ANY/ALPHANUMERIC/NATIONAL §2023:15.19) — words that
// are plain IDENTIFIERs (ANYCASE, HEX, NAT, ANUM, BYTE, CURRENT, ACTIVATING, NESTED, STACK, TOP-LEVEL) arrive
// through dataReference inside arithmeticExpression and are classified by name in the binder. OMITTED is the
// §2023:8.4.3.2.2 format's argument alternative (SR7 bars it for intrinsics — a bind-time diagnostic, not a parse
// error). A superset rule: which words a given function admits is the binder's §15 job.
// §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a boolean expression, or an arithmetic
// expression." The boolean arm sits behind the boolExprAhead() predicate (kb/Work PB65, FMT-15.45.2): it fires only when
// a B-operator belongs to THIS argument, so a bare boolean literal / item still takes its literal / expression arm, and a
// B-AND of a later argument, of a nested function's argument or after the argument list is not this argument's.
// An ADDRESS-IDENTIFIER (§2023:8.4.3.1.2 identifier Format 9) is "an identifier" in SR8's sense, and SR10 names class
// pointer for a user-defined function's BY VALUE argument (kb/Work PB1060: `F(ADDRESS OF A)` was COBOL0901
// "'ADDRESS' is a reserved word"). It is the ONE `addressIdentifier` rule (kb/Work PB1021); ADDRESS heads no other
// arm, so the alternative is unambiguous. Each intrinsic's own argument-class rule then accepts or refuses it.
functionArgument
    : fnArgPhraseWord
    | OMITTED
    | addressIdentifier
    | {Lookahead.boolExprAhead()}? booleanExpression
    | nonNumericLiteral
    | arithmeticExpression
    ;

fnArgPhraseWord
    : LEADING
    | TRAILING
    | LAST
    | FIRST
    | ANY
    | START
    | AFTER
    | ALPHANUMERIC
    | NATIONAL
    ;

// ── COMPILE-TIME DIRECTIVE-EXPRESSION fragments (ISO §2023:7.3.6 arithmetic / §2023:7.3.7 boolean / §2023:7.3.8 constant-
// conditional-expression). Isolated fragment entry rules — reachable ONLY from the frontend's directive-expression
// re-parse (referenced by nothing in compilationUnit, so ZERO blast radius
// on the main parse). They reuse the existing operand sub-rules (arithmeticExpression / booleanExpression /
// nonNumericLiteral / comparisonOperator / cobolWord) — no duplicated expression grammar. The lexer is primed with
// PrimeDirectiveExpr() so DEFINED is a token and every '(' groups. Evaluated by the ONE shared
// CompileTimeExpressionEvaluator (DESIGN-compile-time-expressions.md §4). ──

// One compile-time operand (a >>DEFINE value, a >>EVALUATE selection-subject / >>WHEN object). Operand-kind
// disambiguation is the boolExprAhead() predicate every other operand position asks: booleanExpression is
// entered ONLY when a real B-operator is present, or the operand is a parenthesized boolean literal — §2023:8.8.2's
// "a boolean expression enclosed in parentheses", which has no operator to find (kb/Work PB1370: `>>DEFINE X AS
// (B"101")` was malformed); otherwise an arithmetic operand (a single numeric literal too — GR5 reclassification
// is in the evaluator) or a non-numeric literal. The evaluator dispatches on WHICH sub-node parsed, not a token
// guess (booleanExpression's leaf would otherwise match every arithmetic/non-numeric operand).
compileTimeOperandFragment : compileTimeOperand EOF ;
compileTimeOperand
    : {Lookahead.boolExprAhead()}? booleanExpression      // a genuine boolean expression (a B-operator, or a parenthesized boolean literal)
    | arithmeticExpression                       // numeric operand (a single numeric literal too — GR5 in eval)
    | nonNumericLiteral                          // string / national / boolean / hex literal operand
    ;

// A constant-conditional-expression (§2023:7.3.8) — the >>IF operand and the >>EVALUATE-TRUE >>WHEN operand. §2023:7.3.8.2
// SR1 d): "A complex condition as specified in 8.8.4.9, Complex conditions" — so its logical tiers are THE
// condition tiers' connectives over a compile-time leaf: precedence NOT > AND > XOR > OR (§2023:8.8.4.11.3), the one
// `xorOperator` rule (a 2023 introduction, gated per fragment by the conditional-compilation stage), and a
// non-recursive NOT (Table 5 — 'NOT NOT' is not permissible). The leaf differs, so ANTLR (which has no
// parameterized rules) needs a second spelling of the tiers; ConditionTierConnectiveDriftTests requires each cce
// tier's connective shape to be the runtime tier's, so a connective added to one cannot be missing from the other
// (kb/Work PB1371 — cceOr/cceAnd/cceNot never received XOR and let NOT recurse). No abbreviated relation: "Abbreviated
// combined relation conditions shall not be specified" (SR1 d)). Parentheses group (LPAREN is always a group under
// PrimeDirectiveExpr).
constantConditionalExpressionFragment : constantConditionalExpression EOF ;
constantConditionalExpression : cceOr ;
cceOr      : cceXor ( OR cceXor )* ;
cceXor     : cceAnd ( xorOperator cceAnd )* ;
cceAnd     : cceNot ( AND cceNot )* ;
cceNot     : NOT? ccePrimary ;
ccePrimary : LPAREN constantConditionalExpression RPAREN
           | nnDefinedCondition1=definedCondition
           | cceRelationOrBoolean ;
// §2023:7.3.8.4.4 defined-condition. DEFINED is a token only under PrimeDirectiveExpr (a primed-lexer keyword). Listed
// before cceRelationOrBoolean so a trailing DEFINED selects it; a cobolWord with no DEFINED falls through.
definedCondition : nnCobolWord1=cobolWord IS? NOT? DEFINED ;
// ⛔ NO `IS? NOT?` BEFORE comparisonOperator (kb/Work PB1034): §2023:7.3.8.2 SR1a makes the relation "formed according to
// the rules in 8.8.4.2", whose operator set is comparisonOperator's alone — it carries its own IS and its own NOT. The
// prefix this rule used to write was a second, unscreened way to say NOT, which let `>>IF X NOT >= 3` through the
// narrowed operator rule and `X NOT NOT = 3` through at all.
cceRelationOrBoolean
    : {Lookahead.boolExprAhead()}? booleanExpression                            // §2023:8.8.4.3 simple boolean condition (length-1)
    | compileTimeOperand ( comparisonOperator compileTimeOperand )? ;   // §2023:7.3.8.2 relation (or a bare operand)

// ── The DISPLAY DIRECTIVE's operand list (ISO §2023:7.3.12.2, kb/Work PB807): a REPEATED choice of arithmetic-expression-1 /
// boolean-expression-1 / literal-1 / `PARAMETER compilation-variable-name-1`, then an optional UPON phrase whose braces
// carry §2023:5.2.6.4 CHOICE INDICATORS — ONE OR MORE of `compile-time-device-1 …` and LISTING, each at most once, in any
// order. The operand alternatives are `compileTimeOperand` (the SAME rule a DEFINE value reads, so §2023:7.3.12.3 SR2/SR3
// "formed in accordance with 7.3.6 / 7.3.7" is one grammar, not a third spelling); PARAMETER and LISTING are not
// lexer tokens, so they are read here as words, PARAMETER told apart by `parameterPhraseAhead` and LISTING by the
// stage (a §2023:8.12 compiler-directive word is never a compilation-variable-name, so neither can be mistaken). The UPON words
// are plain words: which of them are devices, and the choice-indicator discipline (each alternative at most once), are
// the stage's semantic rules (§2023:5.2.6.4, §2023:7.3.12.4 GR5), checked against the ONE implementor-name table. Juxtaposed
// operands are separated as an arithmetic expression ends — `1 - 2` is one subtraction (§2023:7.3.6 has no argument
// juxtaposition), `1 "A"` two operands. Reached ONLY from the directive-expression re-parse, like every fragment here.
displayDirectiveFragment : nnDisplayDirectiveOperand1=displayDirectiveOperand+ displayUponPhrase? EOF ;
displayDirectiveOperand
    : {Lookahead.parameterPhraseAhead()}? nnCobolWord1=cobolWord nnCobolWord2=cobolWord        // PARAMETER compilation-variable-name-1
    | compileTimeOperand
    ;
displayUponPhrase : UPON nnCobolWord1=cobolWord+ ;

// The word after FUNCTION (§2023:8.4.3.2.2): a function-prototype-name-1 or an intrinsic-function-name-1.
// ⛔ THE NAME ARM IS cobolWord, NEVER A BARE IDENTIFIER (kb/Work PB2721). A function-prototype-name is a user-defined
// word (§2023:8.3.2.2.10) DECLARED by `FUNCTION-ID.` through programName — which is cobolWord — so this REFERENCE slot,
// and the REPOSITORY specifier that reads this rule too (§2023:12.3.8.2 `FUNCTION function-prototype-name-1`), must admit
// the same word set. It used to be IDENTIFIER, so a function named by a §2023:8.10 context-sensitive word that has a lexer
// token (`FUNCTION-ID. CAPACITY.`, §2023:8.3.2.1 SR3) was declared cleanly and then refused at `REPOSITORY. FUNCTION
// CAPACITY.` and at `FUNCTION CAPACITY(V)`. An intrinsic-function-name is no user-defined word, but no §15 name
// spelled by IDENTIFIER is §2023:8.9-reserved, so the §2023:8.9 funnel the cobolWord arm passes through never meets one; the
// reserved ones have their own tokens and their own arm.
functionName
    : refCobolWord1=cobolWord
    | intrinsicKeywordName
    ;

// The intrinsic-function-names that collide with a lexer token not in cobolWord (reserved words), listed so the parser
// accepts them after FUNCTION. TokenRetypes reads THIS rule's tokens off the ATN: each keeps its '(' a subscript
// trigger, for the keyword-omitted call §2023:8.4.3.2.3 SR2 permits.
intrinsicKeywordName
    : DISPLAY
    | LENGTH
    | MERGE
    | NATIONAL
    | BIT
    | RANDOM
    | SIGN
    | SORT
    | SUM
    ;

// The in-line method invocation's arguments (CobolOO.g4) — juxtaposed like every COBOL argument list. Its parentheses
// are a list region of the lexer (FNARG_LPAREN / FNARG_RPAREN), so the §2023:8.3.5 SR2 separator arrives as
// FNARG_SEPARATOR, alone and inside another list alike, exactly as in functionArgList; a bare COMMA (no space after
// it, so no separator) parses so SeparatorRule names it (COBOL2631), as in subscriptList.
argumentList
    : argument ((FNARG_SEPARATOR | COMMA)? argument)*
    ;

// ⛔ THE FIVE ARGUMENT FORMS ARE THE PRINTED ONES, AND THREE OF THEM WERE MISSING (kb/Work PB428). §2023:8.4.3.4.2's
// brace group — rendered from the canonical PDF page 163, printed folio 133 — is
// `{ arithmetic-expression-1 | boolean-expression-1 | identifier-2 | literal-2 | OMITTED }`, with OMITTED the
// only underlined word. This rule read `arithmeticExpression | literal | dataReference`, which is the shape the
// misnamed `id(args)` statement needed; boolean-expression-1 and OMITTED had no surface at all. The four operand
// forms are the one `expressionArgument` (below), the INVOKE statement's own operand brace.
// ⚠ OMITTED IS FIRST AND IS A RESERVED WORD (§2023:8.9), so it can never be a data-name and shadows nothing.
argument
    : OMITTED
    | expressionArgument   // §2023:8.4.3.4.4 GR1: the arguments of the equivalent INVOKE … USING
    ;

// ⛔ THE ONE OPERAND BRACE OF AN ACTIVATION ARGUMENT, WRITTEN ONCE (kb/Work PB6437). CALL Format 2's keyword-less and
// BY CONTENT operand (§2023:14.9.4.2: arithmetic-expression-1 | boolean-expression-1 | identifier-4 | literal-2), the
// INVOKE statement's keyword-less and BY CONTENT operand (§2023:14.9.23.2: arithmetic-expression-1 |
// boolean-expression-1 | identifier-5 | literal-2) and the inline method invocation's argument (§2023:8.4.3.4.2, whose
// arguments §2023:8.4.3.4.4 GR1 makes those of INVOKE … USING) are the same brace; callArgument, callByContent,
// invokeArgument (its BY CONTENT and keyword-less arms) and argument each reference this rule, so the order and the two
// predicates below cannot drift apart between them (ExpressionArgumentDriftTests). BY VALUE is NOT this brace (no
// boolean-expression-1, and the opposite order for `literal`'s reach — see callByValue).
// ⛔ THE ORDER IS LOAD-BEARING, MEASURED (fix-queue PB46). `arithmeticExpression` SUBSUMES `dataReference` and every
// numeric literal, so the identifier is NOT a separate alternative: it arrives inside an expression node and the binder
// recovers it (§2023:14.9.4.4 GR8, the one reduction ActivationArguments.Reduce over SoleOperand.DataRef),
// because the grammar cannot express "a reference, unless it is part of an expression" without the ambiguity that read
// `N + 1` as the two arguments N and +1 (ANTLR resolves an ambiguity to the lower alternative; kb/Work PB1135, decision
// R59: a keyword-less or BY CONTENT `N + 1` is ONE argument). A first cut wrote `(nonNumericLiteral |
// arithmeticExpression)` and silently destroyed the identifier path: `BY CONTENT A` matched the expression arm, losing
// the §2023:14.9.23.3 SR9/SR10 object-data rules, and `BY CONTENT "XY"` stopped binding. `literal` precedes the expression so a non-numeric
// literal-2, a figurative constant, NULL and a lone numeric literal keep the literal arm — and a numeric literal that is
// the LEFT OPERAND of an operator does not (`{!numericExpressionAhead()}?`: `5 + 1` is the expression, and so are `- 5` and `- 5 + 1`, whose separated sign is the unary operator of §2023:8.8.1.1).
// `booleanExpression` is a separate value channel (D-B1: a '0'/'1' bit-string world), and it takes the proven
// {boolExprAhead()}? gate, because its leaf `valueOperand` is `arithmeticExpression | nonNumericLiteral` and matches
// every operand the other arms match. The gate reads THIS operand alone, so in `USING BY CONTENT N + 1 BY CONTENT B1
// B-AND B2` the first argument is the arithmetic expression it is written as.
// ⛔ THE ADDRESS-IDENTIFIER (§2023:8.4.3.1.2 identifier FORMAT 9) IS identifier-4 / identifier-5 HERE (kb/Work PB239 for
// CALL, §2023:14.9.4.3 SR3/SR4; PB1021 for INVOKE, §2023:14.9.23.3 SR9/SR19): a sending operand whatever the mode.
// ADDRESS is reserved and heads no other alternative, so the arm is unambiguous.
// Every boolean operator written here meets its introduction gate in ExpressionConstructGate.CheckExpressionArgument.
expressionArgument
    : addressIdentifier
    | {Lookahead.boolExprAhead()}? booleanExpression
    | {!Lookahead.numericExpressionAhead()}? literal
    | arithmeticExpression
    ;

// =========================
// Literals
// =========================

literal
    : numericLiteral
    | nonNumericLiteral
    ;

numericLiteral
    : signedNumericLiteral
    ;

// A concatenation expression (ISO §2023:8.8.3) is an ALTERNATIVE OF the non-numeric-literal rule because §2023:8.8.3.3
// GR3 makes it "equivalent to a literal of the same class and value, [usable] anywhere a literal of that class
// may be used" — every literal position (VALUE clauses, statement operands, FUNCTION arguments, …) inherits it
// through this one rule. The concat tier is a distinct ADDITIVE alternative (first, per ANTLR first-match
// precedence); the plain single-token alternatives are untouched, so a non-concatenated literal parses with
// exactly the same shape as before. AMPERSAND appears in no other rule, so prediction is unambiguous: a literal
// followed by '&' can only be a concatenation expression.
// figurativeConstant is listed FIRST (kb/Work PB71): `ALL "A" & "B"` is the figurative ALL over the concatenated
// literal-1 "AB" (§2023:8.3.3.6.3 SR2 — literal-1 "may be a concatenation expression"), and ANTLR resolves the tie
// between that reading and "a concatenation whose first operand is ALL "A"" (illegal — §2023:8.8.3.2 SR1) toward the
// lower alternative. A concatenation that merely CONTAINS an ALL figurative (`"X" & ALL "A"`) still parses as a
// concatenation and is rejected COBOL1541 by ConcatFolder as before.
// ⛔ predefinedNull is NOT a literal and NOT a figurative constant — see its rule below. It is an arm HERE only as
// the parse CARRIER: this rule's slot set is exactly the set of operand positions that parsed NULL while it was
// (wrongly) a figurativeConstant arm, so every position still PARSES it (superset parse) and the binder decides —
// ExpressionBinder refuses it everywhere except the §2023:8.4.3.10.3 SR1 contexts (kb/Work PB1427).
nonNumericLiteral
    : figurativeConstant
    | concatenationExpression
    | quotedLiteral
    | predefinedNull
    ;

// ⛔ THE ONE QUOTED LITERAL (kb/Work PB2725): a delimited literal of class alphanumeric (§2023:8.3.3.2, its X"…"
// hexadecimal format included), boolean (§2023:8.3.3.4) or national (§2023:8.3.3.5), each one token the lexer makes by
// its prefix. Every rule that admits one names THIS rule (nonNumericLiteral, concatOperand, allLiteral, residueLiteral),
// never the four tokens, so a literal token added tomorrow is one edit here; every reader asks the one QuotedLiteral
// reader (Frontend/Parsing/QuotedLiteral.cs) for its class and value, never the token kind. kb/Work PB1627 is the cost
// of the other shape: allLiteral carried its own token list and missed the operands concatOperand had gained.
quotedLiteral
    : STRINGLIT
    | HEXLIT
    | NATLIT
    | BOOLLIT
    ;

// ISO §2023:8.4.3.1.2 identifier FORMAT 8 (predefined-address) and the NULL arm of FORMAT 6 (predefined-object): NULL is
// an IDENTIFIER — §2023:8.4.3.10.1: "NULL is a predefined address of class pointer or a predefined content of class
// message-tag"; §2023:8.4.3.7.3 SR2: "NULL is implicitly described as class object and category object reference" —
// never one of the §2023:8.3.3.6.2 figurative formats. It used to be a `figurativeConstant` arm, which
// is how every generic figurative consumer read it as LOW-VALUE: `STRING NULL …` stored a NUL, `INSPECT … FOR ALL
// NULL` tallied, `FUNCTION LENGTH(NULL)` answered 1 (kb/Work PB1427). ONE rule, read by every slot that names it
// (`nonNumericLiteral`, the SET sender `setToSender`, `objectReferenceTerm`), so the binder has one node to ask.
predefinedNull
    : NULL_
    ;

// ISO §2023:8.8.3.1 general format: {literal-1 | concatenation-expression-1} & literal-2 — left-recursive in the
// spec, flattened here to operand (& operand)+; ConcatFolder folds the class back LEFT-to-right, pair by pair
// (§2023:8.8.3.3 GR1 — kb/Work PB1406). Operands are literals of class alphanumeric (STRINGLIT and its X"…" hex
// format), national, or boolean, or figurative constants (§2023:8.8.3.2 SR1). A numeric literal is a literal-1 / literal-2
// of the general format too, of a class SR1 does not admit: the arm parses it so ConcatFolder refuses it by SR1 (COBOL1540)
// rather than the parse reporting a stray token (kb/Work PB7368). A WORD is an operand too: the two
// words that stand for a literal — a constant-name (§2023:13.10.3 SR2: "anywhere that a format specifies a literal of
// the class and category of constant-name-1") and a symbolic-character (a figurative constant its SPECIAL-NAMES
// SYMBOLIC CHARACTERS clause defines, §2023:12.3.7.4 GR11a
// — are both user-defined words, which the parse cannot tell apart from a data-name, so the arm admits any
// cobolWord and ConcatFolder resolves it (COBOL2473 for a word that stands for no literal). The SR1 same-class
// rule, the no-ALL-figurative rule, and the SR2–SR4 8,191-position caps are BIND-time checks too (a superset
// parse, per the repo's parse-wide/bind-narrow doctrine). Gated 2002+ by the VersionConformancePass parse arm
// (concat-operator-2002 → COBOL0900 below 2002); the grammar itself is edition-agnostic (superset parse at
// every --std).
concatenationExpression
    : refConcatOperand1=concatOperand (AMPERSAND refConcatOperand2=concatOperand)+
    ;

concatOperand
    : quotedLiteral
    | numericLiteral     // class numeric: NO operand (§2023:8.8.3.2 SR1) — admitted so ConcatFolder refuses it by SR1 (kb/Work PB7368)
    | figurativeConstant
    | predefinedNull     // NO operand (§2023:8.8.3.2 SR1) — admitted so ConcatFolder refuses it by name (kb/Work PB1427)
    | refCobolWord1=cobolWord          // a constant-name or a symbolic-character (kb/Work PB1406); LAST, after the keyword figuratives
    ;

signedNumericLiteral
    : (PLUS | MINUS)? numericLiteralCore
    ;

// Numeric literal assembly.
// DOT-based decimals use DECIMALLIT from the lexer (maximal munch resolves
// DOT-as-decimal vs DOT-as-sentence-terminator unambiguously).
// COMMA-based decimals for DECIMAL-POINT IS COMMA are assembled here in the parser — the UNSIGNED ones. A list region's
// sign-adjacent comma decimal (`-1,5`, `+,5`) is ONE lexer token, SIGNED_DECIMALLIT, because the sign and the integer
// part would otherwise already be a SIGNED_INTEGERLIT that no alternative here can extend (kb/Work PB2506); each
// contiguous shape below has a lexer body (DEC_COMMA_BODY), which SignedLiteralShapeDriftTests holds.
// ⛔ A COMMA LITERAL IS ONE CHARACTER-STRING (§2023:8.3.3.3.2 / §2023:8.3.5), so its tokens are CONTIGUOUS — a space before the
// comma ends the previous literal (kb/Work PB1446: `1 ,5` fused into the interior-point literal 1,5 = 1.5, the value
// of characters OUTSIDE the literal, where `,5` is 0.5). The left-edge predicate sees the hidden-channel gap.
numericLiteralCore
    : FLOATLIT                             // 1.5E3, 2.5E-2 (floating-point literal, ISO §2023:8.3.3.3.3 — D16)
    | COMMA_FLOATLIT                       // 1,5E3 (the DECIMAL-POINT IS COMMA floating-point literal — kb/Work PB98)
    | DECIMALLIT                           // 123.45 or .45 (dot decimal from lexer)
    | SIGNED_DECIMALLIT                    // -15.6, -1,5 (sign-adjacent literal — list regions only, P7 Step 12)
    | SIGNED_INTEGERLIT                    // -4 (sign-adjacent literal — FUNCTION-argument regions only)
    | {Lookahead.tokensAreContiguous(3)}? INTEGERLIT COMMA INTEGERLIT  // 123,45 (comma decimal — DECIMAL-POINT IS COMMA)
    | {Lookahead.tokensAreContiguous(2)}? COMMA INTEGERLIT             // ,45 (leading comma decimal)
    | INTEGERLIT  // 123 (integer)
    ;

// ⛔ TWO SLOTS, AND THE DIFFERENCE IS THE SIGN — NOT ONE RULE WITH A HOLE IN IT (kb/Work PB553).
// `integerLiteral` is the metalanguage `integer-n` of a printed general format, which is UNSIGNED: §2023:5.5 SR1 —
// "When the term 'integer-n' (n = 1, 2, …) is used in a general format and associated rules, it refers to a
// fixed-point integer literal that shall be unsigned and nonzero unless otherwise specified in the associated
// rules" (§1985:III.2 p142: "it must be neither signed nor zero unless explicitly allowed by the rules for that
// format"). So `01 T PIC X OCCURS +3.` is non-conforming (§2023:13.18.38.3 SR16 otherwise-specifies only the
// NONZERO half, never the sign). ⚠ SUPERSET-PARSE / SCREEN-NARROW (kb/Work PB6021): the rule PARSES a sign written
// as the literal's leftmost character (a signed literal is one character-string, §2023:8.3.3.3.2 SR2, hence the
// predicate, which also asks for the digits, so a position meeting anything else admits no sign), and the ONE
// integer-n screen, Validation/IntegerOperandPass, refuses it with the rule's own words (COBOL7737), as it refuses
// a zero (COBOL2386). Before, the sign was a parse error naming a closed clause
// list (COBOL0001 + COBOL1941), which is not the rule broken. No integer-n admits a sign, so the screen asks no table.
// `signedIntegerLiteral` is the other slot: one whose own syntax rule constrains the operand as an INTEGER
// NUMERIC LITERAL rather than as `integer-n` — the Format 2 (table) VALUE clause's FROM/TO subscripts. §2023:5.5 SR2a — "if that operand is a literal, it shall be an
// integer literal, as defined in 8.3.3.3.2, Fixed-point numeric literals" — and §2023:8.3.3.3.2 SR2 admits the sign:
// "A literal shall not contain more than one sign character. If a sign is used, it shall appear as the
// leftmost character of the literal." §2023:13.18.63.3 SR19, "Subscript-1 and subscript-2 shall be integer numeric
// literals", is the one such slot in the whole grammar today; SignedIntegerSlotDriftTests pins that inventory
// so a second one cannot be added silently, in either direction.
// ⚠ SUPERSET-PARSE / BIND-NARROW, the standing doctrine: the sign is a SEPARATE token here (a DEFAULT-mode
// `(` after FROM/TO opens no signed-literal lexer region), so `FROM ( + 1 )` — a space between the sign and
// its digits, which §2023:8.3.3.3.2 forbids because a literal is one character-string — also parses, and
// DataBinder reports it BY NAME (COBOL2155) instead of leaving it to the ANTLR error reporter.
integerLiteral
    : ({Lookahead.signedIntegerAhead()}? (PLUS | MINUS))? INTEGERLIT
    ;

// ⛔ THE ONE SPELLING OF AN `integer-n` POSITION THAT MAY BE WRITTEN AS AN INTEGER CONSTANT-NAME (kb/Work PB1947).
// ISO §2023:13.10.3 SR2 — "constant-name-1 may be used anywhere that a format specifies a literal of the class and
// category of constant-name-1" — and §2023:5.5 SR1 makes every `integer-n` of a general format "a fixed-point integer
// literal", so each such position is a literal position a constant-name stands in (§2023:13.10.4 GR1: "as if literal-1 …
// were written where constant-name-1 is written"). The grammar cannot tell a constant-name from any other user
// word, so the alternative is `cobolWord` and the BINDER substitutes (ConstantEntryBinder.IntegerOperandValue — the ONE
// reader, which also asks the §2023:5.5 SR1 unsigned and nonzero questions of the value the constant substitutes). A clause
// whose integer position takes this rule is classified by the CLAUSE that owns it (IntegerOperandRules.Slots), never
// by this rule, so the zero permissions stay per clause. The OCCURS bounds, the report-writer LINE / COLUMN / NEXT
// GROUP / PAGE operands and the OCCURS STEP integer are the sites so far; the next clause whose format prints an
// `integer-n` writes `integerOperand`, not `integerLiteral` (IntegerOperandSlotDriftTests holds the inventory).
integerOperand
    : integerLiteral
    | refCobolWord1=cobolWord
    ;

signedIntegerLiteral
    : (PLUS | MINUS)? INTEGERLIT
    ;

// The literal-1 of the ALL figurative (§2023:8.3.3.6.3 SR2): "an alphanumeric, boolean, or national literal, any of which
// may be a concatenation expression" — one quoted literal of any class (plain / hexadecimal alphanumeric, national
// N"…" / NX"…", boolean B"…" / BX"…"), or THE §2023:8.8.3 concatenationExpression, the same rule every other literal
// position uses, so its operands are every §2023:8.8.3.2 SR1 operand: a figurative constant ("may be specified as one or
// both operands") and a constant-name or symbolic-character word included (kb/Work PB1627 — a second, quoted-only
// operand rule here refused `ALL "A" & SPACE` and `ALL "A" & K`). Greedy: the ALL binds the WHOLE concatenation
// (kb/Work PB71). A constant-name literal-1 written ALONE is the figurativeConstant `ALL cobolWord` arm below (the
// parse cannot tell it from a symbolic-character); ConcatFolder.FoldAllLiteral is the one reader of both shapes.
// A numeric literal is no literal-1 at any edition (§1985:IV.4.2.2.2.3 GR6: "The literal must be a nonnumeric literal"): the arm parses
// it so that ConcatFolder.FoldAllLiteral refuses it by that rule, and the parse does not call it an unfinished concatenation.
// So is the figurative constant of the ALL arm (GR6: "The literal must not be a figurative constant."; §2023:8.3.3.6.3 SR2).
allLiteral
    : concatenationExpression
    | quotedLiteral
    | numericLiteral
    | ALL (figurativeConstant | quotedLiteral | numericLiteral)
    ;

// §2023:8.3.3.6.2 formats 1–5: the figurative spellings a format's braces make INTERCHANGEABLE — and only here
// (kb/Work PB510). Each spelling is its own lexer token (one token per §2023:8.9 reserved word), so a general format
// that names ONE of them as a keyword (BLANK WHEN ZERO, the sign condition's ZERO, OPTIONS INITIALIZE's BINARY
// ZEROES / HIGH-VALUES / LOW-VALUES / SPACES) writes that token and admits no other spelling.
zeroWord      : ZERO | ZEROS | ZEROES ;
spaceWord     : SPACE | SPACES ;
highValueWord : HIGH_VALUE | HIGH_VALUES ;
lowValueWord  : LOW_VALUE | LOW_VALUES ;
quoteWord     : QUOTE_ | QUOTES ;

figurativeConstant
    : zeroWord
    | spaceWord
    | highValueWord
    | lowValueWord
    | quoteWord
    | ALL allLiteral   // Format 6 — ALL literal-1 (§2023:8.3.3.6.3 SR2: an alphanumeric, boolean or national literal, which
                        // may be a concatenation expression; kb/Work PB71 — ONE arm for the four literal kinds)
    | ALL zeroWord
    | ALL spaceWord
    | ALL highValueWord
    | ALL lowValueWord
    | ALL quoteWord
    | ALL refCobolWord1=cobolWord   // Format 7 — ALL symbolic-character-1 (§2023:8.3.3.6.2; SR4: a SYMBOLIC CHARACTERS name — kb/Work PB110),
                      // OR Format 6 over a constant-name literal-1 (§2023:13.10.3 SR2 — kb/Work PB1627): the parse cannot
                      // tell the two words apart, so ConcatFolder.FoldAllLiteral resolves a constant-name first and
                      // the Format 7 readers take the rest. LAST so the keyword forms and ALL literal-1 win; the bare
                      // form is a word reference (the constant-name substitution seams)
    ;

// ==========================================
// IDENTIFIERS
// ==========================================
// "Additional forms of reference are identifiers and condition-names" (§2023:8.4.1): the data reference with its
// qualifiers, subscripts and reference modifier, the address-identifiers, the receiving-position identifier
// forms and the object-reference operand with its object-view and predefined object references. The
// function-identifier (functionCall; "A function-identifier references the unique data item that results from the
// evaluation of a function", §2023:8.4.3.2.1) is above; the inline method invocation is the OO facility's (CobolOO.g4).

dataReferenceList
    : refDataReference1=dataReference (COMMA? refDataReference2=dataReference)*
    ;

dataReference
    // LINAGE-COUNTER special register (ISO §2023:8.4.3.14): a read-only unsigned integer holding the
    // current line within the page body of a LINAGE file, optionally qualified by file-name when more
    // than one LINAGE file exists. Listed first so the distinct LINAGE_COUNTER token is recognized as
    // the register rather than a data name.
    : LINAGE_COUNTER counterQualifier?
    // LINE-COUNTER / PAGE-COUNTER special registers (ISO §2023:8.4.3.15/§13.x): read-only counters the Report
    // Writer Control System maintains per report, optionally qualified by report-name. Listed before the
    // generic data-name alternative so the distinct tokens are recognized as registers, not data names. The reference
    // modifier is a superset parse: the two are binary integers, which §2023:8.4.3.3.3 SR1 does not admit, and
    // CounterResolver.ReportOf refuses it by that rule (COBOL1647).
    | LINE_COUNTER counterQualifier? refModPart*
    | PAGE_COUNTER counterQualifier? refModPart*
    | refCobolWord1=cobolWord dataReferenceSuffix*
    ;

// The file-name or report-name that qualifies a counter register (ISO §2023:8.4.2.2.2 Formats 7 and 8). A rule of its own, so
// that a dataReference's cobolWord is the data word it names and nothing else: a register names no word, and a reader that
// asks what the word is declared as cannot be handed the qualifier.
counterQualifier
    : (OF | IN) qualCobolWord1=cobolWord
    ;

// ⚠ THE SUFFIX ORDER IS A SUPERSET PARSE (kb/Work PB1455, PB1426). The standard prints every qualifier BEFORE the
// subscripts (§2023:8.4.2.3.2 Format 1 `qualified-data-name-1 [ ( subscript … ) ]`) and the reference modifier after the
// whole identifier (§2023:8.4.3.1.2 Format 3), but this loop and `qualification`'s own tail admit `E (1) OF T` too, so
// the refusal can NAME the rule: ExpressionFormationPass.VisitDataReference refuses it (COBOL2776) at every
// edition — no edition prints it. A grammar that refused it would leave `OF T` dangling as a bare parse error.
dataReferenceSuffix
    : subscriptPart
    | refModPart
    | qualification
    | propertyObject
    ;

qualification
    : (OF | IN) qualCobolWord1=cobolWord (subscriptPart | refModPart)*
    ;

// ⛔ THE OBJECT OF AN OBJECT PROPERTY WHEN IT IS NOT A DATA NAME (kb/Work PB1425, PB1783). §2023:8.4.3.1.2 Format 7 is
// `property-name-1 OF identifier-3`, and §2023:8.4.3.1.3 SR1 makes identifier-3 "any of the formats for an identifier":
// a qualified, subscripted data name and a chained property are word chains `qualification` already parses, so they
// stay ONE reference whose qualifier chain the resolver splits by symbol (ReferenceResolver.ResolveObjectProperty —
// a property-name is not a qualifier, and only the declared names tell the two apart). What a word chain cannot spell
// is THIS suffix: SELF, SUPER (§2023:8.4.3.8.3 SR3 names "the object in an object-property identifier" as one of SUPER's
// two homes, and `object-class-name-1 OF SUPER` is the chain `name OF SUPER`), an object-view (§2023:8.4.3.1.4 GR1c
// applies a view before d) applies OF, so `P OF U AS C` is P of the view), a function-identifier, and NULL — refused
// by §2023:8.4.3.9.3 SR2 by name, the P3 superset parse. It FOLLOWS `qualification` so ANTLR's lowest-alternative choice
// keeps `P OF A OF U AS C` a property of `U AS C` (the view binds to the identifier on its left, §2023:8.4.3.1.4 GR1c).
propertyObject
    : OF (objectView | SELF | SUPER | predefinedNull | functionCall)
    ;

// ⛔ A REFERENCE'S PARENTHESIZED TAIL IS PARSED, NOT CAPTURED (kb/Work PB2113, owner ruling D10; DESIGN-frontend-grammar
// §9). The lexer types the '(' after a data-name-capable word REF_LPAREN and its ')' REF_RPAREN (CobolLexer.g4,
// OnDefaultLParen), and between them sit the ordinary DEFAULT-mode tokens — so the subscripts ARE parse nodes. Before
// PB2113 the paren pushed a SUBSCRIPT lexer mode whose SUB_* tokens the grammar kept as one flat uninterpreted run,
// and the binder re-parsed that run by hand (split it on spaces and commas, found the depth-0 colon, rendered each
// segment); none of that exists now.
// ISO §2023:8.4.2.3.2: `qualified-data-name-1 [ ( subscript … ) ]`, a subscript being ALL, arithmetic-expression-1 or
// `index-name-1 [{+|-} integer-1]` (the last is an arithmetic expression too). §2023:8.3.5 SR1/SR2 make the space, and the
// comma or semicolon followed by a space, the separators between them — the lexer keeps the second as FNARG_SEPARATOR
// inside the list region and the first is juxtaposition, exactly the shape functionArgList has. A sign touching its
// digits after a separator is a signed literal (the list region's SIGNED_* retype), so `T (I -1)` is two subscripts and
// `T (I - 1)` one (§2023:8.7.1).
// The SAME paren also carries the keyword-omitted function-identifier's argument list (§2023:8.4.3.2.3 SR2 — only the
// resolved symbol says whether the word before it names a function or a table), so an item is ALL or any
// functionArgument: the superset parse. The binder decides which the reference is and screens the items against that
// reading — a subscript must be an arithmetic expression or ALL (ReferenceResolver), an argument whatever its function
// admits (IntrinsicBinder) — and a bare COMMA (no space after it, so no separator: §2023:8.3.5 SR2) parses so SeparatorRule
// can name it (COBOL2631) instead of a raw parse error.
// ⛔ THE GROUP MAY BE EMPTY (kb/Work PB969). §2023:8.4.3.2.2 prints the argument list `[ ( [ {argument-1 | OMITTED} ] … ) ]`
// — the arguments bracketed INSIDE the parentheses, so `F()` is the zero-argument spelling, and for a function-pointer
// §2023:8.4.3.2.3 SR5 ("If function-pointer-name-1 is specified, the parentheses shall be specified") makes it the ONLY one.
// A DATA reference with empty parentheses is still illegal (§2023:8.4.2.3.2 writes `( subscript … )`, §2023:8.4.3.3.2 a required
// leftmost-position) and is refused BY NAME in the resolver (ReferenceResolver.ScreenEmptyParentheses), never here.
// ⚠ A REFERENCE MODIFIER written straight after the name opens with the same REF_LPAREN (the lexer cannot see the
// colon coming), so refModPart accepts that paren too; the two alternatives are disjoint on refModSpec's COLON.
subscriptPart
    : REF_LPAREN subscriptList? REF_RPAREN
    ;

subscriptList
    : subscriptItem ((FNARG_SEPARATOR | COMMA)? subscriptItem)*
    ;

// ALL is §2023:8.4.2.3.3 SR6's subscript (an intrinsic argument's `table (ALL)`, a SORT table's rightmost subscript); the
// binder screens it where SR6 does not admit it. Before a literal or a figurative-constant word it is the ALL of the
// figurative constant that word completes (§2023:8.3.3.6.2 Formats 1 to 6), an argument of the keyword-omitted function
// (§2023:8.4.3.2.3 SR8): no subscript is a literal of those kinds. Before any other word it is a subscript here, and
// `ALL constant-name` and `ALL symbolic-character` (Formats 6 and 7) are read by the binder, which knows the reference is a
// function's (WrittenListReader.ArgumentItems).
subscriptItem
    : {!Lookahead.allFigurativeAhead()}? ALL
    | functionArgument
    ;

// ⛔ THREE PAREN FLAVOURS. REF_LPAREN is a reference modifier written straight after a data name (`X (1:4)`, kb/Work
// PB2113 — the lexer types that paren before it can see the colon); LPAREN one written after a ')' (`X (I) (1:4)`).
// ⛔ AND THE FNARG ONE IS NOT AN OVERSIGHT (fix-queue PB48). The lexer types a '(' that
// immediately follows `FUNCTION <name>` as FNARG_LPAREN, but §2023:8.4.3.2.3 SR6 hands that paren to the argument list
// only "if a function's definition PERMITS arguments" — a CATALOG question no lexer or grammar can answer. So for
// a zero-argument function the very same token is the reference modifier: `FUNCTION CURRENT-DATE (1:8)` is the
// standard's own shape (D.14.3.6) and `FUNCTION PI (1:2)` is the SR2 negative case. Accepting either flavour here
// keeps the two alternatives disjoint on the COLON exactly as before — the superset parse — and leaves SR6's
// catalog half to IntrinsicBinder, which reads `functionCall.FNARG_LPAREN()` (a DIRECT child, so an argument list
// that actually parsed) to tell `FUNCTION RANDOM (1:4)` from `FUNCTION UPPER-CASE("x") (1:2)`.
refModPart
    : (LPAREN | FNARG_LPAREN | REF_LPAREN) refModSpec (RPAREN | FNARG_RPAREN | REF_RPAREN)
    ;

// ISO §2023:8.4.3.3.2: `( leftmost-position : [ length ] )` — only the length is bracketed. The leftmost position is
// OPTIONAL HERE so that `X (:2)` reaches ReferenceResolver.ReadRefMod, which refuses it by name (COBOL2876, kb/Work
// PB1407 / PB1458), instead of dying as a raw parse error: the superset parse. The labels are what every reader uses.
// Each position is the SAME superset operand a subscript is (`functionArgument`, as in subscriptItem), not
// arithmeticExpression: §2023:8.4.3.3.3 SR4 makes both positions arithmetic expressions, and a position that is not one
// (`X ("A" : 1)`) must reach ReadRefMod's segment renderer and be refused by name (COBOL2363, kb/Work PB1030)
// rather than die as a raw parse error. The binder adjudicates; the grammar only delimits.
refModSpec
    : leftmost=functionArgument? COLON length=functionArgument?
    ;

fileName
    : nameCobolWord1=cobolWord
    ;

// §2023:8.4.3.1.2 identifier FORMAT 9 — "address-identifier": `{ data-address-identifier-1 |
// program-address-identifier-1 }`, and beside them the function-address-identifier of §2023:8.4.3.12. The figure of Format 9
// does not print the third, but it is an identifier: §2023:8.4.3.12.3 SR3 calls it "This identifier format", and no general format
// names it, SET Format 8 included (`SET { identifier-12 } … TO identifier-13`), so read as no identifier it could be written nowhere
// (docs/conformance D-FUNCTION-ADDRESS-POSITION). PROGRAM and FUNCTION are reserved tokens that can never head a
// dataReference, so the data arm cannot claim either.
addressIdentifier
    : programAddressIdentifier
    | functionAddressIdentifier
    | dataAddressIdentifier
    ;

// §2023:8.4.3.11.2 DATA-ADDRESS-IDENTIFIER: `ADDRESS OF identifier-1`, with ADDRESS the whole underline roster
// (rendered, folio 140 — kb/Work PB695), so OF is optional. ONE rule for every surface that takes it: the SET
// Format-7 sender and the CALL argument (kb/Work PB239); the data pass forces each named record onto cell
// storage by walking THESE nodes, so a new surface that uses the rule is storage-forced automatically.
dataAddressIdentifier
    : ADDRESS OF? refDataReference1=dataReference
    ;

// §2023:8.4.3.12.2 FUNCTION-ADDRESS-IDENTIFIER — `ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }`
// (see setFunctionAddressStatement, CobolProcedure.g4, for the optional OF and the one-dataReference-covers-both-arms reading).
// identifier-1 is any identifier format (§2023:8.4.3.1.3 SR1); the binder asks its category (§2023:8.4.3.12.3 SR1).
functionAddressIdentifier
    : ADDRESS OF? FUNCTION sendingIdentifier
    ;

// §2023:8.4.3.13.2 PROGRAM-ADDRESS-IDENTIFIER — its OWN rule, because it is an IDENTIFIER format (§2023:8.4.3), not a
// statement phrase. The printed general format (PDF p172/folio 142, RENDERED at 300 dpi) is
//     ADDRESS OF PROGRAM { identifier-1 | literal-1 | program-prototype-name-1 }
// with ADDRESS and PROGRAM underlined and OF NOT underlined, so §2023:8.3.2.4.3 makes `ADDRESS PROGRAM "X"`
// conforming source too (the kb/Work PB695 family — the same evidence the §2023:8.4.3.11 and §2023:8.4.3.12 twins take
// their optional OF from). The braces are a plain required choice: exactly one operand.
// ⚠ ONE dataReference COVERS TWO OF THE THREE BRACED ARMS, as it does in setFunctionAddressStatement:
// program-prototype-name-1 is a user-defined word and identifier-1 is a data item reference, and the two are
// told apart at BIND (§2023:8.4.3.13.3 SR1 vs SR3), where the REPOSITORY program-specifier table and the item's
// category are both facts. There IS a literal-1 arm here and the FUNCTION twin has none — that asymmetry is
// the standard's, measured on both printed figures, not an omission.
// ⛔ §2023:8.4.3.13.3 SR4 ("This identifier format shall not be specified as a receiving operand") is why the rule
// appears only in the SENDER slot below.
// ⛔ identifier-1 IS ANY IDENTIFIER FORMAT (§2023:8.4.3.1.3 SR1), so it is the one sendingIdentifier and the binder asks its
// category (§2023:8.4.3.13.3 SR1). The literal arm is first and cannot overlap: a literal heads no identifier. It is every literal, as CALL's
// literal-1 is, because the class of literal-1 is a syntax rule (SR2) the binder states about the literal, not a parse error at the word after it.
programAddressIdentifier
    : ADDRESS OF? PROGRAM (literal | sendingIdentifier)
    ;

// ⛔ THE IDENTIFIER IN A SENDING POSITION IS ONE RULE. Where a general format writes `identifier-n` and the statement only reads
// it, §2023:8.4.3.1.3 SR1 makes identifier-n "any of the formats for an identifier", and each format is barred from a RECEIVING
// operand alone (receivingIdentifier, below, lists those rules). So every sending position refers to this rule, by itself or
// through sendingOperand (`identifier-n | literal-n`), and none lists formats of its own: the class, category or integer
// a position asks for is a syntax rule of its statement, asked of the BOUND identifier (SendingIdentifierBinder) and
// refused there by name. The arms are the formats of §2023:8.4.3.1.2:
//   * addressIdentifier — Format 9. ADDRESS is a reserved token no other arm begins with.
//   * functionCall — Format 1 with the word FUNCTION, and a reserved intrinsic name without it. The keyword-omitted form
//     of every other function is a dataReference (§2023:8.4.3.2.3 SR2, the D2 ambiguity above), which the binder resolves.
//   * inlineMethodInvocation — Format 4.
//   * dataReference — Formats 2, 3, 7, 10 and 11, and a function-name or prototype-name written as a bare word. BEFORE the
//     view, for primaryExpression's reason (`P OF U AS C` is a property of the view), which also gives CALL's AS phrase its
//     reading.
//   * objectView, selfAndSuper — Formats 5 and 6.
// NULL (Formats 6 and 8) is no arm: it is a nonNumericLiteral, so it reaches sendingOperand's literal arm, and the positions
// that write no literal admit no NULL (§2023:8.4.3.10.3 SR1 names those of the predefined address).
// primaryExpression writes Formats 1 to 7, 10 and 11 again for the expression tier, where an address is no operand: a position
// that takes an expression OR an identifier (an argument, a SET sender) lists the address-identifier beside its expression.
sendingIdentifier
    : addressIdentifier
    | functionCall
    | inlineMethodInvocation
    | refDataReference1=dataReference
    | objectView
    | selfAndSuper
    ;

// ⛔ THE RECEIVING IDENTIFIER: EVERY RECEIVING POSITION PARSES EVERY IDENTIFIER FORMAT THAT IS NEVER A RECEIVING
// OPERAND, SO THE BINDER REFUSES IT BY ITS OWN RULE (kb/Work PB1551, PB1782 step 1). ISO §2023:8.4.3 writes the exclusion
// into each identifier format, not into the statements: §2023:8.4.3.5.3 SR2 "An object-view shall not be specified as a
// receiving operand", §2023:8.4.3.7.3 SR1 "NULL shall not be specified as a receiving operand", §2023:8.4.3.8.3 SR2 (SELF and
// SUPER), §2023:8.4.3.11.3 SR5, §2023:8.4.3.12.3 SR3 and §2023:8.4.3.13.3 SR4 (the three address-identifiers) "This identifier
// format shall not be specified as a receiving operand". A receiving slot that took only `dataReference` refused them
// as a parse error re-coded to §2023:8.9 (COBOL0901 "'SELF' is a reserved word … cannot be used as a user-defined
// word") — the right verdict for a rule the program did not break, and one that would turn into SILENT ACCEPTANCE the
// moment the identifier tier is widened (PB1782). The P3 superset parse lets ReceivingOperandBinder.ResolveReceiving — the
// ONE receiving chokepoint — name the rule from ONE table keyed by the identifier's form (ReceivingOperandForms).
// The two computed formats (§2023:8.4.3.2.3 SR1 function-identifier, §2023:8.4.3.4.3 SR1 inline invocation) stay out: their
// exclusion is structural (InlineMethodInvocationOperandDriftTests), and the mixed arithmetic rules name them.
receivingIdentifier
    : refDataReference1=dataReference
    | nonReceivableIdentifier
    | dataAddressIdentifier      // §2023:8.4.3.11.3 SR5
    ;

// The receiving identifier of the SET formats that print no ADDRESS receiver (UP / DOWN BY, CONTENT OF, SIZE OF, TO LOCALE, TO
// ENTRY and the two ADDRESS OF { FUNCTION | PROGRAM } senders). Format 7 alone prints `ADDRESS OF data-name-1` as a receiver, of its
// OWN (setToReceiver; Annex D: "the ADDRESS OF phrase in the receiving operand of a SET statement is not considered a
// data-address-identifier"), so in every other format the phrase is a data-address-identifier that SR5 refuses.
setReceivingIdentifier
    : refDataReference1=dataReference
    | nonReceivableIdentifier
    | dataAddressIdentifier      // §2023:8.4.3.11.3 SR5
    ;

// The identifier formats that are never a receiving operand, as a receiving position writes them. An object-view of a
// data reference, and SELF / SUPER / NULL with or without a view (a view of one is an object-view, §2023:8.4.3.5.3 SR2),
// then the function- and program-address-identifiers (FUNCTION / PROGRAM after ADDRESS OF tell them from Format 7's
// receiver, so SET takes them too). Its identifier-1 is never the sending `objectReferenceTerm`, which would let a
// function-identifier or an inline invocation in.
nonReceivableIdentifier
    : refDataReference1=dataReference objectViewPhrase+
    | selfAndSuper objectViewPhrase*
    | predefinedNull objectViewPhrase*
    | functionAddressIdentifier
    | programAddressIdentifier
    ;

// ⛔ SELF AND SUPER ARE ONE RULE, `selfAndSuper`, AND THE QUALIFIED SUPER IS A WORD CHAIN (kb/Work PB1425). §2023:8.4.3.8.2
// prints `{ SELF | [ object-class-name-1 OF ] SUPER }` (SELF, OF and SUPER underlined): the qualifier names the class of
// the containing class's INHERITS clause whose methods GR4 restricts the search to (SR4; SR6 makes it optional with one
// INHERITS class, SR5 required with several — a multiple-INHERITS class is declined, Annex A.4.10 item 1). But
// `K OF SUPER` is ALSO §2023:8.4.3.1.2 Format 7 — the property K of SUPER (§2023:8.4.3.8.3 SR3) — and only the declared names
// tell the two apart, so the grammar has ONE spelling for both: `dataReference` with the `propertyObject` suffix, and
// the resolver decides by symbol (ReferenceResolver.QualifiedSuperClass: a class-name is the qualified SUPER, anything
// else the property). Its one legal home is the invocation receiver (InvokeBinder.OoBindByReceiver); everywhere else
// §2023:8.4.3.8.3 SR3 refuses it (COBOL2900), exactly as it refuses a bare SUPER.
//
// ⛔ AN OBJECT-REFERENCE POSITION TAKES EVERY IDENTIFIER FORMAT THAT CAN YIELD AN OBJECT REFERENCE (kb/Work PB1425,
// PB1197). §2023:14.9.23.3 SR1 ("Identifier-1 shall be an object reference"), §2023:14.9.29.3 SR2 and §2023:14.9.39.3 SR9 ask the
// identifier's CLASS, never its spelling, and §2023:8.4.3.1.3 SR1 makes an identifier "any of the formats for an
// identifier": a function-identifier (§2023:8.4.3.1.2 Format 1 — a user function may RETURN an object reference) and an
// inline method invocation (Format 4 — §2023:8.4.3.4.4 GR1's temporary has the method's RETURNING description) are object
// references exactly when the item they reference is one. So `INVOKE A1 :: "ME" "GETNAME"`, `RAISE A1 :: "ME"` and
// `INVOKE FUNCTION FOBJ (1) "M"` are conforming, and were parse errors. ONE rule serves INVOKE's receiver, SET Format
// 5's sender and RAISE, so a position cannot admit a format another refuses. `objectReferenceAtom` is the receiver an
// inline invocation applies its `::` segments to; the inline form itself cannot be an alternative of the atom
// (indirect left recursion), and needs not be: the segment REPEATS (`O :: "A" :: "B"`, §2023:8.4.3.1.3 SR1's recursion).
objectReference
    : inlineMethodInvocation
    | objectReferenceAtom
    ;

// ⛔ AN ATOM IS AN OBJECT-VIEW OR A TERM, AND THE VIEW IS AN ATOM BECAUSE OF §2023:8.4.3.1.4 GR1's ORDER (kb/Work PB1425).
// Identifier Format 5 (§2023:8.4.3.1.3 SR6, "Object-view-1 is defined by 8.4.3.5, Object-view.") is `identifier-1 AS
// { [FACTORY OF] object-class-name-1 [ONLY] | interface-name-1 | UNIVERSAL }`, and GR1 applies its components in a
// fixed order: a) a data name, a predefined-object reference, a function-identifier; c) "an object-view applies to the
// identifier on the left"; e) the inline invocation operator. So the view binds TIGHTER than `::` — `U AS C :: "M"`
// invokes M on the view — which is exactly where the atom sits: it is what an inline invocation's segments apply to.
// The view's own identifier-1 is a TERM (the four formats GR1 a) applies first), and the phrase REPEATS because a view
// is itself an identifier (§2023:8.4.3.1.3 SR1), the inline segment's precedent. NULL and SUPER are terms although §2023:8.4.3.5.3
// SR1 forbids them as identifier-1: the P3 superset parse, so ObjectViewBinder.OoBindObjectView refuses them by that rule.
// The TERM is the first alternative (kb/Work PB1425, Format 7): `P OF U AS C` reads both as a view of `P OF U` and as
// the property P of `U AS C`, and §2023:8.4.3.1.4 GR1 applies c) the view before d) OF, so the data reference — which
// reads it as the property of the view — wins the tie; when the chain is a qualified DATA name instead (`A OF G AS
// C`), the resolver re-reads it as the view of that item (ReferenceResolver.ResolveObjectProperty). A view of a plain
// name or of a predefined object (`U AS C`, `SELF AS C`) is no term at all, so it still reaches `objectView`.
objectReferenceAtom
    : objectReferenceTerm
    | objectView
    ;

objectReferenceTerm
    : functionCall
    | selfAndSuper
    | refDataReference1=dataReference
    | predefinedNull
    ;

objectView
    : objectReferenceTerm objectViewPhrase+
    ;

// §2023:8.4.3.5.2, rendered from the canonical PDF (printed page 134): ONE brace of three alternatives; AS, FACTORY, ONLY and
// UNIVERSAL underlined, OF not (an optional word,
// §2023:5.2.3 — the `objectReferenceUsage` precedent). interface-name-1 and object-class-name-1 are both one word, so the
// `className` arm is the superset (the USAGE OBJECT REFERENCE precedent, CobolOO.g4#objectReferenceUsage) and the binder
// refuses FACTORY / ONLY on an interface-name once the name resolves.
objectViewPhrase
    : AS UNIVERSAL
    | AS (FACTORY OF?)? refClassName1=className ({Declared.objectViewOnlyHere()}? ONLY)?
    ;

selfAndSuper
    : SELF
    | SUPER
    ;
