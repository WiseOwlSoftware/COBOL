      *>--- conformance-case
      *> id: 2002-RV-15_8-p2
      *> rules: [2002-RV-15.8-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(3).
       01 WS-A PIC 9(3).
       01 WS-S PIC 9(3).
       01 WS-T PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION ANNUITY (0 4) * 100
           DISPLAY WS-R
           COMPUTE WS-A = FUNCTION ACOS (1) + 7
           DISPLAY WS-A
           COMPUTE WS-S = FUNCTION ASIN (0) + 5
           DISPLAY WS-S
           COMPUTE WS-T = FUNCTION ATAN (0) + 3
           DISPLAY WS-T
           IF FUNCTION ASIN (0) + FUNCTION ATAN (0) + 1 = 1
               DISPLAY "NUMERIC OK"
           ELSE
               DISPLAY "NUMERIC BAD"
           END-IF
           STOP RUN.
