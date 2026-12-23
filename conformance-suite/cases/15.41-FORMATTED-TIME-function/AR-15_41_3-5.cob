      *>--- conformance-case
      *> id: AR-15_41_3-5
      *> rules: [AR-15.41.3-5, RV-15.6-T21.35, GR-15.3.3.4-p1,
      *>    2014-AR-15.37.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.41.3 AR5 (FORMATTED-TIME function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTIMEARG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OFFSET   PIC X(11).
       01 WS-LOCAL    PIC X(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm", 45296, -300)
             TO WS-OFFSET
           DISPLAY WS-OFFSET
           MOVE FUNCTION FORMATTED-TIME("hhmmss", 45296)
             TO WS-LOCAL
           DISPLAY WS-LOCAL
           STOP RUN.
