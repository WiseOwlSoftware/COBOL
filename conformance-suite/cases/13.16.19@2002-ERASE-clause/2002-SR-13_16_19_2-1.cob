      *>--- conformance-case
      *> id: 2002-SR-13_16_19_2-1
      *> rules: [2002-SR-13.16.19.2-1, 2014-SR-13.18.21.2-1,
      *>    SR-13.18.21.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.19.2 SR1 (ERASE clause). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERASEEOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(20) VALUE "ERASE EOL ACCEPTED".
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 COLUMN 1 VALUE "A" ERASE EOL.
          05 LINE 2 COLUMN 1 VALUE "B" ERASE END OF LINE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           STOP RUN.
