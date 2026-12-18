      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-7
      *> rules: [2002-GR-13.16.24.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.24.2 GR7 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC 9(3) VALUE 42.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-A FULL.
          05 LINE 2 COLUMN 1 PIC 9(3) FROM WS-B FULL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "WORLD" TO WS-A
           ADD 1 TO WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY "FULL IGNORED"
           STOP RUN.
