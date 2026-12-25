      *>--- conformance-case
      *> id: 2002-SR-14_8_7_2-3
      *> rules: [2002-SR-14.8.7.2-3, 2014-SR-14.9.7.2-3,
      *>    2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.7.2 SR3 (COMPUTE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3:
      *> boolean-expression-1 shall not consist solely of ALL literal;
      *> ALL literal as one operand is permitted. The test DISPLAYs
      *> boolean item R, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1   PIC 1(4) VALUE B"1100".
       01  B2   PIC 1(4) VALUE B"1010".
       01  R    PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = B1 B-AND ALL B"1"
           IF R = B"1100"
               DISPLAY "AND OK"
           ELSE
               DISPLAY "AND BAD"
           END-IF
           COMPUTE R = B2 B-OR ALL B"0"
           IF R = B"1010"
               DISPLAY "OR OK"
           ELSE
               DISPLAY "OR BAD"
           END-IF
           COMPUTE R = B1 B-XOR ALL B"1"
           IF R = B"0011"
               DISPLAY "XOR OK"
           ELSE
               DISPLAY "XOR BAD"
           END-IF
           STOP RUN.
