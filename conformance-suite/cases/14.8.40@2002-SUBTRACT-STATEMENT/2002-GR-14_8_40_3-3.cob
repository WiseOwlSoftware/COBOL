      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-3
      *> rules: [2002-GR-14.8.40.3-3, 2014-GR-14.9.40.3-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.3 GR3 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC V999 VALUE .001.
          05 S PIC S99 VALUE 3.
       01 G2.
          05 A PIC 9(31) VALUE 1000000000000000000000000000000.
          05 S PIC S99 VALUE 10.
       01 SE PIC +99.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT CORRESPONDING G1 FROM G2.
           DISPLAY "A=" A OF G2.
           MOVE S OF G2 TO SE
           DISPLAY "S=" SE.
           STOP RUN.
