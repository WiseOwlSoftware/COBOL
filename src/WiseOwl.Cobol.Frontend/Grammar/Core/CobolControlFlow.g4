// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

// Control flow statements: PERFORM, IF, EVALUATE, GO TO, SEARCH, ALTER, USE,
// EXIT, STOP, CONTINUE, NEXT SENTENCE.
// Imported by CobolParserCore.g4: no options block.

parser grammar CobolControlFlow;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// PERFORM / END-PERFORM (§2023:14.9.28)
// ==========================================

performStatement
    // Inline forms: Formats 2 and 3 are one inline alternative, so no lookahead across formats is needed:
    //   with at least one WHEN it is Format 3 (exception-checking, §2023:14.9.28.2 Format 3), enforced at bind
    //   (COBOL1597); with no WHEN it is Format 2 (inline). With neither performInlineHead nor a WHEN it is the
    //   bare-block inline PERFORM; performInlineHead = performOptions+ is the inline PERFORM with loop control.
    // Must precede the out-of-line `PERFORM procedureName` below: `PERFORM LOCATION …` is genuinely ambiguous
    // (LOCATION is a cobolWord ⇒ a valid out-of-line target), and only the inline arm's trailing END_PERFORM
    // disambiguates, so it is tried first; a period-terminated `PERFORM LOCATION.` has no END_PERFORM and
    // correctly falls through to the out-of-line alternative (the continuity invariant).
    // imperative-statement-1 is unbracketed in both inline formats (rendered from PDF page 712 / printed folio
    // 682): Format 2 is `PERFORM [ times|until|varying ] imperative-statement-1 END-PERFORM`, Format 3 is
    // `PERFORM [ WITH LOCATION ] imperative-statement-1 { WHEN … } … [ WHEN OTHER … ] [ [WHEN] COMMON … ]
    // [ FINALLY … ] END-PERFORM`. §2023:5.2.6.2 licenses omission only inside brackets, so the body is required in
    // both: `statementBlock`, not `statementBlock*` (which would let `PERFORM UNTIL cond END-PERFORM` with no
    // body compile to a loop whose condition the body cannot change).
    // PERFORM_INLINE is a PERFORM whose next word is reserved here and names no procedure (InlinePerformReading): the alternative
    // that takes a procedure-name does not take it, so an unclosed PERFORM around it cannot borrow its END-PERFORM.
    : (PERFORM | PERFORM_INLINE) performInlineHead? statementBlock
        performWhenPhrase* performWhenOther? performWhenCommon? performFinally?
      END_PERFORM
    // Out-of-line: Format 1 (§2023:14.9.28.2), `PERFORM procedure-name-1 [THROUGH procedure-name-2] [times|until|varying]`. The loop
    // phrase is a list as in the inline head, so PerformBinder names a second one (COBOL2117).
    | PERFORM refProcedureName1=procedureName ((THRU | THROUGH) refProcedureName2=procedureName)? performOptions*
    ;

// The inline head: Format-2 loop control (TIMES/UNTIL/VARYING) OR the Format-3 [WITH] LOCATION phrase.
// The FORMAT prints one bracket over three stacked alternatives, so at most one loop-control phrase is
// admitted: `PERFORM [ times-phrase | until-phrase | varying-phrase ] imperative-statement-1 END-PERFORM`
// (§2023:14.9.28.2 Format 2, rendered from the printed page 683/PDF 713), and Format 3 prints
// no loop-control phrase at all. The head stays a list here (the grammar parses a superset), so the
// binder still sees a second phrase and can name the format it violates (COBOL2117 / COBOL2118 in
// PerformBinder.CheckLoopControlPhrases) instead of the programmer getting a bare
// `COBOL0001 no viable alternative`. It is spelled `performOptions performOptions*` (one required element plus
// a superset tail) rather than `performOptions+`, so the cardinality the format prints is legible in the
// grammar itself. A binder that read only the first phrase would silently drop the rest, which is why
// the check is there.
performInlineHead
    : performOptions performOptions*
    | performLocationPhrase
    ;

// [WITH] LOCATION (§2023:14.9.28.2 Format 3, COBOL-2023: the exception-checking format, whose rules are new in 2023, e.g.
// §2023:14.9.28.4 GR14), WITH is an optional word (§2023:8.3.2.4.3); below 2023 a bare
// `PERFORM LOCATION` is an ordinary out-of-line PERFORM where the program has a paragraph or section named
// LOCATION (the continuity invariant, LOCATION remains a cobolWord at every edition).
performLocationPhrase
    : WITH LOCATION
    | {EditionWords.performLocationPhraseHere()}? LOCATION
    ;

// A Format-3 WHEN phrase (§2023:14.9.28.2). Two disjoint operand forms; each operand list's continuation is bounded
// by whenOperandAhead() so it cannot annex the leading verb of imperative-statement-2. The
// first operand after WHEN / WHEN EXCEPTION is taken unconditionally (superset posture, a bad first operand
// binds and the binder emits the specific COBOL0711 rather than a generic parse error).
// imperative-statement-2 is unbracketed inside the WHEN group's brace ⇒ required (§2023:5.2.6.3).
performWhenPhrase
    : WHEN EXCEPTION refPerformWhenModeList1=performWhenModeList statementBlock      // EXCEPTION { INPUT|OUTPUT|I-O|EXTEND | file-name-1… }
    | WHEN           performWhenEcList   statementBlock      // exception-name-1… | exception-name-2 FILE file-name-2…
    ;

