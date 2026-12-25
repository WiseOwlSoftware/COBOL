      *>--- conformance-case
      *> id: 2014-FMT-13_6_1-legal
      *> rules: [2014-FMT-13.6.1, 2002-FMT-13.5.1, FMT-13.6.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.6.1 (Local-storage section). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF057.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
