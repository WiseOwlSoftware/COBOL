      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-1
      *> rules: [2002-GR-13.16.48.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.48.2 GR1 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any program-observable
      *> result of group-level SECURE on elementary input items (e.g.
      *> data received by ACCEPT), beyond the operator not seeing the
      *> characters keyed? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ID PIC X(4) VALUE "U001".
       01 WS-PW PIC X(8) VALUE "ABCDEFGH".
       SCREEN SECTION.
       01 LOGIN-SCREEN SECURE.
          05 LINE 1 COLUMN 1 PIC X(4) USING WS-ID.
          05 LINE 2 COLUMN 1 PIC X(8) USING WS-PW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-ID
           DISPLAY WS-PW
           STOP RUN.
