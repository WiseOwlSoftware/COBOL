// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// The PROCEDURE DIVISION: "The procedure division in a function, a method, or a program
// contains statements that are to be executed" (§2023:14.1). The division header, the declaratives, the
// sections, paragraphs and sentences, the statement dispatcher, the shared arithmetic rules and phrases, and
// the nucleus statements; a facility's statements are in its own fragment (CobolIO.g4, CobolControlFlow.g4,
// CobolOO.g4, CobolReportWriter.g4, CobolScreen.g4, CobolCommunication.g4, CobolValidation.g4).
// Imported by CobolParserCore.g4. A rule lives in the fragment of the clause or statement whose general format
// defines it, so the clause → rule address of the
// spec-grammar-conformance audit is the clause → fragment layout of these files.

parser grammar CobolProcedure;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// PROCEDURE DIVISION
// ==========================================

procedureDivision
    : PROCEDURE DIVISION usingClause? (returningClause)? (raisingClause)? DOT   // returningClause + raisingClause introduction-gated post-bind by ProcedureConstructGate.CheckReturningClause / ProcedureConstructGate.CheckRaisingClause (rearch 14g.4, InMethodDefinition-guarded, program-unit PDs only; this rule is shared with method PDs)
      (declarativePart | sentence)*   // §2023:14.3: the DECLARATIVES portion begins the division; one written after a sentence parses
                         // here too, and ProcedureFormatPass refuses it by name
                         // sentence: §2023:14.4.3: the paragraph-name-OMITTED paragraph, "one or more successive sentences
                         // following the procedure division header or a section header". Legal COBOL with no
                         // paragraph at all; NIST/CCVS never exercises it (it always writes paragraph names),
                         // which is why the GnuCOBOL external corpus was what surfaced it.
      ( ({!EditionWords.keywordContinuesHere()}? paragraphDefinition)+ (sectionDefinition | declarativePart sentence* ({!EditionWords.keywordContinuesHere()}? paragraphDefinition)*)*   // §2023:14.2.1 Format 2's paragraphs (without sections)
      | sectionDefinition (sectionDefinition | declarativePart sentence* ({!EditionWords.keywordContinuesHere()}? paragraphDefinition)*)*      // §2023:14.2.1 Format 1's sections, each holding the paragraphs that follow its header
      )?
      // A DECLARATIVES portion is a member of the leading loop OR of a trailing one, never of both for the same source
      // position (what follows a late portion, its sentences and paragraphs, is read here so the portion's ordering error
      // is the one named, never a parser message): the trailing loops are reached only after a paragraph or a section, so a decision at DECLARATIVES is
      // never ambiguous and looks one token (ProcedureDivisionShapeDriftTests).
    ;
// The SECTION owns its paragraphs in the shape, not by a prediction choice. §2023:14.4.2: "A section
// consists of a section header followed by zero, one, or more successive paragraphs. A section ends immediately before
// the next section or at the end of the procedure division", so every paragraph after a section header is that
// section's. Never one loop over `(sectionDefinition | paragraphDefinition)`: a paragraph after a section header could
// then also close the section's paragraphDefinition* loop and be the division's own, both derivations accept every
// token to the next section header or the end of the division, and full-context LL prediction (the pass every program
// whose SLL pass bails takes) scans that far at every paragraph header, quadratic in a section's paragraphs (a legal
// 400-paragraph section with one `SET p TO NULL` compiled in 112 s that way). In this shape the only continuations
// after a section's last paragraph are another section header, an end marker, a nested source unit or the end of
// input, which differ from `paragraphName DOT` within the header's own tokens.
// The union of the two formats is kept: sentences or paragraphs ahead of the first section, beside a section or a
// DECLARATIVES portion, still parse here so ProcedureFormatPass can refuse them by name (COBOL2797).
// DECLARATIVES portion after a nondeclarative unit parses too, by its first word (reserved at every edition).
// ProcedureDivisionShapeDriftTests holds the bound: no procedure-division decision looks further than one header.

usingClause
    : USING usingParameter (COMMA? usingParameter)*
    ;

// The procedure-division-header using-phrase parameter forms (ISO §2023:14.2.2 :23636):
//   { [BY REFERENCE] { [OPTIONAL] data-name-1 }… | BY VALUE { data-name-1 }… }…
// Parsed flat (one parameter per node, the CALL callArgument precedent), the §2023:14.2.3 GR4 transitivity
// ("both phrases are transitive across the parameters that follow them") is threaded by the binder
// (LinkageBinder.CallBindLinkage), never encoded structurally. BY VALUE and BY REFERENCE are COBOL-2002
// introductions (the 1985 header is `USING {data-name-1} ...`, §1985:X.5.1): gated post-bind by VersionConformancePass
// ProcedureConstructGate.CheckUsingByValue (pd-header-by-value-2002) and VisitUsingByReference (pd-header-by-reference-2002).
usingParameter
    : usingByReference
    | usingByValue
    | OPTIONAL? refDataReference1=dataReference
    ;

usingByReference
    : BY? REFERENCE OPTIONAL? refDataReference1=dataReference
    ;

usingByValue
    : BY? VALUE refDataReference1=dataReference   // BY is optional (§2023:14.2.1, only VALUE is underlined)
    ;

returningClause
    : RETURNING refDataReference1=dataReference
    ;

// ==========================================
// DECLARATIVES
// ==========================================

declarativePart
    : DECLARATIVES DOT declarativeSection+ END DECLARATIVES DOT
    ;

// The optional integer after SECTION is the X3.23-1985 segment-number (Segmentation module, 0-99;
// ≥50 = independent segment): an obsolete '85 element deleted by ISO 2002. Parsed at every edition
// (accepted-inert at 85: all segments resident, a conforming posture); the EditionValidator flags it
// COBOL0902 ≥2002 (`segment-numbers-removed-2002`, VCR Table 7 row 7.18). The companion
// SEGMENT-LIMIT clause is row 7.8 (gated at segmentLimitClause).
declarativeSection
    : sectionName SECTION integerLiteral? DOT sentence* ({!EditionWords.keywordContinuesHere()}? declarativeParagraph)*
    ;

declarativeParagraph
    : paragraphName DOT sentence*
    ;

// ==========================================
// Main procedure body
// ==========================================

// One COBOL sentence: one or more statements, terminated by a period.
// The period is the ONLY place DOT appears in procedure body.
sentence
    : statement+ DOT
    ;

// SECTION integerLiteral?: the '85 segment-number; see the declarativeSection note (VCR Table 7 row 7.18).
sectionDefinition
    : sectionName SECTION integerLiteral? DOT
      sentence*          // §2023:14.4.3: same paragraph-name-omitted form after a SECTION header
      ({!EditionWords.keywordContinuesHere()}? paragraphDefinition)*
    ;

// §2023:14.4.2/§2023:14.4.3 section-name-1 / paragraph-name-1 are user-defined words (§2023:8.3.2.2), and both are definition
// slots: the two IsProvableUserWordPosition procedure-name positions. They reach the reservation gate's
// `reservedGatedWord` through `procedureName` below, the one procedure-name word rule. A word §2023:8.9 reserves is read as
// a header's name only where the header follows it (procedureHeaderHere): elsewhere it is its keyword,
// so a stray END-DISPLAY at the start of a sentence is the misplaced terminator, not a paragraph missing its period.
sectionName
    : {ProcedureNames.procedureHeaderHere(SECTION)}? defProcedureName1=procedureName
    ;

paragraphDefinition
    : paragraphName DOT sentence*
    ;

// NO LINE-POSITION predicate. §2023:14.4.3: "A paragraph consists of a paragraph-name followed by a
// separator period and by zero, one, or more successive sentences", no rule places the name at the start of a line,
// and §2023:6.4.1 lets free-form text "be written anywhere on a line", so `STOP RUN. P2. DISPLAY "B".` on one line is a
// paragraph header exactly as `STOP RUN. S2 SECTION.` is a section header (sectionName carries no predicate either).
// The header can only follow a separator period here: `sentence : statement+ DOT` ends every sentence on its period,
// so a word a statement left unconsumed is a syntax error, never a phantom paragraph, the reason an
// IsAtLineStart() predicate once stood on both alternatives (the WRITE … LINES token the lexer now has).
// COBOL-85's own placement of a header (area A, beginning its fixed-form line) is not a parse rule either: it is the
// reference format's, asked of every token at --std 85 by AreaPlacementPass (ISO §2023:6.3.1 has no areas).
// The converse is a rule of the token stream: a word that begins its line in area A and writes a header is no
// operand of the sentence before it (§1985:IV.7.3.3: "Successive sentences or entries either begin in area B"), so the stream
// carries a separator period before it (MissingPeriodStream) and the sentence whose period is missing ends there; no operand rule asks.
paragraphName
    : {ProcedureNames.procedureHeaderHere(DOT)}? defProcedureName1=procedureName
    ;

// A procedure-name (§2023:14.4.1: "a word used to refer to a paragraph or section") is a user-defined word (§2023:8.3.2.2),
// in a definition (sectionName / paragraphName above) and in every REFERENCE (PERFORM, GO TO, ALTER, RESUME AT,
// the SORT / MERGE procedures) alike, and §2023:8.3.2.1 SR1 "Reserved words shall not be used as user-defined words or
// system-names" holds in both. The `reservedGatedWord` alternative keeps a reservation-gated word parseable here,
// in the one rule every procedure-name slot shares, so the slot itself answers for the word:
// - where §2023:8.9 reserves it, the match stands and CobolWordGate.CheckReservedGatedWord answers the
//   targeted COBOL0901. Without the alternative a REFERENCE could not match the word, and where something else
//   reads it (RECEIVE, SEND and VALIDATE begin statements) the parse took that reading instead: `PERFORM
//   RECEIVE.` became an inline PERFORM whose RECEIVE statement refused the period, and `GO TO SEND.` a target-less
//   GO TO followed by a SEND statement, each a COBOL0001 at the period that never named the word.
// - where §2023:8.9 leaves it FREE, the match is the user-defined-word reading the gate retypes the word for, exactly
//   as a definition's match is.
// The full-context prediction keeps every other reading where it parses: the inline PERFORM is the earlier
// alternative of performStatement, so `PERFORM RECEIVE CD-1 … END-PERFORM` stays the inline statement, and a
// statement reading never parses with an operand missing. Why not on the definition wrappers alone (the PB693
// shape): the only list of procedure-names, GO TO … DEPENDING's, ends at the required DEPENDING, and ALTER's next
// entry needs `TO` after its word, so neither can absorb the next statement's leading verb. Consumers read the
// context's children with GetText(), so the alternative costs no binder change.
// No predicate: in a sentence at --std 85, a procedure-name REFERENCE never takes the word or
// integer that begins its line in area A and writes the next header (`GO TO P2` then `P1.`), whichever of the three spellings
// it is, because the token stream holds a separator period before that word (MissingPeriodStream).
procedureName
    : (refCobolWord1=cobolWord | refIntegerlit1=INTEGERLIT | refReservedGatedWord1=reservedGatedWord)
      ((OF | IN) (qualCobolWord1=cobolWord | qualIntegerlit1=INTEGERLIT | qualReservedGatedWord1=reservedGatedWord))?
    ;

