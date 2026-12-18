      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-4
      *> rules: [2002-GR-13.16.7.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.7.2 GR4 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How can a conforming program observe the foreground colour that
      *> BLANK SCREEN with FOREGROUND-COLOR sets for later screens, when
      *> colour rendering is not output the program can DISPLAY or test?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKFG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FG PIC 9 VALUE 4.
       SCREEN SECTION.
       01 SCR-ONE BLANK SCREEN FOREGROUND-COLOR 2.
          05 LINE 1 COLUMN 1 VALUE "GREEN DEFAULT".
       01 SCR-TWO.
          05 SCR-TWO-GRP BLANK SCREEN FOREGROUND-COLOR WS-FG.
             10 LINE 2 COLUMN 1 VALUE "RED DEFAULT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BLANK SCREEN FOREGROUND-COLOR ACCEPTED"
           DISPLAY WS-FG
           STOP RUN.
