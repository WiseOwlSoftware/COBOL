## R2 batch 3a (pin 9e65164eb3a9): 6 findings on this note

### `lexer-grammar-1--architecture--f1#1` (finding, extract, votes upheld/upheld/upheld)

**Finding:** The identifier-format rules (data reference, subscripts, reference modification, receiving and sending operands, address identifiers, object references) are defined in the core grammar inside the PROCEDURE DIVISION section, but every one of the ten imported fragments uses them; the section 8.4 target leaves them in CobolProcedure

**Rule:** DESIGN-architecture-review 8.4: a grammar rule lives in the fragment of the clause or statement whose general format defines it; 8.1 and 5.3: the dependency runs from the specific to the general, one mechanism in one place. These rules are defined by ISO 2023 8.4.3 (identifiers), not by clause 14.

**Scenario:** dataReference is written in CobolParserCore.g4:767 and referenced 66 times across all ten imported fragments (CobolData, CobolExpressions, CobolIO, CobolOO, CobolReportWriter, CobolScreen, CobolSpecialNames, CobolControlFlow, CobolCommunication, CobolDeclined); receivingIdentifier (18 uses, five fragments), sendingOperand (13, three), addressIdentifier (9, three). After the PB2410 regroup, CobolProcedure would define them, so the DATA and EXPRESSIONS fragments (lower layers: an entry clause, an expression) import a PROCEDURE DIVISION fragment, and CobolProcedure itself stays a 116-rule, about 1500-line fragment (the core today minus identification and environment) that mixes clause 14 verbs with about 430 lines (lines 763-873, 1246-1281, 1834-2043) of clause 8.4.3 identifier rules. A reader looking for a subscript or an object-view rule goes to the procedure fragment; the spec-grammar-conformance clause-to-fragment address space does not equal the file layout for clause 8.4.3.

**Target:** Add one fragment, CobolIdentifiers (ISO 2023 8.4.3 identifier formats and the operand-role rules built on them: dataReference and its suffix, qualification, propertyObject, subscriptPart/List/Item, refModPart/Spec, receivingIdentifier, setReceivingIdentifier, nonReceivableIdentifier, selfAndSuper, objectReference/Atom/Term, objectView/Phrase, addressIdentifier and the three address-identifier rules, sendingOperand), placed in the import list before the verb fragments; CobolProcedure then holds only clause 14. Extend PB2410 and 8.4 with the fourth new fragment; the arithmetic, CALL and SET verb groups follow the same rule if CobolProcedure is later split.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:767-873 (dataReference through refModSpec); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1261-1281 (sendingOperand); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1834-2043 (addressIdentifier through selfAndSuper)

### `lexer-grammar-1--architecture--f2#1` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** INITIALIZE, a procedure-division statement, is defined in the data-division fragment CobolData.g4

**Rule:** DESIGN-architecture-review §8.4 target: a grammar rule lives in the fragment of the clause or statement whose general format defines it, so the clause-to-rule address space equals the file layout; DESIGN-architecture-review §8.2 one responsibility per file

**Scenario:** initializeStatement and its six helper rules (CobolData.g4:971-1065, ISO ISO/IEC 1989:2023 14.9.20) sit under the data-description clauses (DESIGN-architecture-review §13) while the statement dispatcher in CobolParserCore.g4:1001 lists it beside MOVE and ADD. A grammar-conformance audit looking for DESIGN-architecture-review §14.9.20 under the procedure fragments does not find it; DESIGN-architecture-review §8.4 says CobolData keeps its family and names only the core nucleus verbs as moving to CobolProcedure, so INITIALIZE is covered by neither list and the regroup (PB2410) will leave it behind.

**Target:** initializeStatement, initializeOperandList, initializeCategoryToValue, initializeReplacingPhrase, initializeDefaultPhrase, initializeReplacingItem, initializeCategory and initializeCategoryName move to CobolProcedure with the nucleus verbs (DESIGN-architecture-review §8.4); CobolData keeps only DESIGN-architecture-review §13 rules

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolData.g4:967-1065 (initializeStatement and its helpers); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1001 (statement dispatcher arm)

### `lexer-grammar-2--architecture--f1#1` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** STRING, UNSTRING and INSPECT live in CobolIO.g4, which is the file-I/O fragment

**Rule:** DESIGN-architecture-review §8.4 target: a grammar rule lives in the fragment of the clause or statement whose general format defines it, so the clause-to-rule address space equals the file layout; DESIGN-architecture-review §8.2 layout

**Scenario:** CobolIO.g4 (1117 lines, 115 rules) holds the character-string statements STRING (ISO/IEC 1989:2023 14.9.43), UNSTRING and INSPECT (lines 935-1117, ~28 rules) beside OPEN/READ/WRITE/SORT. A reader or the spec-grammar-conformance audit looking for the data-manipulation statements finds them mixed with file-control and I/O verbs; DESIGN-architecture-review §8.4 says CobolIO keeps its family but names no home for these three, so the PB2410 regroup leaves them misfiled

**Target:** Move stringStatement..inspectDelimiters into the CobolProcedure fragment (or a named string-handling fragment) in the PB2410 regroup; CobolIO keeps file control, I-O-control and the I/O verbs; GrammarRuleUniquenessDriftTests already guards the merge

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:935-1117 (stringStatement, unstringStatement, inspectStatement and their phrase rules)

