      *>--- conformance-case
      *> id: 2002-GR-13_16_4_3-4
      *> rules: [2002-GR-13.16.4.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.4.3 GR4 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: Does the 2002 text require a compiler to accept a
      *> BACKGROUND-COLOR value outside 0 to 7, giving a decidable
      *> outcome, or is the only effect an implementor-defined screen
      *> color that a program cannot observe? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COLOR PIC 9 VALUE 9.
       SCREEN SECTION.
       01 SCR-A.
          05 LINE 1 COLUMN 1 VALUE "A" BACKGROUND-COLOR 2.
          05 LINE 2 COLUMN 1 VALUE "B" BACKGROUND-COLOR WS-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COLOR " WS-COLOR
           IF WS-COLOR > 7
              DISPLAY "OUT OF RANGE ACCEPTED"
           ELSE
              DISPLAY "IN RANGE"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
