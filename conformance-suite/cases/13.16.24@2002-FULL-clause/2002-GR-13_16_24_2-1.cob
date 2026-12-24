      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-1
      *> rules: [2002-GR-13.16.24.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.24.2 GR1 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since FULL governs only operator input during ACCEPT of a
      *> screen, what DISPLAYed output could a non-interactive program
      *> show that depends on a group FULL being inherited (or not) by
      *> JUSTIFIED items? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(5) VALUE SPACES.
       01  WS-B                PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  S1 FULL.
           05  S-A LINE 1 COLUMN 1 PIC X(5) USING WS-A.
           05  S-B LINE 2 COLUMN 1 PIC X(5) USING WS-B
               JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WS-A
           MOVE "CD" TO WS-B
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           DISPLAY "FULL GROUP OK"
           STOP RUN.
