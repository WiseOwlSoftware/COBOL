      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-25
      *> rules: [2002-SR-12.2.6.2-25]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR25 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR25.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CURSOR-LINE PIC 9(3) USAGE DISPLAY.
          05 CURSOR-COL  PIC 9(3).
       PROCEDURE DIVISION.
           MOVE 12 TO CURSOR-LINE
           MOVE 34 TO CURSOR-COL
           DISPLAY CURSOR-POS
           DISPLAY CURSOR-LINE
           DISPLAY CURSOR-COL
           STOP RUN.