// ==========================================
// Statement dispatcher
// ==========================================

statement
    : acceptMessageCountStatement   // ISO/IEC 1989:2002 A.2.1; the communication facility (CobolCommunication.g4)
    | acceptStatement
    | addStatement
    | alterStatement
    | useStatement
    | callStatement
    | entryStatement
    | enterStatement
    | cancelStatement
    | closeStatement
    | computeStatement
    | deleteStatement
    | deleteFileStatement   // introduction-gated at bind time (StatementBinder.KeyedIo → Check(DeleteFile2023)); disjoint from deleteStatement above on the 2nd token (FILE ∉ cobolWord)
    | allocateStatement
    | freeStatement
    | unlockStatement   // COBOL-2002; parses at all editions (superset), introduction-gated at bind (BindUnlock → Check(UnlockStatement2002)): DESIGN-version-conformance-pipeline.md residue migration #5
    | displayStatement
    | divideStatement
    | evaluateStatement
    | exitStatement
    | gobackStatement
    | goToStatement
    | ifStatement
    | initializeStatement
    | inspectStatement
    | mergeStatement
    | moveStatement
    | multiplyStatement
    | openStatement
    | performStatement
    | raiseStatement
    | readStatement
    | releaseStatement
    | resumeStatement
    | returnStatement
    | rewriteStatement
    | searchStatement
    | searchAllStatement
    | setStatement
    | sortStatement
    | startStatement
    | stopStatement
    | stringStatement
    | subtractStatement
    | unstringStatement
    | writeStatement
    | initiateStatement
    | generateStatement
    | terminateStatement
    | suppressStatement   // §2023:14.9.45: SUPPRESS PRINTING; SR1/GR1 (USE-BEFORE-REPORTING context) enforced at bind
    | invokeStatement   // introduction-gated in the VersionConformancePass parse arm (VisitInvokeStatement → Check(Invoke2002))
    // ── RECEIVE and SEND (Annex A.3 item 4), COMMIT and ROLLBACK (A.3 items 6 and 7) and VALIDATE (Annex A.4.14): the
    //    statements of the facilities an implementation may leave out, every one provided.
    //    Each arm is KEYWORD-TOKEN-LED (an IDENTIFIER-led arm would poison the ALL(*) DFA).
    //    RECEIVE and SEND are the union grammar, gated on introduction, not on reservation.
    //    Both words are NON-MONOTONIC in §2023:8.9: reserved at COBOL-85 and 2002 (the communication facility's verbs), user
    //    words at 2014, reserved again at 2023. A reservation predicate therefore recognized the 2023-only
    //    §2023:14.9.31.2 / §2023:14.9.38.2 formats at --std 85 and compiled them as a 2023 facility, while
    //    2002/2014 answered a raw parse error. The arm fires wherever the token spells the verb (wordAhead, so a
    //    >>COBOL-WORDS UNDEFINE still removes it), and the edition pass names the introduction
    //    (VersionConformancePass VisitMcs*Statement → async-messaging-2023 → COBOL0900). No legal program of
    //    any edition loses a reading: at 2014 a user-defined word RECEIVE or SEND cannot begin a statement,
    //    and the operand-list keyword choice for an undeclared one is keywordContinuesHere's.
    //    VALIDATE is the union grammar too, gated on introduction. Its reservation does start at
    //    its 2002 introduction and never lapses, but a reservation predicate turned `VALIDATE WS-A.` at --std 85 into
    //    a token-level parse error (COBOL0307 at the operand) where every other post-85 statement (UNLOCK, INVOKE,
    //    ALLOCATE, RAISE) parses at every edition and names its introduction. The arm fires wherever the token spells
    //    the verb, and the edition pass names the introduction (VersionConformancePass VisitValidateFacilityStatement
    //    → validate-statement-2002 → COBOL0900). No COBOL-85 program loses a reading: a user-defined word VALIDATE
    //    cannot begin a statement, `VALIDATE.` (a paragraph header) cannot match the arm, which needs an operand, and a
    //    program that declares the word has every occurrence retyped to IDENTIFIER by the reservation gate.
    //    COMMIT / ROLLBACK (reserved from 2023, their introduction) keep facilityWord: the statement is the bare verb,
    //    so `COMMIT.` at 2014, where COMMIT is a user word, IS a paragraph header and no parse can tell otherwise. ──
    | {Words.wordAhead("RECEIVE") && !Declared.communicationNameFollows()}? messagingReceiveStatement
    | {Words.wordAhead("SEND") && !Declared.communicationNameFollows()}? messagingSendStatement
    //    The communication facility's statements are the union grammar too (CobolCommunication.g4), keyword-led
    //    like the arms above, and gated on recognition (communication-facility-removed-2014). RECEIVE and SEND
    //    have a 2023 format too: a declared cd-name after the verb decides, so a malformed statement is reported by the format it is of,
    //    and `SEND x FROM y`, the shape of both SENDs, is read as the one it is, which
    //    only the predicate above can read; a SEND that writes an indicator fails the 2023 arm and arrives here whatever x is.
    | {Words.wordAhead("RECEIVE")}?     communicationReceiveStatement
    | {Words.wordAhead("SEND")}?        communicationSendStatement
    | {Words.wordAhead("ENABLE")}?      enableStatement
    | {Words.wordAhead("DISABLE")}?     disableStatement
    | {Words.wordAhead("PURGE")}?       purgeStatement
    | {Words.wordAhead("VALIDATE")}?    validateFacilityStatement
    | {EditionWords.facilityWord("COMMIT")}?   commitFacilityStatement
    | {EditionWords.facilityWord("ROLLBACK")}? rollbackFacilityStatement
    | continueStatement
    | nextSentenceStatement
    | embeddedBlockStatement
    ;

// An embedded precompiler block the recovery refused stands for the statements its precompiler writes (
// review R1-1). ISO/IEC 1989 defines no EXEC construct (§2023:4.2.14 lets an implementation require "components outside the
// COBOL implementation, such as precompilers"), and EXEC is no reserved word, so the lexer emits no block and a program
// that names data items EXEC, SQL and END-EXEC parses as written. Only EmbeddedBlockReading mints EMBEDDED_BLOCK, before
// the parse, for a source whose every EXEC opens a block: the block becomes this one token where a statement may begin, so
// a block that is the only statement of an IF, an ELSE, a WHEN or an inline PERFORM leaves that construct whole and draws
// no cascade (§2023:14.9.19.3 SR1: statement-1 and statement-2 are statements); CobolErrorStrategy consumes it as nothing where
// no statement may begin. A keyword-token-led arm of a token no source can spell, so no decision's lookahead changes. The
// node never reaches the binder: EmbeddedBlockReading reports COBOL5818 for it, an error, and such a source never parses.
embeddedBlockStatement
    : EMBEDDED_BLOCK
    ;

// ── The unsupported-facility statements (Wave H). The operand tails are parsed for real, not swallowed:
//    `statement` is reachable from `statementBlock`, so a `(~DOT)*` swallow would eat END-IF and break every
//    enclosing block, and both MCS formats carry `imperative-statement`s of their own, which a swallow would
//    also consume. Nothing obliges us to diagnose syntax errors within unsupported syntax (§2023:4.2.6 says so
//    expressly for the A.3 arms) but nothing excuses us from leaving the surrounding program parseable
//    either. ──

// ISO §2023:14.9.31.2, RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2
//   [ CONTINUE AFTER { arithmetic-expression-1 SECONDS | MESSAGE RECEIVED } ]
//   [| ON EXCEPTION … |] [| NOT ON EXCEPTION … |] [ END-RECEIVE ]
// RECEIVED is not in §2023:8.9's reserved list and is not a §2023:8.10 context-sensitive word either, the standard
// simply never classifies it (recorded as a P14 Step-0 gap row); matched as cobolWord, which is safe here.
// ISO 5.2.3 optional word: see the conditionalPhraseHead note. Measured on page 732: RECEIVE, GIVING,
// CONTINUE, MESSAGE and RECEIVED carry underline rules; FROM, AFTER and SECONDS carry NONE, so each may be
// omitted (§2023:8.3.2.4.3: "Within each format, uppercase words that are not underlined are called optional words").
//
// AFTER AND SECONDS ARE OPTIONAL WORDS OF THIS FORMAT, whatever §2023:14.9.9.2 prints. The rule once
// demanded both on the reading that page 634 (the CONTINUE STATEMENT's format, which underlines AFTER and SECONDS
// and not CONTINUE) "defines" this phrase and wins. It does not: §2023:14.9.31.4 GR2 names it "the CONTINUE phrase" of
// RECEIVE and gives it RECEIVE's own semantics (a wait completed by a message, an exception or the CONTINUE
// parameters), not by reference to the CONTINUE statement, and §2023:8.3.2.4.3 decides optional words within each
// format. Page 634 is also the page with the demonstrable defect (its own statement name unruled, corrected in
// specs/ISO_COBOL_2023.md as C2), so it cannot overrule page 732's internally consistent rules. Nor is `CONTINUE 5`
// meaningless here: the brace selects `arithmetic-expression-1 [SECONDS]` or `MESSAGE RECEIVED`, and the two stay
// apart without the plain words. The CONTINUE statement keeps its own AFTER and SECONDS
// (CobolControlFlow.g4 `continueStatement`, page 634 as printed).
// MESSAGE IS READ THROUGH `messageKeyword`, never as the bare TOKEN. §2023:8.9 does not reserve MESSAGE
// at 2023 (it lists MESSAGE-TAG), so a 2023 program may declare a data item MESSAGE, and the token-level reservation
// gate (ReservationGateRewriter) then retypes EVERY MESSAGE token of the group to IDENTIFIER, this phrase's keyword
// included: `MESSAGE cobolWord` never saw its first token and `CONTINUE AFTER MESSAGE RECEIVED` failed at RECEIVED.
// The generated keyword rule reads the token or the retyped spelling (cobol-words.json `keywordWhereFree`). With
// such a data item both arms begin with the same IDENTIFIER, and the word after it parts them: RECEIVED can follow
// no arithmetic expression, while `MESSAGE + 1` or `MESSAGE SECONDS` is the data item in arithmetic-expression-1.
// The word AFTER MESSAGE IS RECEIVED, NO OTHER (§2023:14.9.31.2 prints `MESSAGE RECEIVED`): the arm was
// `messageKeyword cobolWord`, so `CONTINUE AFTER MESSAGE FOO` compiled. RECEIVED stays a cobolWord because §2023:8.9 does not reserve it and §2023:8.10 does not list
// it as context-sensitive. The two statements are named for the facility, not for its message control system, because the communication facility has an MCS too.
messagingReceiveStatement
    // §2023:14.9.31.2 prints GIVING without brackets: it is required, and the binder names its omission (COBOL1850). A required
    // token here left a RECEIVE without it to the communication facility's rule, the one that takes a word after the operand
    // (its messageKeyword), so the report was that format's:
    // audit:required-word GIVING decided-by MessagingBinder.BindReceive
    : RECEIVE FROM? refDataReference1=dataReference GIVING? refDataReference2=dataReference refDataReference3=dataReference
      (CONTINUE AFTER? (arithmeticExpression SECONDS? | messageKeyword {Words.wordAhead("RECEIVED")}? nnCobolWord1=cobolWord))?
      conditionalPhrases
      END_RECEIVE?
    ;