// EXCEPTION { INPUT | OUTPUT | I-O | EXTEND | {file-name-1}… }. The figure's "IO" denotes I-O (§2023:8.9; a standard
// typesetting defect, every sibling format prints I-O), so the existing I_O token is reused. A single WHEN
// EXCEPTION selects exactly one mode or a file-name list, never a mix: the two alternatives admit no more. The mode arm
// is the shared `openMode` (CobolIO.g4); the file-name list stays this rule's own because its continuation is gated (a
// statement, not a period, follows it), where USE Format 1's `useOnTarget` list is not.
performWhenModeList
    : openMode
    | refFileName1=fileName ({Lookahead.whenOperandAhead()}? refFileName2=fileName)*             // gated continuation only (first operand unconditional)
    ;

// { exception-name-1 }… | { exception-name-2 FILE file-name-2 }…: each operand the shared `exceptionSelectionOperand`.
performWhenEcList
    : nnExceptionSelectionOperand1=exceptionSelectionOperand ({Lookahead.whenOperandAhead()}? nnExceptionSelectionOperand2=exceptionSelectionOperand)*   // gated continuation only
    ;
// Known limitation: a WHEN body that is a bare 2023 inline-method-invocation (`WHEN EC-X  obj(args)`) whose object is
// a cobolWord can be annexed here as a spurious operand, because whenOperandAhead() looks at one token and cannot see
// the following '('. Any WHEN body with a preceding statement is unaffected.

// Each of the three trailing phrases is bracketed as a whole (`[ WHEN OTHER EXCEPTION imperative-statement-3 ]`,
// `[ WHEN COMMON EXCEPTION imperative-statement-4 ]`, `[ FINALLY imperative-statement-5 ]`) so the phrase may be
// omitted but its imperative-statement may not be written empty (§2023:5.2.6.2).
performWhenOther
    : WHEN OTHER  EXCEPTION? statementBlock   // the 2nd EXCEPTION is an optional word (§2023:8.3.2.4.3)
    ;

performWhenCommon
    : WHEN? COMMON EXCEPTION? statementBlock   // the page underlines COMMON alone: WHEN and EXCEPTION are optional words here (§2023:8.3.2.4.3)
    ;

performFinally
    : FINALLY statementBlock
    ;

performOptions
    : performTimes
    | performUntil
    | performVarying
    | performForever
    ;

// PERFORM FOREVER is GnuCOBOL's (NonstandardExtension perform-forever): UNTIL EXIT, which COBOL-2023 adds. FOREVER is a
// context-sensitive word (§2023:8.10), so a procedure or an item may have the name, and the word is that name in a program that declares it.
performForever
    : {Lookahead.foreverHere()}? FOREVER
    ;

// §2023:14.9.28.2 Format 2: `{identifier-1 | integer-1} TIMES`: an identifier includes a function-identifier
// (§2023:8.4.3.1.2 / §2023:8.4.3.2.4 GR1: it references a temporary item; SR2's "an integer" is met by an integer-type
// function), so the arm is the one sendingIdentifier.
performTimes
    : (integerLiteral | sendingIdentifier) TIMES
    ;

performUntil
    : (WITH? TEST (BEFORE | AFTER))? UNTIL performUntilTarget
    ;

// The until-phrase's brace group `UNTIL { condition-1 | EXIT }` (§2023:14.9.28.2 until-phrase; EXIT is §2023:14.9.28.4 GR11,
// COBOL-2023, an infinite loop). One rule for every UNTIL of a PERFORM, and it is a superset on purpose:
// the varying-phrase prints `UNTIL condition-1` and `UNTIL condition-2` only, and §2023:14.9.28.3 SR8
// says "The UNTIL EXIT phrase shall not be specified in a PERFORM statement with or under a PERFORM statement with
// the VARYING phrase or either the TEST BEFORE or TEST AFTER phrase". Spelling EXIT here for all three UNTILs lets
// the binder name that rule (COBOL2954, PerformBinder.CheckUntilExitPlacement), where refusing
// `WITH TEST BEFORE UNTIL EXIT` and `VARYING … UNTIL EXIT` in the grammar would give a bare COBOL0001 naming nothing.
performUntilTarget
    : EXIT
    | condition
    ;

// §2023:14.9.28.2's varying-phrase, rendered from the printed page 683 / PDF 713 (the delimiters below come from the
// page):
//     [ WITH TEST {BEFORE|AFTER} ]
//     VARYING {identifier-2|index-name-1} FROM {identifier-3|index-name-2|literal-1}
//             [ BY {identifier-4|literal-2} ] UNTIL condition-1
//     [ AFTER {identifier-5|index-name-3} FROM {identifier-6|index-name-4|literal-3}
//             [ BY {identifier-7|literal-4} ] UNTIL condition-2 ] …
// Each from/by slot is a brace group, not an arithmetic expression. An `arithmeticExpression` slot would be
// wider than the printed group (`FROM A + B`) and also narrower (`FROM ZERO` is legal, because §2023:14.9.28.3 SR3
// restricts every literal here to numeric and §2023:8.3.3.6.3 SR1 permits ZERO wherever a literal so restricted
// appears, but `primaryExpression`'s only figurative arm is the ZERO_ARITH token ZeroTokenRewriter mints by
// adjacency to an operator, and a bare operand has no neighbour).
// The slot is `valueOperand`, the same `arithmeticExpression | nonNumericLiteral` rule every comparison
// operand uses, so the figurative arm is the one the binder already reads (its one numeric-context literal
// reading: ZERO ⇒ 0, every other figurative ⇒ COBOL0844) rather than a second copy,
// and the brace group itself is screened at bind, where the diagnostic can name the format and the syntax
// rule (COBOL2119 for a shape outside the group, COBOL2120 for §2023:14.9.28.3 SR4/SR5/SR6). Superset parse,
// bind narrow: the standing posture for a general-format shape violation.
performVarying
    // §1985:VI.6.21.2 underlines BY; the version pass refuses its omission at --std 85 (perform-varying-by-omitted-2002):
    // audit:required-word BY decided-by ControlFlowConstructGate.CheckPerformVarying at 1985
    : (WITH? TEST (BEFORE | AFTER))?
      VARYING receivingIdentifier FROM valueOperand
      (BY valueOperand)?    // §2023:14.9.28.4 GR12: an omitted BY augments by 1; a post-85 form (parse-arm gate)
      UNTIL performUntilTarget    // EXIT is the superset spelling §2023:14.9.28.3 SR8 refuses at bind
      performVaryingAfter*
    ;

