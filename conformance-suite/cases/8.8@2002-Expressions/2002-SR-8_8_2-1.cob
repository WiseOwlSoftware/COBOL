      *>--- conformance-case
      *> id: 2002-SR-8_8_2-1
      *> rules: [2002-SR-8.8.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR1 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) USAGE DISPLAY.
       01 B2 PIC 1(4) USAGE DISPLAY.
       01 B3 PIC 1(4) USAGE DISPLAY.
       01 B4 PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           COMPUTE B1 = B-NOT B"1010"
           DISPLAY B1
           COMPUTE B2 = (B"1100" B-AND B"1010")
           DISPLAY B2
           COMPUTE B3 = B1 B-OR B"0010"
           DISPLAY B3
           COMPUTE B4 = B"1100" B-XOR B"1010"
           DISPLAY B4
           STOP RUN.
