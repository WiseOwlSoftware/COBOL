// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// ══════════════════════════════════════════════════════════════════════════════════════════════════════════
// The VALIDATE facility's data division syntax (Annex A.4.14; ISO/IEC 1989:2002 §14.8.46 and §13.16, a required
// element at 2002 by §2002:3.1.1): the §2023:13.16.2 "validation-clauses" group of the data description entry and
// the §2023:13.18.63 format-5 content-validation tail of a level-88 VALUE clause. The VALIDATE statement
// (CobolProcedure.g4) reads every clause here; the binder captures them with their entry
// (ClauseFacts.ValidationClauses), ValidateBinder screens their syntax rules and binds each statement's stages,
// and ValidateEmitter lowers them.
//
// Every rule transcribes its printed general FORMAT exactly, every printed keyword an arm. A keyword the arms
// omit falls to `cobolWord`, which refuses a §2023:8.9-reserved word, so the parse would fail with a false
// COBOL0901 "is a reserved word" on legal source. ValidationGrammarDriftTests derives each rule's keywords from its
// cited general format in specs/ISO_COBOL_2023.md on every run, so the next omission fails there.
//
// The NAME slot is a different position, and these rules must not disturb it: `01 DESTINATION PIC X.` (the word
// in a NAME slot) draws COBOL0901 "'DESTINATION' is a reserved word", which is correct there and has to keep
// firing. `conformance:cases/_unassigned/declined-validate-entry-name-still-0901` pins it.
//
// No rule here is edition-gated: the union grammar spells the facility at every edition. The
// VALIDATE facility is a COBOL-2002 introduction, and its data description syntax does not exist at COBOL-85. Below
// 2002 `VersionConformancePass` names that edition on RECOGNITION (COBOL0900; the construct catalogue row
// `validation-clauses-2002`; ValidationConstructGate.CheckValidationClause and VisitValidateValidPhrase). That is D7 (design
// §1.1): the parse reads the edition only for §2023:8.9 word status, and every construct gate is the post-bind
// pass's. Until PB5007 both entries into this file sat behind {is2002()}? predicates, which kb/Work PB2291 split in
// two: (a) word status, for the arms whose leading word is a §2023:8.9 user-defined word below 2002 (DEFAULT,
// PRESENT, VALIDATE-STATUS, VAL-STATUS and the VALID phrase), and (b) a construct gate, a D7 defect, for CLASS,
// DESTINATION, INVALID and VARYING, which are reserved at every edition (measured against
// tests/version-matrix/reserved-words.json; CLASS because §2023:12.3.7's SPECIAL-NAMES CLASS clause has always
// existed). Both made a COBOL-85 program draw a generic COBOL5506 or COBOL1941 where the edition should be named.
// Reason (a) needs no predicate: the token-level reservation gate (Parsing/ReservationGateRewriter.cs)
// retypes every occurrence of a declared free word to a user-defined word, so `01 DEFAULT PIC X.` at
// COBOL-85 keeps its name and no arm here can take a later DEFAULT of that program, while an undeclared free word in
// a clause position has no user-word reading to keep. The witnesses are
// OptionalFacilityTests.ValidationClauseWords_AreLegalNamesAt85 (names in the entry-name slot, a KEY list, a
// symbolic-character VALUE operand) and ValidationClausesAt85_AreRefusedByTheirEdition.
// ══════════════════════════════════════════════════════════════════════════════════════════════════════════

parser grammar CobolValidation;

options {
    tokenVocab = CobolLexer;
}

// ── A.4.14 item list, the DATA DIVISION half: the §2023:13.16.2 "validation-clauses" group of the data
//    description entry, plus the §2023:13.18.63 format-5 content-validation entry (hooked into valueClause,
//    not here, because it is a tail of the VALUE clause rather than a clause of its own).
//
//    ⚖ The §2023:13.18.11 CLASS clause is here by owner decision, 2026-09-02: it belongs
//    to the VALIDATE facility. It was held out until then because Annex A.4 never lists it (not under A.4.14, not
//    anywhere) and it is the only clause of the group carrying no "obsolete feature" NOTE, so two readings
//    were open and neither is decidable from the text: if the clause is not optional, A.4.1 obliges us to
//    ACCEPT `CLASS IS NUMERIC` whether or not the facility is claimed. The owner decided the other way,
//    on the ground the §2023:13.16.2 group itself supplies: the printed Format-1 `validation-clauses` block opens
//    with `[ class-clause ]` and its meta-language table maps class-clause → "13.18.11, CLASS clause"
//    (rendered, PDF p394 / folio 364, not read from the OCR alone), and §2023:13.18.11.1 gives the clause no
//    content outside the module: "The CLASS clause specifies a range of values for each character of a data
//    item, to be checked during the content validation stage of the execution of a VALIDATE statement."
//    A.4.1's second sentence carries the licence to an optional element's unlisted associated rules.
// The operand alternation is its own rule, and that is load-bearing, not COSMETIC. VersionConformancePass
// names a clause by its LEADING TERMINAL RUN (ValidationConstructGate.ClauseName: the terminals before the first sub-rule) when
// the introduction gate refuses it below 2002. CLASS is the first clause of the group whose operands are reserved
// words rather than sub-rules, so inlining `CLASS IS? (NUMERIC | ALPHABETIC | …)` would make the derived name
// "CLASS NUMERIC" / "CLASS ALPHABETIC": a diagnostic that renames the clause after whatever the user wrote. A
// sub-rule is also the faithful transcription: the printed format's braces are a group, exactly as
// validateVaryingSpec and validateStatusStage already are.
// `OptionalFacilityTests.ClassClauseAt85_IsNamedByItsClauseWord_NotByItsOperand` pins the consequence.
// Where this is HOOKED IN. `CobolData.g4`'s `dataDescriptionClause` carries `| validationClause` as its
// alternative before the error production. It carries no edition predicate; the file header says why. Stated
// once, there; do not restate it here.
validationClause
    : validateClassClause
    | validateDefaultClause
    | validateDestinationClause
    | validateInvalidClause
    | validatePresentWhenClause
    | validateVaryingClause
    | validateStatusClause
    ;

