      *>--- conformance-case
      *> id: 2002-GR-9_2_4-p5
      *> rules: [2002-GR-9.2.4-p5]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.4 p5 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Without a live operator at the keyboard, what
      *> program-observable result does the 2002 text tie to which items
      *> the cursor may reach (TO/USING items, characters within them)?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRCUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-OUT  PIC X(5) VALUE "VWXYZ".
       SCREEN SECTION.
       01 INPUT-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
          05 LINE 2 COLUMN 1 VALUE "OUT:".
          05 LINE 2 COLUMN 7 PIC X(5) TO WS-OUT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NAME=" WS-NAME
           DISPLAY "OUT=" WS-OUT
           STOP RUN.
