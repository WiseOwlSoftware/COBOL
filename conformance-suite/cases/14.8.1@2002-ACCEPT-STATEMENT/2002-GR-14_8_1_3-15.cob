      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-15
      *> rules: [2002-GR-14.8.1.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR15 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text give any way for a program's
      *> DISPLAYed output to show where a screen record was placed, or
      *> when LINE/COLUMN identifiers were evaluated? Must ACCEPT of an
      *> input-less screen finish without the operator? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LIN PIC 99 VALUE 5.
       01 WS-COL PIC 99 VALUE 10.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT SCR AT LINE WS-LIN COLUMN WS-COL
           DISPLAY "LINE " WS-LIN
           DISPLAY "COL " WS-COL
           STOP RUN.
