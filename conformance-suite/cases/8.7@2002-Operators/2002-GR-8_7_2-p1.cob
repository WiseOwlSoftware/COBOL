      *>--- conformance-case
      *> id: 2002-GR-8_7_2-p1
      *> rules: [2002-GR-8.7.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.2 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Boolean
      *> operators B-AND, B-OR, B-XOR and B-NOT give the expected bit
      *> results, but the test DISPLAYs BR, a class boolean item, which
      *> the suite's portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1100".
       01 BB PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE BR = BA B-AND BB
           IF BR = B"1000"
               DISPLAY "AND OK"
           ELSE
               DISPLAY "AND BAD"
           END-IF
           COMPUTE BR = BA B-OR BB
           IF BR = B"1110"
               DISPLAY "OR OK"
           ELSE
               DISPLAY "OR BAD"
           END-IF
           COMPUTE BR = BA B-XOR BB
           IF BR = B"0110"
               DISPLAY "XOR OK"
           ELSE
               DISPLAY "XOR BAD"
           END-IF
           COMPUTE BR = B-NOT BA
           IF BR = B"0011"
               DISPLAY "NOT OK"
           ELSE
               DISPLAY "NOT BAD"
           END-IF
           STOP RUN.
