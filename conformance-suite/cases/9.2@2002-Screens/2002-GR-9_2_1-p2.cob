      *>--- conformance-case
      *> id: 2002-GR-9_2_1-p2
      *> rules: [2002-GR-9.2.1-p2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.1 p2 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "Q".
       01 WS-Y PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01 MAIN-SCREEN.
          05 GRP-A.
             10 LINE 1 COLUMN 1 VALUE "A".
             10 LINE 5 COLUMN 40 PIC X FROM WS-X.
          05 GRP-B.
             10 GRP-C.
                15 LINE 10 COLUMN 1 PIC X(3) USING WS-Y.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-X.
           DISPLAY WS-Y.
           MOVE "Z" TO WS-X.
           DISPLAY WS-X WS-Y.
           STOP RUN.
