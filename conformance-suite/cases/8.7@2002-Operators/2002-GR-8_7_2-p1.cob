      *>--- conformance-case
      *> id: 2002-GR-8_7_2-p1
      *> rules: [2002-GR-8.7.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.2 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1100".
       01 BB PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE BR = BA B-AND BB
           DISPLAY BR
           COMPUTE BR = BA B-OR BB
           DISPLAY BR
           COMPUTE BR = BA B-XOR BB
           DISPLAY BR
           COMPUTE BR = B-NOT BA
           DISPLAY BR
           STOP RUN.
