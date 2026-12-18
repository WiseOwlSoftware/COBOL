      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-1
      *> rules: [2002-GR-13.16.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.7.2 GR1 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X     PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR.
          05 LINE 3 COLUMN 1 BLANK LINE VALUE "HELLO".
          05 LINE 4 COLUMN 1 BLANK LINE PIC X(5) FROM WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR
           DISPLAY "BLANK LINE OK"
           STOP RUN.
