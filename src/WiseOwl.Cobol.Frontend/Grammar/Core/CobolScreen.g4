// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

// SCREEN SECTION, the clauses of the screen description entry, and the three screen statement formats
// (ACCEPT format 3, DISPLAY format 2, SET format 6): the screen module, ISO/IEC 1989:2023 Annex A.4.2.
// Imported by CobolParserCore.g4, so it has no options block of its own.
//
// The module is implemented from COBOL-2002. The rules below are the printed
// general formats; ScreenSectionBinder holds the syntax rules of the entry and its clauses, and AcceptDisplayBinder and
// SetBinder tell the screen format of a statement from its device format: `DISPLAY screen-name-1` and `ACCEPT screen-name-1`
// are the same tokens as the device formats, and only the declaration of the name tells them apart. At
// COBOL-85 the construct catalogue refuses each construct by name (COBOL0900).

parser grammar CobolScreen;

options {
    tokenVocab = CobolLexer;
}

// ==========================================
// SCREEN SECTION (ISO 2002 §2023:13.9)
// ==========================================

// §2023:13.9.2 prints `SCREEN SECTION. [ constant-entry | screen-description-entry ] …`: a constant entry
// (§2023:13.10) may stand among the screen description entries, as it does among a report's (CobolReportWriter.g4's
// reportDescriptionEntry). Without the alternative `01 K CONSTANT AS 5.` would draw a syntax error instead of the section's
// named refusal; DataBinder binds the constant as the report host does, so a reference to it is not "undefined".
screenSection
    : SCREEN SECTION DOT (constantEntry | screenDescriptionEntry)*
    ;

// level-number [ entry-name-clause ] [ clause ] ... .  (§2023:13.17.2; §2023:13.17.3 SR1: "If the entry-name clause is specified,
// only the screen-name format or filler format may be specified"). The entry-name clause is §2023:13.18.20, the same rule as
// the data and report group description entries' (§2023:13.18.20.4 GR1: "The word FILLER may be used to name a data, report,
// or screen item"), so the screen arm reads `dataName` like CobolReportWriter.g4's reportGroupEntry. A
// screen-name rule of its own (`cobolWord | FILLER`) would admit no reservation-gated word, so `01 SCREEN LINE 1.` would leave
// constantEntry as the section loop's one surviving alternative and draw "expected CONSTANT" where WORKING-STORAGE names
// §2023:8.9 with the funnel's COBOL0901. The name slot yields to the clause a reserved word begins (entryNameHere):
// the clause list is its own rule, screenDescriptionBody, followed by the period alone
// (ReadingParsesFollowDriftTests), so the predicate's probe reads exactly the entry's clauses.
screenDescriptionEntry
    : levelNumber ({Readings.entryNameHere(RULE_screenDescriptionBody)}? defDataName1=dataName)? screenDescriptionBody DOT
    ;

screenDescriptionBody
    : screenClause*
    ;

screenClause
    : screenLineClause
    | screenColumnClause
    | screenBlankClause
    | screenEraseClause
    | screenBellClause
    | screenBlinkClause
    | screenHighlightClause
    | screenLowlightClause
    | screenReverseVideoClause
    | screenUnderlineClause
    | screenForegroundColorClause
    | screenBackgroundColorClause
    | screenAutoClause
    | screenSecureClause
    | screenFullClause
    | screenRequiredClause
    | pictureClause
    | screenFromClause
    | screenToClause
    | screenUsingClause
    | valueClause
    | blankWhenZeroClause
    | justifiedClause
    | signClause
    | occursClause
    | usageClause
    | globalClause
    ;

// LINE NUMBER IS [PLUS | + | MINUS | -] {identifier-1 | integer-1}   (ISO §2023:13.17.2 formats 1 and 2, §2023:13.18.35.2
// format 2; the same in §2002:13.15.1 and §2014:13.17.1). On the printed page (PDF page 431 = §2023:13.17.2) NUMBER and is are
// not underlined, so both are optional words, and the four-way sign group is a bracket.
// PLUSWORD is the reserved word PLUS; PLUS and MINUS are the symbols + and -. The word MINUS has no lexer token (§2023:8.9
// reserves it from 2002, and the reserved-word funnel holds it), so it arrives as an IDENTIFIER and the alternative is taken
// by its text alone (wordAhead). Any other word at that place is identifier-1: in `LINE WS-LINE AUTO` the word WS-LINE is the
// operand and AUTO the next clause.
screenLineClause
    : LINE NUMBER? IS? ({Words.wordAhead("MINUS")}? IDENTIFIER | PLUS | PLUSWORD | MINUS)? (refDataReference1=dataReference | integerLiteral)
    ;

