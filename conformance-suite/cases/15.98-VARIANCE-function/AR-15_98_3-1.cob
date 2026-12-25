      *>--- conformance-case
      *> id: AR-15_98_3-1
      *> rules: [AR-15.98.3-1, RV-15.6-T21.92, 2014-AR-15.91.2-1,
      *>    RV-15.98.4-1, 2014-RV-15.6-T22.85, FMT-15.98.2,
      *>    2002-RV-15.5-T22.74]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.98.3 AR1 (VARIANCE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 3.
       01 WS-B PIC 9V9 VALUE 1.5.
       01 WS-C PIC S9V9 VALUE -0.5.
       01 WS-R PIC 99.
       01  WS-R-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION VARIANCE(2 4 4 4 5 5 7 9)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION VARIANCE(WS-A)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION VARIANCE(WS-B 3.5)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R = FUNCTION VARIANCE(WS-C 1.5)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
