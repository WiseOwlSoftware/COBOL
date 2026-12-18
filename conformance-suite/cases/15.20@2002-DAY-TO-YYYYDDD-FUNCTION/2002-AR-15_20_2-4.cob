      *>--- conformance-case
      *> id: 2002-AR-15_20_2-4
      *> rules: [2002-AR-15.20.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR4 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYYYDDD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R1 PIC 9(7).
       01  WS-R2 PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE WS-R1 = FUNCTION DAY-TO-YYYYDDD(50001, 100, 1601)
           COMPUTE WS-R2 = FUNCTION DAY-TO-YYYYDDD(99365, 0, 9999)
           DISPLAY WS-R1
           DISPLAY WS-R2
           STOP RUN.
