      *>--- conformance-case
      *> id: 2002-AR-15_20_2-6
      *> rules: [2002-AR-15.20.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.20.2 AR6 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYBOUND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RESULT PIC 9(7).
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-TO-YYYYDDD (99001 0 1700) TO WS-RESULT
           DISPLAY WS-RESULT
           MOVE FUNCTION DAY-TO-YYYYDDD (01001 0 9999) TO WS-RESULT
           DISPLAY WS-RESULT
           STOP RUN.
