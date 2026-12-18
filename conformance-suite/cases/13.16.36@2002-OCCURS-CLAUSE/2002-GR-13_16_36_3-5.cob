      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-5
      *> rules: [2002-GR-13.16.36.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR5 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any observable program
      *> output (other than the terminal screen image, which it does not
      *> map to output lines) by which a DISPLAY/ACCEPT screen move of
      *> OCCURS elements can be checked? Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-EL PIC X(3) OCCURS 3 TIMES.
       01 WS-IN.
          05 WS-I  PIC X(3) OCCURS 3 TIMES.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1.
             10 SCR-EL PIC X(3) OCCURS 3 TIMES
                COLUMN PLUS 1 FROM WS-EL.
       01 SCR2.
          05 LINE 2.
             10 SCR-I PIC X(3) OCCURS 3 TIMES
                COLUMN PLUS 1 TO WS-I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-EL(1)
           MOVE "DEF" TO WS-EL(2)
           MOVE "GHI" TO WS-EL(3)
           MOVE "XXX" TO WS-I(1)
           MOVE "YYY" TO WS-I(2)
           MOVE "ZZZ" TO WS-I(3)
           DISPLAY SCR
           DISPLAY SCR2
           DISPLAY WS-EL(1) WS-EL(2) WS-EL(3)
           DISPLAY WS-I(1) WS-I(2) WS-I(3)
           STOP RUN.
