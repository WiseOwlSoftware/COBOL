      *>--- conformance-case
      *> id: SR-8_3_3_2_3-2
      *> rules: [SR-8.3.3.2.3-2, SR-8.3.5-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.2.3 SR2 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10) VALUE "a;b,c.d'e ".
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "Abc xyz+-*/=<>()"
           DISPLAY "it's ""q"""
           DISPLAY W
           MOVE FUNCTION LENGTH("a;b,c.d'e ") TO N
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
