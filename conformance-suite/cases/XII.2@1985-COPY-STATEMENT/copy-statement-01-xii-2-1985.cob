      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XII_2_2
      *> rules: [1985-FMT-XII.2.2]
      *> files: [TEXTA.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.2 (THE COPY STATEMENT). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL2449 there; a compiler that accepts it fails. Placed from
      *> written and run by the triage of the drafts that did not match
      *> (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  Y PIC X VALUE "N".
000700 PROCEDURE DIVISION.
000800 P1.
000900     COPY TEXTA REPLACING ==X== ==Y==.
001000     DISPLAY Y.
001100     STOP RUN.
      *>--- test
      *> id: pb5469-replacing-identifier-operands
      *> rules: [1985-FMT-XII.2.2, 1985-GR-XII.2.4-3, 1985-GR-XII.2.4-4]
      *> accept: [85]
      *> files: [PB5469LB.cpy]
      *>---
      *> §1985:XII.2.2: REPLACING {pseudo-text-1 | identifier-1 | literal-1 |
      *> word-1} BY {pseudo-text-2 | identifier-2 | literal-2 | word-2}. An
      *> identifier is a data-name "followed by a syntactically correct
      *> combination of qualifiers, subscripts, or reference modifiers"
      *> (§1985:IV.4.3.8.5.1), or a function-identifier, FUNCTION
      *> function-name-1 with its arguments and a reference-modifier
      *> (§1985:IV.4.3.8.3.2). §1985:XII.2.4 GR4: "For purposes of matching,
      *> identifier-1, word-1, and literal-1 are treated as pseudo-text
      *> containing only identifier-1", and GR3 replaces each properly
      *> matched occurrence (cite.py --check: OK). So TBL (2) (1:1) matches
      *> only that whole sequence (TBL (2) alone is left), and the function
      *> identifiers match as written (kb/Work PB5469). Expected: TBL (3)
      *> (2:1) of AABBCD is D; TBL (2) is BB; LOWER-CASE of CD is cd; the
      *> literal-2 7 replaces FUNCTION LENGTH (X); the library MOVEs it to
      *> the alphanumeric N-OUT (§1985:VI.6.19.4 GR3e), so DISPLAY shows "7".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5469C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-G.
           05  TBL PIC XX OCCURS 3.
       01  X PIC X(3) VALUE "XYZ".
       01  N-OUT PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "AABBCD" TO TBL-G.
           COPY PB5469LB REPLACING TBL (2) (1:1) BY TBL (3) (2:1)
                FUNCTION UPPER-CASE ("ab") BY FUNCTION LOWER-CASE ("CD")
                FUNCTION LENGTH (X) BY 7.
           EXIT PROGRAM.
       END PROGRAM PB5469C.
      *>--- test
      *> id: g85_bf34_01
      *> rules: [1985-GR-XII.2.4-1, 1985-GR-XII.2.4-2]
      *> accept: [85]
      *> files: [G85BF34A.cpy, G85BF34B.cpy, G85BF34C.cpy]
      *>---
      *> §1985:XII.2.4 GR1 - all COPY statements are processed before
      *> the resultant source program is: a MOVE statement and a data
      *> description entry are each completed only by library text, so
      *> they compile only if the program is compiled after copying.
      *> §1985:XII.2.4 GR2 - the library text named by text-name-1
      *> replaces the entire COPY statement from COPY through its
      *> period, inclusive: the COPY's period does not survive.
      *> Library texts: G85BF34A = "ABC"; G85BF34B = VALUE "XYZ";
      *> G85BF34C = DISPLAY "IN-IF-1" (no period in any of them).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   B=ABC     MOVE COPY G85BF34A. TO WS-B becomes
      *>             MOVE "ABC" TO WS-B (GR2: period replaced; GR1:
      *>             the statement is compiled after copying). A
      *>             surviving period or per-unit compile refuses it.
      *>   C=XYZ     the VALUE clause of WS-C comes from G85BF34B and
      *>             the entry's own period follows the COPY (GR1/GR2).
      *>             A wrong library (text-name-1 not honoured) or a
      *>             dropped clause prints other than XYZ.
      *>   AFTER-IF  WS-F is 0: the IF's sentence runs through
      *>             DISPLAY "IN-IF-2". because the COPY's period was
      *>             replaced (GR2). A surviving period would end the
      *>             sentence after the copied DISPLAY "IN-IF-1" and
      *>             print IN-IF-2 unconditionally.
      * NO OTHER LINE MAY BE PRINTED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-B  PIC X(3) VALUE SPACES.
       01  WS-C  PIC X(3)
           COPY G85BF34B.
           .
       01  WS-F  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           MOVE
           COPY G85BF34A.
               TO WS-B.
           DISPLAY "B=" WS-B.
           DISPLAY "C=" WS-C.
           IF WS-F = 1
               COPY G85BF34C.
               DISPLAY "IN-IF-2".
           DISPLAY "AFTER-IF".
           EXIT PROGRAM.
       END PROGRAM G85BF3401.
      *>--- test
      *> id: 1985-GR-XII_2_4-10
      *> rules: [1985-GR-XII.2.4-10]
      *> accept: [85]
      *> files: [LIBP.cpy]
      *>---
      *> §1985:XII.2.4 GR10 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYGR10.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALPHA-FIELD-WITH-LONG-NAME  PIC X(5) VALUE "HELLO".
       01  WS-BETA-FIELD-WITH-A-LONG-NAME PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY LIBP REPLACING ==TAG== BY
               ==DISPLAY WS-ALPHA-FIELD-WITH-LONG-NAME DISPLAY WS-BETA-
      -          FIELD-WITH-A-LONG-NAME DISPLAY "DONE"==.
           EXIT PROGRAM.
       END PROGRAM CPYGR10.
      *>--- test
      *> id: 1985-GR-XII_2_4-11
      *> rules: [1985-GR-XII.2.4-11]
      *> accept: [85]
      *> files: [TXT11.cpy]
      *>---
      *> §1985:XII.2.4 GR11 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * LIBRARY TEXT TXT11 (ONE LINE, AREA B):  DISPLAY XX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           COPY TXT11 REPLACING ==XX== BY
           =="12345678901234567890123456789012345678901234567890ABCDEFGH
      -    "IJKLMNOP"==.
           EXIT PROGRAM.
       END PROGRAM CPYTST.
      *>--- test
      *> id: pb5471-identifier-2-over-debugging-line
      *> rules: [1985-GR-XII.2.4-11, 1985-GR-XII.2.4-9]
      *> accept: [85]
      *> files: [PB5471LB.cpy]
      *>---
      *> §1985:XII.2.4 GR11 (cite.py --check: OK): "the indicator area of
      *> the introduced line contains the same character as the line on
      *> which the text being replaced begins", and GR9: "only those text
      *> words that are specified on debugging lines where the debugging
      *> line is within pseudo-text-2 appear on debugging lines". The
      *> identifier-2 A1 OF B1 OF C2 is written over a source line and a
      *> debugging line of the COPY statement; it is not pseudo-text-2, and
      *> the replaced XX is on a source line (space indicator), so every
      *> line it introduces is a source line and its qualifiers stay in the
      *> program without WITH DEBUGGING MODE (kb/Work PB5471). Expected:
      *> the A1 of C2, [Z]. A compiler that keeps the D hides OF B1 OF C2
      *> and refuses the ambiguous A1 (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5471C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1.
           05  B1.
               10  A1 PIC X VALUE "A".
       01  C2.
           05  B1.
               10  A1 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P1.
           COPY PB5471LB REPLACING XX BY A1
      D        OF B1 OF C2.
           EXIT PROGRAM.
       END PROGRAM PB5471C.
      *>--- test
      *> id: 1985-GR-XII_2_4-12
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [PB5126OU.cpy, PB5126IN.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.4 GR12 (cite.py --check: OK): "The text produced as a result
      *> of the complete processing of a COPY statement must not contain a COPY
      *> statement." PB5126OU holds DISPLAY "OUTER". then COPY PB5126IN., so the
      *> text the COPY on line 11 produces contains a COPY statement: refused at
      *> 85 at that line (COBOL0900, the 2002 introduction of nesting, constructs
      *> row copy-nested-library-text-2002). 2002 added the nesting
      *> (§2002:7.1.2.3 GR14); the legal twin is pb5126_nested_copy_two_levels.
      *> (kb/Work PB5126)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5126N1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           COPY PB5126OU.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5732-copy-replacing-leaves-nested-copy-refused
      *> rules: [1985-GR-XII.2.4-12]
      *> files: [PB5732A.cpy, PB5732Z.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement." The twin of pb5732-copy-replacing-produces-comment-
      *> entry: the REPLACING phrase here matches nothing in PB5732A, so
      *> the produced text is PLACEHOLDER. COPY PB5732Z., where PLACEHOLDER
      *> is no comment-entry paragraph and the COPY is a COPY statement:
      *> the produced text holds one and the program is refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5732S.
       COPY PB5732A REPLACING ==OTHER== BY
       ==AUTHOR==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X=" X.
           STOP RUN.
      *>--- test
      *> id: pb5732-copy-replacing-produces-comment-entry
      *> rules: [1985-GR-XII.2.4-12, 1985-GR-XII.2.4-8]
      *> accept: [85]
      *> files: [PB5732A.cpy, PB5732Z.cpy]
      *>---
      *> §1985:XII.2.4 GR12: "The text produced as a result of the
      *> complete processing of a COPY statement must not contain a COPY
      *> statement." §1985:XII.2.3 SR10: "If the word COPY appears in a
      *> comment-entry or in the place where a comment-entry may appear,
      *> it is considered part of the comment-entry."
      *> PB5732A holds the one line PLACEHOLDER. COPY PB5732Z. The
      *> REPLACING phrase turns PLACEHOLDER into AUTHOR, so the text the
      *> COPY statement produces is the AUTHOR paragraph AUTHOR. COPY
      *> PB5732Z. whose comment-entry holds the word COPY: the produced
      *> text holds no COPY statement, PB5732Z (a second DATA DIVISION
      *> header, which would break the program) is not copied, and the
      *> program runs and displays X=3. (pseudo-text-2 begins on a line
      *> of its own so that AUTHOR stands in area A, where a paragraph
      *> name begins.) Judged on the library text as written the COPY
      *> would be a nested COPY statement, refused at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5732R.
       COPY PB5732A REPLACING ==PLACEHOLDER== BY
       ==AUTHOR==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       01  X-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE X TO X-E
           DISPLAY "X=" X-E.
           EXIT PROGRAM.
       END PROGRAM PB5732R.
