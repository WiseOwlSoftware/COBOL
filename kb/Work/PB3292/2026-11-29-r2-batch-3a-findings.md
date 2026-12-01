## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `preprocessor-1--duplication--f2#3` (finding, unify, votes upheld/upheld/refuted/upheld)

**Finding:** Quoted-literal scanning is hand-rolled twice more beside CobolSourceText

**Rule:** DESIGN-architecture-review §5.2: one rule in one place; CobolSourceText.IsQuotationSymbol/ClosingDelimiterAt/LiteralContent are the owner (used by DivisionCursor and DefineParameterValue) and the LiteralScanDriftTests rule covers these files

**Scenario:** CobolWordsDirectiveProcessor.Tokenize/ReadQuoted (348-415) re-implement quote, doubled-quote and closing-delimiter scanning with literal quote characters, and ConditionalCompilationProcessor.FindRangeWord (1039-1052) skips string literals with its own toggle that tests c is a double or single quote. A change to the literal rule (a doubled quotation symbol, a prefix, a continuation) reaches DivisionCursor.NamesAWordRead and DefineParameterValue through the shared funcs but not these two, so a THRU inside a literal or a closing-delimiter defect is judged one way by the COBOL-WORDS stage and another by the cursor reading the same directive operand.

**Target:** Tokenize and FindRangeWord read literals through CobolSourceText.LiteralContent/ClosingDelimiterAt; ReadQuoted keeps only the defect wording

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/CobolWordsDirectiveProcessor.cs:348-415 (Tokenize, ReadQuoted); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:1039-1052 (FindRangeWord)

The finding is the same mechanism as this note: quoted-literal scanning hand-rolled beside CobolSourceText, the owner PB2621 made of what a literal is and where it ends (two more sites than the three this note names). It is recorded here and not filed apart. Of the 3 members the findings name, 3 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
