      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-14
      *> rules: [2002-GR-14.8.10.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR14 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any outcome a program can
      *> DISPLAY that shows the screen line on which a screen record
      *> started when DISPLAY omits the LINE phrase? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR14TST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(20) VALUE "SCREEN AT LINE 1".
       SCREEN SECTION.
       01 SCR-REC.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR-REC AT COLUMN 1.
           DISPLAY WS-MSG.
           STOP RUN.
