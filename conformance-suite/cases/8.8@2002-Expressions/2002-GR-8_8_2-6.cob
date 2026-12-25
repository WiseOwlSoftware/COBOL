      *>--- conformance-case
      *> id: 2002-GR-8_8_2-6
      *> rules: [2002-GR-8.8.2-6, 2014-GR-8.8.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.2 GR6: without parentheses B-NOT is done first, then
      *> B-AND, B-XOR and B-OR; parentheses come before all of them.
      *> The last line has B-OR on the left of B-XOR: 1 B-XOR 1 is 0
      *> first, and 1 B-OR 0 is 1; from left to right, or with the
      *> two operators at one level, 1 B-OR 1 is 1 and 1 B-XOR 1 is 0.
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
           COMPUTE RES = BIT1 B-OR BIT1 B-XOR BIT1
           MOVE RES TO RES-X
           DISPLAY RES-X
           STOP RUN.
