      *>--- conformance-case
      *> id: SR-8_8_2-4
      *> rules: [SR-8.8.2-4, SR-8.8.2-p1, 2014-FMT-14.9.7.1,
      *>    2014-SR-8.8.2-4, SR-14.9.8.3-3, 2002-SR-8.8.2-4,
      *>    2002-SR-14.8.7.2-3, 2014-SR-14.9.7.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR4 (Expressions). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) USAGE DISPLAY VALUE B"1100".
       01 R  PIC 1(4) USAGE DISPLAY.
       01  R-E PIC X(4).
       PROCEDURE DIVISION.
           COMPUTE R = B1 B-XOR ALL B"1"
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = B1 B-OR ALL B"1"
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = ALL B"0" B-AND B1
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
