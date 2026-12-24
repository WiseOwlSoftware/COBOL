      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-17
      *> rules: [2002-GR-13.16.14.3-17]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR17 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Can any 2002 program observe, without terminal
      *> interaction, the line and column assumed for a screen item with
      *> LINE and COLUMN omitted? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR17TEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 SCR-MAIN.
          05 VALUE "NAME:".
          05 PIC X(5) FROM WS-NAME.
          05 VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN DEFINED"
           DISPLAY WS-NAME
           STOP RUN.
