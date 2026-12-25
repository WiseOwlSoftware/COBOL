      *>--- conformance-case
      *> id: 2002-SR-13_15_2-4
      *> rules: [2002-SR-13.15.2-4, 2014-SR-13.17.2-4, SR-13.17.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR4 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME            PIC X(10) VALUE SPACES.
       SCREEN SECTION.
       01  MAIN-SCREEN.
           05  LINE 1 COLUMN 1 VALUE "NAME:".
           05  NAME-FIELD LINE 1 COLUMN 7 PIC X(10)
               USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ALICE" TO WS-NAME
           DISPLAY WS-NAME
           DISPLAY "GROUP SCREEN OK"
           STOP RUN.
