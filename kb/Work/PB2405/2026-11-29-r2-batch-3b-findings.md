## R2 batch 3b (pin 9e65164eb3a9): 1 finding on this note

### `data-binding-1--architecture--f1#2` (finding, extract, votes upheld/upheld/upheld)

**Finding:** AlgebraicRanges is three types in one: PIC extremes, the counter-register description registry, and decimal-text arithmetic

**Rule:** single responsibility per type and names that state the responsibility (DESIGN-architecture-review §5.1, DESIGN-architecture-review §5.3, DESIGN-architecture-review §8.2 rule 5)

**Scenario:** The static class named for algebraic ranges also owns DescribeCounter and seven CounterRegister* / IsCounterRegister accessors, which answer what LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER ARE (digits, byte length, usage, description) for 10 files: IntrinsicArgumentRules x2, IntrinsicResultType, RelationComparability, StringUnstringBinder, CommunicationBinder, IntrinsicBinder, and the emitters OperandText, ConditionRenderer, IntrinsicRenderer. A new register (or a change to a register description) is found by searching a class named for range arithmetic; the third job, Admits/CompareMagnitude/ParseMagnitude, is exact comparison of decimal TEXT that SetBinder and ConditionRenderer re-parse. PB2405 moves the whole class to compiler.bound as one unit, so the mixture becomes the compiler.bound surface the backends read.

**Target:** extract CounterRegisters (the register description, takes BoundExpr, compiler.bound) from AlgebraicRanges; AlgebraicRanges keeps Of(PicInfo) and the function-returned-value extremes; the decimal-text compare moves beside AlgebraicRange as its comparison members (or the range carries exact values, not text)

**Finding sites (the pin's):** src/WiseOwl.Cobol.Compiler/Binding/AlgebraicRange.cs:167-300 (OfCounterRegister, IsCounterRegister, CounterRegisterDigits, CounterRegisterByteLength, CounterRegisterIsUsageDisplay, CounterRegisterUsage, CounterRegisterDescription, DescribeCounter, ReportCounter, LinageCounter); src/WiseOwl.Cobol.Compiler/Binding/AlgebraicRange.cs:288-368 (Admits, CompareMagnitude, ParseMagnitude)

The finding is about this note's own target: PB2405 sends AlgebraicRanges to compiler.model whole, and the finding says it is three types in one (PIC extremes, the counter-register description registry, and decimal-text arithmetic), so the move as written carries a registry that takes a BoundExpr into the model layer. It is recorded here and not filed apart: it has no target outside the move PB2405 plans. Of the 9 members the findings name, 9 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
