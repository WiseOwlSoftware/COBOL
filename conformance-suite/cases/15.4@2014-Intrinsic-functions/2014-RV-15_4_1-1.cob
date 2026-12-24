      *>--- conformance-case
      *> id: 2014-RV-15_4_1-1
      *> rules: [2014-RV-15.4.1-1, 2014-FMT-15.32.1]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.4.1 RV1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EAE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9V9(9) VALUE 0.073456789.
       01 T PIC S9V9(30) VALUE 0.000000000000000000000000000001.
       01 N PIC 9(3) VALUE 37.
       01 S PIC S9(5)V99 VALUE -12.5.
       01 Z PIC S9(5) VALUE 0.
       PROCEDURE DIVISION.
       M.
           IF FUNCTION ANNUITY(A N) =
              A / (1 - (1 + A) ** (- N))
             DISPLAY "1 EQ" ELSE DISPLAY "1 NE" END-IF
           IF FUNCTION ANNUITY(T N) =
              T / (1 - (1 + T) ** (- N))
             DISPLAY "2 EQ" ELSE DISPLAY "2 NE" END-IF
           IF FUNCTION ANNUITY(0 N) =
              1 / N
             DISPLAY "3 EQ" ELSE DISPLAY "3 NE" END-IF
           IF FUNCTION ABS(S) =
              - S
             DISPLAY "4 EQ" ELSE DISPLAY "4 NE" END-IF
           IF FUNCTION ABS(S / 7) =
              - (S / 7)
             DISPLAY "5 EQ" ELSE DISPLAY "5 NE" END-IF
           IF FUNCTION ABS(Z) =
              0
             DISPLAY "6 EQ" ELSE DISPLAY "6 NE" END-IF
           IF FUNCTION ANNUITY(A / 3 N) =
              (A / 3) / (1 - (1 + (A / 3))
               ** (- N))
             DISPLAY "7 EQ" ELSE DISPLAY "7 NE" END-IF
           IF FUNCTION PRESENT-VALUE(A S N) =
              S / (1 + A) ** 1
               + N / (1 + A) ** 2
             DISPLAY "8 EQ" ELSE DISPLAY "8 NE" END-IF
           IF FUNCTION VARIANCE(A S N) =
              ((A - FUNCTION MEAN(A S N)) ** 2
               + (S - FUNCTION MEAN(A S N)) ** 2
               + (N - FUNCTION MEAN(A S N)) ** 2) / 3
             DISPLAY "9 EQ" ELSE DISPLAY "9 NE" END-IF
           IF FUNCTION EXP(A) =
              FUNCTION E ** A
             DISPLAY "10 EQ" ELSE DISPLAY "10 NE" END-IF
           IF FUNCTION EXP10(A) =
              10 ** A
             DISPLAY "11 EQ" ELSE DISPLAY "11 NE" END-IF
           IF FUNCTION MOD(-11 5) =
              -11 - (5 * FUNCTION INTEGER(-11 / 5))
             DISPLAY "12 EQ" ELSE DISPLAY "12 NE" END-IF
           IF FUNCTION REM(S A) =
              S - (A * FUNCTION INTEGER-PART(S / A))
             DISPLAY "13 EQ" ELSE DISPLAY "13 NE" END-IF
           IF FUNCTION FRACTION-PART(S) =
              S - FUNCTION INTEGER-PART(S)
             DISPLAY "14 EQ" ELSE DISPLAY "14 NE" END-IF
           IF FUNCTION SUM(A S N) =
              A + S + N
             DISPLAY "15 EQ" ELSE DISPLAY "15 NE" END-IF
           IF FUNCTION RANGE(A S N) =
              FUNCTION MAX(A S N) - FUNCTION MIN(A S N)
             DISPLAY "16 EQ" ELSE DISPLAY "16 NE" END-IF
           IF FUNCTION MEDIAN(A S N 2) =
              (A + 2) / 2
             DISPLAY "17 EQ" ELSE DISPLAY "17 NE" END-IF
           IF FUNCTION FACTORIAL(5) =
              120
             DISPLAY "18 EQ" ELSE DISPLAY "18 NE" END-IF
           STOP RUN.
