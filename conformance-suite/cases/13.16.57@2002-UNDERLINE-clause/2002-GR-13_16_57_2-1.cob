      *>--- conformance-case
      *> id: 2002-GR-13_16_57_2-1
      *> rules: [2002-GR-13.16.57.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.57.2 GR1 (UNDERLINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR UNDERLINE.
          05 LINE 1 COLUMN 1 VALUE "NAME".
          05 S-GRP.
             10 S-NAME LINE 1 COLUMN 10 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-NAME
           DISPLAY WS-NAME
           DISPLAY "UNDERLINE GROUP OK"
           STOP RUN.
