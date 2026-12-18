      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-11
      *> rules: [2002-GR-13.16.61.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR11 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRVAL.
       DATA DIVISION.
       SCREEN SECTION.
       01 S-SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO SCREEN".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY S-SCR
           STOP RUN.
