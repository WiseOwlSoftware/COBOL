      *>--- conformance-case
      *> id: 2002-AR-15_8_2-2
      *> rules: [2002-AR-15.8.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8.2 AR2 (ANNUITY function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE WS-R ROUNDED = FUNCTION ANNUITY(0, 4)
           DISPLAY WS-R
           COMPUTE WS-R ROUNDED = FUNCTION ANNUITY(0.5, 2)
           DISPLAY WS-R
           STOP RUN.
