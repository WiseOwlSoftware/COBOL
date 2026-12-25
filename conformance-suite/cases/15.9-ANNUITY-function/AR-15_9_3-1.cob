      *>--- conformance-case
      *> id: AR-15_9_3-1
      *> rules: [AR-15.9.3-1, RV-15.6-T21.3, RV-15.9.1-p1,
      *>    RV-15.9.1-p2, 2014-RV-15.6-T22.3, 2014-AR-15.9.2-1,
      *>    2014-RV-15.9.3-1, 2014-RV-15.9-p1, RV-15.9.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.9.3 AR1 (ANNUITY function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RATE-A PIC 9V9 VALUE 0.
       01 RATE-B PIC 9V9 VALUE 1.
       01 W      PIC 9V99.
       01 RES    PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE W ROUNDED = FUNCTION ANNUITY (RATE-A 4)
           MOVE W TO RES
           DISPLAY RES
           COMPUTE W ROUNDED = FUNCTION ANNUITY (RATE-B 1)
           MOVE W TO RES
           DISPLAY RES
           STOP RUN.
