## R2 batch 3a (pin 9e65164eb3a9): 4 findings on this note

### `lexer-grammar-1--architecture--f2#2` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The identifier-only sending shape is written at nine more sites than PB2146 names, three of them in these files

**Rule:** DESIGN-architecture-review §8.2 / DESIGN-architecture-review §5 one mechanism per job; the rule CobolExpressions.g4:550 states (a function-identifier and an inline method invocation are two formats of ONE identifier, ISO/IEC 1989:2023 8.4.3.1.2)

**Scenario:** The shape functionCall | inlineMethodInvocation | dataReference is spelled inline in CobolCommunication.g4 sendIdentifier (127-131, with the arms in a different order), CobolControlFlow.g4 performTimes (130, plus integerLiteral) and goToStatement (390), CobolParserCore.g4 messagingSendStatement FROM (1157, a third arm order), ADDRESS OF FUNCTION (1883) and the program-address arm (1904), and CobolIO.g4 (684, 957, 1040). PB2146 names only three of these. Each spelling is a place where the next identifier format (a new format 8) is added at nine sites, and the inline copies already differ in order; only InlineMethodInvocationOperandDriftTests catches an omission, not an order change that alters which arm wins.

**Target:** One named identifier rule for the sending identifier (functionCall first, then inlineMethodInvocation, then dataReference) that every site references; sendIdentifier is deleted and its callers use it; the drift test then asserts the rule, not the text

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolCommunication.g4:127-131 (sendIdentifier); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:130 (performTimes); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:390 (goToStatement); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1157 (messagingSendStatement)

### `lexer-grammar-1--duplication--f1#1` (finding, unify, votes upheld/upheld/upheld/refuted)

**Finding:** The identifier-only sending shape (functionCall | inlineMethodInvocation | dataReference) is written inline at eight-plus sites with no rule

**Rule:** One rule written in one place (DESIGN-architecture-review §5.2; dimensions.md 4); the sendingOperand precedent says every {identifier | literal} sending position names one rule and SendingOperandDriftTests keeps a copy from reappearing

**Scenario:** The same three alternatives, in three different orders, are spelled in performTimes (CobolControlFlow.g4:130, plus integerLiteral), goToStatement DEPENDING (CobolControlFlow.g4:390), sendIdentifier (CobolCommunication.g4:127-131), messagingSendStatement FROM (CobolParserCore.g4:1157), strUnstrSender, INSPECT identifier-1 and the WRITE advancing slot (CobolIO.g4). The next identifier format (the PB1452 and PB1421 widenings each had to touch every copy) must be added at each site by hand, and a site missed refuses legal source at that verb only. The drift test guards only the literal-bearing set, so nothing fails when a copy is missed.

**Target:** One rule sendingIdentifier : functionCall | inlineMethodInvocation | refDataReference1=dataReference, referenced by every site; sendingOperand becomes literal | sendingIdentifier. A drift test extends SendingOperandDriftTests to the identifier-only shape. Parse-oracle differential first (design DESIGN-architecture-review §8.4).

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:129-131 (performTimes); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:388-391 (goToStatement); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolCommunication.g4:127-131 (sendIdentifier); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1157 (messagingSendStatement); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1261-1266 (sendingOperand)

### `lexer-grammar-1--duplication--f2#4` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The identifier-operand alternation (function-call | inline invocation | dataReference) is re-spelled at about eight sites after PB2114 unified sendingOperand

**Rule:** One rule in one place (DESIGN-architecture-review §5.2); kb PB2114 and PB5603 (SendingOperandDriftTests) made it a rule for sendingOperand

**Scenario:** performTimes, goToStatement DEPENDING, messagingSendStatement (TO target, FROM and the RAISING part), sendIdentifier (Communication) and arithmeticPhraseOperand each spell their own list of the identifier formats, in different orders (sendIdentifier puts functionCall first; messagingSend puts inlineMethodInvocation first). PB5603 had to patch exactly this in the communication rules after PB2114 (FROM took no inline invocation). The next identifier format (ISO/IEC 1989:2023 8.4.3.1.2) will again be added to some copies and missed in others, and SendingOperandDriftTests guards only sendingOperand.

**Target:** A single identifierOperand rule (functionCall | inlineMethodInvocation | dataReference) beside sendingOperand, with sendingOperand = literal | identifierOperand, and a drift test extended to it. DISPLAY stays the recorded exemption until its error-recovery question is settled.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1261 (sendingOperand); src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1147 (messagingSendStatement); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:129 (performTimes); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:388 (goToStatement); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolCommunication.g4:127 (sendIdentifier)

### `lexer-grammar-2--duplication--f1#1` (finding, unify, votes upheld/upheld/upheld)

**Finding:** The function-identifier / inline-invocation / data-reference sending-operand triple is written out at eight grammar sites beside the strUnstrSender rule that already names it

**Rule:** DESIGN-architecture-review §5.2 and dimensions.md 4: one rule written in one place. CobolIO.g4:1038-1038 (inspectStatement) itself says the unification is kb/Work PB2114; CobolExpressions.g4:550-556 says InlineMethodInvocationOperandDriftTests exists only so the next operand rule cannot forget the pairing.

**Scenario:** The alternative list (functionCall | inlineMethodInvocation | dataReference) is spelled inline in writeBeforeAfter, inspectStatement, performTimes and its sibling in ControlFlow, SET ADDRESS OF FUNCTION / PROGRAM and the roundedPhrase target in CobolParserCore, and is a rule of its own only in strUnstrSender. PB428 added inlineMethodInvocation to every one of them by hand after PB10 added functionCall, and only a text-scanning drift test keeps the next addition from being missed at one site; a ninth operand slot that copies the three-way list but forgets one arm parses legal Format 1 or Format 4 identifiers as COBOL0001.

**Target:** One rule (strUnstrSender renamed, for example sendingIdentifier: functionCall | inlineMethodInvocation | refDataReference1=dataReference) referenced by every slot that prints the triple; the drift test then asserts reference to the rule instead of scanning for the spelling. This is the DESIGN-architecture-review §8 frontend target of one grammar rule per concept.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:681-686 (writeBeforeAfter); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:956-958 (strUnstrSender); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolIO.g4:1039-1044 (inspectStatement); src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:130; src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolControlFlow.g4:390; src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1883; src/WiseOwl.Cobol.Frontend/Grammar/CobolParserCore.g4:1904

All four findings are the mechanism of this note: the identifier-only sending shape (function-call, inline invocation or data reference) is written inline at eight or nine more grammar sites than the three this note names. `lexer-grammar-1--duplication--f2#4` and `lexer-grammar-2--duplication--f1#1` were named by the collector as PB2114, which is landed and unified sendingOperand only; the shape they count is the one this note's fix shape names, so they are re-pointed here. Recorded here and not filed apart. Of the 6 members the findings name, 3 are declared in the files the sites name on the tree after the pin; not found there: WiseOwl.Cobol.Frontend.Generated.CobolParserCore.InspectStatementContext, WiseOwl.Cobol.Frontend.Generated.CobolParserCore.StrUnstrSenderContext, WiseOwl.Cobol.Frontend.Generated.CobolParserCore.WriteBeforeAfterContext. The sites are the pin's.
