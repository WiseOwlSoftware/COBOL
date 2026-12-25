      *>--- conformance-case
      *> id: 2002-RV-15_20_3-1
      *> rules: [2002-RV-15.20.3-1, RV-15.25.4-1, 2014-RV-15.22.3-1, 2002-RV-15.20-p1, 2014-RV-15.22-p1,
      *>    2002-RV-15.5-T22.15, 2014-RV-15.6-T22.16, RV-15.6-T21.19,
      *>    RV-15.25.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.20.3 RV1 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(7).
       01  WS-R-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DAY-TO-YYYYDDD (10004, 20, 2002) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION DAY-TO-YYYYDDD (95005, -10, 2013) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION DAY-TO-YYYYDDD (22001, 20, 2002) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION DAY-TO-YYYYDDD (23001, 20, 2002) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
