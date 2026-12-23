      *>--- conformance-case
      *> id: 2014-SR-13_18_8_2-2
      *> rules: [2014-SR-13.18.8.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.8.2 SR2 (BLANK WHEN ZERO clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE NATIONAL.
           05  A PIC 999 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO A
           DISPLAY "[" A "]"
           MOVE 5 TO A
           DISPLAY "[" A "]"
           STOP RUN.
