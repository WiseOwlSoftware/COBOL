      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_11_2
      *> rules: [1985-FMT-VI.6.11.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.2 (THE DIVIDE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 10.
       01 B PIC 99 VALUE 22.
       01 C PIC 99 VALUE 0.
       01 D PIC 99 VALUE 0.
       01 Q PIC 99 VALUE 0.
       01 R PIC 99 VALUE 0.
       01 Z PIC 9 VALUE 0.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  D-E PIC Z9.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 4 INTO A B ROUNDED
               ON SIZE ERROR DISPLAY "F1 SIZE"
               NOT ON SIZE ERROR DISPLAY "F1 OK"
           END-DIVIDE.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY A-E " " B-E.
           DIVIDE Z INTO A
               ON SIZE ERROR DISPLAY "F1 SIZE".
           MOVE A TO A-E
           DISPLAY A-E.
           DIVIDE A INTO 7 GIVING C ROUNDED D.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY C-E " " D-E.
           DIVIDE 15 BY A GIVING C D ROUNDED.
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY C-E " " D-E.
           DIVIDE 5 INTO 17 GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           DIVIDE 19 BY 5 GIVING Q ROUNDED REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE"
               NOT ON SIZE ERROR DISPLAY "F5 OK"
           END-DIVIDE.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           DIVIDE 19 BY Z GIVING Q REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE"
               NOT ON SIZE ERROR DISPLAY "F5 OK"
           END-DIVIDE.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY Q-E " " R-E.
           EXIT PROGRAM.
       END PROGRAM DIVTST.
      *>--- test
      *> id: 1985-FMT-VI_6_11_2-not-on-size-error-first
      *> rules: [1985-FMT-VI.6.11.2]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.11.2 prints DIVIDE's
      *> [ ON SIZE ERROR imperative-statement-1 ] before its
      *> [ NOT ON SIZE ERROR imperative-statement-2 ], and
      *> §1985:IV.2.1 requires the clauses "in the sequence given in
      *> the general format" (both cite.py --check OK). The program
      *> writes the NOT phrase first, so WiseOwl refuses it at 85 with
      *> COBOL0900 at its ON SIZE ERROR (the free order is ISO/IEC
      *> 1989:2002 Annex F.2's relaxation); a compiler that accepts it
      *> fails. The printed order runs in 1985-FMT-VI_6_11_2
      *> (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85D2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 2 INTO A NOT ON SIZE ERROR DISPLAY "OK"
               ON SIZE ERROR DISPLAY "SE" END-DIVIDE
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VI_6_11_2-function-operand-d3
      *> rules: [1985-FMT-VI.6.11.2, 1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.11.2 writes DIVIDE's
      *> identifier-1 of INTO as an identifier, and §1985:IV.4.3.8.3.3
      *> SR4 says a numeric or integer function "may be used only
      *> in an arithmetic expression" (both cite.py --check OK); an
      *> arithmetic statement's operand is not one. The program writes
      *> FUNCTION INTEGER (2.5) there, so WiseOwl refuses it at 85
      *> with COBOL0900 at the function; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15; the landed fix is
      *> kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           DIVIDE FUNCTION INTEGER (2.5) INTO A
           STOP RUN.
      *>--- test
      *> id: 1985-FMT-VI_6_11_2-function-operand-d4
      *> rules: [1985-FMT-VI.6.11.2, 1985-SR-IV.4.3.8.3.3-4]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:VI.6.11.2 writes DIVIDE's
      *> identifier-2 of BY as an identifier, and §1985:IV.4.3.8.3.3
      *> SR4 says a numeric or integer function "may be used only
      *> in an arithmetic expression" (both cite.py --check OK); an
      *> arithmetic statement's operand is not one. The program writes
      *> FUNCTION INTEGER (2.5) there, so WiseOwl refuses it at 85
      *> with COBOL0900 at the function; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15; the landed fix is
      *> kb/Work PB5108).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85D4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 50.
       01  R PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           DIVIDE A BY FUNCTION INTEGER (2.5) GIVING R
           STOP RUN.
      *>--- test
      *> id: g85_bf14_04
      *> rules: [1985-GR-VI.6.11.4-1, 1985-GR-VI.6.11.4-2, 1985-GR-VI.6.11.4-3, 1985-GR-VI.6.11.4-4, 1985-GR-VI.6.11.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.11.4 GR1 - format 1: identifier-1 is stored in a
      *> temporary that is divided into each identifier-2 left to right.
      *> L1 (01 05 15) fails if A, the divisor and the first dividend, is
      *> re-read after it becomes 01 (B and C would stay 10 and 30).
      *> §1985:VI.6.11.4 GR2 - format 2: identifier-1 is divided INTO
      *> identifier-2 and stored in each identifier-3. L2 fails if the
      *> direction is reversed (0.4) or a receiver is skipped; L3 likewise.
      *> §1985:VI.6.11.4 GR3 - format 3: identifier-1 is divided BY
      *> identifier-2 into each identifier-3. L4 fails if the direction is
      *> reversed; L5 if B, both divisor and receiver, is stored before Q.
      *> §1985:VI.6.11.4 GR4 - format 4: quotient into identifier-3, then
      *> the remainder into identifier-4, whose subscript is evaluated just
      *> before that store. L6/L7 fail on a wrong quotient or remainder; L8
      *> if T (I) is resolved with I = 1 rather than the new quotient 5.
      *> §1985:VI.6.11.4 GR5 - format 5 (BY) continues as format 4: L9,
      *> L10 and L11 as L6, L7 and L8 (new quotient 3 selects T (3)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 2.
       01 B PIC 99 VALUE 10.
       01 C PIC 99 VALUE 30.
       01 X PIC 9V9 VALUE 0.
       01 Y PIC 9 VALUE 0.
       01 Q PIC 99 VALUE 0.
       01 R PIC 99 VALUE 0.
       01 Q1 PIC 9V9 VALUE 0.
       01 R1 PIC 9V99 VALUE 0.
       01 I PIC 99 VALUE 1.
       01 TBL.
           05 T PIC 99 OCCURS 6 TIMES.
       01 EX PIC 9.9.
       01 ER PIC 9.99.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  Y-E PIC X.
       01  Q-E PIC Z9.
       01  R-E PIC Z9.
       01  I-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE A INTO A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "L1 " A-E " " B-E " " C-E.
           DIVIDE 4 INTO 10 GIVING X Y ROUNDED.
           MOVE X TO EX.
           MOVE Y TO Y-E
           DISPLAY "L2 " EX " " Y-E.
           DIVIDE B INTO C GIVING Q.
           MOVE Q TO Q-E
           DISPLAY "L3 " Q-E.
           DIVIDE 10 BY 4 GIVING X Y.
           MOVE X TO EX.
           MOVE Y TO Y-E
           DISPLAY "L4 " EX " " Y-E.
           DIVIDE C BY B GIVING Q B.
           MOVE Q TO Q-E
           MOVE B TO B-E
           DISPLAY "L5 " Q-E " " B-E.
           DIVIDE 3 INTO 17 GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY "L6 " Q-E " " R-E.
           DIVIDE 3 INTO 10 GIVING Q1 REMAINDER R1.
           MOVE Q1 TO EX.
           MOVE R1 TO ER.
           DISPLAY "L7 " EX " " ER.
           MOVE ZEROS TO TBL.
           MOVE 1 TO I.
           DIVIDE 3 INTO 17 GIVING I REMAINDER T (I).
           MOVE I TO I-E
           DISPLAY "L8 " I-E " " TBL.
           DIVIDE 17 BY 3 GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           MOVE R TO R-E
           DISPLAY "L9 " Q-E " " R-E.
           DIVIDE 10 BY 3 GIVING Q1 REMAINDER R1.
           MOVE Q1 TO EX.
           MOVE R1 TO ER.
           DISPLAY "L10 " EX " " ER.
           MOVE ZEROS TO TBL.
           MOVE 1 TO I.
           DIVIDE 20 BY 6 GIVING I REMAINDER T (I).
           MOVE I TO I-E
           DISPLAY "L11 " I-E " " TBL.
           EXIT PROGRAM.
       END PROGRAM G85BF1404.
