      *>--- conformance-case
      *> id: 2002-GR-13_16_46_2-1
      *> rules: [2002-GR-13.16.46.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.46.2 GR1 (REVERSE-VIDEO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What observable program outcome (in DISPLAYed
      *> text) does the 2002 standard require for group-level
      *> REVERSE-VIDEO being applied to each elementary screen item,
      *> given that video attributes are not part of DISPLAYed line
      *> content? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "WORLD".
       01 WS-B PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR REVERSE-VIDEO.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-B.
          05 LINE 2 COLUMN 1 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
           DISPLAY WS-B
           DISPLAY WS-A
           STOP RUN.
