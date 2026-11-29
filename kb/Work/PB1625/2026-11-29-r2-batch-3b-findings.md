## R2 batch 3b (pin 9e65164eb3a9): 3 findings on this note

### `parser-tree-1--architecture--f2#4` (finding, unify, votes upheld/upheld/upheld)

**Finding:** BitString is a second copy of the CobolBool kernel, and its stated reason (the Frontend cannot reference the Runtime) is gone

**Rule:** One rule in one place; the compiler folds constants with the code the generated program runs (DESIGN-architecture-review section 8.1 point 2: Frontend.Expressions to Runtime is an allowed edge)

**Scenario:** BitString.Not, Combine, Shift and EqualExtended re-implement CobolBool.Not, And, Or, Xor, Shift* and Equal (Runtime/Values/Text/CobolBool.cs); the doc says the algorithm was copied before the Frontend referenced the Runtime assembly. The edge now exists (15 uses). A fix to a boolean shift or zero-extension rule in the runtime leaves the compile-time fold unchanged, so a DEFINE and the run-time COMPUTE of the same expression can disagree.

**Target:** Keep BitString only as the length-sensitive value type CtValue needs; its Not, Combine, Shift and EqualExtended call CobolBool, as PB1625 already files.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/BitString.cs:42-109 (BitString.Not, Combine, Shift, EqualExtended)

### `parser-tree-1--duplication--f1#5` (finding, unify, votes upheld/upheld/upheld)

**Finding:** BitString is a second implementation of the CobolBool section 8.8.2 kernel (Not, Combine, Shift, relational equality)

**Rule:** one rule in one place (DESIGN-architecture-review §5.2); its stated reason, the Frontend cannot reference the Runtime, no longer holds (CompileTimeArithmetic and CtNumeric in the same folder already use Runtime types CobolDec, CobolRounding, CobolSizeError)

**Scenario:** BitString.Not, Combine (and/xor/or with right-zero-extension), Shift (logical and circular, count reduction) and EqualExtended re-implement CobolBool.Not, And/Or/Xor, Shift and Equal; the shift is a per-position loop of count iterations in the Frontend copy. A fix to rule 8 or 9/10 semantics must be made twice or the directive lane (>>DEFINE B-SHIFT) and the COMPUTE lane disagree.

**Target:** CtValue holds its boolean as the CobolBool string kernel (or BitString wraps CobolBool calls) so one implementation of the fold exists; BitString keeps only the length-sensitive value equality.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/BitString.cs:36-102 (BitString.Not, Combine, Shift, EqualExtended)

### `parser-tree-1--performance--f1#1` (finding, extract, votes upheld/upheld/upheld)

**Finding:** BitString.Shift moves the whole array once per shifted position: O(count x length) where one rotation is O(length)

**Rule:** DESIGN-architecture-review section 5.4 and its section 4 item 5 (complexity at a stated input size); dimensions.md 3

**Scenario:** BitString.Shift (BitString.cs:69-93) runs an outer loop of `count` iterations, each an inner O(n) element move. CompileTimeExpressionEvaluator.BooleanShift (lines 459-464) clamps the count to n (non-circular) or c % n (circular), so the cost is up to (n-1)*(n-1) char moves per shift suffix. A boolean literal may hold 8191 positions (CobolLiteral.MaxLiteralPositions), so one B-SHIFT-L 8190 on such an operand is about 67 million char moves, and each chained shift suffix repeats it. Counted from the code at n=8191, not benchmarked. A single span copy with a modular offset gives the same bits in O(n).

**Target:** Compute the shifted string in one pass (rotation by count % n for circular; slice plus zero fill for non-circular), keeping BitString semantics unchanged; a differential test over random bits, counts and the four shift kinds pins it.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/BitString.cs:69-93 (BitString.Shift); src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:459-464 (CompileTimeExpressionEvaluator.BooleanShift)

All three findings are about the compile-time boolean kernel BitString, which this note replaces with the runtime CobolBool kernel now the Frontend can reference it: the first two say the stated reason for the second copy is gone, the third that BitString.Shift moves the whole array once per shifted position (O(count x length) where one rotation is O(length)). The third is a defect of the second copy that disappears with its deletion, and its differential-test target (random bits, counts and the four shift kinds) is the witness this note's wave can reuse. They are recorded here and not filed apart. Of the 7 members the findings name, 7 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