// {COLUMN | COL} NUMBER IS [PLUS | + | MINUS | -] {identifier-2 | integer-2}   (ISO §2023:13.17.2, §2023:13.18.14.2 format 2).
// "COLUMN, COL, COLUMNS, and COLS are synonyms" (§2023:13.18.14.3 SR1, a rule of all formats).
screenColumnClause
    : (COLUMN | COL | COLUMNS | COLS) NUMBER? IS? ({Words.wordAhead("MINUS")}? IDENTIFIER | PLUS | PLUSWORD | MINUS)? (refDataReference1=dataReference | integerLiteral)
    ;

// BLANK {LINE | SCREEN}   (§2023:13.18.7.2). Format 2 of the entry (elementary) prints both and format 1 (group) BLANK SCREEN
// alone. Which format an entry has is a fact of the level-numbers that follow it, so ScreenSectionBinder holds that rule for
// this clause and for every clause format 1 does not print (COBOL9773).
screenBlankClause
    : BLANK (LINE | SCREEN)
    ;

// ERASE {[END] [OF] {LINE | SCREEN} | EOL | EOS}   (§2023:13.17.2 format 2 / §2023:13.18.21.3 SR1: "The word EOL is
// equivalent to the words END OF LINE").
// END and OF are optional words (§2023:8.3.2.4.3). On printed page 429 / folio
// 399, ERASE carries an underline at 92.2% cover, LINE 89.7%, SCREEN 94.0%, EOL 87.9% and EOS 87.5%, while both
// occurrences of END (boxes 127.54-148.05 and 127.53-148.03) and both of OF (150.39-163.11 and 150.37-163.09)
// have no horizontal rule in their band at all. The transcription's own figure note agrees.
// The brace is required: LINE / SCREEN / EOL / EOS is a mandatory choice (§2023:5.2.6.3), so a bare
// `ERASE` is a parse error; only the two words inside the alternative are optional, the alternative is
// not empty. Because END and OF are optional, ERASE can be followed directly by LINE, which is also the head of
// screenLineClause; that is unambiguous because ANTLR is deciding inside screenEraseClause once ERASE is
// consumed, and screenClause* only resumes after the alternative completes.
screenEraseClause
    : ERASE (END? OF? (LINE | SCREEN) | EOL | EOS)
    ;

// Screen attribute clauses
screenBellClause          : BELL ;
screenBlinkClause         : BLINK ;
screenHighlightClause     : HIGHLIGHT ;
screenLowlightClause      : LOWLIGHT ;
screenReverseVideoClause  : REVERSE_VIDEO ;
screenUnderlineClause     : UNDERLINE_ ;

// FOREGROUND-COLOR IS {identifier | integer}
screenForegroundColorClause
    : FOREGROUND_COLOR IS? (refDataReference1=dataReference | integerLiteral)
    ;

// BACKGROUND-COLOR IS {identifier | integer}
screenBackgroundColorClause
    : BACKGROUND_COLOR IS? (refDataReference1=dataReference | integerLiteral)
    ;

// AUTO, SECURE, FULL, REQUIRED
screenAutoClause     : AUTO ;
screenSecureClause   : SECURE ;
screenFullClause     : FULL_ ;
screenRequiredClause : REQUIRED ;

// FROM {identifier | literal}
screenFromClause
    : FROM (refDataReference1=dataReference | literal)
    ;

// TO identifier
screenToClause
    : TO refDataReference1=dataReference
    ;

// USING identifier
screenUsingClause
    : USING refDataReference1=dataReference
    ;

// ==========================================
// The screen STATEMENT surfaces (ACCEPT ISO §2023:14.9.1 format 3, DISPLAY §2023:14.9.11 format 2,
// SET §2023:14.9.39 format 6)
// ==========================================

// The positioning phrase shared verbatim by ACCEPT format 3 and DISPLAY format 2. Rendered from the printed
// general formats (PDF pages 607 and 640):
//
//     [ AT {| [ LINE NUMBER {identifier|integer} ] [ {COLUMN|COL} NUMBER {identifier|integer} ] |} ]
//
// AT and NUMBER are not underlined (optional words); LINE, COLUMN and COL are. The formats print no IS, which the LINE and
// COLUMN clauses of the screen description entry print. The inner group carries choice
// indicators (§2023:5.2.6.4, one or more, each at most once, any order), which is why this is a `+` over the two
// legs and not a fixed LINE-then-COLUMN sequence: `DISPLAY SG COLUMN 5` with no LINE is legal.
// The exception phrases are the statement's own `conditionalPhrases`, not a tail of this phrase.
// The printed formats (pages 607 and 640) put the AT group and the [| ON EXCEPTION | NOT ON EXCEPTION |] group in two
// independent brackets, so `ACCEPT screen-name-1 ON EXCEPTION …` is the screen format too; tying the phrases to this
// phrase would make that unpositioned spelling a parse error. An inner DISPLAY must still not steal an enclosing
// statement's arm:
//
//     DELETE FILE F ON EXCEPTION DISPLAY X NOT ON EXCEPTION DISPLAY "NOEXC" END-DELETE
//
// That is §2023:14.5.3.3's association question, which ConditionalPhraseAssociation answers for every owner: a literal,
// function-identifier, inline-invocation or second operand, UPON, NO ADVANCING or FROM rules the screen format out
// (Format.Unprinted); this positioning phrase proves it, and so does an operand that is a screen-name, which the parser
// knows from the screen description entries it has read (Format.ProvedBy, ScreenNameScopes). With neither, `X` is the
// identifier-1 of the device format and the phrase is the DELETE's. AcceptDisplayBinder.ScreenFormatOf names what the
// screen format took.
screenPositionPhrase
    : AT? screenPositionLeg+
    ;

