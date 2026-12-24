      *>--- conformance-case
      *> id: 2002-SR-13_16_21_2-2
      *> rules: [2002-SR-13.16.21.2-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.21.2 SR2 (FOREGROUND-COLOR clause). An output test:
      *> the program must translate and run at 2002 where the
      *> implementor supports the screen facility, the optional module
      *> A.4.2, and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FGCOLOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       SCREEN SECTION.
       01 SCR-1.
          05 LINE 1 COLUMN 1 VALUE "LOW" FOREGROUND-COLOR 0.
          05 LINE 2 COLUMN 1 VALUE "HIGH" FOREGROUND-COLOR 7.
       PROCEDURE DIVISION.
           DISPLAY "FOREGROUND 0 AND 7 ACCEPTED".
           STOP RUN.
