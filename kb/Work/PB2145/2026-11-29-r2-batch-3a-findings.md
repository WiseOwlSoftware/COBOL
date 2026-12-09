## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `lexer-grammar-2--duplication--f2#2` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The call/invoke/function operand alternation is written four times

**Rule:** DESIGN-architecture-review §5.2 / dimensions.md 4: one rule in one place; DESIGN-architecture-review §8.4 names PB2145 for this

**Scenario:** The ordered alternation addressIdentifier | {boolExprAhead()}? booleanExpression | {!numericLiteralIsLeftOperand()}? literal | arithmeticExpression, whose order and predicates were measured (PB46, PB1135), is spelled in callArgument, callByContent, invokeArgument (bare and BY CONTENT arms) and argument. The comments cite each other as the twin; a fix to the guard (as PB1135 needed) must be applied to every copy or the CALL, INVOKE and inline-invocation forms parse the same text differently.

**Target:** One shared operand rule (sendingArgumentOperand) referenced by callArgument, callByContent, invokeArgument and argument, with BY VALUE and BY REFERENCE bodies shared the same way; the regroup the design already plans.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1489-1497 (callArgument), 1534 (callByValue), 1552-1554 (callByContent); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolOO.g4:223-250 (invokeArgument); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:861-867 (argument)

The finding is the same mechanism as this note and counts one more place: the call, invoke and function operand alternation written four times (callArgument, callByContent, invokeArgument, argument), where this note names the invokeArgument bodies against callByReference, callByValue and callByContent. It is recorded here and not filed apart. Of the 5 members the findings name, 5 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