### `lexer-grammar-2--architecture--f1#2` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** CobolExpressions.g4 holds the data VALUE-clause operands, the error production and the directive-expression grammar

**Rule:** DESIGN-architecture-review §8.4 target (a rule lives in the fragment of the clause whose general format defines it) and DESIGN-architecture-review §8.2 layout

**Scenario:** CobolExpressions.g4 (header: literals, arithmetic, conditions) also defines valueClauseOperand/valueClauseRange (lines 142-178, used by CobolData.g4 VALUE clauses), unrecognizedClause/unrecognizedDataClause/residue* (lines 58-130, the closed-format error production used by core, data and I-O) and the compile-time directive entry rules compileTimeOperandFragment, constantConditionalExpressionFragment, definedCondition, displayDirectiveFragment (lines 738-870, standalone entry grammar parsed by DirectiveExpressionFragment). Editing the directive language or the VALUE clause means opening the 1067-line expression file, and CobolExpressions is not a self-contained expression layer

**Target:** valueClause* move to CobolData; the directive entry rules to a CobolDirectives fragment; the error production beside CobolDeclined; CobolExpressions keeps conditions, arithmetic, literals and function calls

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:58-130 (unrecognizedClause, residue*); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:142-178 (valueClauseOperand, valueClauseRange); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:738-870 (directive fragments)

### `lexer-grammar-2--architecture--f2#1` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** CobolExpressions.g4 holds four families that are not expressions: error productions, VALUE-clause operands, compiler-directive entry rules

**Rule:** DESIGN-architecture-review §8.4 target: a grammar rule lives in the fragment of the clause or statement whose general format defines it, so the clause-to-rule audit address space equals the file layout; the DESIGN-architecture-review §8.4 regroup (PB2410) lists CobolExpressions as keeping its family and does not place these

**Scenario:** CobolExpressions.g4 (header: literals, arithmetic, conditions) also defines unrecognizedClause/unrecognizedDataClause/residue* (the closed-format error production used by the identification, environment, SPECIAL-NAMES and data divisions), valueOperand/valueClauseOperand/valueRange/valueClauseRange (EVALUATE and VALUE-clause operands), and the directive-expression entry rules compileTimeOperandFragment, constantConditionalExpressionFragment, definedCondition and displayDirectiveFragment (EOF-terminated, reached only from the directive re-parse, a different phase from the program parse). A reader fixing the VALUE clause or a directive bug must look in the expressions file, and CobolData/CobolSpecialNames comments already have to point at CobolExpressions.g4#unrecognizedDataClause to be found; the regroup that creates CobolEnvironment/CobolProcedure would leave these in place.

**Target:** Move the error-production rules to the fragment that owns closed-format recovery (a small CobolRecovery fragment or CobolProcedure/Core skeleton per PB2410), valueClause* operands to CobolData, and the directive fragments to a CobolDirectives fragment (section 7), keeping import order explicit; GrammarRuleUniquenessDriftTests already guards the merge; run under the token-stream/parse-tree differential like every grammar wave

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:58-130 (unrecognizedClause, residue*); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:131-180 (valueOperand..valueClauseRange); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolExpressions.g4:753-806 (directive fragments)

### `lexer-grammar-2--architecture--f2#2` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** CobolIO.g4 holds STRING, UNSTRING and INSPECT and the whole INPUT-OUTPUT SECTION, beyond file verbs

**Rule:** DESIGN-architecture-review §8.4: a rule lives in the fragment of the clause or statement whose general format defines it (environment division = section 12, statements by their section 14 family); the target keeps CobolIO as a family without saying which

**Scenario:** CobolIO.g4 is headed File I/O statements and file control but also defines the text-handling verbs stringStatement, unstringStatement and inspectStatement (about 180 lines, 935-1117) that read no file, and the FILE-CONTROL and I-O-CONTROL paragraphs (section 12.4, environment division) at lines 13-483. The DESIGN-architecture-review §8.4 target creates CobolEnvironment for section 12 yet leaves file-control in CobolIO, so the same section is split across two fragments and a text-verb change (the INSPECT/STRING work in notes naming this file) edits the I/O fragment.

**Target:** Three homes: file-control and I-O-CONTROL fold into CobolEnvironment with SPECIAL-NAMES; the file verbs stay in CobolIO; STRING, UNSTRING and INSPECT move to a text-handling fragment (or CobolProcedure) named for section 14 text verbs; amend DESIGN-architecture-review §8.4 text to say so

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:13-483 (inputOutputSection..ioControl); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:935-1117 (stringStatement..inspectDelimiters)

All six findings are about this note's own target, the grammar regroup of the DESIGN-architecture-review section 8.4: the identifier-format rules sit in the core inside the PROCEDURE DIVISION section though every fragment uses them, INITIALIZE sits in CobolData.g4, STRING, UNSTRING and INSPECT and the whole INPUT-OUTPUT SECTION sit in CobolIO.g4, and CobolExpressions.g4 holds the VALUE-clause operands, the error productions and the directive-expression grammar. Each says the planned fragment set leaves the rule without a home or puts it in the wrong one, so each belongs to the regroup's own wave and is recorded here and not filed apart. Two further findings of batch 3a on the same note (`lexer-grammar-1--architecture--f1#2` and `lexer-grammar-1--architecture--f2#3`) were refuted by the adjudication and are not filed. Of the 8 members the findings name, 8 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