// ISO §2023:14.9.38.2: Format 1 (to-message-server) and Format 2 (message-server-response), merged: they differ
// only in the RETURNING vs RAISING tail, both optional here, which keeps one rule for one statement.
// ISO 5.2.3 optional word: see the conditionalPhraseHead note. Measured on page 756, in both send formats:
// SEND, FROM, RETURNING and RAISING carry underline rules; TO carries none, so it may be omitted.
// The second `EXCEPTION` is an OPTIONAL word here too: the third site of one rule.
// PB407 relaxed `raisingPhrase` to `LAST EXCEPTION?` on the GOBACK and EXIT Format-2 figures and this inline
// copy, which is not that rule, kept the falsely-restrictive spelling: `SEND TO D FROM I RAISING LAST` was a
// raw parse error. Measured on the printed §2023:14.9.38.2 Format 2 figure (canonical PDF page 756 / printed folio
// 726, rendered at 190 dpi): RAISING is underlined, the FIRST EXCEPTION is underlined, LAST is underlined, and
// the EXCEPTION after LAST is NOT, the same typesetting as PDF 653 and PDF 661, which is now three pages
// carrying it (§2023:5.2.3 makes a non-underlined uppercase word an optional word).
// And this rule is not `raisingPhrase`, deliberately: §2023:14.9.38.2 Format 2's brace prints two alternatives,
// while §2023:14.9.18.2 / §2023:14.9.14.2 F2 print three, they add `identifier-1`, the exception-OBJECT form. Sharing
// the rule would admit `SEND … RAISING <identifier>`, a shape SEND's format does not print, which is the
// over-acceptance defect PB412/PB421 are. The shared fact (that the second EXCEPTION is optional wherever the
// standard prints `LAST EXCEPTION`) is held across every spelling by
// PrintedFormatAlternativeDriftTests.EveryPrintedLastExceptionSpelling_MakesTheSecondExceptionOptional.
messagingSendStatement
    // §2023:14.9.38.2 prints END-SEND, and Format 1's RETURNING line, without brackets: both are required, and the binder
    // names their omission (COBOL1850) rather than this rule turning it into a token-level parse error. The grammar
    // audit reads the next line and reports END-SEND as decided:
    // audit:required-word END-SEND decided-by MessagingBinder.ScreenSendRequiredPhrases
    // the two formats stay one rule on purpose: the name after TO is a message-server-name-1
    // in Format 1 and a message-tag data-name-2 in Format 2 (§2023:14.9.38.3 SR2, SR4), both a bare word, and which it is
    // is a fact about its declaration, which no parse alternative can read, so splitting the rule per format would
    // still leave `SEND TO name FROM x` to the binder. MessagingBinder.ClassifySend assigns the format once;
    // a phrase of each format in one statement is COBOL5488 and a Format 1 without RETURNING is COBOL1850.
    : SEND TO? (literal | refDataReference1=dataReference) FROM sendingIdentifier
      (RETURNING refDataReference2=dataReference)?
      (RAISING (EXCEPTION nnCobolWord1=cobolWord | LAST EXCEPTION?))?
      conditionalPhrases
      END_SEND?
    ;

// ISO §2023:14.9.50.2: VALIDATE { identifier-1 } …
validateFacilityStatement
    : VALIDATE refDataReference1=dataReference+
    ;

// A.3 items 6-7: bare-verb transaction statements. Real tokens + real rules rather than refining the §2023:8.9
// reserved-word diagnostic: binding COMMIT as a paragraph-name would split the enclosing paragraph and change
// control flow (PERFORM would stop at the new boundary), a silent wrong answer under a rule that requires the
// statement to behave as CONTINUE.
commitFacilityStatement
    : COMMIT
    ;

rollbackFacilityStatement
    : ROLLBACK
    ;

// Safety net for vendor extensions, disabled to prevent exponential backtracking
// genericStatement:
//      IDENTIFIER (IDENTIFIER | literal)*;

// The imperative-statement operand of every conditional phrase (§2023:14.5.1), and IF's statement-1 / statement-2.
// ProcedureFormatPass refuses a conditional statement standing in it (COBOL2796) everywhere but IF.
statementBlock
    : statement+
    ;

// ==========================================
// The paired conditional phrases (ISO §2023:14.5.1 Table 12, §2023:14.5.3.3), one rule for every statement
// ==========================================
// every Table 12 [not] phrase of every statement, on SIZE error, on EXCEPTION, on overflow, invalid KEY, at end,
// at end-of-page, each with its not twin, and SEARCH's at end, is spelled here and nowhere else (
// owner 2026-10-26: "all COBOL paired conditional phrases should be handled grammatically in the same consistent
// manner"). A statement that owns such phrases writes `conditionalPhrases` (never `?`: the rule matches empty) at the
// position its general format prints them. ConditionalPhraseDriftTests holds the owners to Table 12 and holds every
// phrase keyword to this one rule.
//
// Which statement a phrase belongs to is §2023:14.5.3.3's rule, decided by the one predicate below and nowhere else: "Any
// phrase encountered is the next phrase of the most-recently preceding unterminated statement with which that phrase
// may be syntactically associated. If all permitted occurrences of a phrase have already been specified for a given
// statement, a subsequent occurrence of that phrase is not syntactically associated with that statement." ANTLR's
// greedy loop supplies "most-recently preceding" (the innermost open statement is asked first); the predicate supplies
// "may be syntactically associated", the phrase is in one of the owner's printed general formats together with the
// phrases already written, and is not one already written (ConditionalPhraseAssociation; a phrase only an earlier
// edition's format prints still associates, last of all, so the conformance pass names it, and a phrase NO open
// statement may take is named COBOL2269 by CobolErrorStrategy).
// So in `SUBTRACT A FROM C ON SIZE ERROR ADD 1 TO D NOT ON SIZE ERROR …` the NOT phrase is the ADD's, the ADD is a
// conditional statement inside an imperative-statement, and COBOL2796 refuses it; in `READ F AT END ADD 1 TO X NOT
// AT END …` the ADD cannot take NOT AT END, so it is the READ's.
// The predicate reads `$ctx`, which makes it CONTEXT-DEPENDENT: ANTLR evaluates it only in this rule's own
// decisions (with this rule's context) and treats it as true when prediction reaches it from an enclosing rule, so an
// inner statement's prediction never asks an outer loop's predicate with the inner context. That is why the loop is
// here and the owners write the rule bare: an owner-level `conditionalPhrases?` decision would reach the predicate one
// rule deep, ignore it, and fail the parse at it.
conditionalPhrases
    : ({EditionWords.conditionalPhraseAssociates($ctx)}? conditionalPhrase)*
    ;

// One phrase: §2023:5.2.6.4 choice indicators print each pair as `[| phrase-1 | NOT phrase-1 |]` (each at most once, in
// either order) which the loop above and the predicate's "already specified" test express for every family at once.
conditionalPhrase
    : NOT? conditionalPhraseHead statementBlock
    ;

// The phrase keywords. ON, AT and KEY are printed without an underline in every one of these figures (§2023:5.2.3 optional
// words, measured per figure with scripts/spec/figure_extract.py: ON on pages 607, 632, 644, 703, 756; KEY on 635,
// 722, 740, 784, 816), so each may be omitted. CALL's ON OVERFLOW is the COBOL-74-carried phrase of the 85-2014 CALL
// format (removed 2023, gated by name in VersionConformancePass).
conditionalPhraseHead
    : ON? SIZE ERROR
    | ON? EXCEPTION
    | ON? OVERFLOW
    | INVALID KEY?
    | AT? END
    | AT? (END_OF_PAGE | EOP)
    ;

// ==========================================
// Shared arithmetic rules
// ==========================================

receivingArithmeticOperand
    : receivingIdentifier roundedPhrase?
    ;

// The sending operand `{identifier-n | literal-n}` is one rule. Every general format that writes
// an operand as `identifier-n | literal-n` in a sending role parses it here: the operands of ADD, SUBTRACT, MULTIPLY
// and DIVIDE ahead of their TO / FROM / BY / INTO phrases (§2023:14.9.2.2, §2023:14.9.44.2, §2023:14.9.26.2, §2023:14.9.12.2; the
// phrases' own operands are arithmeticPhraseOperand); MOVE's identifier-1 / literal-1 (§2023:14.9.25.2); the FROM phrases of WRITE, REWRITE and
// RELEASE, each the implicit MOVE that §2023:14.9.51.4 GR5a, §2023:14.9.35.4 and §2023:14.9.32.4 make it; INITIALIZE's REPLACING
// item (§2023:14.9.20.3 SR4: "a MOVE statement with identifier-2 or literal-1 as the sending item"); and every INSPECT
// operand after identifier-1 (§2023:14.9.22.2). Its identifier is the one sendingIdentifier (CobolExpressions.g4), so a position
// that writes a literal beside the identifier and one that does not admit the same formats; SendingOperandDriftTests keeps a
// copy of either rule from appearing. The binders bind both through SendingIdentifierBinder.
sendingOperand
    : literal
    | sendingIdentifier
    ;

// The TO / FROM / BY / INTO OPERAND OF ADD, SUBTRACT, MULTIPLY and DIVIDE is one rule.
// §2023:14.9.2.2, §2023:14.9.44.2, §2023:14.9.26.2 and §2023:14.9.12.2 print the position twice: Format 1 as receivers,
// `{identifier-2 [rounded-phrase]} …`, and every GIVING format (DIVIDE's BY formats among them) as one sending
// `{identifier-2 | literal-2}` with no ROUNDED. Every phrase writes `arithmeticPhraseOperand+` and
// every operand admits every shape with an optional ROUNDED, so a shape a format does not print always reaches
// ArithmeticBinder, which narrows the union per format with one diagnostic (COBOL1689: Format1Receivers /
// Format2SendingOperand, through the one ArithmeticOperandRole classification). Written narrower at any one
// position, the same error is a parse error there and a named refusal at its siblings (ADD's
// `TO 2 3 GIVING C` drew COBOL2269 where MULTIPLY's `BY 2 3 GIVING C` drew COBOL1689). Only the receivingIdentifier
// arm is a receiver; a function-identifier and an inline method invocation are identifiers barred only from a
// receiving operand (§2023:8.4.3.2.3 SR1, §2023:8.4.3.4.3 SR1), so they are sending arms here.
arithmeticPhraseOperand
    : (receivingIdentifier | literal | functionCall | inlineMethodInvocation) roundedPhrase?
    ;

