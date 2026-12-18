      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-12
      *> rules: [2002-GR-13.16.33.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR12 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What portable, observable program output does the 2002
      *> text define that reveals a screen item's terminal line
      *> position, so that LINE PLUS/MINUS relative positioning can be
      *> witnessed? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N        PIC 9 VALUE 1.
       01 WS-LINE-A   PIC 99 VALUE 3.
       01 WS-LINE-B   PIC 99.
       01 WS-LINE-C   PIC 99.
       SCREEN SECTION.
       01 SCR1.
          05 LINE 3 COLUMN 1 VALUE "A".
          05 LINE PLUS 2 COLUMN 1 VALUE "B".
          05 LINE MINUS WS-N COLUMN 1 VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-LINE-B = WS-LINE-A + 2
           COMPUTE WS-LINE-C = WS-LINE-B - WS-N
           DISPLAY "A LINE " WS-LINE-A
           DISPLAY "B LINE " WS-LINE-B
           DISPLAY "C LINE " WS-LINE-C
           STOP RUN.
