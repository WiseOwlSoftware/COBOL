## COMPUTE formats: one edition-aware reading for the selector and the binder; at 85 a boolean operator beside a size-error phrase is refused as 1985's (PB6868)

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
