## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `lexer-grammar-2--performance--f1#1` (finding, unify, votes upheld/upheld/upheld)

**Finding:** Lookahead predicates scan with TokenStream.LA(i), which is O(i) on CommonTokenStream, so each scan is quadratic in its window

**Rule:** DESIGN-architecture-review §5.4 and DESIGN-architecture-review §4 item 5 (passes over a collection at a stated size); dimensions.md 3 (complexity at a stated input size)

**Scenario:** boolExprAhead (CobolParserCoreBase.cs:1498-1566) calls TokenStream.LA(i) for i=1..96 and boolArgAhead (1728-1771) for i=1..512, plus LA(i+1) for prefix B-NOT. CommonTokenStream.LT(k) walks k on-channel tokens from the current position (NextTokenOnChannel per step), so a scan that runs to its window end costs 96*97/2 = 4,656 and 512*513/2 = 131,328 token hops, against 96 and 512 for one forward pass. The predicates are the left-edge gate of primaryCondition (CobolExpressions.g4:348), functionArgument (721), compileTimeOperand (755), cceRelationOrBoolean (787), argument (864) and invokeArgument (CobolOO.g4:237,248), so they run once per condition or argument decision. A typical condition (6-12 tokens to AND/OR/THEN/DOT) costs 21-78 hops instead of 6-12; a long arithmetic condition or one USING argument list running to the cap pays the full figure, per decision, in the SLL pass and again in the LL fallback pass. The cost is a count read from the code, not a timed run: how many decisions per program reach it is not measured on the pin.

**Target:** The planned LookaheadPredicates static type (DESIGN-architecture-review §8.3 row for CobolParserCoreBase) reads tokens by absolute index from one cursor (TokenStream.Get with NextTokenOnChannel, one forward pass) in a single shared window scanner used by boolExprAhead, boolArgAhead, numericLiteralIsLeftOperand and ParenRunOpensOnBoolLiteral, instead of four LA(i) loops

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Parsing/CobolParserCoreBase.cs:1498-1566 (CobolParserCoreBase.boolExprAhead); src/WiseOwl.Cobol.Frontend/Parsing/CobolParserCoreBase.cs:1728-1771 (CobolParserCoreBase.boolArgAhead)

The finding is about this note's own target: the planned LookaheadPredicates type that PB2333 extracts from CobolParserCoreBase reads tokens through TokenStream.LA(i), which is O(i) on CommonTokenStream, so each window scan is quadratic; the finding's target is the one-cursor window scanner inside that extracted type. It is recorded here and not filed apart. Of the 3 members the findings name, 3 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
