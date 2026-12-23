      *>--- conformance-case
      *> id: 2014-SR-7_3_20_2-2
      *> rules: [2014-SR-7.3.20.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.20.2 SR2 (TURN directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER-NEVER-RAISED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURN-USER-UNUSED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
