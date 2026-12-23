      *>--- conformance-case
      *> id: 2002-SR-8_8_2-p1
      *> rules: [2002-SR-8.8.2-p1, 2014-SR-8.8.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 p1 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 R  PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE R = B1 B-AND B2
           DISPLAY R
           COMPUTE R = B-NOT (B1 B-OR B2)
           DISPLAY R
           COMPUTE R = B1 B-XOR B"1111"
           DISPLAY R
           COMPUTE R = B1 B-AND ZERO
           DISPLAY R
           STOP RUN.
