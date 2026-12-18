      *>--- conformance-case
      *> id: 2002-SR-8_7_1-p1-legal
      *> rules: [2002-SR-8.7.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 4.
       01 R PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE R = 2 ** 3 + 10 / 2 - 3 * 2
           DISPLAY R
           COMPUTE R = (- A) + 10
           DISPLAY R
           COMPUTE R = (-(A)) + 10
           DISPLAY R
           COMPUTE R = 20 + -(A + 1) * 2
           DISPLAY R
           COMPUTE R = (+ A) * 3
           DISPLAY R
           STOP RUN.
