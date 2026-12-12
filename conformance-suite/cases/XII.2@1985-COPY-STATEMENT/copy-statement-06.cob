      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XII_2_3-3
      *> rules: [1985-SR-XII.2.3-3]
      *> files: [CPY233.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR3 (THE COPY STATEMENT). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected); run with its library
      *> texts (drafts-85n, kb/Work PB5067) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPT1.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           COPY CPY233 REPLACING == == BY ==W-A==.
           DISPLAY W-A.
           STOP RUN.
      *>--- test
      *> id: pb5803-copy-pseudo-text-1-line-initial-gt-at-85
      *> rules: [1985-SR-XII.2.3-3]
      *> accept: [85]
      *> files: [PB5803L.cpy]
      *>---
      *> kb/Work PB5803. §1985:XII.2.3 SR3: "Pseudo-text-1 must contain one or
      *> more text words" (cite.py --check: OK). COBOL-85 has no compiler
      *> directive lines, so ">>XYZ" at the head of a line is one text word
      *> (§1985:III.2 GRL4.3). Pseudo-text-1 below is that word, and the
      *> library text PB5803L is that word alone, so COPY ... REPLACING
      *> turns it into the statement the BY operand holds and the program
      *> DISPLAYs "[LIB ]". Each leg can fail: the edition-blind directive
      *> recognizer refused the COPY statement (COBOL2697, COBOL2449) and
      *> nothing was run; unreplaced, the word is a syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5803C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
       P1.
           COPY PB5803L REPLACING ==
           >>XYZ
           == BY ==MOVE "LIB" TO W==.
           DISPLAY "[" W "]".
           EXIT PROGRAM.
       END PROGRAM PB5803C.
      *>--- test
      *> id: pb6963-pseudo-text-2-separator-space
      *> rules: [1985-SR-XII.2.3-4]
      *> accept: [85]
      *> files: [PB6963LB.cpy]
      *>---
      *> kb/Work PB6963 - the separator space of pseudo-text-2 is placed.
      *> §1985:XII.2.3 SR4 (cite.py --check: OK) "Pseudo-text-2 may
      *> contain zero, one, or more text words": the pseudo-text is what
      *> the delimiters bound, so ==_ _== (a separator space between the
      *> delimiters) places one space and ==== places none.
      *> §1985:XII.2.4 GR10 (cite.py --check: OK) "additional spaces may
      *> be introduced only between text words where there already
      *> exists a space": the space the pseudo-text writes is the space
      *> that is placed, and a replacement that holds a literal keeps it
      *> apart from the words beside it.
      *> EXPECTED OUTPUT, DERIVED. The library holds AB(1)C, AB(2)C and
      *> AB(3)C, and the program AB(4)C and AB(5)C, with AB = "A",
      *> C = "C", ABC = "XYZ" (so the glued word ABC is told from the
      *> two words AB and C):
      *>   (1) BY == ==     -> AB C       -> [AC]
      *>   (2) BY ====      -> ABC        -> [XYZ]
      *>   (3) BY == "-" == -> AB "-" C   -> [A-C]
      *>   REPLACE (4) BY == ==     -> AB C  -> <AC>
      *>   REPLACE (5) BY == "-" == -> AB "-" C -> <A-C>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6963SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB   PIC X VALUE "A".
       01  C    PIC X VALUE "C".
       01  ABC  PIC XXX VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB6963LB REPLACING ==(1)== BY == ==
                                   ==(2)== BY ====
                                   ==(3)== BY == "-" ==.
           REPLACE ==(4)== BY == ==
                   ==(5)== BY == "-" ==.
           DISPLAY "<" AB(4)C ">".
           DISPLAY "<" AB(5)C ">".
           EXIT PROGRAM.
       END PROGRAM PB6963SP.
      *>--- test
      *> id: g85_f28_01
      *> rules: [1985-SR-XII.2.3-5]
      *> accept: [85]
      *> files: [G85F28LB.cpy]
      *>---
      *> §1985:XII.2.3 SR5 - character-strings within pseudo-text-1 and
      *> pseudo-text-2 of COPY REPLACING are continued: a word, a numeric
      *> literal and a nonnumeric literal, each split by a continuation
      *> line. cite.py --check "§1985:XII.2.3 SR5" "Character-strings
      *> within pseudo-text-1 and pseudo-text-2 may be continued" -> OK.
      *> §1985:IV.7.2.5 "the normal rules for continuation of lines
      *> apply to the formation of text words" -> OK; §1985:IV.7.2.2: a
      *> hyphen joins the first nonblank character in area B to the last
      *> nonblank character of the preceding line, and a continued
      *> nonnumeric literal resumes after the quotation mark that opens
      *> area B (-> OK). Each opening literal fragment ends in column 72
      *> (margin R), so no trailing space enters the literal.
      *> Library text G85F28LB:
      *>   MOVE "ALPHA" TO WS-RESULT.  MOVE 1111 TO WS-NUM.
      *> DERIVED (§1985:XII.2.4 GR3: each matched pseudo-text-1 replaced):
      *>   WS-RES+ULT = WS-RESULT    -> WS-OTH+ER = WS-OTHER
      *>   11+11 = 1111              -> 22+22 = 2222
      *>   "AL"+"PHA" = "ALPHA"      -> "CONTINUED-"+"OK"
      *> so the library text becomes MOVE "CONTINUED-OK" TO WS-OTHER.
      *> MOVE 2222 TO WS-NUM. and the one line is
      *>   [            ][CONTINUED-OK]2222
      *> A pseudo-text not joined fails to match or places other text:
      *> WS-RESULT would show ALPHA, WS-NUM 1111, or WS-OTHER differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2801.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESULT PIC X(12) VALUE SPACES.
       01  WS-OTHER  PIC X(12) VALUE SPACES.
       01  WS-NUM    PIC 9(4) VALUE 0.
       01  WS-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G85F28LB REPLACING
               ==WS-RES
      -        ULT== BY ==WS-OTH
      -        ER==
               ==11
      -        11== BY ==22
      -        22==
               ==                                                    "AL
      -        "PHA"== BY
               ==                                            "CONTINUED-
      -        "OK"==.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "[" WS-RESULT "][" WS-OTHER "]" WS-NUM-E.
           EXIT PROGRAM.
       END PROGRAM G85F2801.
      *>--- test
      *> id: 1985-SR-XII_2_3-6
      *> rules: [1985-SR-XII.2.3-6]
      *> files: [PB5085LB.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR6 (cite.py --check: OK): "Word-1 or word-2 may be any
      *> single COBOL word except 'COPY'." The REPLACING phrase below names COPY
      *> as word-1, so the program is not conforming: refused (COBOL7006) at 85,
      *> and at 2002 and 2014 whose text keeps the rule (§2002:7.1.2.2 SR10,
      *> §2014:7.2.2.2 SR10). 2023 removed the word operand forms (COBOL0902).
      *> The library text PB5085LB holds one line, DISPLAY "OK". (kb/Work PB5085)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5085CW.
       PROCEDURE DIVISION.
       P1.
           COPY PB5085LB REPLACING COPY BY DISPLAY.
           STOP RUN.
      *>--- test
      *> id: pb5418-replacing-reserved-words
      *> rules: [1985-SR-XII.2.3-6]
      *> accept: [85]
      *> files: [PB5418LB.cpy]
      *>---
      *> §1985:XII.2.3 SR6 (cite.py --check: OK): "Word-1 or word-2 may be any
      *> single COBOL word except 'COPY'." BY, TRAILING and LEADING are COBOL
      *> words (reserved words), so each is a legal word-1: the operands are
      *> read by position, operand BY operand, and LEADING or TRAILING opens
      *> the 2002 partial-word phrase only before ==partial-word-1==. Each
      *> replaces the word of PB5418LB: AB, CD, EF. Why it can fail: an operand
      *> reader that takes every BY for the keyword, or every LEADING and
      *> TRAILING for the phrase, refuses the statement (kb/Work PB5418).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5418C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB5418LB REPLACING BY BY "B" TRAILING BY "D"
                                   LEADING BY "F".
           EXIT PROGRAM.
       END PROGRAM PB5418C.
      *>--- test
      *> id: pb5608-copy-replacing-identifier-non-cobol-character-refused-85
      *> rules: [1985-SR-XII.2.3-6]
      *> files: [PB5608J.cpy]
      *> portable: unverified
      *>---
      *> Identifier-1 below is X<U+20AC> OF G. Its data-name is a
      *> user-defined word, and §1985:IV.4.2.2.1.1 (cite.py --check: OK)
      *> says "Each character of a user-defined word is selected from
      *> the set of characters" A-Z, 0-9 and the hyphen. U+20AC EURO
      *> SIGN is none of them, so the program is refused at 85
      *> (COBOL2773), as the word-1 form is
      *> (pb5608-copy-replacing-word-non-cobol-character-refused-85).
      *> CAN FAIL: identifier-1 MATCHES the library's X<U+20AC> OF G,
      *> which is replaced by Y, so no library word reaches the lexer
      *> and the operand screen is the only source of COBOL2773
      *> (without it the program compiles and prints Y).
      *> The library text PB5608J holds DISPLAY X<U+20AC> OF G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608J85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5608J REPLACING X€ OF G BY Y.
           STOP RUN.
      *>--- test
      *> id: pb5608-copy-replacing-word-non-cobol-character-refused-85
      *> rules: [1985-SR-XII.2.3-6]
      *> files: [PB5608W.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR6 (cite.py --check: OK): "Word-1 or word-2 may
      *> be any single COBOL word except 'COPY'." §1985:IV.4.2.2.1.1
      *> (OK): "Each character of a user-defined word is selected from
      *> the set of characters" A-Z, 0-9 and the hyphen. Word-1 below
      *> is X, U+20AC EURO SIGN: no COBOL word, so the program is
      *> refused at 85 (COBOL2773), as the same characters written as
      *> pseudo-text are (COBOL2572; §1985:III.2: a text-word is "Any
      *> other sequence of contiguous COBOL characters"). Before
      *> kb/Work PB5608's review finding R1-1 only the pseudo-text form
      *> was screened, and this word operand replaced the library's
      *> X<U+20AC> by "Z" and the program ran.
      *> CAN FAIL: word-1 MATCHES the library's only X<U+20AC>, so no
      *> library word reaches the lexer and the operand screen is the
      *> only source of COBOL2773 (without it the program prints Z).
      *> The library text PB5608W holds one line, DISPLAY X<U+20AC>.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5608W85.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB5608W REPLACING X€ BY "Z".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XII_2_3-7
      *> rules: [1985-SR-XII.2.3-7]
      *> files: [TXT37.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR7 (THE COPY STATEMENT). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2451 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected); run with its library
      *> texts (drafts-85n, kb/Work PB5067) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYNEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY TXT37 REPLACING ==ZZQ== BY
           ==COPY TEXTB.==.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XII_2_3-8
      *> rules: [1985-SR-XII.2.3-8]
      *> accept: [85]
      *> files: [LONGLIT.cpy]
      *>---
      *> §1985:XII.2.3 SR8 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8TEST.
      * LIBRARY TEXT LONGLIT (SEPARATE LIBRARY FILE) IS ITS LINES BELOW:
      * 01 LONG-REC. / 05 LONG-LIT PIC X(160) VALUE / 160-CHAR LITERAL
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY LONGLIT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY LONG-LIT.
           EXIT PROGRAM.
      *---- CONTENTS OF LIBRARY TEXT LONGLIT ----
      *01 LONG-REC.
      *    05 LONG-LIT PIC X(160) VALUE
      *    "012345678901234567890123456789012345678901234567890123456789
      *-   "012345678901234567890123456789012345678901234567890123456789
      *-   "0123456789012345678901234567890123456789".
      * (IN THE LIBRARY FILE THESE LINES HAVE A SPACE IN COLUMN 7, THE
      * CONTINUATION LINES A HYPHEN IN COLUMN 7, AND EACH OPENING QUOTE
      * IN COLUMN 12; THE 162-CHARACTER LITERAL IS ONE TEXT WORD)
       END PROGRAM SR8TEST.
      *>--- test
      *> id: 1985-SR-XII_2_3-9
      *> rules: [1985-SR-XII.2.3-9]
      *> accept: [85]
      *> files: [SR2339.cpy]
      *>---
      *> §1985:XII.2.3 SR9: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." The legal form:
      *> pseudo-text-1 holds a separator comma between two words.
      *> Matching treats each separator comma and each space as one
      *> space (§1985:XII.2.4 GR5b), so ==ALPHA, BETA== matches the
      *> library text ALPHA, BETA and the program ends up
      *> DISPLAY "COPIED". A leg fails if the pair is refused or left
      *> unreplaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3178SR2239.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY SR2339
               REPLACING ==ALPHA, BETA== BY ==DISPLAY "COPIED"==.
           EXIT PROGRAM.
       END PROGRAM PB3178SR2239.
