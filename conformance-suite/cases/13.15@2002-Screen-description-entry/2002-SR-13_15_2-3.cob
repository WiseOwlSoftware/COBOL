      *>--- conformance-case
      *> id: 2002-SR-13_15_2-3
      *> rules: [2002-SR-13.15.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.15.2 SR3 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE SPACES.
       01 WS-B PIC 99 VALUE 0.
       SCREEN SECTION.
       01 SCR-MAIN.
          05 SCR-GRP.
             48 SCR-LIT VALUE "NAME:" LINE 1 COLUMN 1.
             48 SCR-FLD PIC X(5) FROM WS-A LINE 1 COLUMN 7.
          48 SCR-NUM PIC 99 FROM WS-B LINE 2 COLUMN 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-A
           MOVE 48 TO WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
