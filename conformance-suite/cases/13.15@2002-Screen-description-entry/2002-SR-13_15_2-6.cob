      *>--- conformance-case
      *> id: 2002-SR-13_15_2-6
      *> rules: [2002-SR-13.15.2-6, 2014-SR-13.17.2-6, SR-13.17.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR6 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 MAIN-SCREEN.
          05 NAME-FLD LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
           MOVE "GAMMA" TO WS-NAME
           DISPLAY WS-NAME
           STOP RUN.
