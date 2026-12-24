      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-13
      *> rules: [2002-SR-13.16.33.2-13]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR13 (LINE clause). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(9) VALUE "SCREEN OK".
       SCREEN SECTION.
       01  SCR-REC.
           05  LINE 1 COLUMN 1 VALUE "FIRST".
           05  LINE PLUS 1 COLUMN 1 VALUE "SECOND".
           05  LINE PLUS 1 COLUMN 1 VALUE "THIRD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           STOP RUN.