// The GIVING phrase of ADD, SUBTRACT, MULTIPLY and DIVIDE: `GIVING {identifier-3 [rounded-phrase]} …` in all four
// figures (§2023:14.9.2.2, §2023:14.9.44.2, §2023:14.9.26.2, §2023:14.9.12.2). DIVIDE's REMAINDER formats print one identifier-3, which
// ArithmeticBinder enforces.
arithmeticGivingPhrase
    : GIVING receivingArithmeticOperand+
    ;

// ROUNDED [MODE IS rounding-mode] (§2023:14.7.4, COBOL-2002). The MODE phrase selects one of the
// eight ISO rounding modes; bare ROUNDED defaults to NEAREST-AWAY-FROM-ZERO.
roundedPhrase
    : ROUNDED (MODE IS? roundingModeName)?
    ;

roundingModeName
    : AWAY_FROM_ZERO
    | NEAREST_AWAY_FROM_ZERO
    | NEAREST_EVEN
    | NEAREST_TOWARD_ZERO
    | TOWARD_GREATER
    | TOWARD_LESSER
    | PROHIBITED
    | TRUNCATION
    ;

// ==========================================
// ADD (§2023:14.9.2)
// ==========================================

// Format 1 `ADD {identifier-1 | literal-1} … TO {identifier-2 [rounded]} …`, Format 2 `… [TO] {identifier-2 |
// literal-2} GIVING …` (only the word TO optional: without it the last sendingOperand is identifier-2) and Format 3
// CORRESPONDING. ArithmeticBinder narrows the union per format, and refuses a Format 2 of one addend.
addStatement
    : ADD (CORRESPONDING | CORR) sendingIdentifier TO receivingIdentifier roundedPhrase? conditionalPhrases END_ADD?
    | ADD sendingOperand+ addToPhrase? arithmeticGivingPhrase? conditionalPhrases END_ADD?
    ;

addToPhrase
    : TO arithmeticPhraseOperand+
    ;

// ==========================================
// SUBTRACT (§2023:14.9.44)
// ==========================================

subtractStatement
    // Every §2023:14.9.44.2 format prints FROM; `subtractFromPhrase?` lets the binder name the omission (COBOL1689), and
    // the grammar audit reads the next line and reports FROM as decided:
    // audit:required-word FROM decided-by ArithmeticBinder.BindSubtract
    : SUBTRACT (CORRESPONDING | CORR) sendingIdentifier FROM receivingIdentifier roundedPhrase? conditionalPhrases END_SUBTRACT?
    | SUBTRACT sendingOperand+ subtractFromPhrase? arithmeticGivingPhrase? conditionalPhrases END_SUBTRACT?
    ;

subtractFromPhrase
    : FROM arithmeticPhraseOperand+
    ;

// ==========================================
// MULTIPLY (§2023:14.9.26)
// ==========================================

multiplyStatement
    : MULTIPLY sendingOperand BY arithmeticPhraseOperand+ arithmeticGivingPhrase? conditionalPhrases END_MULTIPLY?
    ;

// ==========================================
// DIVIDE (§2023:14.9.12)
// ==========================================

divideStatement
    : DIVIDE sendingOperand (divideIntoPhrase | divideByPhrase)
      arithmeticGivingPhrase? divideRemainderPhrase? conditionalPhrases END_DIVIDE?
    ;

divideIntoPhrase
    : INTO arithmeticPhraseOperand+
    ;

divideByPhrase
    : BY arithmeticPhraseOperand+
    ;

divideRemainderPhrase
    : REMAINDER receivingIdentifier
    ;

// ==========================================
// COMPUTE (§2023:14.9.8)
// ==========================================

computeStatement
    : COMPUTE computeStore+ EQUALS arithmeticExpression conditionalPhrases END_COMPUTE?          // F1 (§2023:14.9.8)
    | COMPUTE computeStore+ EQUALS booleanExpression conditionalPhrases END_COMPUTE?  // F2 boolean-compute (§2023:14.9.8 Format 2); superset-parsed (F1 arithmetic is tried first; only a genuine boolean RHS falls here), introduction-gated in ProcedureConstructGate.CheckComputeStatement → GateBooleanOperators (kb/Work PB157 corrected the stale BindBoolExpr claim here)
    ;

computeStore
    : receivingIdentifier roundedPhrase?
    ;

// ==========================================
// MOVE (§2023:14.9.25)
// ==========================================

moveStatement
    : MOVE (CORRESPONDING | CORR) sendingIdentifier TO receivingIdentifier
    | MOVE sendingOperand moveReceivingPhrase
    ;

// One alternative, because the receiving phrase has one printed shape. §2023:14.9.25.2 prints
// exactly two general formats (`MOVE { identifier-1 | literal-1 } TO { identifier-2 } …` and
// `MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4`) and the second is spelled whole by
// `moveStatement`'s first alternative above. This rule used to carry a second alternative
// `(CORRESPONDING | CORR) dataReference TO dataReference`, which composed with `MOVE sendingOperand
// moveReceivingPhrase` to admit `MOVE <sending-operand> CORRESPONDING id-3 TO id-4`: a shape neither format
// prints, and one the binder could not build, so `MoveBinder.Bind` fell through to a BoundUnsupported and the
// program compiled clean and died at run time claiming a COBOL feature was not yet implemented. §2023:4.2.2's first
// paragraph fixes what an implementation may accept, and a construct no general format prints is not in it.
moveReceivingPhrase
    : TO receivingIdentifier (COMMA? receivingIdentifier)*
    ;

// ==========================================
// CALL (§2023:14.9.4)
// ==========================================

// §2023:14.9.4.2 Format 2 prints `CALL ⎡{ identifier-1 | literal-1 } AS⎤ { NESTED | program-prototype-name-1 }`: the
// OPTIONAL bracket encloses the target brace AND the word AS (PDF page 619 rendered; the earlier
// comment here paraphrased it with the bracket dropped, which is why this rule was believed to need a required
// target). Two consequences:
//   • `CALL … AS …` IS a syntactic Format-2 discriminator when it is written, PB46's "the formats are NOT
//     distinguishable at parse time" is refuted for that spelling, since Format 1 has no AS phrase at all.
//   • but the bracket may be omitted whole, so `CALL <program-prototype-name-1>`, no target operand, no AS, is
//     ALSO Format 2, and it is spelled exactly like Format 1's `CALL identifier-1`. That arm is genuinely
//     semantic: the binder selects it when the bare word names a program-prototype declared by the REPOSITORY
//     paragraph's program-specifier (§2023:12.3.8.2) and does not resolve as a data item (CallBinder.BindCall). No
//     grammar change is needed for it: `callTarget → sendingOperand → dataReference` already carries the word.
callStatement
    : CALL callTarget
      callAsPhrase?
      callUsingPhrase?
      callReturningPhrase?
      conditionalPhrases
      END_CALL?

    ;

// identifier-1 or literal-1 is a sending operand, so the one sendingOperand rule: a function-identifier is an identifier
// (§2023:8.4.3.1.2 Format 1) barred only from a receiving operand (§2023:8.4.3.2.3 SR1), and so is an inline method
// invocation (§2023:8.4.3.4.3 SR1); X3.23-1985 Amendment 1 says the same of an alphanumeric function (§1985:IV.4.3.8.3.3
// SR3). CallBinder asks §2023:14.9.4.3 SR1's category of every shape.
// literal-1 is the one place a literal names a SYMBOL: a program (§2023:14.9.4.3 SR2, §1985:X.5.2.3 SR1). Its alternative carries the `lit`
// label, the grammar's own statement that the literal is a reference
// slot the symbol table records an occurrence at, as a `ref` label says it of a name. The same literal is a sendingOperand's too, so
// the two alternatives are one ambiguity ANTLR settles to the first: a literal is always the `lit` alternative, and every other
// operand (identifier-1 in any of its formats, a program-prototype-name) the second. `CALL X AS P` reads as CALL's own AS
// phrase, not as the object-view `X AS P`, because sendingIdentifier lists dataReference before objectView.
callTarget
    : litProgramName1=literal
    | sendingOperand
    ;

// `AS NESTED` | `AS program-prototype-name-1`. NESTED IS NOT LEXED AS A TOKEN and deliberately so: §2023:8.9 makes
// it a reserved word from 2002 (reserved-words.json r85=false, r2002+=true), but this repo enforces reservation
// through the VisitCobolWord funnel on the word's spelling, not through tokenization, which is how its sibling
// MODULE-NAME phrase words (CURRENT / ACTIVATING / STACK / TOP-LEVEL) are already handled. Tokenizing it would
// break `FUNCTION MODULE-NAME(NESTED)`, force an entry in fnArgPhraseWord, and make NESTED asymmetric with those
// siblings: all to answer a question the binder answers in one comparison.
// But the keyword arm is A formatWord: the brace is { NESTED | program-prototype-name-1 }, and
// only the NAME arm is a user-defined word the §2023:8.9 funnel screens (a prototype-name is declared in the REPOSITORY
// paragraph, §2023:14.9.4.3 SR16, so a reserved word there is a real violation). The predicate reads NESTED through the
// >>COBOL-WORDS map, so an UNDEFINE'd NESTED falls to the name arm and an EQUATEd synonym takes the keyword arm.
callAsPhrase
    : AS ({Words.wordAhead("NESTED")}? formatWord | refCobolWord1=cobolWord)
    ;

callUsingPhrase
    : USING callArgument+
    ;

