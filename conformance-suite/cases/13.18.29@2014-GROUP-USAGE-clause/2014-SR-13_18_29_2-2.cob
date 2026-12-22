      *>--- conformance-case
      *> id: 2014-SR-13_18_29_2-2
      *> rules: [2014-SR-13.18.29.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.29.2 SR2 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> USAGE BIT implied from an enclosing group is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 E USAGE BIT.
             10 G GROUP-USAGE BIT.
                15 A PIC 1(4).
       PROCEDURE DIVISION.
           MOVE B"11" TO G
           DISPLAY A
           STOP RUN.
