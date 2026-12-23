      *>--- conformance-case
      *> id: 2002-GR-8_8_2-6
      *> rules: [2002-GR-8.8.2-6, 2014-GR-8.8.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 GR6 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RES-X PIC X.
       01 BIT1 PIC 1 VALUE B"1".
       01 BIT0 PIC 1 VALUE B"0".
       01 RES  PIC 1.
       PROCEDURE DIVISION.
           COMPUTE RES = BIT1 B-OR BIT0 B-AND BIT0
           MOVE RES TO RES-X
           DISPLAY RES-X
           COMPUTE RES = BIT1 B-XOR BIT1 B-OR BIT1
           MOVE RES TO RES-X
           DISPLAY RES-X
           COMPUTE RES = B-NOT BIT0 B-AND BIT0
           MOVE RES TO RES-X
           DISPLAY RES-X
           COMPUTE RES = BIT1 B-XOR BIT1 B-AND BIT0
           MOVE RES TO RES-X
           DISPLAY RES-X
           COMPUTE RES = (BIT1 B-OR BIT0) B-AND BIT0
           MOVE RES TO RES-X
           DISPLAY RES-X
           STOP RUN.
