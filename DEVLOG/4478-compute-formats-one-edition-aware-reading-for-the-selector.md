## Entry 4478 — 2026-12-07 04:14 PST — COMPUTE formats: one edition-aware reading for the selector and the binder; at 85 a boolean operator beside a size-error phrase is refused as 1985's (PB6868)

Four follow-ups of the PB6858 review.

1. `ArithmeticBinder.BindComputeBoolean` rebuilt the edition rule from `PrintsBooleanFormat` and `SoleNonNumericLiteral`
   beside its own ZERO test. It now makes one call, `ComputeFormats.SoleFormat1Literal(boolExpr, edition)` (non-null edition; the
   null-edition meaning is deleted), and the duplicate branch is gone. The selector asks `ComputeFormats.IsFormat1`, built on it.
2. `ConditionalPhrases.MayAssociate` had `edition: null` and `anyEditionConstruct` both meaning "the superset". The edition is
   now always the edition in force (it also feeds the selectors' `AlsoPrinted`); `anyEditionConstruct` is the one documented,
   required parameter for the superset. `UnownedPhraseMessage` takes the edition from `CobolErrorStrategy`.
3. Tests at 2002 and 2014 pin the Format 2 boundary: `COMPUTE A = "5" ON SIZE ERROR` is COBOL2269 there, COBOL0844 at 85.
4. Re-probe: at 85, `COMPUTE A = X B-AND "1" ON SIZE ERROR DISPLAY "SE".` gave only COBOL2269 ("specifies a boolean-expression").
   Cause: the BooleanCompute selector read any boolean expression as Format 2 at every edition. Below 2002 there is no
   Format 2, so `IsFormat1` is true for every right side there, the phrase associates, and the program reaches the
   version pass's COBOL0900 as the same COMPUTE without the phrase does. 2002 and 2023 keep COBOL2269 (probed).
   Legal 85 forms (ZERO, ALL ZERO, literal, - B, ROUNDED, both phrases) are pinned to compile clean.

Tests: `Refusal1985CitationTests` filter (with the conditional-phrase and compute drift tests) 40 passed, 0 failed.
5. Finisher (the implementer's own lead): at 85 the boolean-COMPUTE path still bound the statement as Format 2, so beside
   COBOL0900 it emitted COBOL1511 citing §2023:14.9.8 (a non-boolean operand, ON SIZE ERROR, ROUNDED, the receiver). Below
   COBOL-2002 `ArithmeticBinder` no longer binds a boolean COMPUTE at all: a right side with a boolean operator reads the
   operator gate's quiet twin (`BooleanOperatorGate.Refuses`, one table with `Check`) and binds to a no-op, the version
   pass's COBOL0900 per operator construct being the whole answer; a boolean receiver or sole boolean operand is not
   re-routed to Format 2 and is refused by 1985's Format 1 (§1985:VI.6.8.3 SR1, §1985:VI.6.2.1 p2) beside the declaration's
   own COBOL0900 or the function's COBOL1502. `ComputeFormats.SoleNonNumericLiteral` reads through parentheses, so
   `COMPUTE A = ("5")` at 85 is COBOL0844 like `"5"`. 2002, 2014 and 2023 unchanged (a real boolean COMPUTE runs; its
   Format 2 refusals stay).
6. Review R1-1 (round 1, high): the below-2002 throw was reachable. With a boolean FIRST receiver the Format 1 re-route
   skipped a sole literal (its boolean-receiver guard is Format 2's), so `COMPUTE <PIC 1> = "5"` (and `= ZERO`, `= B"1"`)
   at 85 crashed with exit 70. Below 2002 the sole literal is now Format 1 whatever the receiver, which draws its own
   §1985:VI.6.8.3 SR1 refusal (COBOL1675). The 85 arm is made total by the grammar: `ComputeFormats.SoleValueOperand`
   reads a right side with no boolean operator through its parentheses to its value operand, so a parenthesized
   arithmetic expression the parse put in the boolean alternative binds as Format 1 too; only an operator the gate
   refuses binds the no-op, and the throw names a booleanFactor alternative the reader does not know.