// The identifier of a leg is the one sendingIdentifier (CobolExpressions.g4). The formats print `identifier-n` and the statement only
// reads it, so it is "any of the formats for an identifier" (§2023:8.4.3.1.3 SR1): the integer form of FUNCTION ABS may stand here, which
// §2023:8.4.3.2.3 SR12 excepts by name. The rule that it is an unsigned integer data item (§2023:14.9.1.3 SR5, §2023:14.9.11.3 SR3) is asked of
// the bound identifier (ScreenStatementBinder). The identifier-1 of a clause of the screen description entry, above, stays a dataReference: each
// clause wants an item "described in the file, working-storage, local-storage, or linkage section", which no temporary data item is.
screenPositionLeg
    : LINE NUMBER? (sendingIdentifier | integerLiteral)
    | (COLUMN | COL | COLUMNS | COLS) NUMBER? (sendingIdentifier | integerLiteral)
    ;

// The vendors' ACCEPT and DISPLAY at a screen position (Micro Focus, GnuCOBOL), a nonstandard extension (§2023:4.2.10; docs/conformance §3.2):
//
//     DISPLAY { [(line, column)] {identifier | literal | ERASE} ... [AT llcc] [LINE n] [COLUMN n] [WITH option ...] } ...
//     ACCEPT [(line, column)] identifier [AT llcc] [LINE n] [COLUMN n] [WITH option ...]
//
// ScreenStatementPredicates tells these from the standard's statements, and ScreenStatementOptions lists the options that are single words. The operands of a DISPLAY
// end at the first position or option after them.
positionedDisplay
    : positionedDisplayItem+
    ;

positionedDisplayItem
    : screenCell? ({ScreenStatements.eraseHere()}? ERASE | sendingOperand ({!ScreenStatements.phraseHere()}? sendingOperand)*) positionedPhrase*
    ;

positionedAccept
    : screenCell? receivingIdentifier positionedPhrase*
    ;

screenCell
    : (LPAREN | REF_LPAREN) screenCellNumber COMMA? screenCellNumber (RPAREN | REF_RPAREN)   // after the word DISPLAY the lexer makes it the parenthesis of a reference
    ;

screenCellNumber
    : sendingIdentifier
    | integerLiteral
    ;

positionedPhrase
    : AT? screenPositionLeg
    | AT? {ScreenStatements.phraseHere()}? POSITION NUMBER? screenCellNumber
    | AT screenCellNumber
    | WITH? NO ADVANCING
    | WITH? (screenBlankClause | screenEraseClause | {ScreenStatements.eraseHere()}? ERASE | screenForegroundColorClause | screenBackgroundColorClause)
    | WITH? {ScreenStatements.optionHere()}? positionedOption
    ;

positionedOption
    : HIGHLIGHT | LOWLIGHT | BLINK | BELL | REVERSE_VIDEO | REVERSED | UNDERLINE_ | AUTO | SECURE | OFF | FULL_ | REQUIRED
    | formatWord
    ;

// SET screen-name-1 ATTRIBUTE {| BELL | BLINK | HIGHLIGHT | LOWLIGHT | REVERSE-VIDEO | UNDERLINE |} {OFF|ON} …
// (ISO §2023:14.9.39.2 Format 6, rendered from PDF page 760.)
// The format has no `TO`: `SET SG ATTRIBUTE HIGHLIGHT TO ON` is not legal source, because the printed diagram puts
// ON/OFF directly after the attribute group.
// ATTRIBUTE is a §2023:8.10 context-sensitive word ("SET statement"), not a reserved word and not a lexer token,
// so it arrives as an ordinary word and the arm is recognized by a left-edge predicate on the text, as
// ORDER TABLE and SET LOCALE are. Not edition-gated: `SET x ATTRIBUTE …` has no other reading at any
// edition (Format 1 requires TO, Format 2 requires UP/DOWN BY), so recognizing it everywhere is what lets the
// named refusal replace a raw parse error at COBOL-85 too.
setScreenAttributeStatement
    : {Lookahead.setAttributeAhead()}? SET refDataReference1=dataReference nnCobolWord1=cobolWord screenAttributeSetting+
    ;

screenAttributeSetting
    : screenAttributeName+ (ON | OFF)
    ;

screenAttributeName
    : BELL | BLINK | HIGHLIGHT | LOWLIGHT | REVERSE_VIDEO | UNDERLINE_
    ;
