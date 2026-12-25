      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2-p3-legal
      *> rules: [2002-SR-8.3.1.2-p3, 2014-SR-8.3.1.2-p3, SR-8.3.3.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2 p3 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Hexadecimal digits ... are the basic digits '0' through '9' and
      *> the basic letters 'A' through 'F'; each hex digit stands for
      *> four bits of the boolean value; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXDIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(8) USAGE DISPLAY.
       01 B2 PIC 1(16) USAGE DISPLAY.
       01 B3 PIC 1(8) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE BX"A5" TO B1
           IF B1 = B"10100101"
               DISPLAY "A5 OK"
           ELSE
               DISPLAY "A5 BAD"
           END-IF
           MOVE BX"BCDF" TO B2
           IF B2 = B"1011110011011111"
               DISPLAY "BCDF OK"
           ELSE
               DISPLAY "BCDF BAD"
           END-IF
           MOVE BX"E9" TO B3
           IF B3 = B"11101001"
               DISPLAY "E9 OK"
           ELSE
               DISPLAY "E9 BAD"
           END-IF
           STOP RUN.
