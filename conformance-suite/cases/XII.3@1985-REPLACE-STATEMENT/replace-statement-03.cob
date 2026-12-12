      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5422-replace-library-text-not-after-period
      *> rules: [1985-SR-XII.3.3-1]
      *> files: [PB5422LB.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.3.3 SR1 (cite.py --check: OK): a REPLACE statement "must be
      *> preceded by a separator period except when it is the first statement in
      *> a separately compiled program". PB5422LB begins with a REPLACE, and the
      *> COPY statement that brings it follows DISPLAY "X" with no period; the
      *> COPY statement is not part of the resultant text, so the REPLACE
      *> follows "X": refused at 85 (COBOL0900). The twin whose COPY follows a
      *> separator period is pb5422-replace-library-text-after-period
      *> (kb/Work PB5422).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5422N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X" COPY PB5422LB.
           DISPLAY AAA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XII_3_3-3
      *> rules: [1985-SR-XII.3.3-3]
      *> portable: unverified
      *>---
      *> §1985:XII.3.3 SR3 (THE REPLACE STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLTST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE == == BY ==DISPLAY==.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5803-replace-pseudo-text-1-line-initial-gt-at-85
      *> rules: [1985-SR-XII.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5803. §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or
      *> more text words" (cite.py --check: OK). COBOL-85 has no compiler
      *> directive lines, so a line that begins with two greater-than signs is
      *> text: ">>XYZ" is a sequence of contiguous COBOL characters bounded by
      *> separators, a text word (§1985:III.2 GRL4.3, cite.py --check: OK).
      *> Pseudo-text-1 below is that one text word, so the REPLACE statement
      *> is legal and replaces the ">>XYZ" word of the program text
      *> (§1985:XII.3.4 GR1: "Each matched occurrence of pseudo-text-1 in
      *> the source program is replaced by the corresponding pseudo-text-2",
      *> cite.py --check: OK): the program DISPLAYs "[HIT ]". Each leg
      *> can fail: the edition-blind directive recognizer refused the
      *> REPLACE statement (COBOL2572, COBOL2697) and nothing was run; a
      *> recognizer that left the word unreplaced would display "[OK  ]".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5803A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
           REPLACE ==
           >>XYZ
           == BY ==MOVE "HIT" TO W==.
       P1.
           >>XYZ
           DISPLAY "[" W "]".
           EXIT PROGRAM.
       END PROGRAM PB5803A.
      *>--- test
      *> id: pb5803-replace-pseudo-text-1-line-initial-gt-source-at-85
      *> rules: [1985-SR-XII.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5803. §1985:XII.3.3 SR3: "Pseudo-text-1 must contain one or
      *> more text words" (cite.py --check: OK). COBOL-85 has no compiler
      *> directive lines, so the line ">>SOURCE X" that pseudo-text-1 holds
      *> below is the text words ">>SOURCE" and "X" (§1985:III.2 GRL4.3,
      *> cite.py --check: OK), and the REPLACE statement is legal. It
      *> matches nothing, so the program DISPLAYs "[OK  ]". The leg can
      *> fail: the edition-blind logical conversion discarded the >>SOURCE
      *> line as a SOURCE FORMAT directive and the statement was refused
      *> (COBOL0900, COBOL2697, COBOL2572) and nothing was run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5803D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
           REPLACE ==NEVERMATCHED
           >>SOURCE X
           == BY ==MOVE "HIT" TO W==.
       P1.
           DISPLAY "[" W "]".
           EXIT PROGRAM.
       END PROGRAM PB5803D.
      *>--- test
      *> id: pb5803-replace-pseudo-text-2-line-initial-gt-at-85
      *> rules: [1985-SR-XII.3.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5803. §1985:XII.3.3 SR4: "Pseudo-text-2 may contain zero,
      *> one, or more text words" (cite.py --check: OK). COBOL-85 has no
      *> compiler directive lines, so the line ">>XYZ" that pseudo-text-2
      *> holds below is one text word (§1985:III.2 GRL4.3), and the REPLACE
      *> statement is legal. Its pseudo-text-1 matches nothing, so the
      *> program DISPLAYs "[OK  ]". The leg can fail: the edition-blind
      *> directive recognizer refused the statement (COBOL2697, COBOL2572)
      *> and nothing was run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5803B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "OK".
       PROCEDURE DIVISION.
           REPLACE ==NEVERMATCHED== BY ==
           >>XYZ
           ==.
       P1.
           DISPLAY "[" W "]".
           EXIT PROGRAM.
       END PROGRAM PB5803B.
      *>--- test
      *> id: g85_f28_02
      *> rules: [1985-SR-XII.3.3-5]
      *> accept: [85]
      *>---
      *> §1985:XII.3.3 SR5 - character-strings within pseudo-text-1 and
      *> pseudo-text-2 of REPLACE are continued: words, a numeric literal
      *> and a nonnumeric literal split by continuation lines.
      *> cite.py --check "§1985:XII.3.3 SR5" "Character-strings within
      *> pseudo-text-1 and pseudo-text-2 may be continued" -> OK.
      *> §1985:IV.7.2.5 and §1985:IV.7.2.2 (each -> OK) form the text
      *> words by the continuation rules; the opening literal fragment
      *> ends in column 72 (margin R), so no trailing space enters it.
      *> DERIVED (§1985:XII.3.4 GR1: each matched pseudo-text-1 replaced):
      *>   SET-RES+ULT = SET-RESULT -> MOVE "CONT"+"INUED-OK" TO
      *>      WS-RES+ULT = MOVE "CONTINUED-OK" TO WS-RESULT
      *>   SET-N+UM = SET-NUM -> MOVE 12+34 TO WS-NUM (1234)
      *> so the one line is [CONTINUED-OK]1234. A pseudo-text-1 not
      *> joined leaves SET-RESULT or SET-NUM in the source and the program
      *> does not compile; a pseudo-text-2 not joined moves other text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2802.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESULT PIC X(12) VALUE SPACES.
       01  WS-NUM    PIC 9(4) VALUE 0.
       01  WS-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE ==SET-RES
      -        ULT== BY
               ==MOVE                                              "CONT
      -        "INUED-OK" TO WS-RES
      -        ULT==
                   ==SET-N
      -        UM== BY ==MOVE 12
      -        34 TO WS-NUM==.
           SET-RESULT.
           SET-NUM.
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY "[" WS-RESULT "]" WS-NUM-E.
           EXIT PROGRAM.
       END PROGRAM G85F2802.
      *>--- test
      *> id: 1985-SR-XII_3_3-6
      *> rules: [1985-SR-XII.3.3-6]
      *> accept: [85]
      *>---
      *> §1985:XII.3.3 SR6 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLTST.
       PROCEDURE DIVISION.
           REPLACE ==X== BY =="A"==
               ==ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRS
      -    TUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGH
      -    IJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456
      -    789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUV
      -    WXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJK
      -    LMNOPQRSTUVWXYZ01234567==
               BY =="B"==
             =="""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """"""""""""""""""""""""""==
               BY =="C"==.
       P1.
           DISPLAY X.
           DISPLAY ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQ
      -    RSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEF
      -    GHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01234
      -    56789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRST
      -    UVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHI
      -    JKLMNOPQRSTUVWXYZ01234567.
           DISPLAY """""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      -    """""""""""""""""""""""""""""".
           EXIT PROGRAM.
       END PROGRAM RPLTST.
      *>--- test
      *> id: 1985-SR-XII_3_3-7
      *> rules: [1985-SR-XII.3.3-7]
      *> accept: [85]
      *>---
      *> §1985:XII.3.3 SR7: "Pseudo-text-1 must not consist entirely of
      *> a separator comma or a separator semicolon." The legal form:
      *> pseudo-text-1 holds a separator comma between two words.
      *> Matching treats each separator comma and each space as one
      *> space (§1985:XII.3.4 GR6b), so ==ALPHA, BETA== matches the source
      *> text ALPHA, BETA and the statement ends up
      *> DISPLAY "REPLACED". A leg fails if the pair is refused or
      *> left unreplaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3178SR1237.
       PROCEDURE DIVISION.
       MAIN-PARA.
       REPLACE ==ALPHA, BETA== BY ==DISPLAY "REPLACED"==.
           ALPHA, BETA.
       REPLACE OFF.
           EXIT PROGRAM.
       END PROGRAM PB3178SR1237.
      *>--- test
      *> id: 1985-SR-XII_3_3-8
      *> rules: [1985-SR-XII.3.3-8]
      *> accept: [85]
      *>---
      *> §1985:XII.3.3 SR8 (THE REPLACE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8TEST.
       AUTHOR. REPLACE =="AAA"== BY =="BBB"==.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "AAA".
           EXIT PROGRAM.
       END PROGRAM SR8TEST.
