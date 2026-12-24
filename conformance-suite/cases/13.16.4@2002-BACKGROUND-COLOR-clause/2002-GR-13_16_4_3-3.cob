      *>--- conformance-case
      *> id: 2002-GR-13_16_4_3-3
      *> rules: [2002-GR-13.16.4.3-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.4.3 GR3 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 COLOR-SCREEN BACKGROUND-COLOR IS 1.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "GROUP BACKGROUND-COLOR ACCEPTED"
           DISPLAY WS-NAME
           STOP RUN.
