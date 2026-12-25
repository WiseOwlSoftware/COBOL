      *>--- conformance-case
      *> id: 2014-GR-13_18_11_3-4-2
      *> rules: [2014-GR-13.18.11.3-4, 2002-GR-13.16.11.3-4,
      *>    GR-13.18.11.4-4, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.11.3 GR4 (CLASS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SW PIC 9 VALUE 0.
       01  REC.
           05  G CLASS IS NUMERIC.
               10  A PIC X PRESENT WHEN SW = 1.
               10  B PIC X.
       01  ST PIC X VALIDATE-STATUS "N" WHEN NO ERROR FOR G.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO A
           MOVE "1" TO B
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY "[" ST "]"
           MOVE 1 TO SW
           MOVE "-" TO ST
           VALIDATE REC
           DISPLAY "[" ST "]"
           STOP RUN.
