      *>--- conformance-case
      *> id: 2014-GR-13_18_40_4-2
      *> rules: [2014-GR-13.18.40.4-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.4 GR2 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ER2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB PIC +9B9.9E+99.
       01 FZ PIC -909.9E+99.
       01 FS PIC +9/9.9E+99.
       01 FC PIC +9,99.9E+99.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO FB
           MOVE -1234.5 TO FZ
           MOVE 1234.5 TO FS
           MOVE 1234.5 TO FC
           DISPLAY "[" FB "]"
           DISPLAY "[" FZ "]"
           DISPLAY "[" FS "]"
           DISPLAY "[" FC "]"
           STOP RUN.
