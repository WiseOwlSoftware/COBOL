      *>--- conformance-case
      *> id: 2002-GR-13_16_54_3-2
      *> rules: [2002-GR-13.16.54.3-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.54.3 GR2 (TO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       01 WS-SRC PIC X(5) VALUE "WORLD".
       SCREEN SECTION.
       01 SCR.
           05 LINE 1 COLUMN 1 PIC X(5) TO WS-NAME.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           MOVE WS-SRC TO WS-NAME
           DISPLAY WS-NAME
           STOP RUN.
