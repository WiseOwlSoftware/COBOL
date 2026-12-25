      *>--- conformance-case
      *> id: 2002-SR-13_8_2-1
      *> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.8.2 SR1 (Screen section). An output test: the program
      *> must translate and run at 2002 where the implementor supports
      *> the screen facility, the optional module A.4.2, and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 MAIN-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           DISPLAY "SCREEN SECTION IN PROGRAM OK"
           STOP RUN.