// Kb/work pb130Format 2's keyword-less argument may be literal-2, arithmetic-expression-1,
// boolean-expression-1 or OMITTED (all three BY phrases print in plain brackets there): parsed wide on the
// callByContent alternation's own precedent and narrowed in the binder by formatTwo (Format 1's bare
// argument is identifier-2 only).
// Determination (it REVERSES PB130's list reading, for CALL and INVOKE together):
// a keyword-less `N + 1` is one argument, the arithmetic-expression-1 the format prints under its OPTIONAL
// `[ BY CONTENT ]` bracket (§2023:14.9.4.2 Format 2; SR20 forbids omitting BY CONTENT only for an identifier permitted as a receiving operand; SR17
// makes every identifier inside it a sending operand). The lexer skips whitespace, so `N + 1` could also be read as
// the two arguments N and +1, but a sign separated from its digits is no literal (§2023:8.3.3.3.2 SR2) and an operator is
// "preceded by a space and followed by a space" (§2023:8.7.1): the `+` is the BINARY operator. (The two-argument list is
// still writable: a literal that opens an argument list or follows a BY phrase is a literal, `USING +1 N` and
// `USING N BY CONTENT +1`, `N (+ 1)` is N subscripted where N is a table element, and where it is
// none the parenthesis begins the next argument, WrittenListReader.ReadByDeclarations.)
// How the grammar says it. There is no bare `dataReference` arm: `arithmeticExpression` subsumes the identifier, so a
// lone identifier arrives inside an expression node and the binder recovers it (§2023:14.9.4.4 GR8, `ActivationArguments.Reduce`
// over `SoleOperand.DataRef`, the reduction the BY CONTENT / BY VALUE arms already ran), and with no
// `dataReference` alternative to win the ambiguity `N + 1` is parsed greedily as the expression. The `literal` arm
// is the one other operand the expression spine subsumes (a numeric literal), so it carries the
// `numericExpressionAhead()` guard: `5 + 1` is the expression too, while `"AB"`, `ZERO`, `NULL` and a lone
// numeric literal keep the literal arm. OMITTED joins both the bare list and the BY REFERENCE arm (§2023:14.9.4.2
// Format 2: `[BY REFERENCE] {identifier-2 | OMITTED}`).
// The address-identifier arm. §2023:14.9.4.3 SR3 ("Identifier-2 shall reference an
// address-identifier or a data item defined in the file, working-storage, local-storage, or linkage section")
// and SR4 ("… or if identifier-2 is an address-identifier, identifier-2 is a sending operand") name a second
// operand kind that no CALL alternative could spell: ADDRESS OF existed only inside SET, so `CALL "S" USING
// BY CONTENT ADDRESS OF R` was a bare COBOL0001 on conforming source. It is the §2023:8.4.3.1.2 identifier FORMAT 9
// (`addressIdentifier`, below) and it joins every operand slot identifier-2 / identifier-4 occupies, the bare
// argument, BY REFERENCE, BY CONTENT and BY VALUE (Annex D: address-identifiers "may be passed … with all
// three passing mechanisms"). ADDRESS is a reserved token that heads no other alternative, so each arm is
// unambiguous and every spelling that parsed before parses identically.
callArgument
    : callByReference
    | callByValue
    | callByContent
    | OMITTED
    | expressionArgument   // §2023:14.9.4.3 SR3/SR4: its address-identifier arm is a sending operand whatever the mode
    ;

// predefinedNull is admitted only so CallBinder can refuse it by §2023:14.9.4.3 SR3's name (superset parse, bind narrow):
// identifier-2 "shall reference an address-identifier or a data item defined in the file, working-storage,
// local-storage, or linkage section", and the predefined NULL is neither, without the arm it matched `dataReference`
// and drew the §2023:8.9 reserved-word diagnostic, a rule it does not break.
// EVERY OTHER identifier-2 here is a receiving IDENTIFIER (kb/Work PB1551 review R1-1): §2023:14.9.4.3 SR5 ("If the BY
// REFERENCE phrase is specified or implied for an identifier-2 and identifier-2 is not an address-identifier, it is a
// receiving operand") so the slot is `receivingIdentifier`, and SELF / SUPER / an object-view / a function-address-
// identifier written here is refused by its own §2023:8.4.3 rule (ReceivingOperandBinder.ResolveReceiving), not as a parse error
// re-coded to §2023:8.9. The two leading arms take the shapes receivingIdentifier also spells, first (ANTLR resolves the
// overlap to the lower alternative): an address-identifier is SR4's sending operand, and NULL keeps SR3's refusal.
callByReference
    : BY? REFERENCE (addressIdentifier | predefinedNull | receivingIdentifier | OMITTED)
    ;

// BY is an OPTIONAL word before VALUE exactly as before REFERENCE/CONTENT, only VALUE is underlined in the
// figure (§2023:5.2.3; `BY VALUE` required the word and rejected `USING VALUE X` on legal source).
// The operand SET IS `arithmetic-expression-1 | identifier-4 | literal-2`. §2023:14.9.4.2
// Format 2's printed figure gives the BY VALUE brace three arms, and the single `arithmeticExpression` here
// carried only one and a half of them: the expression spine bottoms out at
// `primaryExpression : numericLiteral | ZERO_ARITH | functionCall | dataReference | ( arithmeticExpression )`,
// so a lone identifier-4 and a NUMERIC literal-2 were subsumed (and thereby MISCLASSIFIED, §2023:14.9.4.4 GR8:
// "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal
// rather than an arithmetic or boolean expression"), while a NON-numeric literal-2 could not be written at
// all. §2023:14.9.4.3 SR23 makes a non-numeric literal-2 illegal under BY VALUE, but a syntax rule is a
// compiler's verdict to deliver by name, not a hole in the grammar to leave the ANTLR error reporter, so
// the alternative is admitted here and CallBinder reports SR23 with its citation.
// The order is deliberately the opposite of `callByContent`'s, and the reason is `literal`'s reach.
// `literal` covers `figurativeConstant`, so putting it first would take `BY VALUE ZERO` away from
// `ZERO_ARITH` (the numeric-zero arm §2023:8.3.3.6.3 SR1a sanctions where a literal is restricted to numeric)
// and re-route a conforming operand through the figurative/character channel. With `arithmeticExpression`
// first, every spelling that parses today parses identically, and the `literal` arm catches exactly the
// residue the expression spine cannot reach: a NON-numeric literal-2. Its identifier-4 and numeric-literal-2
// arms need no alternative at all: the spine subsumes both, and CallBinder recovers them before it binds
// (the GR8 reduction, `ActivationArguments.Reduce`), which is `callByContent`'s discipline rather than its alternation.
callByValue
    : BY? VALUE (addressIdentifier | arithmeticExpression | literal)   // introduction-gated at bind time (CallArgumentSpellings.Format1Narrowing → ConstructRegistry.Check(CallByValue2002))
    ;

// The two formats' by CONTENT operand sets differ, and one rule cannot be both (CALL half).
// §2023:14.9.4.2 Format 1's by CONTENT is `{ identifier-2 } …` and nothing else; Format 2's is
// `arithmetic-expression-1 | boolean-expression-1 | identifier-4 | literal-2`. This rule serves both, so it is
// parsed wide and narrowed in the binder by whether the AS phrase selected Format 2: the repo's standing
// superset-parse / bind-narrow doctrine. Widening the grammar alone would trade a rejection of legal Format-2
// source for an acceptance of illegal Format-1 source, which is the trade this item's note correctly refused.
// The Format 2 operand is the one `expressionArgument` (CobolExpressions.g4) INVOKE's BY CONTENT shares, whose order and
// predicates are measured there.
callByContent
    : BY? CONTENT expressionArgument
    ;

callReturningPhrase
    : RETURNING receivingIdentifier
    ;

// ==========================================
// ENTRY (§2023:14.9.14, alternate entry point)
// ==========================================

entryStatement
    : ENTRY literal usingClause?
    ;

// ==========================================
// ENTER (X3.23-1985 Nucleus, obsolete '85 element deleted by ISO 2002)
// ==========================================

// ENTER language-name-1 [routine-name-1]: the other-language entry statement, which this implementation does not
// provide (§1985:I.1.5.2.5.5 leaves it to the implementor, and GnuCOBOL refuses it). It parses so the
// refusal can name the statement: StatementBinder.BindEnter reports COBOL7240 at 85, and the VersionConformancePass parse arm
// flags it COBOL0902 >=2002 (`enter-removed-2002`, VCR Table 7 row 7.16).
// language-name-1 is deliberately NOT cobolWord: it is a SYSTEM-name (`ENTER COBOL.` is the canonical '85
// switch-back and COBOL is an '85 reserved word, a cobolWord slot would trip the §2023:8.9 funnel 0901 on
// source this refusal names). The classic `ENTER LINKAGE.` idiom collides with the LINKAGE SECTION keyword, so
// LINKAGE is admitted explicitly.
// routine-name-1 is a user-defined word (§1985:VI.6.12.3 SR2): it takes the user-defined-word slot's two arms,
// cobolWord, and reservedGatedWord for a word a later edition reserves (FREE, UNLOCK, VALIDATE, GOBACK), so the
// sentence parses whole and is refused once, at the statement, rather than at the routine-name.
enterStatement
    : ENTER enterOperand nnRoutineName1=routineName?
    ;

// Every operand word yields to an area-A procedure header at --std 85: the token stream holds a
// separator period before the header's name (MissingPeriodStream), so no arm asks.
enterOperand
    : IDENTIFIER
    | LINKAGE
    ;

routineName
    : nameCobolWord1=cobolWord
    | nameReservedGatedWord1=reservedGatedWord
    ;

// ==========================================
// CANCEL (§2023:14.9.5)
// ==========================================

cancelStatement
    : CANCEL cancelTarget+
    ;

// The CALL target's rule, for the same reason; CancelBinder.BindCancel asks §2023:14.9.5.3 SR1.
cancelTarget
    : litProgramName1=literal
    | sendingOperand
    ;

// ==========================================
// SET (§2023:14.9.39, all forms)
// ==========================================

setStatement
    : setLocaleStatement          // F11/F12 (A.4.9 item 9): FIRST: predicated on the LOCALE word, so no other form can claim it
    | setScreenAttributeStatement // F6 (A.4.2 item 24): predicated on the ATTRIBUTE word; bound by ScreenStatementBinder
    | setLastExceptionStatement
    | setContentStatement       // F15 (numeric-content): CONTENT is a reserved token, so no other form can claim it
    | setSwitchStatement
    | setEntryStatement
    | setSizeStatement
    | setToStatement              // F1, F5, F7, F8, F9, F14, F16, F17: every `SET receivers TO sender`
    | setBooleanStatement
    | setFunctionAddressStatement // F8 with the §2023:8.4.3.12 ADDRESS OF FUNCTION sender
    | setProgramAddressStatement  // F9 with the §2023:8.4.3.13 ADDRESS OF PROGRAM sender. FUNCTION and
                                  // PROGRAM are reserved tokens that head no dataReference, so neither sender can
                                  // be read as setToStatement's `ADDRESS OF identifier` or as each other's.
    | setIndexStatement
    ;

