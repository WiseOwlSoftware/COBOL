      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-13
      *> rules: [2002-GR-14.8.10.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR13 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does the 2002 text define any outcome a program can
      *> observe for where DISPLAY screen-name AT LINE/COLUMN places the
      *> screen record, beyond the terminal itself? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L       PIC 99 VALUE 0.
       01  C       PIC 99 VALUE 0.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "HI".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO L
           MOVE 5 TO C
           DISPLAY SCR AT LINE L COLUMN C
           DISPLAY "L=" L " C=" C
           STOP RUN.