// ISO §2023:13.18.11.2 — CLASS IS { NUMERIC | ALPHABETIC | ALPHABETIC-LOWER | ALPHABETIC-UPPER | BOOLEAN |
//                              alphabet-name-1 | class-name-1 }
// rendered (PDF p412 / folio 382): CLASS and the five class-name keywords are underlined; is is not (§2023:5.2.3
// optional word); the braces are a plain required choice with no choice indicators, exactly one alternative.
// Every printed keyword is an arm, BOOLEAN included. BOOLEAN has a lexer token and is
// reserved at 2002+, so cobolWord does not admit it there: without its own arm the parse fails at the operand
// and the error listener answers COBOL0901 ("'BOOLEAN' is a reserved word ... cannot be used as a user-defined
// word"), a FALSE statement, since §2023:13.18.11.2 prints BOOLEAN as the clause's own keyword. The same mechanism
// hit FORMAT in validateStatusStage and the class condition's BOOLEAN.
// ValidationGrammarDriftTests.EveryPrintedKeyword_IsAnArmOfItsRule derives each rule's keywords from its cited
// general format in specs/ISO_COBOL_2023.md on every run, so the next omission fails there.
// This IS NOT THE CLASS CONDITION'S LIST. §2023:13.18.11.2's brace group and §2023:8.8.4.4.2's are different formats
// of different constructs that happen to share four keywords: `className` (Core/CobolExpressions.g4) is the
// condition's one list, and ClassConditionTableDriftTests exempts this rule BY NAME with that reason.
validateClassClause
    : CLASS IS? refValidateClassOperand1=validateClassOperand
    ;

// The printed brace group. alphabet-name-1 and class-name-1 are user-defined words (§2023:8.9 reserves neither),
// so they ride cobolWord; the five keywords are reserved at every edition the clause exists in and need
// explicit arms because cobolWord does not admit them. Order follows the printed column.
validateClassOperand
    : nnNumeric1=NUMERIC
    | nnAlphabetic1=ALPHABETIC
    | nnAlphabeticLower1=ALPHABETIC_LOWER
    | nnAlphabeticUpper1=ALPHABETIC_UPPER
    | nnBoolean1=BOOLEAN
    | nameCobolWord1=cobolWord
    ;

// ISO §2023:13.18.17.2 — DEFAULT IS { literal-1 | identifier-1 | NONE }. NONE is a §2023:8.10 context-sensitive word
// ("DEFAULT clause") with no token of its own, so the keyword is recognized by its spelling (defaultNoneWord, listed before
// the sending operand that would also take it). IS is not underlined in the printed format (an optional word, §2023:5.2.3).
// Otherwise the operand is a sending operand of a MOVE to the subject of the entry (§2023:13.18.17.3 SR2): the one sendingOperand.
validateDefaultClause
    : DEFAULT IS? (defaultNoneWord | sendingOperand)
    ;

defaultNoneWord
    : {Words.wordAhead("NONE")}? IDENTIFIER
    ;

// ISO §2023:13.18.18.2: DESTINATION IS { identifier-1 } … (DESTINATION underlined, IS not).
validateDestinationClause
    : DESTINATION IS? refDataReference1=dataReference+
    ;

// ISO §2023:13.18.31.2: INVALID WHEN condition-1 (both words underlined). §2023:13.16.2 prints this clause inside a
// `{ … } …` repetition group, so an entry may carry several.
validateInvalidClause
    : INVALID WHEN condition
    ;

// ISO §2023:13.18.41.2 FORMAT 2 (validation): PRESENT WHEN condition-2. Format 1 (report-writer) has the same
// spelling and is supported (Annex A.4.11 item 14; §5 records report writer as Partial with it implemented):
// the two are told apart by where they are written, not by how, so format 1 keeps its own rule
// (reportPresentWhenClause, CobolReportWriter.g4) and this arm reaches only data description entries.
validatePresentWhenClause
    : PRESENT WHEN condition
    ;

