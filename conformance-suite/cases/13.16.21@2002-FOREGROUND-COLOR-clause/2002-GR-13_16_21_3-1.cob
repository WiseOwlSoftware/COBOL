      *>--- conformance-case
      *> id: 2002-GR-13_16_21_3-1
      *> rules: [2002-GR-13.16.21.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.21.3 GR1 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-COLOR PIC 9 VALUE 0.
       SCREEN SECTION.
       01 COLOR-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "HELLO"
             FOREGROUND-COLOR IS FG-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO FG-COLOR
           DISPLAY COLOR-SCREEN
           DISPLAY "FG=" FG-COLOR
           STOP RUN.
