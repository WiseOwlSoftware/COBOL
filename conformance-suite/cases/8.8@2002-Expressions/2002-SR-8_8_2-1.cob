      *>--- conformance-case
      *> id: 2002-SR-8_8_2-1
      *> rules: [2002-SR-8.8.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR1 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: SR1: a boolean
      *> expression shall begin with '(', a boolean identifier, a
      *> boolean literal or B-NOT. The test uses all four, but DISPLAYs
      *> boolean items, which the suite forbids; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           IF B1 = B"0101"
               DISPLAY "B1 OK"
           ELSE
               DISPLAY "B1 BAD"
           END-IF
           COMPUTE B2 = (B"1100" B-AND B"1010")
           IF B2 = B"1000"
               DISPLAY "B2 OK"
           ELSE
               DISPLAY "B2 BAD"
           END-IF
           COMPUTE B3 = B1 B-OR B"0010"
           IF B3 = B"0111"
               DISPLAY "B3 OK"
           ELSE
               DISPLAY "B3 BAD"
           END-IF
           COMPUTE B4 = B"1100" B-XOR B"1010"
           IF B4 = B"0110"
               DISPLAY "B4 OK"
           ELSE
               DISPLAY "B4 BAD"
           END-IF
           STOP RUN.