// ISO §2023:13.18.64.2: VARYING { data-name-1 [ FROM arith-1 ] [ BY arith-2 ] } … The report-writer leg is the
// same shape and is supported (A.4.11 item 20 / reportVaryingClause); same split as PRESENT WHEN.
validateVaryingClause
    : VARYING defValidateVaryingSpec1=validateVaryingSpec+
    ;

validateVaryingSpec
    : defCobolWord1=cobolWord (FROM arithmeticExpression)? (BY arithmeticExpression)?
    ;

// ISO §2023:13.18.62.2 — { VALIDATE-STATUS | VAL-STATUS } IS { identifier-1 | literal-1 }
//                   WHEN { ERROR | NO ERROR } [ ON { |FORMAT| |CONTENT| |RELATION| } ] FOR { identifier-2 } …
// §2023:13.18.62.3 SR9: the two leading words are equivalent ("The words VAL-STATUS and VALIDATE-STATUS are
// equivalent"). The printed ON group carries choice indicators (§2023:5.2.6.4, "one or more of the alternatives
// contained within the choice indicators shall be specified, but any single alternative shall be specified
// only once", "in any order"), which is why the stage list is a repetition rather than a single alternation.
// The loop terminates on FOR, a hard token.
//
// FORMAT, CONTENT and RELATION are keywords here, all three are underlined in §2023:13.18.62.2's printed
// diagram (keywords, §2023:5.2.2, "shown in uppercase and underlined"), NOT user-defined words, so each
// needs an arm that survives the §2023:8.9 reservation gate on cobolWord. That gate enforces
// §2023:8.3.2.1 SR1 ("Reserved words shall not be used as user-defined words or system-names") by removing a
// reserved word's cobolWord alternative at the editions that reserve it, so a keyword slot that borrows
// cobolWord is broken by construction there. FORMAT is §2023:8.9-reserved from 2002 and does have a lexer
// token (CobolLexer.g4 FORMAT, serving the FD FORMAT clause §2023:13.18.24), so it gets its own arm, the CONTENT
// precedent in this rule and the validateClassOperand precedent above; riding cobolWord made `ON FORMAT …` a
// parse error at 2002+ with a FALSE "'FORMAT' is a reserved word". RELATION arrives through the cobolWord arm:
// §2023:8.10 makes it context-sensitive ("VALIDATE-STATUS clause"), so it is reserved at no edition, has no lexer
// token and arrives as IDENTIFIER. ValidationClauseScreen.ScreenStatus reads that arm's word and refuses any word but
// RELATION (COBOL9097), and refuses a stage written twice (§2023:5.2.6.4).
//
// WHEN IS AN OPTIONAL word (§2023:8.3.2.4.3), so `VALIDATE-STATUS IS "E" ERROR FOR X` is
// conforming source (conformance:cases/_unassigned/pb695-validate-status-no-when). Measured on printed page 543 / folio 513: WHEN's box
// 312.75-343.36 has no horizontal rule in its band, and neither does IS (already optional here), while ERROR
// (93.3%), NO (83.5%) and ON (83.5%) all carry one. ERROR stays the required anchor of the phrase.
// When is underlined in the VALUE clause's format 5 (§2023:13.18.63.2), whose `[ WHEN condition-1 ]` is a
// different phrase on a different page: validateValidPhrase below keeps VALUE's WHEN required. Two formats,
// two verdicts, both measured.
// The first operand is a sending operand of a MOVE to the subject of the entry (§2023:13.18.62.3 SR1): the one sendingOperand.
validateStatusClause
    : (VALIDATE_STATUS | VAL_STATUS) IS? sendingOperand
      WHEN? NO? ERROR (ON nnValidateStatusStage1=validateStatusStage+)? FOR refDataReference1=dataReference+
    ;

validateStatusStage
    : nnContent1=CONTENT
    | nnFormat1=FORMAT
    | nnCobolWord1=cobolWord      // RELATION (§2023:8.10 context-sensitive, no token, arrives as IDENTIFIER)
    ;

// ISO §2023:13.18.63.2 FORMAT 5 (content-validation-entry), the tail that turns a level-88 VALUE list into a
// content-validation entry: [ IS | ARE ] { INVALID | VALID } [ WHEN condition-1 ]. Hooked onto valueClause's
// condition-name arm, so the literal/THRU list ahead of it is the arm the supported formats 1/3/4 already
// parse. §2023:13.16.2 Format 4 (`88 [ condition-name-2 ] value-clause .`) makes the condition-name OPTIONAL in
// this format; the entry-name slot is already optional in dataDescriptionEntry, so no change is needed for it.
validateValidPhrase
    : (IS | ARE)? (VALID | INVALID) (WHEN condition)?
    ;
