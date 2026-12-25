      *>--- conformance-case
      *> id: 2002-SR-13_15_2-8
      *> rules: [2002-SR-13.15.2-8, 2014-SR-13.17.2-8, SR-13.17.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR8 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME             PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  NAME-SCREEN.
           05  NAME-FLD LINE 1 COLUMN 1 PIC X(5)
               USING WS-NAME FULL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-NAME
           DISPLAY WS-NAME
           DISPLAY "FULL WITHOUT JUSTIFIED OK"
           STOP RUN.
