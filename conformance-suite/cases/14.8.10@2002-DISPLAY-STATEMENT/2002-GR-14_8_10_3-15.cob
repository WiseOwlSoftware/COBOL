      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-15
      *> rules: [2002-GR-14.8.10.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR15 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Through what observable output can a program show the
      *> screen column where a displayed screen record starts, given
      *> that 2002 leaves terminal rendering and its capture outside the
      *> output the program DISPLAYs? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DSPCOL1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-LINE    PIC 9(2) VALUE 1.
000600 SCREEN SECTION.
000700 01  SCR-REC.
000800     05  LINE 1 COLUMN 1 VALUE "HELLO".
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     DISPLAY SCR-REC AT LINE WS-LINE
001200     END-DISPLAY
001300     DISPLAY "SCREEN SHOWN WITHOUT COLUMN PHRASE"
001400     DISPLAY "DONE"
001500     STOP RUN.
