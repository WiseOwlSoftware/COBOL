      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_03
      *> rules: [1989-AR-A.2.6.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.6.3 AR1 - argument-1 of ANNUITY is class numeric: a
      *> numeric data item, a numeric literal and an arithmetic
      *> expression are each accepted as the interest rate.
      *> Line 1: ANNUITY (W-RATE, 2), rate 0.1, §1989:A.2.6.4 RV2:
      *> 0.1 / (1 - 1.1 ** -2) = 0.121 / 0.21 = 0.576190... -> 0.5762.
      *> Line 2: ANNUITY (0, 4), §1989:A.2.6.4 RV1: 1 / 4 = 0.2500.
      *> Line 3: ANNUITY (W-RATE - W-RATE, 5) = ANNUITY (0, 5) = 0.2000.
      *> Results are ROUNDED to four places.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RATE PIC 9V9    VALUE 0.1.
       01 W-R    PIC 9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (W-RATE, 2).
           DISPLAY "ANNUITY(0.1,2)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0, 4).
           DISPLAY "ANNUITY(0,4)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (W-RATE - W-RATE, 5).
           DISPLAY "ANNUITY(0.1-0.1,5)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3203.
      *>--- test
      *> id: g85_f33_06
      *> rules: [1989-AR-A.2.6.3-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.6.3 AR3 - argument-2 a positive integer, given as a
      *> literal (lines 1, 3, 5), an integer expression (line 2) and an
      *> integer data item (line 4); values by §1989:A.2.6.4 RV1 (rate zero:
      *> 1 / argument-2) and RV2, rounded to 4 places. A refusal of any
      *> integer form, or a wrong ratio, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3306.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       01 W-P PIC 9(2) VALUE 12.
       01 W-R PIC 9V9(4).
       01 W-E PIC 9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0 4).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0.1, W-N + 1).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0 3).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0 W-P).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R ROUNDED = FUNCTION ANNUITY (0.05 1).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3306.
      *>--- test
      *> id: g85_f34_05
      *> rules: [1989-FMT-A.2.6.2, 1989-AR-A.2.6.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.6.2 - FUNCTION ANNUITY ( argument-1 argument-2 ), the
      *> two arguments separated by a space (all lines). §1989:A.2.6.3
      *> AR2 - argument-1 >= 0: its boundary value zero, as a literal
      *> and as a data item, is accepted and §1989:A.2.6.4 RV1 gives 1 /
      *> argument-2 = 1 / 4 = 0.25 (lines 1-2); the positive rate 0.1
      *> with 2 periods takes §1989:A.2.6.4 RV2: 0.1 / (1 - 1.1 ** -2) =
      *> 0.1 / 0.17355371.. = 0.57619047.. (line 3). Each value is an
      *> approximation, pinned by a narrow range. A line fails if the
      *> format is refused, zero is rejected, or a value leaves its
      *> range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R     PIC S9V9(6).
       01  RATE  PIC 9V99 VALUE 0.
       01  NPER  PIC 99 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION ANNUITY ( 0 4 ).
           IF R NOT < 0.249999 AND R NOT > 0.250001
               DISPLAY "ANN-ZERO-LIT OK"
           ELSE
               DISPLAY "ANN-ZERO-LIT BAD"
           END-IF.
           COMPUTE R = FUNCTION ANNUITY ( RATE NPER ).
           IF R NOT < 0.249999 AND R NOT > 0.250001
               DISPLAY "ANN-ZERO-ID OK"
           ELSE
               DISPLAY "ANN-ZERO-ID BAD"
           END-IF.
           MOVE 0.10 TO RATE.
           MOVE 2 TO NPER.
           COMPUTE R = FUNCTION ANNUITY ( RATE NPER ).
           IF R NOT < 0.576190 AND R NOT > 0.576191
               DISPLAY "ANN-RATE OK"
           ELSE
               DISPLAY "ANN-RATE BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F3405.
      *>--- test
      *> id: 1989-GR-A_2_6_1-p1
      *> rules: [1989-GR-A.2.6.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.6.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1969).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe annuity-85: ANNUITY value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PANNUIT.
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
           COMPUTE R ROUNDED = FUNCTION ANNUITY(0 4).
           IF R = 0.25
               DISPLAY "OK   ANNUITY value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ANNUITY value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ANNUITY(0.1 2).
           IF R = 0.576190
               DISPLAY "OK   ANNUITY value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ANNUITY value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ANNUITY(0 4) * 2 - FUNCTION
               ANNUITY(0 4).
           IF R = 0.25
               DISPLAY "OK   ANNUITY in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ANNUITY in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION ANNUITY(0
               1)) 7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PANNUIT.
