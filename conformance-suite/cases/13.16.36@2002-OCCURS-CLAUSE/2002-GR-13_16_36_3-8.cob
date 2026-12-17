      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-8
      *> rules: [2002-GR-13.16.36.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR8 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 GRP.
          05 E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 G2.
          05 N2 PIC 9.
          05 F PIC X OCCURS 1 TO 4 TIMES DEPENDING ON N2.
       01 R PIC X(5).
       PROCEDURE DIVISION.
           MOVE 5 TO N
           MOVE "ABCDE" TO GRP
           MOVE 2 TO N
           MOVE GRP TO R
           DISPLAY "[" R "]"
           MOVE 1 TO N2
           MOVE "3WXYZ" TO G2
           MOVE G2 TO R
           DISPLAY "[" R "]"
           STOP RUN.
