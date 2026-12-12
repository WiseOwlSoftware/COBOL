      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f37_02
      *> rules: [1989-AR-A.2.24.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.24.3 AR1 - argument-1 of MEAN is class numeric: every
      *> argument here is class numeric (an unsigned integer item, a
      *> signed noninteger item, numeric literals) and the program must
      *> be accepted and run. The values pin §1989:A.2.24.4 RV2 (sum /
      *> number of arguments) so a mis-bound argument shows: (7 - 1.25 +
      *> 3 + N3=-0.75) / 4 = 2; MEAN (7) = 7; MEAN (1 2) = 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3702.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 N3      PIC S9V99   VALUE -0.75.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MEAN (N1 N2 3 N3).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MEAN (N1).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MEAN (1 2).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3702.
      *>--- test
      *> id: g85_bf05_05
      *> rules: [1989-FMT-A.2.24.2]
      *> accept: [85]
      *>---
      * §1989:A.2.24.2 - FUNCTION MEAN ( { argument-1 } ... ): one, two
      *    and three arguments and an ALL subscript are each accepted at
      *    85; values from §1989:A.2.24.4 RV2 "the sum of the argument-1
      *    series divided by the number of occurrences referenced by
      *    argument-1":
      * MEA1 (7) = 7; MEA2 (1 2) = 1.5; MEA3 (3 9 6) = 6;
      * MEA4 (T (ALL) 0.50) = (2.5 + 8 + 1 + 0.5) / 4 = 3.
      * §1989:A.2.2 AR4 - the repeated argument as T (ALL): T = 2.50
      *    8.00 1.00, "as if each table element ... were specified".
      * Results are COMPUTEd into ZZZ9.9999, so a value shows as 4
      *    integer and 4 fraction positions with leading zeros as
      *    spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0505.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-TBL.
           02  T           PIC 9(2)V99 OCCURS 3 TIMES.
       01  E               PIC ZZZ9.9999.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 2.50 TO T (1).
           MOVE 8.00 TO T (2).
           MOVE 1.00 TO T (3).
           COMPUTE E = FUNCTION MEAN (7).
           DISPLAY "MEA1=" E.
           COMPUTE E = FUNCTION MEAN (1 2).
           DISPLAY "MEA2=" E.
           COMPUTE E = FUNCTION MEAN (3 9 6).
           DISPLAY "MEA3=" E.
           COMPUTE E = FUNCTION MEAN (T (ALL) 0.50).
           DISPLAY "MEA4=" E.
           EXIT PROGRAM.
       END PROGRAM G85BF0505.
      *>--- test
      *> id: 1989-GR-A_2_24_1-p1
      *> rules: [1989-GR-A.2.24.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.24.1 p1 (THE MEAN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe mean-85: MEAN value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMEAN.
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
           COMPUTE R ROUNDED = FUNCTION MEAN(1 2 4).
           IF R = 2.333333
               DISPLAY "OK   MEAN value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEAN value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION MEAN(6).
           IF R = 6
               DISPLAY "OK   MEAN value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEAN value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION MEAN(1 2 4) * 2 - FUNCTION
               MEAN(1 2 4).
           IF R = 2.333333
               DISPLAY "OK   MEAN in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEAN in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION MEAN(2
               4)) 7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMEAN.
      *>--- test
      *> id: g85_bf40_02
      *> rules: [1989-RV-A.2.24.4-1, 1989-RV-A.2.24.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.24.4 RV1 - the arithmetic mean of the argument-1
      *> series; §1989:A.2.24.4 RV2 - the sum divided by the number of
      *> occurrences referenced by argument-1 (an ALL subscript
      *> references each one). MEAN1 10.5/4; MEAN2 (-5+2)/2; MEAN3
      *> TE(ALL) is 4 occurrences, 12/4; MEAN4 two occurrences, 7/2. A
      *> divisor of other than the occurrence count, or a lost sign or
      *> fraction, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       01 TV PIC X(8) VALUE "01020306".
       01 T REDEFINES TV.
           05 TE PIC 99 OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MEAN (1 2 3 4.5).
           DISPLAY "MEAN1 " R.
           COMPUTE R = FUNCTION MEAN (N1 N3).
           DISPLAY "MEAN2 " R.
           COMPUTE R = FUNCTION MEAN (TE (ALL)).
           DISPLAY "MEAN3 " R.
           COMPUTE R = FUNCTION MEAN (TE (1) TE (4)).
           DISPLAY "MEAN4 " R.
           EXIT PROGRAM.
       END PROGRAM G85BF4002.
