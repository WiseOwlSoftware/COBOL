      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-5-legal
      *> rules: [2014-SR-13.18.33.2-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.2 SR5 (Level-number). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L5LS.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  V PIC X(3).
       77  N PIC 9.
       88  N-ON VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED"
           STOP RUN.