performVaryingAfter
    // audit:required-word BY decided-by ControlFlowConstructGate.CheckPerformVaryingAfter at 1985
    : AFTER receivingIdentifier FROM valueOperand
      (BY valueOperand)?    // §2023:14.9.28.4 GR12: an omitted BY augments by 1; a post-85 form (parse-arm gate)
      UNTIL performUntilTarget    // EXIT is the superset spelling §2023:14.9.28.3 SR8 refuses at bind
    ;

// ==========================================
// IF / END-IF (§2023:14.9.19)
// ==========================================

// The imperative is required, and the quantifier is where that rule lives. Rendered from the
// printed page (PDF page 665 / printed folio 635): Format 1 is `IF condition-1 THEN statement-1
// [ ELSE statement-2 ] END-IF` (statement-1 carries no bracket) and Format 2 stacks
// `{ statement-1 | NEXT SENTENCE }` inside braces. §2023:5.2.6.2 gives the omission licence to bracketed portions
// only; §2023:5.2.6.3 requires one brace alternative to be "explicitly specified". §2023:14.9.19.3 SR1 says it a second
// way as a cardinality: "Statement-1 and statement-2 represent either one or more imperative statements or a
// conditional statement optionally preceded by one or more imperative statements".
// `statementBlock` is `statement+`, so the bare reference is the format's own cardinality; `statementBlock*`
// would admit the zero case, and `IF X = 1 END-IF` would compile to an empty C# block in silence.
// The ELSE arm is the same rule: the bracket encloses `ELSE statement-2` as a unit, so writing ELSE obliges
// statement-2. Pinned by RequiredImperativeStatementDriftTests (no `statementBlock*` may reappear in any .g4).
// The two formats are one rule, so `END_IF?` also parses `IF X = 1 NEXT SENTENCE END-IF`, which neither format prints (and
// which §1985:VI.6.16.3 SR3 forbids): ControlFlowConstructGate.CheckIfStatement refuses it at every edition (COBOL7486).
ifStatement
    : IF condition THEN?
      statementBlock
      (ELSE statementBlock)?
      END_IF?
    ;

// ==========================================
// EVALUATE / END-EVALUATE (§2023:14.9.13)
// ==========================================

// The FORMAT's own shape, one element per line (rendered from PDF page 648 / printed folio 618):
//     EVALUATE selection-subject [ ALSO selection-subject ] …
//     { { WHEN selection-object [ ALSO selection-object ] … } … imperative-statement-1 } …
//     [ WHEN OTHER imperative-statement-2 ]
//     [ END-EVALUATE ]
// Two cardinalities follow, which one flattened `evaluateWhenClause+` would lose:
//  1. imperative-statement-1 sits inside the outer brace group, unbracketed ⇒ required (§2023:5.2.6.3), and the
//     outer `{ … } …` is itself unbracketed ⇒ at least one ordinary WHEN group is required. `EVALUATE X
//     WHEN OTHER …` with no ordinary WHEN is therefore not a spelling of this statement.
//  2. `[ WHEN OTHER imperative-statement-2 ]` is one optional phrase that follows the repetition: per §2023:5.2.7
//     the ellipsis applies only to the portion between the matching braces immediately to its left, so WHEN
//     OTHER is outside it, at most once, and only last. Written as a second alternative of the repeated
//     clause it would be admissible any number of times at any position, and all but the last would be silently
//     discarded (§2023:14.9.13.4 GR5b is written for exactly one such phrase).
evaluateStatement
    : EVALUATE evaluateSubject (ALSO evaluateSubject)*
      evaluateWhenClause+
      evaluateWhenOther?
      END_EVALUATE?
    ;

// Condition-1 is the one `condition` rule, not a hand-picked subset of it. §2023:14.9.13.2's
// selection-subject brace prints `condition-1` beside identifier-1 / literal-1 / arithmetic-expression-1 /
// boolean-expression-1 / TRUE / FALSE, and §2023:14.9.13.4 GR3e) gives it its semantics ("Any selection subject
// specified by condition-1 is assigned a truth value according to the rules for evaluating conditional
// expressions"). So `EVALUATE NOT BW` (§2023:8.8.4.3.2's `[ NOT ] boolean-expression-1`),
// `EVALUATE WS-N > 1`, a sign condition and every combined condition are all subjects. The class test is
// one of the forms `condition` already spells (comparisonExpression's className arm, the one
// §2023:8.8.4.4 alternative list), bound by the one condition binder.
// Alternative order is load-bearing: a bare word (`EVALUATE X`, `EVALUATE COND-88`) is both a valueOperand and a
// condition, and ANTLR resolves that ambiguity to the FIRST alternative, the value subject, whose bare-operand
// resolution (WhenPhraseBinder.ClassifyPair) is what tells a level-88 / switch-status condition-name from a data
// item, exactly as for a bare selection object. `condition` is reached only when the subject has a shape no
// value operand spells (a relational operator, a class/sign test, NOT, AND/OR, a parenthesised condition), so
// a subject that reads as a value operand parses as one.
// boolean-expression-1 (§2023:14.9.13.4 GR3d), "Any selection subject in which boolean-expression-1 is specified is
// assigned a boolean value according to the rules for evaluating boolean expressions", is an alternative here,
// behind the same `{boolExprAhead()}?` discriminator every other boolean-expression host uses
// (primaryCondition, callArgument, argument, functionArgument …), because booleanExpression's leaf is valueOperand and
// would otherwise claim every bare operand. Placed after valueOperand, so a subject that reads as a value operand
// still is one (a bare boolean item or literal, a parenthesized one, an identifier), and before condition, so an
// operator-bearing expression with no relational tail (`EVALUATE A B-AND C WHEN B"1000"`) is Table 15's
// Boolean-expression column rather than a condition held to §2023:8.8.4.3.3 SR1's length-1 rule. A boolean RELATION
// (`EVALUATE A B-AND C = B"1000"`) has a tail the alternative cannot consume and still parses as `condition`.
// An address-identifier (§2023:8.4.3.1.2 identifier Format 9) is identifier-1 / identifier-2, and §2023:14.9.13.3 SR7a makes
// each subject/object pair "valid operands for comparison … in accordance with 8.8.4.2": the relation that compares
// data-pointers. It is the one `addressIdentifier` rule comparisonOperand uses, so the
// storage forcing and the 2002 introduction gate reach this surface too. ADDRESS heads no valueOperand, so
// the arm is unambiguous.
evaluateSubject
    : booleanLiteral                                     // EVALUATE TRUE / FALSE
    | addressIdentifier                                  // identifier-1 that is an address-identifier
    | valueOperand                                       // identifier-1 / literal-1 / arithmetic-expression-1
    | {Lookahead.boolExprAhead()}? booleanExpression               // boolean-expression-1 (§2023:14.9.13.4 GR3d)
    | condition                                          // condition-1 (§2023:14.9.13.4 GR3e)
    ;

