      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-7-2
      *> rules: [2014-GR-14.9.35.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR7 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> With the count 0 the group has the length zero, and the SET
      *> leaves it so; with 3 it takes "CD" and one space. No element
      *> above the count is read, for its content is undefined
      *> (§2014:13.18.38.3 GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          88 G-ON VALUE "AB" WHEN SET TO FALSE "CD".
          05 E PIC X OCCURS 0 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE 5 TO N
           MOVE "ZZZZZ" TO G
           MOVE 0 TO N
           SET G-ON TO TRUE
           DISPLAY "T=[" G "]"
           MOVE 0 TO N
           SET G-ON TO FALSE
           DISPLAY "F=[" G "]"
           MOVE 3 TO N
           SET G-ON TO FALSE
           DISPLAY "3=[" G "]"
           STOP RUN.
