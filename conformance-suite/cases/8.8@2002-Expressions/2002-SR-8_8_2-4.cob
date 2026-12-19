      *>--- conformance-case
      *> id: 2002-SR-8_8_2-4
      *> rules: [2002-SR-8.8.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR4 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: 8.8.2 SR4
      *> forbids only both operands being ALL literal; X B-XOR ALL B"1"
      *> is the permitted form. The test DISPLAYs boolean items, which
      *> the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 1(4) USAGE DISPLAY VALUE B"1010".
       01  WS-Y    PIC 1(4) USAGE DISPLAY VALUE B"0110".
       01  WS-R1   PIC 1(4) USAGE DISPLAY VALUE B"0000".
       01  WS-R2   PIC 1(4) USAGE DISPLAY VALUE B"0000".
       01  WS-R3   PIC 1(4) USAGE DISPLAY VALUE B"0000".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-R1 = WS-X B-XOR ALL B"1"
           COMPUTE WS-R2 = WS-X B-AND WS-Y
           COMPUTE WS-R3 = WS-X B-OR ALL B"0"
           IF WS-R1 = B"0101"
               DISPLAY "R1 0101"
           ELSE
               DISPLAY "R1 WRONG"
           END-IF
           IF WS-R2 = B"0010"
               DISPLAY "R2 0010"
           ELSE
               DISPLAY "R2 WRONG"
           END-IF
           IF WS-R3 = B"1010"
               DISPLAY "R3 1010"
           ELSE
               DISPLAY "R3 WRONG"
           END-IF
           STOP RUN.
