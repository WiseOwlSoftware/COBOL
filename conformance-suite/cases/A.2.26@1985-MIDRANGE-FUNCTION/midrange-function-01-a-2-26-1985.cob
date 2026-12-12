      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f37_04
      *> rules: [1989-AR-A.2.26.3-1, 1989-RV-A.2.26.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.26.3 AR1 - every argument is class numeric (integer
      *> and signed noninteger items, numeric literals): accepted and
      *> run. §1989:A.2.26.4 RV1 - the mean of the greatest and least
      *> argument, compared as simple conditions do (§1985:VI.6.3.1.1.1:
      *> by algebraic value). Line 1: (3 M7=-7 10 1) -> (10 + -7) / 2 =
      *> 1.5 (a magnitude comparison would give (10 + 1) / 2 = 5.5).
      *> Line 2: (N2=-1.25 N1=7 0.125) -> (7 + -1.25) / 2 = 2.875. Line
      *> 3: (M4=-4 M8=-8) -> -6. Line 4: one argument (42) -> 42.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3704.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 M4      PIC S9      VALUE -4.
       01 M7      PIC S9      VALUE -7.
       01 M8      PIC S9      VALUE -8.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MIDRANGE (3 M7 10 1).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MIDRANGE (N2 N1 0.125).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MIDRANGE (M4 M8).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION MIDRANGE (42).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3704.
      *>--- test
      *> id: g85_bf05_07
      *> rules: [1989-FMT-A.2.26.2]
      *> accept: [85]
      *>---
      * §1989:A.2.26.2 - FUNCTION MIDRANGE ( { argument-1 } ... )
      *    accepted with one, two and three arguments and an ALL
      *    subscript; values from
      * §1989:A.2.26.4 RV1 "the arithmetic mean of the greatest
      *    argument-1 value and the least argument-1 value":
      * MID1 (7) = 7; MID2 (2 5) = 3.5; MID3 (3 9 4) = (3 + 9) / 2 = 6;
      * MID4 T (ALL) = (1 + 8) / 2 = 4.5.
      * §1989:A.2.2 AR4 - the repeated argument as T (ALL): T = 2.50
      *    8.00 1.00, "as if each table element ... were specified".
      * Results are COMPUTEd into ZZZ9.9999, so a value shows as 4
      *    integer and 4 fraction positions with leading zeros as
      *    spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0507.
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
           COMPUTE E = FUNCTION MIDRANGE (7).
           DISPLAY "MID1=" E.
           COMPUTE E = FUNCTION MIDRANGE (2 5).
           DISPLAY "MID2=" E.
           COMPUTE E = FUNCTION MIDRANGE (3 9 4).
           DISPLAY "MID3=" E.
           COMPUTE E = FUNCTION MIDRANGE (T (ALL)).
           DISPLAY "MID4=" E.
           EXIT PROGRAM.
       END PROGRAM G85BF0507.
      *>--- test
      *> id: 1989-GR-A_2_26_1-p1
      *> rules: [1989-GR-A.2.26.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.26.1 p1 (THE MIDRANGE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MID.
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
           COMPUTE R = FUNCTION MIDRANGE(3 9 -1 5).
           IF NOT (R = 4)
               DISPLAY "BAD MID1" MOVE 1 TO E.
           COMPUTE R = FUNCTION MIDRANGE(1 2).
           IF NOT (R = 1.5)
               DISPLAY "BAD MID2" MOVE 1 TO E.
           COMPUTE W = FUNCTION MIDRANGE(1 3) + 0.
           IF E = 0 DISPLAY "S21MID OK" ELSE DISPLAY "S21MID FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MID.
