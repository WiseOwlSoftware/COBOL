      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_75-legal-2
      *> rules: [2002-RV-15.5-T22.75]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 75 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(21).
       01 YR PIC 9(4).
       01 MO PIC 99.
       01 DY PIC 99.
       01 HR PIC 99.
       01 MI PIC 99.
       PROCEDURE DIVISION.
           MOVE FUNCTION WHEN-COMPILED TO W
           IF FUNCTION LENGTH (FUNCTION WHEN-COMPILED) = 21
               DISPLAY "LENGTH 21"
           END-IF
           IF W (1:16) IS NUMERIC AND W (18:4) IS NUMERIC
               DISPLAY "DIGITS OK"
           ELSE
               DISPLAY "DIGITS BAD"
           END-IF
           IF W (17:1) = "+" OR "-" OR "0"
               DISPLAY "SIGN OK"
           ELSE
               DISPLAY "SIGN BAD"
           END-IF
           MOVE W (1:4) TO YR
           MOVE W (5:2) TO MO
           MOVE W (7:2) TO DY
           MOVE W (9:2) TO HR
           MOVE W (11:2) TO MI
           IF YR >= 1601 AND MO >= 1 AND MO <= 12 AND DY >= 1
              AND DY <= 31 AND HR <= 23 AND MI <= 59
               DISPLAY "RANGES OK"
           ELSE
               DISPLAY "RANGES BAD"
           END-IF
           STOP RUN.