// One or more consecutive WHEN phrases share the following imperative (ISO 1989:1985
// 14.8.4): "WHEN a  WHEN b  WHEN c  imperative" executes the imperative if a, b, OR c
// matches. Each phrase is bound to its own match arm over the shared body.
// `statementBlock` (= `statement+`) is imperative-statement-1, unbracketed inside the outer brace group.
evaluateWhenClause
    : evaluateWhenPhrase+ statementBlock
    ;

// `[ WHEN OTHER imperative-statement-2 ]` - One optional trailing phrase of evaluateStatement, never a member
// of the repeated clause (§2023:5.2.7). OTHER is a hard keyword (CobolLexer.g4) and is not reachable from
// `cobolWord`, so no selection-object can spell it and the two rules do not compete in prediction.
evaluateWhenOther
    : WHEN OTHER statementBlock
    ;

// Exactly one selection-object per position, not a list.
// §2023:14.9.13.2's general format is `{ { WHEN selection-object [ ALSO selection-object ] … } … imperative-statement-1 } …`
// (verified against the printed page, folio 618): selection-objects repeat only through ALSO, this rule's own loop,
// never by juxtaposition. §2023:14.9.13.3 SR2 fixes the count against the subjects ("The number of selection objects
// within each set of selection objects shall be equal to the number of selection subjects"), and the figure
// records the object brace as "a single pair of braces spanning ten stacked alternatives — exactly one shall be
// selected".
// A repetition here would silently miscompile a function-identifier object.
// `WHEN FUNCTION SQRT(W-Z) > 1` has two readings: the correct one (a relation condition whose left operand is the
// function-identifier) and a peeled one that takes `FUNCTION SQRT` as a bare zero-argument object and re-reads the
// argument parenthesis as a second, parenthesised object `(W-Z) > 1`. The correct reading cannot consume the
// trailing `> 1` once the item ends, so under `+` only the peel would be viable, and because
// `valueOperand` precedes `condition` in evaluateWhenItem, ANTLR would prefer it. The result would be a value object
// under an `EVALUATE TRUE` subject: a clean compile that throws at run time (and, for an alphanumeric function, a raw
// parse error). `FUNCTION PI > 1` has no argument parenthesis to peel.
// What prevents the peel is the arity, not the alternative order. Putting `condition` before `valueOperand` would also retarget
// `EVALUATE X / WHEN Y` where Y is a level-88 condition-name (a value comparison silently becoming a condition test)
// and §2023:14.9.13.3 Table 15 makes the object's legality depend on the subject, which no context-free ordering can
// express. With one item the peel is simply not a parse of this rule, and the alternative order is left untouched.
// Pinned by EvaluateSelectionObjectArityDriftTests.
evaluateWhenPhrase
    : WHEN evaluateWhenItem (ALSO evaluateWhenItem)*
    ;

