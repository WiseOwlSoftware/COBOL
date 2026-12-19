      *>--- conformance-case
      *> id: 2002-AR-15_74_2-1
      *> rules: [2002-AR-15.74.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.74.2 AR1 (TEST-DAY-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDYD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC 9(7) VALUE 2000366.
       01 WS-R   PIC 9.
       01  WS-R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION TEST-DAY-YYYYDDD (WS-ARG)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION TEST-DAY-YYYYDDD (2002000 + 1)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION TEST-DAY-YYYYDDD (2001366)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION TEST-DAY-YYYYDDD (1600001)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
