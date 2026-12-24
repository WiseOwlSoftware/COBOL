      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-2
      *> rules: [2002-GR-13.16.45.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.45.2 GR2 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REQTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME          PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  ENTRY-SCREEN.
           05  LINE 1 COLUMN 7 PIC X(5) USING WS-NAME REQUIRED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO WS-NAME
           DISPLAY "[" WS-NAME "]"
           MOVE "ABCDE" TO WS-NAME
           DISPLAY "[" WS-NAME "]"
           DISPLAY "DONE"
           STOP RUN.
