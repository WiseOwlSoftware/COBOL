      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_2
      *> rules: [2002-RV-15.5-T22.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACOSTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC S9V9(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R = FUNCTION ACOS(-1)
           IF WS-R > 3.14 AND WS-R < 3.15
               DISPLAY "ACOS(-1) PI OK"
           ELSE
               DISPLAY "ACOS(-1) BAD"
           END-IF
           COMPUTE WS-R = FUNCTION ACOS(0)
           IF WS-R > 1.57 AND WS-R < 1.58
               DISPLAY "ACOS(0) HALF-PI OK"
           ELSE
               DISPLAY "ACOS(0) BAD"
           END-IF
           COMPUTE WS-R = FUNCTION ACOS(0.5)
           IF WS-R > 1.047 AND WS-R < 1.048
               DISPLAY "ACOS(0.5) OK"
           ELSE
               DISPLAY "ACOS(0.5) BAD"
           END-IF
           IF FUNCTION ACOS(1) < 0.0001
               DISPLAY "ACOS(1) ZERO OK"
           ELSE
               DISPLAY "ACOS(1) BAD"
           END-IF
           STOP RUN.
