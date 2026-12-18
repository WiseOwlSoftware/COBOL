      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-16
      *> rules: [2002-GR-13.16.14.3-16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.3 GR16 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRCOL.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 VALUE "TITLE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR1
           STOP RUN.
