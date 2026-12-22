      *>--- conformance-case
      *> id: pb7804_boolean_pairs_permitted
      *> rules: [SR-8.8.2-6, 2002-SR-8.8.2-5, 2014-SR-8.8.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO table of the combination of symbols in boolean expressions
      *> (2002 and 2014 8.8.2 Table 5, 2023 8.8.2 Table 4): a left
      *> parenthesis may follow an operator or B-NOT or begin the
      *> expression, B-NOT may follow an operator or a left
      *> parenthesis, and an operator or a right parenthesis may follow
      *> an operand or a right parenthesis. B1 B-AND (B-NOT B2) is 1100
      *> and 0101 = 0100; B-NOT B1 B-OR B2 is 0011 or 1010 = 1011.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BT5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
           COMPUTE BR = (B1) B-AND (B-NOT (B2))
           IF BR = B"0100" DISPLAY "AND" END-IF
           COMPUTE BR = B-NOT B1 B-OR (B2)
           IF BR = B"1011" DISPLAY "OR" END-IF
           STOP RUN.