// SET LOCALE {LC_ALL | LC_COLLATE | LC_CTYPE | LC_MESSAGES | LC_MONETARY | LC_NUMERIC | LC_TIME | USER-DEFAULT} TO
// {identifier-10 | locale-name-1 | USER-DEFAULT | SYSTEM-DEFAULT} (ISO §2023:14.9.39 Format 11, set-locale) and
// SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT} (Format 12, save-locale).
// Implemented since kb/Work PB64 T1 (the binder's SetLocaleBinder.BindSetLocale / BindSaveLocale; it used to be parsed only to
// draw COBOL1518, F11 used to bind as a generic SET of a data item named LOCALE, "'LOCALE' is not
// defined" plus false 0901s about the format's own keywords; F12 was `unexpected '.'`). The category operand is a
// SET: the printed format's inner LC_ brace carries choice indicators (§2023:5.2.6.4, one or more, each at most once, any
// order), hence `cobolWord+` after LOCALE; the binder enforces "each at most once" (the grammar cannot) and the
// USER-DEFAULT-first shape. The TO operand is one dataReference split at bind: a locale-name (§2023:14.9.39.3 SR26), a
// data-pointer identifier-10 (SR27), USER-DEFAULT or SYSTEM-DEFAULT. LOCALE / LC_* / USER-DEFAULT / SYSTEM-DEFAULT are
// plain words (reserved 2002+, §2023:8.9, the predicates are edition-gated like localeClauseAhead), so the arms are
// predicated on the word texts, and every one of them is a `formatWord`, the format's own
// keywords, which the §2023:8.9 funnel never meets. Only identifier-10 / locale-name-1 in the TO operand are names.
// The predicates are LEFT-EDGE. A predicate after SET is not hoisted into prediction (it is asserted only when
// the alternative is entered) and the first cut put them mid-alternative: ANTLR chose this rule for `SET IDX-1 TO
// SUB-1.` (the two arms share the SET … TO … prefix) and every NIST program with a SET died with "rule
// setLocaleStatement failed predicate". Left-edge, a false predicate makes the alternative non-viable and the
// ordinary SET forms are chosen as before.
setLocaleStatement
    : {Locale.setLocaleAhead()}? SET formatWord formatWord+ TO setLocaleSource  // F11: LOCALE {category+ | USER-DEFAULT} TO …
    | {Locale.saveLocaleAhead()}? SET setReceivingIdentifier TO formatWord formatWord+   // F12: identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT}; any other word is refused by name at bind (SetLocaleBinder.BindSaveLocale)
    ;

// Format 11's TO operand: { identifier-10 | locale-name-1 | USER-DEFAULT | SYSTEM-DEFAULT } — two keywords and two
// names. A locale-name is one word, so it is the sendingIdentifier's dataReference and the binder splits the two
// (§2023:14.9.39.3 SR26 / SR27); identifier-10 is a data-pointer in any identifier format, a data-address-identifier included.
setLocaleSource
    : {Words.wordAhead("USER-DEFAULT", "SYSTEM-DEFAULT")}? formatWord
    | sendingIdentifier
    ;

// SET program-pointer+ TO ENTRY {literal | identifier} is a vendor extension, NOT an ISO FORMAT, and this
// comment used to say the opposite. It called the shape "ISO §2023:14.9.39 Format 9 with the
// §2023:8.4.3.13 program-address-identifier as the sender", and it is neither: Format 9 prints
// `SET { identifier-7 } … TO identifier-8` and §2023:8.4.3.13.2 prints `ADDRESS OF PROGRAM { … }`, the words
// `TO ENTRY` occur nowhere in ISO/IEC 1989:2023 (a grep of specs/ISO_COBOL_2023.md for "TO ENTRY" returns
// nothing). It is the Micro Focus / IBM spelling, and it is kept because the semantics behind it are the
// standard's and programs in the field are written to it. The STANDARD spelling is
// setProgramAddressStatement below, which is what §2023:14.9.39 Format 9 + §2023:8.4.3.13 actually admit.
// ENTRY is a reserved token (not in cobolWord), so no other SET form can claim the `TO ENTRY` prefix. A not-locatable program → EC-PROGRAM-NOT-FOUND + NULL (§2023:8.4.3.13.4 GR4, which
// governs the shared semantics whichever surface reaches them).
setEntryStatement
    : SET setReceivingIdentifier+ TO ENTRY (literal | refDataReference1=dataReference)
    ;

// SET LAST EXCEPTION TO OFF (ISO §2023:14.9.39 Format 13, saved-exception; 2002+, binder-gated): the last
// exception status indicates no exception condition exists (§2023:14.6.13.1.1). Listed FIRST: LAST is a reserved
// token (never a dataReference head), so no other SET form can claim the prefix.
// Every word is required, measured: unlike the RAISING LAST [EXCEPTION] printings (PDF 653, 661, 756,
// where the EXCEPTION after LAST is plain), the Format 13 figure on canonical PDF page 761 carries a vector underline
// rule under each of SET, LAST, EXCEPTION, TO and OFF (y 530.9; x 82-98, 103-125, 131-184, 190-201, 207-223), so
// `SET LAST TO OFF` is not a spelling of it and the rule needs no optional word.
setLastExceptionStatement
    : SET LAST EXCEPTION TO OFF
    ;

// SET CONTENT OF { identifier-14 } … TO { FARTHEST-FROM-ZERO [IN-ARITHMETIC-RANGE] | FLOAT-INFINITY |
// FLOAT-NOT-A-NUMBER | FLOAT-NOT-A-NUMBER-SIGNALING | NEAREST-TO-ZERO [IN-ARITHMETIC-RANGE] } [SIGN {NEGATIVE |
// POSITIVE}] (ISO §2023:14.9.39.2 Format 15, numeric-content; COBOL-2014). Transcribed against the
// printed general format (folio 732, rendered at 300 dpi): the outer brace of the value list is a plain required
// choice with no choice indicators (exactly one alternative) and each SIGN phrase is an optional bracket over a
// required NEGATIVE/POSITIVE choice, so it is factored out here rather than repeated five times.
// OF IS AN OPTIONAL word, on the same evidence as Format 7's and Format 16's: the figure
// underlines SET, CONTENT and TO and leaves OF bare, and §2023:5.2.3 makes an unstressed reserved word optional. CONTENT
// is a reserved token at every edition (CALL … BY CONTENT is COBOL-85) and can never head a dataReference, so
// `SET CONTENT X TO …` stays unambiguous against setToStatement with or without the word.
// The five value words are not reserved below 2014, so each is also a cobolWord alternative under the derived
// reservation gate; that costs this rule nothing, because the words appear here in keyword position where the
// alternative is chosen by token type. The FORMAT itself is introduction-gated at bind (SetContentBinder.BindSetContent →
// ConstructRegistry.Check(SetNumericContent2014)): a parse-level gate would answer a 2002 program with a raw
// ANTLR cascade instead of naming the edition.
setContentStatement
    : SET CONTENT OF? setReceivingIdentifier+ TO setContentValue
    ;

setContentValue
    : (FARTHEST_FROM_ZERO | NEAREST_TO_ZERO) IN_ARITHMETIC_RANGE? setContentSign?
    | (FLOAT_INFINITY | FLOAT_NOT_A_NUMBER | FLOAT_NOT_A_NUMBER_SIGNALING) setContentSign?
    ;

setContentSign
    : SIGN (NEGATIVE | POSITIVE)
    ;

// The printed outer repetition is a named phrase rule, in every FORMAT that prints one.
// §2023:14.9.39.2 gives Format 3 and Format 4 the same printed skeleton (an inner brace `{ name } …` and an outer
// brace around the whole `{ name } … TO { keyword | keyword }` unit with a trailing `…`) and the rendered
// figure (PDF p760 / folio 730) shows both ellipses for Format 4 exactly as it does for Format 3. The grammar
// transcribed Format 3's outer `…` and dropped Format 4's, eighteen lines away in this same file, so
// `SET CF-A TO TRUE CG-A TO FALSE` was `error COBOL0001: unexpected 'TO'` on conforming source.
//   python scripts/spec/cite.py --check 14.9.39.2 "The outer braces enclose the single repeated unit; the trailing"
//   OK  §2023:14.9.39.2   (General formats): Format 4's figure note
// and the repeated unit is a rule, not an inline `( … )+` GROUP. An inline group flattens the phrases into
// one list of `dataReference()` plus one list of `TO()`, which forced the binder (SetAlterBinder.SwitchBindSet) to
// re-derive the grouping by comparing token indices: a hand-written copy of a structure the parser already knew. One phrase rule per
// printed unit gives each group its own node, so the binder loops over groups and the NEXT format that prints an
// outer ellipsis needs no re-assembler at all.
// `PrintedFormatAlternativeDriftTests.EverySetStatementRule_NamesItsRepeatedUnitInsteadOfInliningIt` holds it.

// SET {{mnemonic-name-1}… TO {ON | OFF}}… (COBOL-85 §2023:14.9.39 Format 3, switch-setting)
setSwitchStatement
    : SET refSetSwitchPhrase1=setSwitchPhrase+
    ;

// One printed Format-3 unit: `{ mnemonic-name-1 } … TO { ON | OFF }`. Each receiver is a mnemonic-name: a word
// (§2023:8.3.2.2.16), never a dataReference, so a subscript, reference modification or qualifier on it is no SET
// statement (`SET MYSW (1) TO ON` used to bind the word and drop the suffix; acceptSource and
// displayUpon spell the same slot the same way).
setSwitchPhrase
    : refCobolWord1=cobolWord+ TO (ON | OFF)
    ;

// SET [SIZE OF] data-name-3 TO {integer-2 | arithmetic-expression-5} (ISO §2023:14.9.39 Format 16, COBOL-2023):
// set the current length of a DYNAMIC LENGTH elementary item. SIZE OF is the explicit form (SIZE is a reserved
// token, so it cannot head a dataReference, no ambiguity with setToStatement). The SIZE-OF-absent bare form
// `SET dyn TO n` parses as setToStatement and re-routes at bind via a dynamic-length peek.
// OF IS AN OPTIONAL word: printed folio 732 sets Format 16 as `SET [ SIZE OF ] data-name-3
// TO …` with underline rules under SET, SIZE and TO and none under OF, so `SET SIZE DYN TO 5` is conforming.
setSizeStatement
    : SET SIZE OF? setReceivingIdentifier TO arithmeticExpression
    ;

