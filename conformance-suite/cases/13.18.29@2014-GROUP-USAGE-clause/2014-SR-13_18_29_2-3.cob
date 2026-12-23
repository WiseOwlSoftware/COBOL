      *>--- conformance-case
      *> id: 2014-SR-13_18_29_2-3
      *> rules: [2014-SR-13.18.29.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.29.2 SR3 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> USAGE NATIONAL implied from an enclosing group is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 E USAGE NATIONAL.
             10 G GROUP-USAGE NATIONAL.
                15 A PIC N(2).
       PROCEDURE DIVISION.
           MOVE N"ab" TO G
           DISPLAY A
           STOP RUN.
