      *>--- conformance-case
      *> id: 2002-GR-13_16_6_2-2
      *> rules: [2002-GR-13.16.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.6.2 GR2 (BELL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Since the BELL clause's only effect is an audible signal when a
      *> screen is displayed or accepted, what program outcome could
      *> show that a group-level BELL applies to each elementary item?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME   PIC X(3) VALUE "ABC".
       01  WS-CODE   PIC 9(2) VALUE 42.
       SCREEN SECTION.
       01  BELL-SCREEN BELL.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  LINE 1 COLUMN 7 PIC X(3) FROM WS-NAME.
           05  LINE 2 COLUMN 1 VALUE "CODE:".
           05  LINE 2 COLUMN 7 PIC 9(2) FROM WS-CODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY WS-CODE
           DISPLAY "BELL GROUP OK"
           STOP RUN.