// One rule for every `SET receivers TO sender` the other rules do not claim by a keyword.
// Formats 1, 5, 7, 8, 9, 14, 16 (bare) and 17 of §2023:14.9.39.2 share the shape `SET { operand } … TO operand`, and
// only the receivers' categories tell them apart, which is SetFormatSelection's question at bind, never the
// parser's. The grammar used to split the shape three ways on the sender (setToValueStatement for an
// arithmeticExpression, setObjectReferenceStatement for an objectReference, setAddressStatement for Format 7),
// and all three could consume `NULL`. After `SET X TO NULL` SLL prediction held the three alternatives at shared
// ATN states with no state owned by one of them, so ANTLR's conflict heuristic stopped and took the lowest,
// setToValueStatement, which needs `AS` or `::` after NULL; the SLL pass bailed at the next token and the whole
// file was parsed again under full LL. That was 75 of the corpus's legal programs, and on the LL pass decision
// setStatement reported 125 context sensitivities. Here the format decision is the sender rule's own, made at
// its left edge: NULL first, so `NULL` alone is the predefinedNull arm and `NULL AS c` / `NULL :: "m"` (an
// object-view or an inline invocation, which §2023:8.4.3.5.3 SR1 refuses at bind) the arithmetic arm, decided by the
// token after NULL. `SetToStatementSllDriftTests` holds that SLL predicts every sender shape without a bail.
//
// The receiving operand is FORMAT 7's printed brace (kb/Work PB450 half 2), rendered, never inherited (specs-private
// PDF p760 / folio 730 at 300 dpi):
//     SET { ADDRESS OF data-name-1 | identifier-5 } … TO identifier-6
// The brace is a plain required choice and the `…` is outside it, so a Format-7 statement carries one or more
// receiving operands, each independently either spelling, while the sender identifier-6 is one operand.
//   python scripts/spec/cite.py --check 14.9.39.2 "repeats the braced receiving operand"
//   OK  §2023:14.9.39.2   (General formats), Format 7's figure note
// The other formats' receivers are `identifier`s, so the one receiver rule is Format 7's superset; a statement that
// spells an ADDRESS phrase (an `ADDRESS OF data-name-1` receiver or a data-address-identifier sender) IS Format 7,
// and SetBinder routes it to PtrBinder by that spelling (SetToStatementCst.SpellsAddressPhrase), so no other
// format ever sees the phrase. §2023:14.9.39.4 GR12 and GR13 ("each … in the order specified") are rules about the list,
// which is why it is one list rather than fixed arities.
// Of is an OPTIONAL word in both positions: the rendered figure rules ADDRESS and TO and
// leaves OF bare, and the sender's phrase is the §2023:8.4.3.11.2 data-address-identifier on folio 140, whose whole
// underline roster is {ADDRESS}. ADDRESS is a reserved token and can never head a dataReference.
setToStatement
    : SET setToReceiver+ TO setToSender
    ;

// One receiving operand of setToStatement: Format 7's brace `{ ADDRESS OF data-name-1 | identifier-5 }`, the
// superset of every other format's identifier receiver. The operand carries its own kind: `ADDRESS()` present is
// data-name-1, the BASED receiver §2023:14.9.39.3 SR18 screens and §2023:14.9.39.4 GR13 assigns to; absent is an identifier,
// which the selected format screens (SR17 and GR12 for Format 7's identifier-5).
setToReceiver
    : (ADDRESS OF?)? refDataReference1=dataReference
    | nonReceivableIdentifier
    ;

// The sending operand of setToStatement, in the order that keeps prediction SLL:
//  * predefinedNull, the predefined address NULL of Format 7 (§2023:14.9.39.3 SR19), the predefined object reference
//    NULL of Format 5, and Formats 8/9/17's NULL; FIRST, so `NULL` alone is never read as the start of an
//    object-view or an inline invocation (the arithmetic arm needs `AS` or `::` after it).
//  * dataAddressIdentifier, Format 7's `ADDRESS OF identifier` sender. The one §2023:8.4.3.11 rule,
//    not an inline `ADDRESS OF?` spelling: §2023:8.4.3.11 is an IDENTIFIER format, and a second copy of it is how the CALL
//    argument list came to have none. The receiving `ADDRESS OF data-name-1` above is deliberately not that rule,
// Annex D: "the ADDRESS OF phrase in the receiving operand of a SET statement is not considered a
//    data-address-identifier" (§2023:8.4.3.11.3 SR5 forbids one as a receiving operand).
//  * arithmeticExpression, everything else: a literal, an expression, and every identifier format the expression
//    tier carries (a data reference, a function-identifier, an inline invocation, an object-view, SELF / SUPER),
// which SetSenders.Classify reads once. It already derives every objectReference shape but the
//    bare NULL, so an objectReference arm after it could never be chosen: the arithmetic-before-object order that
//    kb/Work PB450 made load-bearing is kept by there being no second arm to order.
setToSender
    : predefinedNull
    | dataAddressIdentifier
    | arithmeticExpression
    ;

// SET {{condition-name-1}… TO {TRUE | FALSE}}… (COBOL-85; §2023:14.9.39 Format 4, condition-setting, the FALSE
// arm is a COBOL-2002 addition, gated recognition-first on the FALSE_ token by VersionConformancePass).
// The outer repetition and the phrase rule are the Format-3 twin's, for the reason written above setSwitchStatement.
setBooleanStatement
    // §1985:VI.6.23.2 prints Format 4 with no outer ellipsis; the version pass refuses a second phrase at --std 85
    // (set-condition-repeated-2002):
    // audit:repeated-word TRUE decided-by ProcedureConstructGate.CheckSetBooleanStatement at 1985
    : SET setConditionPhrase+
    ;

// One printed Format-4 unit: `{ condition-name-1 } … TO { TRUE | FALSE }`. §2023:14.9.39.4 GR8 ("If multiple
// condition-names are specified, the results are the same as if a separate SET statement had been written for
// each condition-name-1") is why the binder may flatten the phrases into one ordered list of stores.
setConditionPhrase
    : refDataReference1=dataReference+ TO (TRUE_ | FALSE_)
    ;

// SET { identifier-12 } … TO ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }:
// ISO §2023:14.9.39.2 Format 8 (function-pointer-assignment) with the §2023:8.4.3.12 function-address-identifier as its
// sender. Format 8's own printed figure (folio 730) is just `SET { identifier-12 } … TO identifier-13` with no
// choice indicators, so the plain Format 8 (`SET fp1 fp2 TO fp3`, `SET fp TO NULL`) needs no rule of its own:
// setToStatement parses those shapes and SetBinder re-routes on the receiver's category, exactly as Format 9 does. What needs a rule is the sender: §2023:8.4.3.12.2 prints
// `ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }`, and that phrase appears nowhere else in
// the grammar. kb/Work PB452 + PB817.
// OF IS AN OPTIONAL word (kb/Work PB695 family): the rendered §2023:8.4.3.12.2 figure underlines ADDRESS and
// FUNCTION and NOT OF, so §2023:8.3.2.4.3 makes `SET FP TO ADDRESS FUNCTION FPROTO` conforming source.
// One dataReference operand covers both braced arms: function-prototype-name-1 is a user-defined word and
// identifier-1 is a data item reference, and the two are told apart at bind (§2023:8.4.3.12.3 SR1/SR2), where the
// REPOSITORY function-specifier table and the item's category are both facts. FUNCTION is a reserved token and
// can never head a dataReference, so this rule cannot be claimed by setToSender's data-address-identifier arm.
// There is no literal-1 arm, and that is measured, not an omission: §2023:8.4.3.13's PROGRAM twin prints three
// operands including literal-1 and §2023:8.4.3.12's FUNCTION figure prints only two.
// identifier-1 IS ANY IDENTIFIER FORMAT (§2023:8.4.3.1.3 SR1: "whenever the format for an identifier allows another
// identifier to be specified, that other identifier may be any of the formats for an identifier"), so the operand
// is its own rule, as the PROGRAM twin's is, and admits a function-identifier and an inline method invocation
// beside the data reference, the Format 1 and Format 4 pairing InlineMethodInvocationOperandDriftTests
// holds. The keyword-omitted function form (§2023:8.4.3.2.3 SR2) is already a dataReference and is told apart at bind.
// A sending-only position: the receiving list is the `dataReference+` before TO, never this rule.
setFunctionAddressStatement
    : SET setReceivingIdentifier+ TO functionAddressIdentifier
    ;

// SET { identifier-7 } … TO program-address-identifier: ISO §2023:14.9.39.2 Format 9 (program-pointer-assignment)
// with the §2023:8.4.3.13 program-address-identifier as its sender. Format 9's own printed figure is just
// `SET { identifier-7 } … TO identifier-8` with no choice indicators, so the plain Format 9
// (`SET pp1 pp2 TO pp3`, `SET pp TO NULL`) needs no rule of its own: setToStatement parses those shapes and
// SetBinder re-routes on the receiver's category. What
// needs a rule is the sender, and §2023:8.4.3.13.2's phrase appeared nowhere in this grammar: the
// only route into a program-pointer was setEntryStatement's `TO ENTRY`, a Micro Focus / IBM vendor spelling
// whose words are in no ISO general format, so the STANDARD spelling was a bare parse error at every edition
// while the extension was the only way in.
// PROGRAM is a reserved token and can never head a dataReference, so setToSender's `ADDRESS OF identifier` arm
// cannot claim this shape. Gate: COBOL-2002 (the program-pointer family's edition, usage-program-pointer-2002).
setProgramAddressStatement
    : SET setReceivingIdentifier+ TO programAddressIdentifier
    ;

// ALLOCATE statement (COBOL-2002 §2023:14.9.3): obtain dynamic storage, returned as a managed data-pointer.
//   ALLOCATE n CHARACTERS [INITIALIZED] [RETURNING p] (allocate n bytes, return the pointer
//   ALLOCATE based-item   [INITIALIZED] [RETURNING p]) allocate storage for a BASED item, set its address
allocateStatement
    : ALLOCATE arithmeticExpression CHARACTERS INITIALIZED? (RETURNING receivingIdentifier)?
    | ALLOCATE refDataReference1=dataReference INITIALIZED? (RETURNING receivingIdentifier)?
    ;

// FREE statement (COBOL-2002 §2023:14.9.15): release storage previously ALLOCATEd; set each data-pointer to NULL.
freeStatement
    : FREE refDataReference1=dataReference+
    ;

// SET dataReference+ UP/DOWN BY arithmeticExpression (COBOL-85 §2023:14.9.39 Format 2)
setIndexStatement
    : SET setReceivingIdentifier+ ( UP | DOWN ) BY arithmeticExpression
    ;

// ==========================================
// ACCEPT (§2023:14.9.1)
// ==========================================

// Formats 1 (device), 2 (temporal) and 3 (screen, §2023:14.9.1.2, Annex A.4.2 item 1). The MINIMAL shape of
// format 3, `ACCEPT screen-name-1`, is token-identical to the format-1 device ACCEPT: the binder's screen-name
// test tells them apart. The positioning phrase lives in CobolScreen.g4; the exception phrases are the
// statement's own `conditionalPhrases`, printed independently of it (see screenPositionPhrase).
acceptStatement
    : ACCEPT receivingIdentifier (FROM refAcceptSource1=acceptSource)? screenPositionPhrase? conditionalPhrases END_ACCEPT?   // END-ACCEPT: 2002+ (gated in VersionConformancePass)
    ;

