      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf41_02
      *> rules: [1989-AR-A.2.37.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.37.3 AR2 - "The value of argument-2 must not be
      *> zero": every reference below keeps argument-2 nonzero over
      *> the values the rule permits - a fraction (R1, R2), a negative
      *> integer held in an item (R3, R5) and a negative fraction
      *> computed at run time (R4). A zero argument-2 is outside the
      *> permitted values and its result is undefined (§1989:A.2.2
      *> AR4), so no line probes it. Each value follows §1989:A.2.37.4
      *> RV1, argument-1 - (argument-2 * FUNCTION INTEGER-PART
      *> (argument-1 / argument-2)):
      *>   R1 REM (7.3 0.5)    7.3 / 0.5 = 14.6;  7.3 - 7     =  0.30
      *>   R2 REM (-7.3 0.5)  -14.6 -> -14;      -7.3 + 7     = -0.30
      *>   R3 REM (10 D)      D = -3, -3.33 -> -3; 10 - 9     =  1.00
      *>   R4 REM (1.3 DV)    DV = 0.5 - 0.75 = -0.25, -5.2 -> -5,
      *>                      1.3 - 1.25                     =  0.05
      *>   R5 REM (-11 D2)    D2 = -5, 2.2 -> 2; -11 + 10     = -1.00
      *> A leg fails on a refused fractional, negative or computed
      *> divisor, or on a remainder that floors (R2 would print 0.20,
      *> R3 -2.00, R4 -0.20) or drops the fraction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4102.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N73             PIC S9V9 VALUE -7.3.
       01  D               PIC S9 VALUE -3.
       01  D2              PIC S9 VALUE -5.
       01  N-11            PIC S99 VALUE -11.
       01  DV              PIC S9V99 VALUE 0.
       01  R               PIC -9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION REM (7.3 0.5).
           DISPLAY "R1=" R.
           COMPUTE R = FUNCTION REM (N73 0.5).
           DISPLAY "R2=" R.
           COMPUTE R = FUNCTION REM (10 D).
           DISPLAY "R3=" R.
           COMPUTE DV = 0.5 - 0.75.
           COMPUTE R = FUNCTION REM (1.3 DV).
           DISPLAY "R4=" R.
           COMPUTE R = FUNCTION REM (N-11 D2).
           DISPLAY "R5=" R.
           EXIT PROGRAM.
       END PROGRAM G85BF4102.
      *>--- test
      *> id: g85_f39_02
      *> rules: [1989-FMT-A.2.37.2, 1989-AR-A.2.37.3-1, 1989-RV-A.2.37.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.37.2 - the general format FUNCTION REM ( argument-1
      *> argument-2 ): two arguments separated by a space (R1, R2, R4,
      *> R5) or by a comma (R3). §1989:A.2.37.3 AR1 - "Argument-1 and
      *> argument-2 must be class numeric": integer literals, a signed
      *> integer item, decimal items, a negative literal and an
      *> arithmetic expression are each accepted. §1989:A.2.37.4 RV1 -
      *> the value is argument-1 - (argument-2 * FUNCTION INTEGER-PART
      *> (argument-1 / argument-2)), so it takes the sign of
      *> argument-1:
      *>   R1 REM (17 5)       = 17 - 5 * 3          = 2
      *>   R2 REM (-17 5)      = -17 - 5 * (-3)      = -2
      *>   R3 REM (17, -5)     = 17 - (-5) * (-3)    = 2
      *>   R4 REM (7.5 2)      = 7.5 - 2 * 3         = 1.5
      *>   R5 REM (A + 1 B)    = REM (10 2.75), 10 / 2.75 = 3.63..,
      *>                         10 - 2.75 * 3       = 1.75
      *> A leg fails on a refused format, a refused numeric argument,
      *> a remainder that floors instead of truncating (R2 would print
      *> 3.00, R3 -3.00) or one that drops the fraction (R4, R5). R is
      *> numeric edited (-9.99), so each line shows a space or a minus
      *> sign, one digit, a point and two digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3902.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NEG-17          PIC S99 VALUE -17.
       01  A               PIC 9 VALUE 9.
       01  B               PIC 9V99 VALUE 2.75.
       01  HALF            PIC 9V9 VALUE 7.5.
       01  R               PIC -9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION REM (17 5).
           DISPLAY "R1=" R.
           COMPUTE R = FUNCTION REM (NEG-17 5).
           DISPLAY "R2=" R.
           COMPUTE R = FUNCTION REM (17, -5).
           DISPLAY "R3=" R.
           COMPUTE R = FUNCTION REM (HALF 2).
           DISPLAY "R4=" R.
           COMPUTE R = FUNCTION REM (A + 1 B).
           DISPLAY "R5=" R.
           EXIT PROGRAM.
       END PROGRAM G85F3902.
      *>--- test
      *> id: 1989-RV-A_2_37_1-p1
      *> rules: [1989-RV-A.2.37.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.37.1 p1 (THE REM FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21REM.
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
           COMPUTE R = FUNCTION REM(11 5).
           IF NOT (R = 1)
               DISPLAY "BAD REM1" MOVE 1 TO E.
           COMPUTE R = FUNCTION REM(-11 5).
           IF NOT (R = -1)
               DISPLAY "BAD REM2" MOVE 1 TO E.
           COMPUTE R = FUNCTION REM(7.5 2).
           IF NOT (R = 1.5)
               DISPLAY "BAD REM3" MOVE 1 TO E.
           COMPUTE W = FUNCTION REM(7 2) + 0.
           IF E = 0 DISPLAY "S21REM OK" ELSE DISPLAY "S21REM FAIL".
           EXIT PROGRAM.
       END PROGRAM S21REM.
      *>--- test
      *> id: g85_f37_07
      *> rules: [1989-RV-A.2.37.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.37.4 RV1 - REM is argument-1 - (argument-2 * FUNCTION
      *> INTEGER-PART (argument-1 / argument-2)); INTEGER-PART truncates
      *> toward zero (§1989:A.2.18.4 RV2, RV3), so the remainder takes
      *> the sign of argument-1. (11 4) -> 3; (-11 4) -> -11 - 4 * -2 =
      *> -3 (a floor-based remainder would give 1); (11 -4) -> 11 - (-4
      *> * -2) = 3; (-11 -4) -> -11 - (-4 * 2) = -3; (7.5 2) -> 7.5 - 2
      *> * 3 = 1.5; (-1.25 0.5) -> -1.25 - 0.5 * -2 = -0.25.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3707.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P11     PIC S99     VALUE 11.
       01 M11     PIC S99     VALUE -11.
       01 M4      PIC S9      VALUE -4.
       01 N2      PIC S9V99   VALUE -1.25.
       01 R       PIC S9(3)V9(4).
       01 E       PIC -ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION REM (P11 4).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION REM (M11 4).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION REM (P11 M4).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION REM (M11 M4).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION REM (7.5 2).
           MOVE R TO E. DISPLAY "[" E "]".
           COMPUTE R = FUNCTION REM (N2 0.5).
           MOVE R TO E. DISPLAY "[" E "]".
           EXIT PROGRAM.
       END PROGRAM G85F3707.
