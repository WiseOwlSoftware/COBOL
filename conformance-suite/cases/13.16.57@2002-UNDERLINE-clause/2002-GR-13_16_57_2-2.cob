      *>--- conformance-case
      *> id: 2002-GR-13_16_57_2-2
      *> rules: [2002-GR-13.16.57.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.57.2 GR2 (UNDERLINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can a conforming program observe the underlining
      *> GR2 requires, given that underlined rendering on the terminal
      *> yields no DISPLAYed line content the 2002 text specifies?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNDLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR-MAIN.
          05 SCR-FLD LINE 1 COLUMN 1 PIC X(5)
                USING WS-NAME UNDERLINE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-NAME
           DISPLAY WS-NAME
           DISPLAY "UNDERLINE ACCEPTED"
           STOP RUN.