// One selection-object (§2023:14.9.13.2), spelled alternative by alternative as the printed brace stacks them.
// The `[ NOT ]` is printed on five alternatives, and it is written on exactly those:
// "The bracketed `NOT` applies only to the first five alternatives, exactly as stacked", which are identifier-2,
// literal-2, arithmetic-expression-2, boolean-expression-2, range-expression. condition-2 and partial-expression-1
// carry no bracketed not because each already owns its own: `NOT A > B` is a negated condition (§2023:8.8.4.10.1, "A
// condition is negated by use of the logical operator 'NOT'"), and `NOT > 5` / `NOT NUMERIC` / `NOT POSITIVE` are
// partial-expressions whose leftmost portion is the relational operator `NOT >` (§2023:8.7.5) or the class / sign
// condition's own `IS [NOT]` (§2023:14.9.13.3 SR5).
// The NOT is written per alternative, not hoisted over all of them. ANTLR enters a greedy `?` whenever both readings
// are viable, so a hoisted NOT would take the leading NOT of every condition-2 and partial-expression-1 and negate
// the whole object: `WHEN NOT A > B AND A > B` is, by §2023:8.8.4.11.3 ("The order of precedence of logical operators is
// 'NOT', 'AND' …"), (NOT A > B) AND A > B, never true, and would bind as NOT (A > B AND A > B), always true; and
// `EVALUATE X WHEN NOT > 5 AND < 2` (SR8's `X NOT > 5 AND < 2`) would bind as NOT (X > 5 AND X < 2). Written on the
// alternatives that print it, the NOT cannot be read as anything but theirs: `NOT A > B` has no `NOT identifier-2`
// reading (the `>` cannot follow a selection object), so only `condition` is viable and its own unaryLogicalExpression
// takes the NOT with §2023:8.8.4.11.3's precedence. EvaluateSelectionObjectArityDriftTests pins which alternatives may
// carry it.
// `NOT? booleanLiteral` and `NOT? ANY` are the parse-wide half of a screen that parses wide and binds narrow.
// §2023:14.9.13.2 prints TRUE, FALSE and ANY with no NOT, so `WHEN NOT ANY` and `WHEN NOT TRUE` are source no
// format admits and §2023:4.2.2 owes them an indication: they parse so WhenPhraseBinder.ScreenObjectNegation refuses
// them by name (COBOL3710) rather than ANTLR reporting a stray token. TRUE/FALSE is its own alternative, so the object
// word is read off the parse tree as ANY is; it precedes `condition`, which a TRUE or FALSE inside a longer condition
// still parses as.
// Alternative order is load-bearing and is not the place table 15 is decided (see the block above). `valueRange`
// leads because its THRU is what distinguishes it; `valueOperand` precedes `condition` because a bare word is both
// and only the resolved symbol can say which (WhenPhraseBinder.ClassifyPair asks, once), so `NOT X` too reads as
// `NOT identifier-2` ahead of the negated condition `NOT X`, the same truth value for a condition-name; and
// `partialExpression` is last of the shapes because `className`'s user-word alternative would otherwise claim a bare
// identifier-2.
// partial-expression-1 (§2023:14.9.13.3 SR5) is its own alternative: `EVALUATE WS-N WHEN > 5` is the first
// shape SR5's own list names and the ordinary way to write a threshold arm, and SR5, SR7 d), SR8, SR6 e),
// §2023:14.9.13.4 GR4a.2) and Table 15's Partial-expression row apply to it.
// boolean-expression-2 (§2023:14.9.13.2's `[ NOT ] boolean-expression-2`) sits between valueOperand and
// condition for the subject rule's reason: an operator-bearing object with no relational tail is Table 15's
// Boolean-expression row, not condition-2. Its `{boolExprAhead()}?` stays at the left edge, ahead of the NOT: a
// predicate after a token is only asserted, never used in prediction, and the scan reads past a leading NOT anyway.
// `valueRange` leads and is untouched (a boolean operand may not end a range, SR4).
evaluateWhenItem
    : NOT? valueRange                            // [NOT] range-expression: WHEN 1 THRU 10, WHEN NOT "A" THRU "M" IN ALPH
    | NOT? addressIdentifier                     // [NOT] identifier-2 that is an address-identifier
    | NOT? valueOperand                          // [NOT] identifier-2 / literal-2 / arithmetic-expression-2: "A", 1, var
    | {Lookahead.boolExprAhead()}? NOT? booleanExpression  // [NOT] boolean-expression-2: WHEN A B-AND C (§2023:14.9.13.4 GR4a.6)
    | NOT? booleanLiteral                        // TRUE / FALSE: a NOT here is refused by name (COBOL3710)
    | condition                                  // condition-2 (EVALUATE TRUE / complex WHEN), owning its leading NOT
    | partialExpression                          // WHEN > 5, WHEN NOT NUMERIC, WHEN > 5 AND < 10 (§2023:14.9.13.3 SR5), owning its NOT
    | NOT? ANY                                   // ANY: a NOT here is refused by name (COBOL3710)
    ;

// ==========================================
// GO TO (§2023:14.9.17)
// ==========================================

// One alternative per printed general FORMAT, never their union. §2023:14.9.17.2 prints exactly
// two formats, rendered from the canonical PDF page 660 / printed folio 630 at 190 dpi because a general-format
// diagram is load-bearing:
//     Format 1 (unconditional):  GO TO procedure-name-1
//     Format 2 (depending):      GO TO { procedure-name-1 } … DEPENDING ON identifier-1
// Only GO and DEPENDING are underlined, so TO and ON are optional words (§2023:5.2.3) and GO is required (§2023:5.2.2);
// procedure-name-1 is unbracketed in Format 1 (so exactly one, §2023:5.2.6.2) and carries the ellipsis in Format 2
// (so one or more, §2023:5.2.7). A single union of the two, `GO TO? procedureName? (procedureName)* (DEPENDING ON?
// dataReference)?`, would also accept every shape the two formats do not print (`GO TO A B.`, `GO TO DEPENDING ON X.`),
// and §2023:4.2.2 owes a compile-time indication for source no format admits, so the narrowing belongs here, in the
// parser, not in a pair of bind-time ifs.
// Arm order is deliberate: ANTLR takes the first matching alternative, and Format 2 is a proper superset of
// Format 1's prefix.
// identifier-1 is an IDENTIFIER, so it is the one sendingIdentifier. A function-identifier references
// a temporary elementary data item (§2023:8.4.3.2.4 GR1), so §2023:14.9.17.3 SR1's "numeric elementary data item that is an
// integer" is met by an integer function and refused for a numeric one (§2023:8.4.3.2.3 SR11), at bind, by the one
// operand-class screen (OperandPositions.GoToDependingSelector).
goToStatement
    : GO TO? refProcedureName1=procedureName+ DEPENDING ON?                 // §2023:14.9.17.2 Format 2 (depending)
      sendingIdentifier
    | GO TO? refProcedureName2=procedureName                                // §2023:14.9.17.2 Format 1 (unconditional)
    | GO TO?                                              // ANSI X3.23-1985 target-less GO TO, no ISO 2023
                                                          // format prints it; deleted by ISO 2002 and gated by
                                                          // name (BareGotoRemoved2002) rather than left to a
                                                          // no-viable-alternative parse error, because the
                                                          // four-compilers rule wants the EDITION named.
    ;

