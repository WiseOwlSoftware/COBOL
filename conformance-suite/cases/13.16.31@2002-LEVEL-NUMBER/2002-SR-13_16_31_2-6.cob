      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-6
      *> rules: [2002-SR-13.16.31.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR6 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRLVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 42.
       SCREEN SECTION.
       1   MAIN-SCREEN.
           05  SCR-GRP.
               49  LINE 1 COLUMN 1 VALUE "HELLO".
               49  SCR-NUM LINE 2 COLUMN 1 PIC 99 FROM WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NUM
           DISPLAY "SCREEN LEVELS 1 TO 49 OK"
           STOP RUN.
