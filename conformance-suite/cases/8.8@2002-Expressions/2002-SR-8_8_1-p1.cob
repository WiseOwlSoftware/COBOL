      *>--- conformance-case
      *> id: 2002-SR-8_8_1-p1
      *> rules: [2002-SR-8.8.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1 p1 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(4) VALUE 7.
       01  R        PIC 9(4) VALUE 0.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = - (A - 10) * 2 + ZERO
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = (A + 3) * (A - ZEROS)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = + A + 5 * ZEROES
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = ((A))
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
