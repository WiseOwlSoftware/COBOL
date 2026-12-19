      *>--- conformance-case
      *> id: 2002-AR-15_20_2-2
      *> rules: [2002-AR-15.20.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR2 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ARG2 PIC S9(4) VALUE 50.
       01 W-R PIC 9(7).
       01 W-OUT PIC 9(5).
       01  W-OUT-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE W-R = FUNCTION DAY-TO-YYYYDDD(95123, W-ARG2)
           COMPUTE W-OUT = FUNCTION MOD(W-R, 100000)
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           COMPUTE W-OUT = FUNCTION MOD(W-R, 1000)
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           COMPUTE W-R = FUNCTION DAY-TO-YYYYDDD(95123, 25 + 25)
           COMPUTE W-OUT = FUNCTION MOD(W-R, 100000)
           MOVE W-OUT TO W-OUT-E
           DISPLAY W-OUT-E
           STOP RUN.
