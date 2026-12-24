      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-6
      *> rules: [2002-GR-13.16.45.2-6]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.45.2 GR6 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(3) USING WS-F FULL REQUIRED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-F
           DISPLAY "FULL REQUIRED OK"
           STOP RUN.
