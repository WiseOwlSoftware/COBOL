      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-11
      *> rules: [2002-GR-13.16.33.3-11]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3 GR11 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(10) VALUE "LINE OK".
       SCREEN SECTION.
       01  SCR-REC.
           05  LINE 1 COLUMN 1 VALUE "FIRST".
           05  LINE 3 COLUMN 1 VALUE "THIRD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIRST"
           DISPLAY WS-MSG
           STOP RUN.