// ==========================================
// SEARCH (§2023:14.9.37, Linear Search)
// ==========================================

// `[ AT END imperative-statement-1 ]` - and nothing else, in both SEARCH formats (PDF page 750): the
// one AT END phrase is `conditionalPhrases`, and ConditionalPhraseAssociation's table gives SEARCH the AT END phrase
// alone, so a NOT AT END never associates with a SEARCH (§2023:14.5.3.3) and arrives as a syntax error that
// CobolErrorStrategy re-codes by name (COBOL2269, the one statement-format-shape code). AT is printed without an
// underline in every AT END phrase (§2023:5.2.3 optional word), so `SEARCH … END …` is conforming ISO.
searchStatement
    : SEARCH refDataReference1=dataReference (VARYING receivingIdentifier)?
      conditionalPhrases
      searchWhenClause+
      END_SEARCH?
    ;

// `{ WHEN condition-1 { imperative-statement-2 | NEXT SENTENCE } } …` (rendered from PDF page 750 / printed
// folio 720): the body is a brace alternation ⇒ exactly one shall be specified (§2023:5.2.6.3). NEXT SENTENCE is a
// `statement` to the grammar, so `statementBlock` spells both alternatives, and the binder's one arm reader
// (`StatementBinder.BindArm`) is what admits it, and only as the whole arm.
searchWhenClause
    : WHEN condition statementBlock
    ;

// ==========================================
// SEARCH ALL (§2023:14.9.37, Binary Search)
// ==========================================

// FORMAT 2 prints one when phrase and no key phrase (rendered from PDF page 750 / printed folio
// 720). The ellipsis sits on the `[ AND … ]` bracket, not on the WHEN brace (§2023:5.2.7 scopes an ellipsis to the
// delimited portion immediately to its left), so the WHEN phrase occurs exactly once and its AND phrase repeats:
// a repeated WHEN clause would admit N WHENs and, nested in an enclosing WHEN-bearing
// statement, would capture the enclosing statement's next WHEN as its own. And there is no `KEY IS` phrase in any
// edition's SEARCH format: the key lives in the OCCURS clause (§2023:14.9.37.3 SR7). Both shapes arrive as
// syntax errors that CobolErrorStrategy re-codes as COBOL2269.
searchAllStatement
    : SEARCH ALL refDataReference1=dataReference
      conditionalPhrases
      searchAllWhenClause
      END_SEARCH?
    ;

// Format 2's trailing `{ imperative-statement-2 | NEXT SENTENCE }` is a brace alternation ⇒ required
// (§2023:5.2.6.3). `condition` is the general rule on the standing superset posture: the Format-2
// operand shape (data-name-1 IS EQUAL TO … / condition-name-1, AND-joined) is decomposed and screened once by
// SearchAllFormat2Rules, which names the rule a violation breaks.
searchAllWhenClause
    : WHEN condition statementBlock
    ;

// ==========================================
// ALTER (§2023:14.9.2)
// ==========================================

alterStatement
    : ALTER alterEntry+
    ;

alterEntry
    : refProcedureName1=procedureName TO (PROCEED TO)? refProcedureName2=procedureName
    ;

// ==========================================
// USE (§2023:14.9.49, declaratives)
// ==========================================

