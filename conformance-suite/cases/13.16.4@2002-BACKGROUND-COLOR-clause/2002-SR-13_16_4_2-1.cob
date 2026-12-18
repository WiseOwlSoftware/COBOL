      *>--- conformance-case
      *> id: 2002-SR-13_16_4_2-1
      *> rules: [2002-SR-13.16.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.4.2 SR1 (BACKGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BGCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG-COLOR       PIC 9 VALUE 4.
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 VALUE "HELLO"
               BACKGROUND-COLOR IS BG-COLOR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO BG-COLOR
           DISPLAY "BG=" BG-COLOR
           ADD 3 TO BG-COLOR
           DISPLAY "BG=" BG-COLOR
           STOP RUN.
