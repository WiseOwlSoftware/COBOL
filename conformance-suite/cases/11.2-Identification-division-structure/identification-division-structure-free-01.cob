*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1508-options-paragraph-repeated
*> rules: [FMT-11.2.1]
*> portable: unverified
*>---
      *> ISO 11.2.1 prints `[ options-paragraph ]` once in the identification division (5.2.6.2, 5.2.7).
      *> kb/Work PB1508's sibling arm: the second OPTIONS paragraph compiled clean and was never read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508ND.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb2533-identification-reserved-word-paragraph
*> rules: [FMT-11.2.1]
*> portable: unverified
*>---
      *> kb/Work PB2533 - a RESERVED word written as a paragraph header of the CLOSED ISO 11.2.1 general
      *> format is refused BY NAME, as an ordinary word is (pb829-identification-unrecognized-paragraph).  The
      *> list is a list of PARAGRAPHS, so the code is COBOL1971 and the noun "paragraph".  It used to be a
      *> bare "COBOL0001: unexpected 'GLOBAL'": the error production that names a closed format's residue
      *> begins at an IDENTIFIER, so a reserved word never entered it.  Refused at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2533ID.
       GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb829-cobol-words-after-headerless-unit
*> rules: [FMT-11.2.1]
*> portable: unverified
*>---
       PROGRAM-ID. PB829CW.
      *> kb/Work PB829 (sibling sweep) - ISO 7.3.10.3 SR1: "The COBOL-WORDS directive may be
      *> specified only before the first IDENTIFICATION DIVISION within a compilation group."  The
      *> division header is optional (11.2.1), so this unit's identification division begins at the
      *> PROGRAM-ID line above, and the directive below is INSIDE it.  The COBOL-WORDS stage looked
      *> only for the header line, so the directive was accepted in silence; the placement is now judged by
      *> DirectiveSiteProcessor from the row's directivePlacement data, on the ONE unit-start test that knows
      *> the header-less forms (COBOL2652, kb/Work PB1377; it was COBOL1623 from the COBOL-WORDS stage).
       >>COBOL-WORDS UNDEFINE "ZQX"
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB829CW".
           STOP RUN.
*>--- test
*> id: pb829-identification-header-omitted-85
*> rules: [FMT-11.2.1]
*> portable: unverified
*>---
       PROGRAM-ID. PB829IX.
      *> kb/Work PB829 - X3.23-1985 REQUIRED the IDENTIFICATION DIVISION header; ISO 2002 made it
      *> optional (2023 11.2.1 prints `[ IDENTIFICATION DIVISION. ]` in brackets).  Below 2002 the
      *> header-less unit is refused by the named relaxation gate identification-header-optional-2002
      *> (COBOL0900), not by a raw `unexpected 'PROGRAM-ID'` parse error.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB829IX".
           STOP RUN.
*>--- test
*> id: pb829-identification-unrecognized-paragraph
*> rules: [FMT-11.2.1]
*> portable: unverified
*>---
      *> kb/Work PB829 - the CLOSED ISO 11.2.1 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1971.
      *> The 11.2.1 clause list was RENDERED from the printed page (PDF p293 / folio 263) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
      *> The COMMENT-ENTRY paragraphs are a different matter and are untouched: AUTHOR, INSTALLATION,
      *> DATE-WRITTEN, DATE-COMPILED and SECURITY take arbitrary text by definition, so an unbounded
      *> token run is exactly what the standard describes there.  WIBBLE is not one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829ID.
       WIBBLE WOBBLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb829_identification_header_optional
*> rules: [FMT-11.2.1]
*> accept: [2002]
*> portable: unverified
*>---
       PROGRAM-ID. PB829IH.
      *> kb/Work PB829 - ISO 11.2.1 prints the identification division header in BRACKETS,
      *>   [ IDENTIFICATION DIVISION. ]
      *> (rendered, PDF p293 / folio 263), so a program source unit may open directly on its
      *> PROGRAM-ID paragraph - this one, and the NESTED program below, which also omits it.
      *> Both units were `COBOL0001: unexpected 'PROGRAM-ID'` at every edition.  X3.23-1985
      *> required the header, so the header-less form is a 2002 relaxation
      *> (identification-header-optional-2002; the 85 negative is its twin).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB829IN".
           DISPLAY "PB829IH " MSG.
           GOBACK.
       PROGRAM-ID. PB829IN.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "PB829IN INNER".
           GOBACK.
       END PROGRAM PB829IN.
       END PROGRAM PB829IH.
*>--- test
*> id: pb829_closed_formats_legal
*> rules: [FMT-11.2.1, FMT-12.3.2, FMT-12.3.7.2, FMT-12.4.5.1, FMT-12.4.6.2, FMT-13.4.5.2, FMT-13.4.6.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB829 - the POSITIVE half of closing the grammar's last total sink.  Six alternative lists
      *> spanning EIGHT closed general formats used to end in `genericClause : IDENTIFIER (IDENTIFIER|literal)*`
      *> and now end in the ONE `unrecognizedClause` error production, refused by name (COBOL1941/1970/1971).
      *> Closing a general-format clause list against a lossy OCR diagram REJECTS LEGAL SOURCE, which is
      *> strictly worse than the silence it replaces (kb/Work PB487's ALIGNED trap), so every list was RENDERED
      *> from the printed page first.  THIS program is the witness that the rendering was right: it writes a
      *> LEGAL clause or paragraph in each newly-closed format and must compile and run.
      *>   11.2.1   IDENTIFICATION DIVISION  -> the OPTIONS paragraph
      *>   12.3.2   CONFIGURATION SECTION    -> SOURCE-COMPUTER, OBJECT-COMPUTER, SPECIAL-NAMES, REPOSITORY
      *>   12.3.7.2 SPECIAL-NAMES paragraph  -> CURRENCY SIGN, ALPHABET, CLASS
      *>   12.4.5.1 file control entry       -> ORGANIZATION, ACCESS MODE, FILE STATUS
      *>   12.4.6.2 I-O-CONTROL paragraph    -> SAME RECORD AREA
      *>   13.4.5.2 file description entry   -> BLOCK CONTAINS, RECORD CONTAINS, CODE-SET
      *>   13.4.6.2 sort-merge file desc.    -> RECORD CONTAINS (the format's ONE clause)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829OK.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ-9000.
       OBJECT-COMPUTER. XYZ-9000.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#"
           ALPHABET ALPHA-1 IS STANDARD-1
           CLASS DIGITS IS "0" THROUGH "9".
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb829ok.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT G ASSIGN TO "pb829ok2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "pb829ok3.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           BLOCK CONTAINS 1 RECORDS
           RECORD CONTAINS 10 CHARACTERS
           CODE-SET IS ALPHA-1.
       01 FREC PIC X(10).
       FD  G
           RECORD CONTAINS 10 CHARACTERS.
       01 GREC PIC X(10).
       SD  SF
           RECORD CONTAINS 10 CHARACTERS.
       01 SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-AMT  PIC #99.99 VALUE 12.34.
       01 WS-DIG  PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "AMT=" WS-AMT
           IF WS-DIG IS DIGITS
               DISPLAY "CLASS-OK"
           END-IF
           DISPLAY "PB829-LEGAL-FORMATS-OK"
           GOBACK.
       END PROGRAM PB829OK.
