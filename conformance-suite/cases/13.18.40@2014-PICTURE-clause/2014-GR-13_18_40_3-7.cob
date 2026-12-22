      *>--- conformance-case
      *> id: 2014-GR-13_18_40_3-7
      *> rules: [2014-GR-13.18.40.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.3 GR7 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E-B PIC AABAA.
          05 E-Z PIC AA0AA.
          05 E-S PIC AA/AA.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO E-B E-Z E-S
           DISPLAY "[" E-B "][" E-Z "][" E-S "]"
           INITIALIZE G REPLACING ALPHANUMERIC-EDITED DATA
               BY "WXYZ"
           DISPLAY "[" E-B "][" E-Z "][" E-S "]"
           STOP RUN.
