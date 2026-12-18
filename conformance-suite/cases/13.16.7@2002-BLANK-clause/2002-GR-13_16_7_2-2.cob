      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-2
      *> rules: [2002-GR-13.16.7.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.7.2 GR2 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLANKSC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG  PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 MAIN-SCREEN BLANK SCREEN.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-MSG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY MAIN-SCREEN
           DISPLAY "BLANK SCREEN DONE"
           STOP RUN.
