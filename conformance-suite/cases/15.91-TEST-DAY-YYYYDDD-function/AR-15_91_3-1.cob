      *>--- conformance-case
      *> id: AR-15_91_3-1
      *> rules: [AR-15.91.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-DAY-YYYYDDD(WS-ARG) TO WS-RES
           DISPLAY "A" WS-RES
           MOVE FUNCTION TEST-DAY-YYYYDDD(2003366) TO WS-RES
           DISPLAY "B" WS-RES
           MOVE FUNCTION TEST-DAY-YYYYDDD(FUNCTION DAY-OF-INTEGER(1))
             TO WS-RES
           DISPLAY "C" WS-RES
           MOVE FUNCTION TEST-DAY-YYYYDDD(1600001) TO WS-RES
           DISPLAY "D" WS-RES
           STOP RUN.
