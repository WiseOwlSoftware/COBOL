      *>--- conformance-case
      *> id: 2002-SR-13_16_21_2-1
      *> rules: [2002-SR-13.16.21.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.21.2 SR1 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG-COL PIC 9 VALUE 4.
       SCREEN SECTION.
       01 SCR.
           05 LINE 1 COLUMN 1 VALUE "HI"
              FOREGROUND-COLOR IS FG-COL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FG-COL
           MOVE 2 TO FG-COL
           ADD 1 TO FG-COL
           DISPLAY FG-COL
           STOP RUN.
