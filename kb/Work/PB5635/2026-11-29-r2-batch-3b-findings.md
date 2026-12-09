## R2 batch 3b (pin 9e65164eb3a9): 1 finding on this note

### `parser-tree-1--duplication--f1#6` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The fixed-point literal digit-capacity count is recomputed in the compile-time evaluator instead of asking NumericLiteral.WrittenDigits

**Rule:** one rule in one place; NumericLiteral.WrittenDigits is documented as the one count of digit capacity

**Scenario:** CompileTimeExpressionEvaluator.WithinLiteralCapacity counts canonicalText.Count(char.IsAsciiDigit), the body of NumericLiteral.WrittenDigits, and states the limit message itself; the same Normalize + ReportSeparator + IsFloatingPointForm + WithinLiteralCapacity sequence is also written twice inside the evaluator (the sole-literal branch of EvaluateArithmeticOperand and ParseLiteral). A change to how capacity is counted (PB5529 moved it to LiteralScreen) misses this copy.

**Target:** WithinLiteralCapacity asks NumericLiteral.WrittenDigits and EditionInfo.DigitCapacityExcess, and one private helper (normalize, report separator, classify, check capacity) serves both literal sites.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:146-153 (CompileTimeExpressionEvaluator.WithinLiteralCapacity); src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:113-126 (CompileTimeExpressionEvaluator.EvaluateArithmeticOperand); src/WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs:262-275 (CompileTimeExpressionEvaluator.ParseLiteral)

The finding is the same mechanism as this note: the fixed-point literal digit-capacity count is recomputed in CompileTimeExpressionEvaluator.WithinLiteralCapacity instead of asking NumericLiteral.WrittenDigits and EditionInfo.DigitCapacityExcess. It is recorded here and not filed apart. Of the 2 members the findings name, 1 are declared in the files the sites name on the tree after the pin; not found there: WiseOwl.Cobol.Common.NumericLiteral.WrittenDigits. The sites are the pin's.