// The FORMAT-1 slot is a word, NOT A dataReference. §2023:14.9.1.2 Format 1 prints
// `ACCEPT identifier-1 [ FROM mnemonic-name-1 ]`, and a mnemonic-name "identifies an implementor-defined
// device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word, with no data description to subscript or
// reference-modify and no qualified format in §2023:8.4.2.2.2. The arm used to be `dataReference`, which admits
// `cobolWord dataReferenceSuffix*`, and the binder read only the word, so `ACCEPT X FROM MYIN (1)`,
// `FROM MYIN (1:1)` and `FROM MYIN OF WS-G` compiled clean and the suffix vanished. `displayUpon` and
// `setSwitchPhrase` spell the same printed slot the same way: the three mnemonic-name-1 positions whose
// grammar can tell a mnemonic from an identifier (WRITE ADVANCING cannot, its mnemonic arm shares
// identifier-2's `dataReference`, so SequentialIoBinder.MnemonicOperand refuses the suffix there instead).
acceptSource
    : DATE YYYYMMDD
    | nnDate1=DATE
    | nnTime1=TIME
    | DAY YYYYDDD
    | nnDay1=DAY
    | nnDayOfWeek1=DAY_OF_WEEK
    | refCobolWord1=cobolWord
    ;

// ==========================================
// DISPLAY (§2023:14.9.11)
// ==========================================

// An operand may be a function-identifier (ISO §2023:8.4.4.1, an identifier includes a function-identifier;
// §2023:14.9.11.2 identifier-1): DISPLAY FUNCTION EXCEPTION-STATUS is the EC model's canonical interrogation shape.
// functionCall starts with the FUNCTION token, so the alternative is unambiguous.
// Format 2 (screen, §2023:14.9.11.2, Annex A.4.2 item 9) is told from format 1 as ACCEPT format 3 is.
// The operand loop must stop at the positioning phrase. `DISPLAY SG COLUMN 5` used to bind as a
// THREE-operand device DISPLAY because COL/COLS/COLUMN/COLUMNS are cobolWord alternatives while AT/LINE are
// not: the same construct produced two different non-diagnoses (GR-14.9.11.4-16).
// `{!screenPositionAhead()}?` closes it, honouring reservedHere for COL/COLS/COLUMNS, which are §2023:8.9
// reserved only from 2002 (AT, LINE and COLUMN are reserved at every edition).
//
// And the first operand is deliberately unguarded, which is the whole difference between this rule and
// the one that shipped. Guarding EVERY iteration of a `( … )+` loop leaves a DISPLAY whose first token is a
// positioning word with no viable reading at all, so the rule dies on a raw `COBOL0001: failed predicate`.
// The argument for guarding it ("none of them can legally be a DISPLAY operand, so nothing legal is lost")
// is true of legal source and misses that illegal source must still reach its named diagnostic:
// `01 COLUMN PIC 9.` … `DISPLAY COLUMN.` is a §2023:8.3.2.1 rule-1 violation whose answer is COBOL0901 from
// the §2023:8.9 funnel, and the guard turned that into an unexplained parse error at every edition
// (ReservedWordPositionConformanceTests.DataItemNamedColumn_Rejected0901_EvenAt85; the memory is
// `left_edge_predicates`). Requiring one operand unconditionally and guarding only the continuation keeps
// both answers: `DISPLAY COLUMN.` binds COLUMN as a dataReference and the funnel names it, while
// `DISPLAY SG COLUMN 5` still takes SG as its one operand and hands COLUMN 5 to screenPositionPhrase.
// The exception phrases are the statement's own `conditionalPhrases`, independent of the positioning phrase as the
// printed Format 2 has them; which DISPLAY a phrase belongs to is ConditionalPhraseAssociation's
// §2023:14.5.3.3 decision, where the operand arms written here (a literal, a function-identifier, an inline invocation, a
// second operand) and UPON / NO ADVANCING are the selectors that rule Format 2 out.
// The operand SET is `sendingOperand`'s, written inline on purpose. Naming the rule parses every
// legal DISPLAY identically, but it moves the error-recovery boundary: `DISPLAY COLUMN.` / `DISPLAY COLS.` (a data
// item named by a word the edition reserves) then count one to three more syntax errors on the way to the §2023:8.9
// funnel's named diagnostic. A unification that changes a parse is not a unification, so the set stays here until
// that recovery is settled; SendingOperandDriftTests names this rule as its one recorded exemption.
// Its arms keep sendingIdentifier's order: dataReference before objectView (`P OF U AS C` is the property P of the view).
displayStatement
    : DISPLAY (inlineMethodInvocation | addressIdentifier | refDataReference1=dataReference | objectView | selfAndSuper | literal | functionCall)
      ({!EditionWords.screenPositionAhead()}? (inlineMethodInvocation | addressIdentifier | refDataReference2=dataReference | objectView | selfAndSuper | literal | functionCall))*
      displayUpon? displayNoAdvancing? screenPositionPhrase? conditionalPhrases END_DISPLAY?
    ;

displayUpon
    : UPON refCobolWord1=cobolWord
    ;

displayNoAdvancing
    : WITH? NO ADVANCING
    ;

// ==========================================
// GOBACK (§2023:14.9.18)
// ==========================================

// The tail is a choice-indicator GROUP, not an ordered AT-MOST-ONE STACK. §2023:14.9.18.2's
// printed figure (PDF page 661 / printed folio 631, rendered at 300 dpi) encloses `raising-phrase` and
// `status-phrase` in a bracket carrying choice indicators (the pair of `|` bars just inside `⎡ … ⎤`) and
// §2023:5.2.6.4 reads that as "zero or more of the alternatives … but any single alternative may be specified only
// once", with "The alternatives may be specified in any order." The rule used to be `(raisingPhrase |
// statusPhrase)?`, which is the FALSELY-RESTRICTIVE reading: `GOBACK RAISING EXCEPTION EC-USER-X WITH ERROR
// STATUS 5` and its reverse were both rejected as syntax errors. `*` expresses "zero or more, any order"; the
// "each at most once" half is §2023:5.2.6.4's and is screened at bind (GobackBinder.DecodeGobackPhrases →
// ChoiceIndicators.AtMostOnce), because a grammar cannot say it without enumerating the orderings.
//
// RETURNING / GIVING IS an extension, and §2023:14.9.18.2 contains no such phrase: the figure above has exactly
// two alternatives. It is kept (the `goback-returning` registry row records the latitude and its authority);
// what it may not do is cite a GOBACK clause as if the standard printed it.
gobackStatement
    : GOBACK ((RETURNING | GIVING) refDataReference1=dataReference)? (raisingPhrase | statusPhrase)*
    ;

// ==========================================
// RAISE / RESUME + the RAISING phrase (EC model, ISO §2023:14.9.29 / §2023:14.9.33 / §2023:14.9.18; 2002+)
// ==========================================
// UNgated alternatives by design: the statements parse at every edition and the binder issues the targeted
// not-in-this-edition diagnostic at --std 85 (a no-viable-alternative parse error names nothing, the
// four-compilers rule wants the edition named).

// RAISE {EXCEPTION exception-name-1 | identifier-1} (ISO §2023:14.9.29.2). The exception-name is a cobolWord:
// EC names are an OPEN set (EC-USER-*/EC-IMP-*, §2023:14.6.13.1.1), so name validation is the binder's (SR1/SR2).
// RAISE identifier-1 takes objectReference (not bare dataReference) so SR2's "NULL and SUPER shall not
// be specified" gets a targeted diagnostic instead of a parse error, and RAISE SELF (legal) parses
// (§2023:14.9.29.3 SR2).
raiseStatement
    : RAISE (EXCEPTION nnCobolWord1=cobolWord | objectReference)
    ;

// RESUME [AT] {NEXT STATEMENT | procedure-name-1} (ISO §2023:14.9.33.2, AT is an OPTIONAL word: it is not
// underlined in the general format, so `RESUME NEXT STATEMENT` / `RESUME procedure-name` are legal too).
resumeStatement
    : RESUME AT? (NEXT STATEMENT | refProcedureName1=procedureName)
    ;

// RAISING {EXCEPTION exception-name-1 | identifier-1 | LAST EXCEPTION} (ISO §2023:14.9.18.2 / §2023:14.9.14.2 F2) —
// the one raising-phrase rule GOBACK and EXIT PROGRAM share.
// The second `EXCEPTION` is an OPTIONAL word. Measured on the printed figures at 300 dpi,
// PDF page 661 (GOBACK, folio 631) and PDF page 653 (EXIT Format 2, folio 623): `RAISING`, `LAST` and the
// FIRST `EXCEPTION` are underlined; the `EXCEPTION` after `LAST` is NOT, and §2023:5.2.3 makes a non-underlined
// uppercase word an optional word. `GOBACK RAISING LAST.` and `EXIT PROGRAM RAISING LAST.` are therefore legal
// and were rejected outright. §2023:7.3.21.4 GR2 is third-party evidence inside the standard: the PROPAGATE rule
// writes the phrase back as "as though a GOBACK RAISING LAST statement were executed".
// identifier-1 is the object-reference operand rule, not a bare `dataReference`: §2023:14.9.18.3 SR4 /
// §2023:14.9.14.3 SR5 ask "Identifier-1 shall be an object reference", a CLASS question §2023:8.4.3.1.3 SR1 lets any identifier
// format answer, SELF, an object-view, an inline invocation or a function returning one, exactly the operand RAISE's
// identifier-1 is. RaisingBinder.EcBindRaising binds it through the same door RAISE does (OoBindComputedObjectReference).
raisingPhrase
    : RAISING (EXCEPTION nnCobolWord1=cobolWord | LAST EXCEPTION? | objectReference)
    ;

// The PROCEDURE DIVISION header RAISING phrase (ISO §2023:14.2.1), measured off the printed diagram (PDF page 557,
// printed folio 527):
//
//     RAISING { exception-name-1                    } …
//             { [ FACTORY OF ] object-class-name-1  }
//             { interface-name-1                    }
//
// Each element is a tuple, not a word. This rule used to read `RAISING cobolWord+` (one
// axis) so `RAISING FACTORY OF C` died on FACTORY's §2023:8.9 reservation (COBOL0901) and the binder had only a
// name, never the FACTORY phrase that §2023:14.9.18.3 SR4a/SR4c and §2023:14.9.14.3 SR5a/SR5c compare against the
// identifier's description. FACTORY is underlined (required when its bracket is taken); OF is NOT, so it is an
// optional word (§2023:5.2.3). The three alternatives are all one cobolWord in the grammar (an exception-name, a
// class-name and an interface-name cannot be told apart without the EC catalog and the REPOSITORY scope) so
// the partition is the binder's (RaisingPhrase.Partition, the one partition every header arm calls); FACTORY is
// the only axis the grammar can see, and it is kept.
raisingClause
    : RAISING refRaisingTarget1=raisingTarget+
    ;

raisingTarget
    : FACTORY OF? refCobolWord1=cobolWord          // object-class-name-1 with its optional phrase; SR8 of §2023:14.2.2 is the binder's
    | refCobolWord2=cobolWord                      // exception-name-1 | object-class-name-1 | interface-name-1 — §2023:14.2.2 SR7/SR8/SR9
    ;
