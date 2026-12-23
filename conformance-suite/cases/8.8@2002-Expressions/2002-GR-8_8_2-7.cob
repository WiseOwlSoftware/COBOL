      *>--- conformance-case
      *> id: 2002-GR-8_8_2-7
      *> rules: [2002-GR-8.8.2-7, 2014-GR-8.8.2-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 GR7 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R-X PIC X(4).
       01 A PIC 1(4) VALUE B"1010".
       01 B PIC 1(2) VALUE B"11".
       01 R PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE R = A B-XOR B
           MOVE R TO R-X
           DISPLAY R-X
           COMPUTE R = A B-AND B
           MOVE R TO R-X
           DISPLAY R-X
           COMPUTE R = A B-OR B
           MOVE R TO R-X
           DISPLAY R-X
           STOP RUN.
