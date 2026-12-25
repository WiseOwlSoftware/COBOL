      *>--- conformance-case
      *> id: 2002-SR-13_15_2-2
      *> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.15.2 SR2 (Screen description entry). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRGLB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG              PIC X(16) VALUE "SCREEN GLOBAL OK".
       SCREEN SECTION.
       01  MAIN-SCREEN GLOBAL.
           05  LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           STOP RUN.
       END PROGRAM SCRGLB.
