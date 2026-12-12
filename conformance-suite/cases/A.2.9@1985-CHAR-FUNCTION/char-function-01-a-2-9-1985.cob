      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6019_argument_breach_text_85
      *> rules: [1989-AR-A.2.9.3-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> kb/Work PB6019 - at COBOL-85 a function whose result is
      *> alphanumeric takes the same one path as a numeric one when
      *> its argument breaks the function's argument rules: the run
      *> unit is terminated, never continued with a made-up space.
      *>
      *> §1989:A.2.9.3 AR2 (cite.py --check): "The value of
      *> argument-1 must be greater than zero and less than or equal
      *> to the number of positions in the collating sequence."
      *> N - 1 is 0. §1989:A.2.2 p5 makes "the result of the
      *> reference to the function-identifier" undefined, and the
      *> Correction Amendment's clarification
      *> "allows an implementation of amended third Standard COBOL
      *> to terminate processing" (§1993:p.B-46).
      *> EXPECTED: CHAR (66) is "A" in the native collating sequence
      *> (position 66 is code 65, as ORD ("A") is 66), shown as
      *> CHAR A; BEFORE is shown; CHAR (0) ends the run, so AFTER is
      *> never shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6019C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC S99 VALUE 1.
       01  P  PIC 99 VALUE 66.
       01  C  PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION CHAR (P) TO C.
           DISPLAY "CHAR " C.
           DISPLAY "BEFORE".
           MOVE FUNCTION CHAR (N - 1) TO C.
           DISPLAY "AFTER " C.
           EXIT PROGRAM.
       END PROGRAM PB6019C.
      *>--- test
      *> id: g85_f06_09
      *> rules: [1989-AR-A.2.9.3-2, 1989-RV-A.2.9.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR/ORD) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> The program collating sequence is MY-ALPHA (§1985:VI.4.4.4
      *> GR5): "M" ALSO "K" ALSO "Q" share position 1, "D" ALSO "C"
      *> share position 2, "W" is position 3, and every other native
      *> character follows in native order (§1985:VI.4.5.4 GR4).
      *> §1989:A.2.9.4 RV1 - where several characters share a
      *>   position, CHAR returns the first literal written for it:
      *>   CHAR(1) is "M" (not "K" or "Q"), CHAR(2) is "D" (not "C").
      *> §1989:A.2.9.3 AR2 - argument-1 ranges from 1 to the number
      *>   of positions in the collating sequence. The low end is
      *>   CHAR(1); the high end is the position of HIGH-VALUE, the
      *>   character with the highest position (§1985:VI.4.5.4 GR5),
      *>   found with ORD (§1989:A.2.31.4 RV1): CHAR of that number
      *>   is HIGH-VALUE again. The count itself is the native set's
      *>   and is not displayed; it exceeds the 3 written positions.
      *> A leg fails if CHAR returns a later literal of an ALSO group,
      *> if ORD does not give ALSO characters one shared position, or
      *> if the top position does not map back to HIGH-VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0609.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "M" ALSO "K" ALSO "Q"
                                "D" ALSO "C"
                                "W".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-K PIC 9(9).
       01  WS-N PIC 9(9).
       01  WS-C PIC X.
       01  WS-H PIC X.
       01  WS-L PIC X.
       01  WS-N-E PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 1 TO WS-K.
           MOVE FUNCTION CHAR (WS-K) TO WS-C.
           DISPLAY "CHAR(1)=" WS-C.
           MOVE 2 TO WS-K.
           MOVE FUNCTION CHAR (WS-K) TO WS-C.
           DISPLAY "CHAR(2)=" WS-C.
           MOVE FUNCTION CHAR (3) TO WS-C.
           DISPLAY "CHAR(3)=" WS-C.
           MOVE "Q" TO WS-L.
           COMPUTE WS-N = FUNCTION ORD (WS-L).
           MOVE WS-N TO WS-N-E
           DISPLAY "ORD(Q)=" WS-N-E.
           MOVE "C" TO WS-L.
           COMPUTE WS-N = FUNCTION ORD (WS-L).
           MOVE WS-N TO WS-N-E
           DISPLAY "ORD(C)=" WS-N-E.
           MOVE HIGH-VALUE TO WS-H.
           COMPUTE WS-N = FUNCTION ORD (WS-H).
           IF WS-N > 3
               DISPLAY "TOP POSITION > 3 YES"
           ELSE
               DISPLAY "TOP POSITION > 3 NO".
           MOVE FUNCTION CHAR (WS-N) TO WS-C.
           IF WS-C = WS-H
               DISPLAY "CHAR(TOP)=HIGH-VALUE YES"
           ELSE
               DISPLAY "CHAR(TOP)=HIGH-VALUE NO".
           EXIT PROGRAM.
       END PROGRAM G85F0609.
      *>--- test
      *> id: g85_f34_02
      *> rules: [1989-FMT-A.2.9.2, 1989-AR-A.2.9.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1989:A.2.9.2 - FUNCTION CHAR ( argument-1 ) is accepted (all
      *> lines). §1989:A.2.9.3 AR1 - argument-1 is an integer: an
      *> integer literal, an integer data item and an integer arithmetic
      *> expression (§1989:A.2.2 AR4) are each accepted and each selects
      *> the ordinal position its value names (§1989:A.2.9.1).
      *> §1985:VI.4.5.4 GR4d.2: the order of the ALPHABET literals gives
      *> the ordinal numbers, so under MY-ALPHA position 1 is Q, 2 is R,
      *> 3 is S. A line fails if an integer form is refused or picks the
      *> wrong position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3402.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "Q" "R" "S".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C  PIC X.
       01  N  PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CHAR ( 1 ) TO C.
           DISPLAY "CHAR-LIT=" C.
           MOVE FUNCTION CHAR ( N ) TO C.
           DISPLAY "CHAR-ID=" C.
           MOVE FUNCTION CHAR ( N + 1 ) TO C.
           DISPLAY "CHAR-EXPR=" C.
           EXIT PROGRAM.
       END PROGRAM G85F3402.
      *>--- test
      *> id: 1989-GR-A_2_9_1-p1
      *> rules: [1989-GR-A.2.9.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION CHAR: "If the
      *> current program collating sequence was not specified by an
      *> ALPHABET clause, the implementor determines the value"
      *> (§1989:A.2.9.4 RV2). No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1989:A.2.9.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1976).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination DOC-A.1-8 (the ordinal position of a native
      *> character is its code unit plus one, so CHAR(66) is A), not on
      *> the rule alone. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-20.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCHAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION CHAR(66) TO X.
           IF X = "A"
               DISPLAY "OK   CHAR(66) is A in the native sequence"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR(66) is A in the native sequence"
           END-IF.
           COMPUTE I = FUNCTION LENGTH(FUNCTION CHAR(66)).
           IF I = 1
               DISPLAY "OK   CHAR is one character"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is one character"
           END-IF.
           MOVE FUNCTION CHAR(66) TO X(2:1).
           IF X(1:2) = "AA"
               DISPLAY "OK   CHAR is an alphanumeric sending item"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL CHAR is an alphanumeric sending item"
           END-IF.
           COMPUTE N = FUNCTION ORD(FUNCTION CHAR(66)).
           IF N = 66
               DISPLAY "OK   ORD of CHAR"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ORD of CHAR"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PCHAR.
      *>--- test
      *> id: 1989-RV-A_2_9_4-1
      *> rules: [1989-RV-A.2.9.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.9.4 RV1 (THE CHAR FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CHARTST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. X.
000600 OBJECT-COMPUTER. X
000700     PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
000800 SPECIAL-NAMES.
000900     ALPHABET MY-ALPHA IS "Z" ALSO "Y" ALSO "X" "A".
001000 DATA DIVISION.
001100 WORKING-STORAGE SECTION.
001200 01  WS-CH PIC X.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     MOVE FUNCTION CHAR (1) TO WS-CH.
001600     DISPLAY WS-CH.
001700     EXIT PROGRAM.
       END PROGRAM CHARTST.
