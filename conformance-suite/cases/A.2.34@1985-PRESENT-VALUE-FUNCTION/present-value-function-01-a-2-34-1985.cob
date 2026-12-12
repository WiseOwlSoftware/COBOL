      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_06
      *> rules: [1989-AR-A.2.34.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.34.3 AR1 - argument-1 and argument-2 of
      *> PRESENT-VALUE are class numeric: numeric data items, numeric
      *> literals and arithmetic expressions are each accepted in both
      *> positions. §1989:A.2.34.4 RV1: sum of argument-2 / (1 +
      *> argument-1) ** n, n = 1, 2, ... ROUNDED to two places.
      *> Line 1: PV (W-RATE, 110, 121), rate 0.1: 110/1.1 + 121/1.21 =
      *> 100 + 100 = 200.00.
      *> Line 2: PV (0, W-AMT, W-AMT * 2), W-AMT = 50: 50+100 = 150.00.
      *> Line 3: PV (W-RATE * 0, 0 - W-AMT, 25) = -50 + 25 = -25.00; the
      *> sign of an argument-2 expression is kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3206.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-RATE PIC 9V9    VALUE 0.1.
       01 W-AMT  PIC 999    VALUE 50.
       01 W-R    PIC -999.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED =
               FUNCTION PRESENT-VALUE (W-RATE, 110, 121).
           DISPLAY "PV(0.1,110,121)=" W-R.
           COMPUTE W-R ROUNDED =
               FUNCTION PRESENT-VALUE (0, W-AMT, W-AMT * 2).
           DISPLAY "PV(0,50,100)=" W-R.
           COMPUTE W-R ROUNDED =
               FUNCTION PRESENT-VALUE (W-RATE * 0, 0 - W-AMT, 25).
           DISPLAY "PV(0,-50,25)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3206.
      *>--- test
      *> id: g85_bf42_03
      *> rules: [1989-FMT-A.2.34.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.34.2 - FUNCTION PRESENT-VALUE ( argument-1 { argument-2 } ... ):
      *> one rate and one or more amounts. Values from §1989:A.2.34.4 RV1:
      *> sum of argument-2 / (1 + argument-1) ** n, n = 1, 2, ...; each
      *> result is ROUNDED to 2 places, so the approximation shows exactly.
      *>   PV (1 100)              100/2                     -> 50.00
      *>   PV (1 100 100)          100/2 + 100/4             -> 75.00
      *>   PV (0, 10, 20, 30)      10 + 20 + 30              -> 60.00
      *>   PV (0.25 125)           125/1.25                  -> 100.00
      *>   PV (-0.5 50)            50/0.5 (AR2: > -1 legal)  -> 100.00
      *>   PV (A - 4 100)          rate 1, 100/2             -> 50.00
      *>   PV (RATE AMT (ALL))     110/1.1 + 121/1.21        -> 200.00
      *> A leg fails if a count of argument-2, a separator or an argument
      *> form is refused, or a term is omitted or mis-exponented.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                    PIC 9(3)    VALUE 5.
       01  WS-RATE                 PIC 9V99    VALUE 0.10.
       01  WS-TAB.
           05  WS-AMT              PIC 9(3)    OCCURS 2 TIMES.
       01  WS-R                    PIC 9(6)V99.
       01  WS-SHOW                 PIC Z(5)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 110 TO WS-AMT (1).
           MOVE 121 TO WS-AMT (2).
           COMPUTE WS-R ROUNDED = FUNCTION PRESENT-VALUE (1 100).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED = FUNCTION PRESENT-VALUE (1 100 100).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE (0, 10, 20, 30).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED = FUNCTION PRESENT-VALUE (0.25 125).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED = FUNCTION PRESENT-VALUE (-0.5 50).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE (WS-A - 4 100).
           PERFORM SHOW-PARA.
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE (WS-RATE WS-AMT (ALL)).
           PERFORM SHOW-PARA.
           EXIT PROGRAM.
       SHOW-PARA.
           MOVE WS-R TO WS-SHOW.
           DISPLAY WS-SHOW.
       END PROGRAM G85BF4203.
      *>--- test
      *> id: 1989-GR-A_2_34_1-p1
      *> rules: [1989-GR-A.2.34.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.34.1 p1 (THE PRESENT-VALUE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21PV.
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
           COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(0.1 110 121).
           IF NOT (R = 200)
               DISPLAY "BAD PV1" MOVE 1 TO E.
           COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(0 5 6).
           IF NOT (R = 11)
               DISPLAY "BAD PV2" MOVE 1 TO E.
           COMPUTE W = FUNCTION PRESENT-VALUE(0 4) + 0.
           IF E = 0 DISPLAY "S21PV OK" ELSE DISPLAY "S21PV FAIL".
           EXIT PROGRAM.
       END PROGRAM S21PV.