// The optional words of a format are a property of the format, not of what the witness corpus happens to
// spell. §2023:14.9.49.2 was measured off the PDF's vector rectangles (`figure_extract.py 804`, confirmed on the
// 600 dpi render of PDF page 804 / printed folio 774): in
// Format 1 `USE`, `GLOBAL`, `EXCEPTION`, `ERROR`, `INPUT`, `OUTPUT`, `I-O` and `EXTEND` are underlined while
// `AFTER`, `STANDARD`, `PROCEDURE` and `ON` are not; in Formats 3 and 4 only `USE` and the bracketed keywords
// are underlined, and `AFTER` is not. §2023:5.2.3 and §2023:8.3.2.4.3 make every non-underlined uppercase word an
// OPTIONAL word "specified at the user's option with no effect on the semantics of the format", so all five
// are omittable.
//
// FORMAT order is load-bearing, because AFTER is optional. `useOnTarget`'s `fileName+` arm
// accepts any cobolWord, and CONDITION / EC / OBJECT / EO are context-sensitive words (§2023:8.10 lists them and
// makes such a word "reserved in the specified language construct or context … otherwise it is treated as a
// user-defined word", which is exactly what `cobolWord` admits) so `USE EXCEPTION CONDITION EC-ALL` can be
// read as Format 1 over two file-names. The
// specific formats are therefore listed FIRST and ANTLR's first-match-wins prediction settles it; Format 1
// still claims `USE EXCEPTION F1` unambiguously, because Formats 3 and 4 demand CONDITION/EC/OBJECT/EO right
// after EXCEPTION and Format 3 demands at least one entry after them.
useStatement
    // Format 2: USE [GLOBAL] BEFORE REPORTING identifier-1, identifier-1 references a REPORT GROUP (SR9), so
    // the operand is the shared `reportGroupReference` (§2023:8.4.2.2.2 Format 1's `data-name-1
    // [ IN/OF report-name-1 ]`), not `procedureName`. The two spell the same tokens, but naming the rule after
    // the thing it references is what lets one funnel (ReportGroupResolution) bind this operand and GENERATE's,
    // the qualified spelling and the ambiguity rule are then the same code.
    // §1985:VII.4.6.2 underlines AFTER and PROCEDURE in Format 1; the version pass refuses each omission at --std 85
    // (use-without-after-2002, use-without-procedure-2002):
    // audit:required-word AFTER PROCEDURE decided-by ControlFlowConstructGate.CheckUseStatement at 1985
    : USE GLOBAL? BEFORE REPORTING refReportGroupReference1=reportGroupReference
    // Format 3 (exception-name, EC model 2002+, binder-gated): USE [AFTER] {EXCEPTION CONDITION | EC}
    // {exception-name-1 | exception-name-2 {FILE file-name-2}…}… (ISO §2023:14.9.49.2; SR12: EC ≡ EXCEPTION
    // CONDITION). Exception-names are cobolWords: an open set (EC-USER-*, §2023:14.6.13.1.1 / §2023:7.3.25.3 SR2), so
    // name validation (and SR13/SR14) is the binder's, never a token enumeration. (§2023:7.3.25.3 is the TURN
    // compiler directive's syntax rules, which is where the EC-USER-* name shape is fixed.)
    // GLOBAL? is the superset: §2023:14.9.49.2 prints GLOBAL in Formats 1 and 2 only, and a GLOBAL written before the
    // exception-name format is refused by the binder for what it is (UseStatementBinder.DeclBindUse, COBOL2269). Without it
    // here, Format 1 would take the statement and read CONDITION as a file-name.
    | USE GLOBAL? AFTER? (EXCEPTION CONDITION | EC) nnExceptionSelectionOperand1=exceptionSelectionOperand+
    // Format 4 (ISO §2023:14.9.49.2: USE [AFTER] {EXCEPTION OBJECT | EO} {class-name | interface-name}, one
    // operand; SR15: EO ≡ EXCEPTION OBJECT): the exception-OBJECT declarative selector (GR14, class-or-
    // subclass / IMPLEMENTS match; GR3: F4 replaces the F1/F3 tiers for object raises).
    | USE GLOBAL? AFTER? (EXCEPTION OBJECT | EO) refCobolWord1=cobolWord   // GLOBAL?: the superset, as Format 3
    // Format 1: USE [GLOBAL] [AFTER] [STANDARD] {EXCEPTION | ERROR} [PROCEDURE] [ON] {file-name+ | INPUT | OUTPUT | I-O | EXTEND}
    | USE GLOBAL? AFTER? STANDARD? (EXCEPTION | ERROR) PROCEDURE? ON? refUseOnTarget1=useOnTarget
    // X3.23-1985 debug-module format (obsolete '85 element deleted by ISO 2002, the whole facility,
    // DEBUG-* registers included, is absent from the 2023 text): USE FOR DEBUGGING ON {cd-name-1 |
    // [ALL REFERENCES OF] identifier-1 | file-name-1 | procedure-name-1 | ALL PROCEDURES}… .
    // At 85 the section is compiled as if comment lines when WITH DEBUGGING MODE is absent, and compiled
    // when it is present, running under the object-time switch (RunUnit.DebugMode: on by default,
    // turned by WISEOWL_COBOL_DEBUG); the
    // version pass flags it COBOL0902 ≥2002 (`use-for-debugging-removed-2002`).
    // The printed format (§1985:XV.3.2.2, page XV-5) underlines only USE and DEBUGGING: FOR and ON are
    // optional words, so `USE DEBUGGING ALL PROCEDURES` is the same statement.
    | USE FOR? DEBUGGING ON? useDebugTarget+
    ;

// One '85 debug-operand: ALL PROCEDURES / [ALL REFERENCES OF] identifier / a bare name (file-name,
// procedure-name, cd-name, or unqualified identifier, the binder never distinguishes: the whole
// section is inert). dataReference covers the OF/IN-qualified identifier forms (DB201A writes
// `ABC1 OF AB2 OF A1`). The ALL-led alternatives precede the bare form (first-alternative-wins).
// In `[ALL REFERENCES OF] identifier-1` only ALL is a keyword: REFERENCES and OF are optional words,
// so `ALL W-A`, `ALL OF W-A`, `ALL REFERENCES W-A` and `ALL REFERENCES OF W-A` are one operand. ISO
// 2023 prints no debug format, so the rule for implementor-defined behavior falls to GnuCOBOL, whose
// `-std=cobol85` accepts all four; CCVS DB201A writes `ALL ID-2` and `ALL AB2 OF A2` (
// docs/conformance D-DEBUG-USE). ALL alone marks the arm: the binder reads `ALL()`, never
// `REFERENCES()`. REFERENCES is a context word (a cobolWord at 2023), and the greedy `REFERENCES?`
// takes it as the optional word whenever an identifier follows.
useDebugTarget
    : ALL PROCEDURES
    | ALL REFERENCES? OF? refDataReference1=dataReference
    | refDataReference2=dataReference
    ;

// USE Format 1's operand: { file-name-1 }… | INPUT | OUTPUT | I-O | EXTEND. The mode arm is the shared `openMode`
// (CobolIO.g4); the file-name list is ungated, because a period, never a statement, follows it.
useOnTarget
    : openMode                               // all files opened (or being opened) in that mode
    | refFileName1=fileName+                 // specific file name(s)
    ;

// ==========================================
// The EXCEPTION-SELECTION operands (USE Formats 1 and 3, PERFORM Format 3 WHEN)
// ==========================================
// §2023:14.9.28.4 GR17: "The rules for determining a match are specified in General rules 3a to 3g of the USE
// statement." A PERFORM Format-3 WHEN operand is a USE operand, so each operand shape is written once and both
// statements reference it: the exception-name operand
// below, and the open mode INPUT | OUTPUT | I-O | EXTEND, which is the OPEN statement's own `openMode` (CobolIO.g4),
// because the GR3b tier selects the files open in the mode an OPEN statement writes. Only the lists stay per statement:
// a WHEN list's continuation is gated by whenOperandAhead() because imperative-statement-2 follows it.

