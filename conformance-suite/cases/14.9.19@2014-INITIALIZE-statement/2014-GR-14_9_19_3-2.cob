      *>--- conformance-case
      *> id: 2014-GR-14_9_19_3-2
      *> rules: [2014-GR-14.9.19.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.3 GR2 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR2NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 NA PIC N(3) VALUE N"abc".
          05 NE PIC NNBNN VALUE N"ab cd".
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE G REPLACING NATIONAL-EDITED DATA BY N"wxyz".
           DISPLAY "[" NA "][" NE "]".
           INITIALIZE G ALL TO VALUE.
           DISPLAY "[" NA "][" NE "]".
           STOP RUN.
