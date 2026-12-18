      *>--- conformance-case
      *> id: 2002-GR-13_15-p1
      *> rules: [2002-GR-13.15-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.15 p1 (Data division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
           IF WS-FLAG = "Y"
               DISPLAY SCR
               ACCEPT SCR
           END-IF
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
