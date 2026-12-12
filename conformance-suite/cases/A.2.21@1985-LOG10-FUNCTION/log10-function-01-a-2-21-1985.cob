      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf38_05
      *> rules: [1989-AR-A.2.21.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.21.3 AR1 - argument-1 of class numeric: a numeric
      *> literal, DISPLAY items (integer and fraction), a COMPUTATIONAL item
      *> and an arithmetic expression are each accepted and give the base-10
      *> logarithm (§1989:A.2.21.4 RV1), rounded to four places.
      *> A refusal of any numeric form or a wrong value fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3805.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  H           PIC 9(3)    VALUE 100.
       01  F           PIC V99     VALUE .01.
       01  C           PIC 9(4)    COMP VALUE 2.
       01  X           PIC 9       VALUE 1.
       01  R           PIC S9V9(4).
       01  E           PIC -9.9(4).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R ROUNDED = FUNCTION LOG10 (1000).
           MOVE R TO E.
           DISPLAY "LOG10(1000) " E.
           COMPUTE R ROUNDED = FUNCTION LOG10 (H).
           MOVE R TO E.
           DISPLAY "LOG10(100)  " E.
           COMPUTE R ROUNDED = FUNCTION LOG10 (X * 10).
           MOVE R TO E.
           DISPLAY "LOG10(X*10) " E.
           COMPUTE R ROUNDED = FUNCTION LOG10 (F).
           MOVE R TO E.
           DISPLAY "LOG10(.01)  " E.
           COMPUTE R ROUNDED = FUNCTION LOG10 (C).
           MOVE R TO E.
           DISPLAY "LOG10(2)    " E.
           EXIT PROGRAM.
       END PROGRAM G85BF3805.
      *>--- test
      *> id: g85_bf39_02
      *> rules: [1989-AR-A.2.21.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.21.3 AR2 - LOG10 with arguments that satisfy
      *> "The value of argument-1 must be greater than zero.": a
      *> data item 1000, a fraction 0.01, and an arithmetic expression
      *> 0.5 * 4. Each is > 0, so a 1985 compiler must accept and
      *> evaluate them (§1989:A.2.21.4 RV1: the approximation of the
      *> logarithm to the base 10). Rounded to 4 places:
      *> log10 1000 = 3.0000, log10 0.01 = -2.0000,
      *> log10 2 = 0.3010 (0.30103...). A compiler that refuses a legal
      *> positive argument or computes the wrong base or sign fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3902.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-THOU PIC 9(4) VALUE 1000.
       01 W-HUND PIC V99 VALUE 0.01.
       01 W-R    PIC S9V9(4).
       01 W-E    PIC -9.9999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-R ROUNDED = FUNCTION LOG10 (W-THOU).
           MOVE W-R TO W-E.
           DISPLAY "LOG10-1000=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION LOG10 (W-HUND).
           MOVE W-R TO W-E.
           DISPLAY "LOG10-HUNDREDTH=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION LOG10 (0.5 * 4).
           MOVE W-R TO W-E.
           DISPLAY "LOG10-EXPR=" W-E.
           EXIT PROGRAM.
       END PROGRAM G85BF3902.
      *>--- test
      *> id: 1989-GR-A_2_21_1-p1
      *> rules: [1989-GR-A.2.21.1-p1, 1989-FMT-A.2.21.2]
      *> accept: [85]
      *>---
      *> Also the accepted witness of §1989:A.2.21.2, the general format
      *> FUNCTION LOG10 ( argument-1 ): each reference below writes that
      *> form (kb/Work PB5740).
      *> §1989:A.2.21.1 p1 (THE LOG10 FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe log10-85: LOG10 value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLOG10.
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
           COMPUTE R ROUNDED = FUNCTION LOG10(1000).
           IF R = 3
               DISPLAY "OK   LOG10 value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG10 value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION LOG10(2).
           IF R = 0.301030
               DISPLAY "OK   LOG10 value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG10 value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION LOG10(1000) * 2 - FUNCTION
               LOG10(1000).
           IF R = 3
               DISPLAY "OK   LOG10 in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG10 in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION
               LOG10(1000)) 7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PLOG10.