// exception-name-1 | exception-name-2 { FILE file-name-2 }… (§2023:14.9.49.2 Format 3; §2023:14.9.28.2 Format 3).
// The exception-name set is open (EC-USER-*, §2023:14.6.13.1.1), so the name is a cobolWord and its validation the
// binder's (ExceptionSelectionOperands.Resolve). Each file carries its own FILE word; the inner FILE loop is
// self-bounding (FILE is no cobolWord and leads no statement). §2023:14.9.49.3 SR13 / §2023:14.9.28.3 SR16 require an
// EC-I-O name when FILE is given.
exceptionSelectionOperand
    : nnCobolWord1=cobolWord (FILE refFileName1=fileName)*
    ;

// ==========================================
// EXIT (§2023:14.9.14)
// ==========================================

exitStatement
    // EXIT PROGRAM [RAISING …] (ISO §2023:14.9.14 Format 2, the RAISING tail re-raises in the activator; archaic-
    // flagged in 2023, parsed at every edition and binder-gated). The METHOD/FUNCTION forms share the tail
    // syntactically (Formats 3/4).
    // EXIT_PERFORM is the PERFORM that follows an EXIT (ExitPerformRewriter): no statement begins with it, so no decision
    // carries the EXIT of format 1 and an inline PERFORM beside the EXIT PERFORM of format 3.
    // EXIT PROGRAM RETURNING / GIVING value is a nonstandard extension (§2023:4.2.10; ExtensionIds.ExitProgramReturning), GOBACK's phrase.
    : EXIT ( PROGRAM ((RETURNING | GIVING) sendingOperand)? raisingPhrase? | EXIT_PERFORM CYCLE? | SECTION | PARAGRAPH | methodKeyword raisingPhrase? | FUNCTION raisingPhrase? )?
    ;

// ==========================================
// STOP (§2023:14.9.42)
// ==========================================

// Literal-1 may be written as a word. A symbolic-character is a figurative constant (§1985:IV.4.2.2.2.3
// GR7), and "a figurative constant may be used whenever 'literal' appears in a format" (GRL2.3); §1985:VI.6.24.3 SR1 bars
// only the figurative constants that begin with ALL. The literal rule spells a word only as a concatenation operand,
// so without the word arm `STOP STAR.` is a parse error expecting '&'. The word arm is the superset: the binder decides what the word names
// (ControlFlowBinder.BindStop) and the edition gate removes the statement from 2002 as it does the literal form.
stopStatement
    : STOP RUN (statusPhrase | exitValuePhrase)?   // status phrase introduction-gated after binding (VersionConformancePass → Check(StopRunStatus2002))
    | STOP literal                     // STOP literal (Format 2, obsolete)
    | STOP refCobolWord1=cobolWord                   // STOP literal-1 written as a symbolic-character (Format 2, obsolete)
    ;

// The shared run-unit-termination status phrase (ISO §2023:14.9.42.2 STOP / §2023:14.9.18.2 GOBACK). One rule referenced
// by both stopStatement and gobackStatement, Annex item 32: "GOBACK … now allows the same status phrase as
// the STOP statement". STOP-status is a 2002 introduction; GOBACK-status is 2023.
// [WITH] {ERROR|NORMAL} [STATUS] [id|lit]: WITH is an optional word (§2023:5.2.3, not underlined); exactly one of the
// underlined keywords ERROR/NORMAL is required (§2023:14.9.42.2/§2023:14.9.18.2 brace group); the operand is bracketed
// (optional).
// `STATUS` is an optional word too, before an operand as well: `GOBACK WITH ERROR 5.` and `STOP RUN WITH ERROR 5.`
// are both legal. In the printed figure (PDF page 661 / printed folio 631, the GOBACK
// status-phrase), only `ERROR` and `NORMAL` are underlined, and `WITH` and `STATUS` are not; the STOP figure
// at §2023:14.9.42.2 carries the identical underlining, which is why one rule is right for both verbs.
// The operand is `identifier-1 | literal-1` and the statement only reads it ("literal-1 or the contents of the data item
// referenced by identifier-1 are passed to the operating system", §2023:14.9.42.4 GR5): the one sendingOperand, whose class
// TerminationStatusBinder asks (§2023:14.9.42.3 SR2). A paragraph-name after a forgotten period stands where the operand, and the
// exit value of STOP RUN below, would: CobolPrediction leaves it out of both (ProcedureNameReadings.HeaderWithoutItsPeriodHere).
statusPhrase
    : WITH? (ERROR | NORMAL) STATUS? sendingOperand?
    ;

// The exit value of STOP RUN with no status phrase: `STOP RUN 4`, `STOP RUN RETURNING WS-RC`, `STOP RUN GIVING 8`
// (Micro Focus, GnuCOBOL; ACUCOBOL's bare form). A nonstandard extension (§2023:4.2.10; ExtensionIds.StopRunValue): the
// value is the run unit's exit status, as the GOBACK RETURNING extension's is (TerminationStatusBinder.ReturningAsStatus).
exitValuePhrase
    : (RETURNING | GIVING)? sendingOperand
    ;

// ==========================================
// CONTINUE (§2023:14.9.9) / NEXT SENTENCE (a phrase of the IF statement, §2023:14.9.19)
// ==========================================

// CONTINUE [AFTER arithmetic-expression-1 SECONDS] (ISO §2023:14.9.9). Plain CONTINUE is a 1985-continuous no-op;
// the AFTER … SECONDS timed-pause phrase is a COBOL-2023 addition (introduction-gated on the phrase, not the verb).
continueStatement
    : CONTINUE (AFTER arithmeticExpression SECONDS)?
    ;

nextSentenceStatement
    : NEXT SENTENCE
    ;
