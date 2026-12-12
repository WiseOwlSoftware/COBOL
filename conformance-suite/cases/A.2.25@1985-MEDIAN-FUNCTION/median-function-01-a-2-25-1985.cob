      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f37_03
      *> rules: [1989-AR-A.2.25.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.25.3 AR1 - argument-1 of MEDIAN is class numeric:
      *> every argument is class numeric (unsigned integer item, signed
      *> noninteger items, numeric literals) and the program must be
      *> accepted and run. Values per §1989:A.2.25.4 RV2: (7 -1.25 3)
      *> sorted -1.25 3 7, odd count, middle 3; (7 -1.25 3 -0.75) sorted
      *> -1.25 -0.75 3 7, even count, mean of -0.75 and 3 = 1.125;
      *> MEDIAN (5) = 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3703.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 N3      PIC S9V99   VALUE -0.75.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MEDIAN (N1 N2 3).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MEDIAN (N1 N2 3 N3).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MEDIAN (5).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3703.
      *>--- test
      *> id: g85_bf05_06
      *> rules: [1989-FMT-A.2.25.2, 1989-RV-A.2.25.4-2]
      *> accept: [85]
      *>---
      * §1989:A.2.25.2 - FUNCTION MEDIAN ( { argument-1 } ... ) accepted
      *    with one to four arguments and an ALL subscript (every line
      *    pins it).
      * §1989:A.2.25.4 RV2 - odd count: "at least half of the
      *    occurrences referenced by argument-1 are greater than or
      *    equal to the returned value" and at least half less or equal;
      *    even count: "the arithmetic mean of the values referenced by
      *    the two middle occurrences":
      * MED1 (7) = 7 (odd, one); MED2 (3 1 2) = 2 (odd, unsorted input);
      * MED3 (5 1 5) = 5 (odd, duplicates); MED4 (2 9) = 5.5 (even);
      * MED5 (4 1 3 10) sorted 1 3 4 10 -> (3 + 4) / 2 = 3.5 (even; the
      *    unsorted middle pair 1 3 would give 2); MED6 T (ALL) = 2.50
      *    8.00 1.00 sorted 1 2.5 8 -> 2.5 (odd);
      * MED7 (T (ALL) 4) sorted 1 2.5 4 8 -> (2.5 + 4) / 2 = 3.25
      *    (even).
      * §1989:A.2.2 AR4 - the repeated argument as T (ALL): T = 2.50
      *    8.00 1.00, "as if each table element ... were specified".
      * Results are COMPUTEd into ZZZ9.9999, so a value shows as 4
      *    integer and 4 fraction positions with leading zeros as
      *    spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0506.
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
           COMPUTE E = FUNCTION MEDIAN (7).
           DISPLAY "MED1=" E.
           COMPUTE E = FUNCTION MEDIAN (3 1 2).
           DISPLAY "MED2=" E.
           COMPUTE E = FUNCTION MEDIAN (5 1 5).
           DISPLAY "MED3=" E.
           COMPUTE E = FUNCTION MEDIAN (2 9).
           DISPLAY "MED4=" E.
           COMPUTE E = FUNCTION MEDIAN (4 1 3 10).
           DISPLAY "MED5=" E.
           COMPUTE E = FUNCTION MEDIAN (T (ALL)).
           DISPLAY "MED6=" E.
           COMPUTE E = FUNCTION MEDIAN (T (ALL) 4).
           DISPLAY "MED7=" E.
           EXIT PROGRAM.
       END PROGRAM G85BF0506.
      *>--- test
      *> id: 1989-GR-A_2_25_1-p1
      *> rules: [1989-GR-A.2.25.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.25.1 p1 (THE MEDIAN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe median-85: MEDIAN value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMEDIAN.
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
           COMPUTE R ROUNDED = FUNCTION MEDIAN(5 1 3).
           IF R = 3
               DISPLAY "OK   MEDIAN value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEDIAN value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION MEDIAN(4 1 3 2).
           IF R = 2.5
               DISPLAY "OK   MEDIAN value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEDIAN value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION MEDIAN(5 1 3) * 2 - FUNCTION
               MEDIAN(5 1 3).
           IF R = 3
               DISPLAY "OK   MEDIAN in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MEDIAN in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION MEDIAN(5
               1 3)) 7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMEDIAN.
      *>--- test
      *> id: g85_bf40_03
      *> rules: [1989-RV-A.2.25.4-1, 1989-RV-A.2.25.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.25.4 RV1 - the content of the argument-1 with the
      *> middle value once all are sorted; §1989:A.2.25.4 RV3 - the sort
      *> compares by the rules for simple conditions (algebraic value).
      *> §1985:VI.6.3.1.1.1 - numeric operands compare by algebraic
      *> value; the length of a literal is not significant. MED1 5 1 3
      *> sorts 1 3 5; MED2 10 9.5 -20 sorts -20 9.5 10 (a text or
      *> unsigned sort picks another); MED3 TE(ALL) 9 7 1 5 3 sorts 1 3
      *> 5 7 9. An unsorted middle (the 2nd written) fails each line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4003.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       01 TV PIC X(10) VALUE "0907010503".
       01 T REDEFINES TV.
           05 TE PIC 99 OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MEDIAN (5 1 3).
           DISPLAY "MED1 " R.
           COMPUTE R = FUNCTION MEDIAN (10 9.5 NEG20).
           DISPLAY "MED2 " R.
           COMPUTE R = FUNCTION MEDIAN (TE (ALL)).
           DISPLAY "MED3 " R.
           EXIT PROGRAM.
       END PROGRAM G85BF4003.
