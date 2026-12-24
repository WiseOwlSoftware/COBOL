      *>--- conformance-case
      *> id: 2014-GR-13_18_19_3-2
      *> rules: [2014-GR-13.18.19.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.19.3 GR2 (DYNAMIC LENGTH clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC N DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION.
       P1.
           MOVE N"ABCDEFG" TO D
           DISPLAY "[" D "]"
           STOP RUN.
