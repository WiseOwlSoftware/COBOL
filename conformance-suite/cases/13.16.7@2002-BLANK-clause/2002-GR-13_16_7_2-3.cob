      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-3
      *> rules: [2002-GR-13.16.7.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.7.2 GR3 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text give any program-observable result (a value
      *> a program can read back and DISPLAY) of the default background
      *> color set by BLANK SCREEN with BACKGROUND-COLOR, or is it only
      *> visual terminal appearance? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(20) VALUE "BLANK SCREEN BG OK".
       SCREEN SECTION.
       01 SCR-ONE BLANK SCREEN BACKGROUND-COLOR 1.
          05 LINE 1 COLUMN 1 VALUE "FIRST".
       01 SCR-TWO.
          05 BLANK SCREEN BACKGROUND-COLOR 2.
          05 LINE 2 COLUMN 1 VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG.
           STOP RUN.
