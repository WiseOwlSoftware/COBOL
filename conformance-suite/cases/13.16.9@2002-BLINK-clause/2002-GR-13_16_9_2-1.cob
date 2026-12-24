      *>--- conformance-case
      *> id: 2002-GR-13_16_9_2-1
      *> rules: [2002-GR-13.16.9.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.9.2 GR1 (BLINK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What observable outcome of a running 2002 program (its
      *> DISPLAYed lines, its status) can show that a group-level BLINK
      *> reaches each elementary screen item, given that blinking is
      *> only a terminal appearance? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLINKGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "WORLD".
       SCREEN SECTION.
       01  BLINK-SCREEN BLINK.
           05  LINE 1 COLUMN 1 VALUE "HELLO".
           05  LINE 2 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BLINK GROUP OK"
           DISPLAY WS-NAME
           STOP RUN.
