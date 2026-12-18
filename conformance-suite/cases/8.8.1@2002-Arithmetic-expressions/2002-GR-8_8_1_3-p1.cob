      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3-p1
      *> rules: [2002-GR-8.8.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3 p1 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDAR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99.
       01 R PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W = 1 / 3 * 3
           MOVE W TO R
           DISPLAY R
           COMPUTE W = 10 / 4
           MOVE W TO R
           DISPLAY R
           STOP RUN.
