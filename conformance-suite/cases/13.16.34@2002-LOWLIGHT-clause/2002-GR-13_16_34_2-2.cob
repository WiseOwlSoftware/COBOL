      *>--- conformance-case
      *> id: 2002-GR-13_16_34_2-2
      *> rules: [2002-GR-13.16.34.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.34.2 GR2 (LOWLIGHT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What program-observable outcome, if any, does the 2002
      *> standard attach to a screen item being displayed at the lowest
      *> intensity, other than its appearance on the terminal? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-MSG LOWLIGHT.
          05 LINE 2 COLUMN 1 VALUE "DIM" LOWLIGHT.
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY "LOWLIGHT OK"
           STOP RUN.
