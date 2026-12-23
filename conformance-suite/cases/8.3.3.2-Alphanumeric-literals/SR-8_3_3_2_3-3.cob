      *>--- conformance-case
      *> id: SR-8_3_3_2_3-3
      *> rules: [SR-8.3.3.2.3-3, SR-8.3.5-p1, 2014-SR-8.3.1.2.1.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.2.3 SR3 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DQLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "A""B".
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY "A""B"
           DISPLAY 'IT''S'
           DISPLAY "[" X "]"
           MOVE FUNCTION LENGTH("A""B") TO N
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY 'SAY "HI"'
           STOP RUN.
