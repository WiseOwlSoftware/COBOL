      *>--- conformance-case
      *> id: SR-8_8_2-2
      *> rules: [SR-8.8.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.2 SR2 (Expressions). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLSHFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"0011".
       01 B3 PIC 1(4) VALUE B"1000".
       01 B2 PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE B2 = B1 B-SHIFT-L 1
           DISPLAY B2
           COMPUTE B2 = B1 B-OR B3
           DISPLAY B2
           COMPUTE B2 = (B1 B-SHIFT-L 2)
           DISPLAY B2
           STOP RUN.
