      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_07
      *> rules: [1989-AR-A.2.36.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.36.3 AR1 - argument-1 of RANGE is class numeric:
      *> numeric data items, numeric literals and arithmetic expressions
      *> are each accepted. §1989:A.2.36.4 RV1: greatest minus least.
      *> Line 1: RANGE (W-A, -3, W-A * 5), W-A = 1: 5 - (-3) = 8.0.
      *> Line 2: RANGE (1.5, W-NEG), W-NEG = -1: 1.5 - (-1) = 2.5.
      *> Line 3: RANGE (W-A - 2.5, W-A) = 1 - (-1.5) = 2.5; the sign of
      *> the expression decides which argument is least.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3207.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A    PIC 9      VALUE 1.
       01 W-NEG  PIC S9     VALUE -1.
       01 W-R    PIC 99.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION RANGE (W-A, -3, W-A * 5).
           DISPLAY "RANGE(1,-3,5)=" W-R.
           COMPUTE W-R = FUNCTION RANGE (1.5, W-NEG).
           DISPLAY "RANGE(1.5,-1)=" W-R.
           COMPUTE W-R = FUNCTION RANGE (W-A - 2.5, W-A).
           DISPLAY "RANGE(-1.5,1)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3207.
      *>--- test
      *> id: g85_bf05_08
      *> rules: [1989-FMT-A.2.36.2]
      *> accept: [85]
      *>---
      * §1989:A.2.36.2 - FUNCTION RANGE ( { argument-1 } ... ) accepted
      *    with one, two and three arguments and an ALL subscript;
      *    values from
      * §1989:A.2.36.4 RV1 "equal to the greatest value of argument-1
      *    minus the least value of argument-1":
      * RAN1 (7) = 0; RAN2 (1.25 4) = 2.75; RAN3 (3 9 4) = 6;
      * RAN4 T (ALL) = 8 - 1 = 7.
      * §1989:A.2.2 AR4 - the repeated argument as T (ALL): T = 2.50
      *    8.00 1.00, "as if each table element ... were specified".
      * Results are COMPUTEd into ZZZ9.9999, so a value shows as 4
      *    integer and 4 fraction positions with leading zeros as
      *    spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0508.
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
           COMPUTE E = FUNCTION RANGE (7).
           DISPLAY "RAN1=" E.
           COMPUTE E = FUNCTION RANGE (1.25 4).
           DISPLAY "RAN2=" E.
           COMPUTE E = FUNCTION RANGE (3 9 4).
           DISPLAY "RAN3=" E.
           COMPUTE E = FUNCTION RANGE (T (ALL)).
           DISPLAY "RAN4=" E.
           EXIT PROGRAM.
       END PROGRAM G85BF0508.
      *>--- test
      *> id: 1989-RV-A_2_36_1-T1_1
      *> rules: [1989-RV-A.2.36.1-T1.1]
      *> accept: [85]
      *>---
      *> §1989:A.2.36.1 Table 1 row 1 (THE RANGE FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21RNGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION RANGE(3 9 1).
           IF NOT (R = 8)
               DISPLAY "BAD RGI1" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION RANGE(3 9 1) 5).
           IF NOT (W = 3)
               DISPLAY "BAD RGI2" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21RNGI OK" ELSE DISPLAY "S21RNGI FAIL".
           EXIT PROGRAM.
       END PROGRAM S21RNGI.
      *>--- test
      *> id: 1989-RV-A_2_36_1-T1_2
      *> rules: [1989-RV-A.2.36.1-T1.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.36.1 Table 1 row 2 (THE RANGE FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21RNGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION RANGE(1.5 4 2).
           IF NOT (R = 2.5)
               DISPLAY "BAD RGN1" MOVE 1 TO E.
           COMPUTE W = FUNCTION RANGE(1.5 4) + 0.
           IF E = 0 DISPLAY "S21RNGN OK" ELSE DISPLAY "S21RNGN FAIL".
           EXIT PROGRAM.
       END PROGRAM S21RNGN.
      *>--- test
      *> id: g85_bf40_07
      *> rules: [1989-RV-A.2.36.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.36.4 RV1 - the greatest argument-1 minus the least,
      *> both found by the rules for simple conditions.
      *> §1985:VI.6.3.1.1.1 - numeric operands compare by algebraic
      *> value; the length of a literal is not significant. RANGE1 10.5
      *> - (-20) = 30.5; RANGE2 7 - 3 = 4; RANGE3 3.5 - (-5) = 8.5. A
      *> text or unsigned compare, or first minus last, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4007.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION RANGE (9 10.5 NEG20).
           DISPLAY "RANGE1 " R.
           COMPUTE R = FUNCTION RANGE (3 7 5).
           DISPLAY "RANGE2 " R.
           COMPUTE R = FUNCTION RANGE (N2 N1 N3).
           DISPLAY "RANGE3 " R.
           EXIT PROGRAM.
       END PROGRAM G85BF4007.
