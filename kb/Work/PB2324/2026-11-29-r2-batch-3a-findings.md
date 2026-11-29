## R2 batch 3a (pin 9e65164eb3a9): 3 findings on this note

### `preprocessor-1--architecture--f1#1` (finding, extract, votes upheld/upheld/upheld)

**Finding:** CopyProcessor hosts the REPLACE statement (ISO/IEC 1989:2023 7.2.4) and the shared statement-operand parser, which no DESIGN-architecture-review §8.3 target names

**Rule:** single responsibility per type, names say the responsibility (DESIGN-architecture-review §5.1, DESIGN-architecture-review §5.3, DESIGN-architecture-review §8.2 rule 5); the DESIGN-architecture-review §8.3 CopyProcessor row names only CopyTextLocator and ReplacingMatcher and keeps the nesting driver

**Scenario:** About 700 of CopyProcessor 1873 lines are not COPY: the REPLACE statement of ISO/IEC 1989:2023 7.2.4 (ApplyReplaceStatements, ReplaceStates for the GR4-GR7 active and inactive queue, SeparatelyCompiledProgramEnds, FollowsSeparatorPeriod, ReplaceLineMap) and the statement-operand parser both statements share (StatementCursor, OperandScreen, ParseReplacingOperands, ReadOperand, FindStatementKeyword, OpenStatementAt). They are static and read no CopyProcessor instance state, and ConditionalCompilationProcessor.Manipulate reaches into them (CopyProcessor.ApplyReplaceStatements at ConditionalCompilationProcessor.cs:106, ReplaceLineMap :112, OpenStatementAt :330, :339, :369). After the planned CopyTextLocator and ReplacingMatcher extraction the type still holds the REPLACE state machine and the operand parser, so a REPLACE rule change (ALSO/LAST queue, scope end) edits the type that also owns COPY nesting, listing trace and library probing, and the type stays far over the 800-line god-class line.

**Target:** Add to the DESIGN-architecture-review §8.3 CopyProcessor row three more targets: ReplaceStatementProcessor (ApplyReplaceStatements, ReplaceStates, ReplaceLineMap, scope ends), StatementWordScanner (FindStatementKeyword, OpenStatementAt: the one answer to is a COPY or REPLACE statement open here) and ReplacingOperandParser (StatementCursor, OperandScreen, ParseReplacingOperands, ReadOperand) used by both ReplaceStatementProcessor and the COPY driver; ConditionalCompilationProcessor then calls the new types, not CopyProcessor statics.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:123-380 (ApplyReplaceStatements, ReplaceStates, ReplaceLineMap); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:1274-1297 (OpenStatementAt); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:1313-1760 (StatementCursor, OperandScreen, ParseReplacingOperands, ReadOperand); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:106-112 (Manipulate)

### `preprocessor-1--architecture--f2#2` (finding, extract, votes upheld/upheld/upheld)

**Finding:** The REPLACE statement (ISO/IEC 1989:2023 7.2.4) is a second statement processor hidden in CopyProcessor, and DESIGN-architecture-review §8.3's CopyProcessor row does not name it

**Rule:** single responsibility per type; a god class's concerns are each named by DESIGN-architecture-review §8.3 (DESIGN-architecture-review §5.1, DESIGN-architecture-review §8.3)

**Scenario:** CopyProcessor is the COPY statement engine (instance state: search paths, inclusions, copy names, trace). Inside it sits a whole second statement: ApplyReplaceStatements (CopyProcessor.cs:123-246) scans for REPLACE, parses its operands through StatementCursor, runs the ReplaceStates active/inactive queue (:248, ISO/IEC 1989:2023 7.2.4.4 GR6-GR7), computes the separately-compiled-program scope ends (:320) and writes the output, plus ReplaceLineMap (:357), which calls ApplyReplaceStatements a second time over the same text only to learn the line map. Its only product caller is ConditionalCompilationProcessor.Manipulate (:106, :112), a static call reaching into another stage's class; it uses none of the COPY state. DESIGN-architecture-review §8.3 splits CopyProcessor into CopyTextLocator and ReplacingMatcher and says CopyProcessor keeps the nesting driver, so the REPLACE statement is named by neither new type: it stays in the driver. A change to REPLACE scope (PB5277's edition ends) edits and re-reviews the class that also owns COPY resolution.

**Target:** a ReplaceStatementProcessor (own file, own type) owning REPLACE scanning, ReplaceStates, scope ends and one result that returns the text and its line map from a single application (so ReplaceLineMap's second run disappears); it uses ReplacingMatcher (DESIGN-architecture-review §8.3) for the operand matching it shares with COPY ... REPLACING; ConditionalCompilationProcessor's step 3 calls it. DESIGN-architecture-review §8.3's CopyProcessor row is amended to name the REPLACE statement as the third extracted concern.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:123-246 (CopyProcessor.ApplyReplaceStatements); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:248-306 (ReplaceStates); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:320-342 (SeparatelyCompiledProgramEnds); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:357-375 (ReplaceLineMap); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:100-125 (Manipulate)

### `preprocessor-1--duplication--f2#5` (finding, extract, votes upheld/upheld/upheld)

**Finding:** The extent of a COPY or REPLACE statement (keyword, pseudo-text toggle, separator period) is walked three times

**Rule:** DESIGN-architecture-review §5.2: one rule written in several places

**Scenario:** CopyProcessor.OpenStatementAt (1274-1291) is documented as the one answer to where a COPY/REPLACE statement is open, but DivisionCursor.Feed (200-231) keeps its own _inStatement/_inPseudoText/separator-period state machine over the same TextWordScanner words, and ApplyReplaceStatements/StatementCursor parse the same statement a third time. A change to what ends a statement (for example a period inside a literal operand, or a new operand form) is made in each; the cursor, which decides the division a COPY stands in, would then read a different statement end than the expander that splices it.

**Target:** one StatementExtent scanner returning keyword, start, end and in-pseudo-text, used by OpenStatementAt, DivisionCursor and the REPLACE walk; this is the seam the DESIGN-architecture-review §8.3 ReplacingMatcher extract should take

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:1274-1291 (OpenStatementAt); src/WiseOwl.Cobol.Frontend/Preprocessor/DivisionCursor.cs:200-250 (Feed); src/WiseOwl.Cobol.Frontend/Preprocessor/CopyProcessor.cs:123-242 (ApplyReplaceStatements)

All three findings are about this note's own target: PB2324 splits CopyProcessor into three types, and the REPLACE statement with the shared statement-operand parser, and the three walks of a COPY or REPLACE statement's extent (keyword, pseudo-text toggle, separator period), have no target type in the DESIGN-architecture-review section 8.3 row. The third gives the seam the ReplacingMatcher extract should take. They are recorded here and not filed apart. Of the 14 members the findings name, 14 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
