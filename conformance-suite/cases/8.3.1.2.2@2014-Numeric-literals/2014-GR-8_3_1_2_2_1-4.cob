      *>--- conformance-case
      *> id: 2014-GR-8_3_1_2_2_1-4
      *> rules: [2014-GR-8.3.1.2.2.1-4, GR-8.3.3.3.2-4,
      *>    2002-GR-8.3.1.2.2.1-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.2.1 GR4 (Numeric literals). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
           MOVE 007 TO X
           DISPLAY "[" X "]"
           STOP RUN.
