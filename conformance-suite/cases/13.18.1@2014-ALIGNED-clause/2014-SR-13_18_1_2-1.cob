      *>--- conformance-case
      *> id: 2014-SR-13_18_1_2-1
      *> rules: [2014-SR-13.18.1.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.1.2 SR1 (ALIGNED clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGSR1.
      * 2014 13.18.1.2 SR1: ALIGNED on a bit group item is accepted.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 F PIC 1 USAGE BIT.
          05 BG GROUP-USAGE BIT ALIGNED.
             10 B1 PIC 1(2).
       PROCEDURE DIVISION.
           MOVE B"1" TO F
           MOVE B"11" TO B1
           DISPLAY "F=" F " B1=" B1
           STOP RUN.
