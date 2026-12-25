      *>--- conformance-case
      *> id: 2002-GR-8_5_4-2
      *> rules: [2002-GR-8.5.4-2, 2014-GR-8.5.4-2, GR-8.5.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR2 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLGRP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 R PIC X(3) VALUE "XYZ".
       01 REC.
          05 OUTER.
             10 INNER.
                15 ITM PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
      *> REC2 contains a zero-length item and another one, so it is no
      *> zero-length item: it has the one character of F. Fails if a
      *> group with any zero-length item counts as one: [] and [   ].
       01 REC2.
          05 F PIC X VALUE "F".
          05 INNER2.
             10 ITM2 PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO N
           DISPLAY "[" OUTER "]"
           MOVE OUTER TO R
           DISPLAY "[" R "]"
           DISPLAY "[" REC2 "]"
           MOVE REC2 TO R
           DISPLAY "[" R "]"
           STOP RUN.
