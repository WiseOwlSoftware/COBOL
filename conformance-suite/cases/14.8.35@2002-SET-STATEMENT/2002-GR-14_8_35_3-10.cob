      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-10
      *> rules: [2002-GR-14.8.35.3-10]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR10 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Can a program observe the attribute settings made by
      *> SET screen-name-1 ATTRIBUTE in its output (beyond rendering on
      *> a terminal), and does the 2002 text oblige a conforming
      *> implementation to accept the SCREEN SECTION at all? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 SCR-MAIN.
          05 SCR-FLD LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SCR-FLD ATTRIBUTE HIGHLIGHT ON
           DISPLAY "HIGHLIGHT ON"
           SET SCR-FLD ATTRIBUTE BLINK OFF
           DISPLAY "BLINK OFF"
           SET SCR-FLD ATTRIBUTE UNDERLINE ON
           DISPLAY "UNDERLINE ON"
           DISPLAY WS-NAME
           STOP RUN.
