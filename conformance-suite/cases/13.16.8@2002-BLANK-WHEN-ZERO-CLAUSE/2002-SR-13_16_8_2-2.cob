      *>--- conformance-case
      *> id: 2002-SR-13_16_8_2-2
      *> rules: [2002-SR-13.16.8.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.8.2 SR2 (BLANK WHEN ZERO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) USAGE DISPLAY BLANK WHEN ZERO.
       01 B PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 0 TO A
           MOVE 42 TO B
           DISPLAY "[" A "]"
           DISPLAY "[" B "]"
           MOVE 7 TO A
           DISPLAY "[" A "]"
           MOVE 0 TO B
           DISPLAY "[" B "]"
           STOP RUN.
