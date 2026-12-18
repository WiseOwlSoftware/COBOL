      *>--- conformance-case
      *> id: 2002-GR-13_16_21_3-4
      *> rules: [2002-GR-13.16.21.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.21.3 GR4 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What observable behavior, if any, does the 2002
      *> text require for a screen item whose FOREGROUND-COLOR is absent
      *> or out of 0-7, given that the color is implementor-defined?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-VAL PIC 9 VALUE 2.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO" FOREGROUND-COLOR 4.
          05 LINE 2 COLUMN 1 VALUE "WORLD"
             FOREGROUND-COLOR FG-VAL.
       PROCEDURE DIVISION.
           DISPLAY "FG " FG-VAL
           IF FG-VAL >= 0 AND FG-VAL <= 7
              DISPLAY "IN RANGE"
           ELSE
              DISPLAY "OUT OF RANGE"
           END-IF
           STOP RUN.
