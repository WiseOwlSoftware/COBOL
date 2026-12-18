      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-3
      *> rules: [2002-GR-13.16.24.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.24.2 GR3 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "AB CD".
       01 WS-NUM  PIC 9(3) VALUE 123.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-NAME FULL.
          05 LINE 2 COLUMN 1 PIC ZZ9 USING WS-NUM FULL.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           DISPLAY WS-NUM
           STOP RUN.
