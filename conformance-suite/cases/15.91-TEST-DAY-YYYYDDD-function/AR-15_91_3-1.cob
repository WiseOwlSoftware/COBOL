      *>--- conformance-case
      *> id: AR-15_91_3-1
      *> rules: [AR-15.91.3-1, RV-15.24.1-p2, 2014-AR-15.84.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.91.3 AR1 (TEST-DAY-YYYYDDD function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.91.3 AR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSTDAY2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG    PIC S9(7) VALUE +2004366.
       01 WS-RES    PIC 9.
       01  WS-RES-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DAY-YYYYDDD(WS-ARG) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY "A" WS-RES-E
           MOVE FUNCTION TEST-DAY-YYYYDDD(2003366) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY "B" WS-RES-E
           MOVE FUNCTION TEST-DAY-YYYYDDD(FUNCTION DAY-OF-INTEGER(1))
             TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY "C" WS-RES-E
           MOVE FUNCTION TEST-DAY-YYYYDDD(1600001) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY "D" WS-RES-E
           STOP RUN.
