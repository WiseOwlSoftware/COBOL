      *>--- conformance-case
      *> id: 2002-SR-8_8_2-2-legal
      *> rules: [2002-SR-8.8.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR2 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1100".
       01 BB PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE BR = BA B-AND BB
           DISPLAY BR
           COMPUTE BR = BA B-OR B"0001"
           DISPLAY BR
           COMPUTE BR = (BA B-XOR BB)
           DISPLAY BR
           STOP RUN.
