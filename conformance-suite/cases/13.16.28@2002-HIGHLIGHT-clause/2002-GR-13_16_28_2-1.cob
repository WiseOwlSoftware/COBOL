      *>--- conformance-case
      *> id: 2002-GR-13_16_28_2-1
      *> rules: [2002-GR-13.16.28.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.28.2 GR1 (HIGHLIGHT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any outcome a program can
      *> observe in its own output (not visual rendering) that shows a
      *> group-level HIGHLIGHT reaching each elementary screen item?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       01 WS-CODE PIC 9(3) VALUE 123.
       SCREEN SECTION.
       01 SCR-MAIN HIGHLIGHT.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
          05 LINE 2 COLUMN 1 VALUE "CODE:".
          05 LINE 2 COLUMN 7 PIC 9(3) FROM WS-CODE.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           DISPLAY WS-CODE
           STOP RUN.
