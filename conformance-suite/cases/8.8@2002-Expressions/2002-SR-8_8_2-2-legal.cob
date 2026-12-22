      *>--- conformance-case
      *> id: 2002-SR-8_8_2-2-legal
      *> rules: [2002-SR-8.8.2-2, 2014-SR-8.8.2-1, 2014-SR-8.8.2-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.2 SR2 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: A boolean
      *> expression shall end with ... ')' ... an identifier that
      *> references a boolean data item ... a boolean literal; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1100".
       01 BB PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE BR = BA B-AND BB
           IF BR = B"1000"
               DISPLAY "AND-OK"
           ELSE
               DISPLAY "AND-BAD"
           END-IF
           COMPUTE BR = BA B-OR B"0001"
           IF BR = B"1101"
               DISPLAY "OR-OK"
           ELSE
               DISPLAY "OR-BAD"
           END-IF
           COMPUTE BR = (BA B-XOR BB)
           IF BR = B"0110"
               DISPLAY "XOR-OK"
           ELSE
               DISPLAY "XOR-BAD"
           END-IF
           STOP RUN.
