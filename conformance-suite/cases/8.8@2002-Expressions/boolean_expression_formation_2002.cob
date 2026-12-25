      *>--- conformance-case
      *> id: boolean_expression_formation_2002
      *> rules: [2002-SR-8.8.2-1, 2002-SR-8.8.2-3, 2002-SR-8.8.2-4,
      *>    2002-GR-8.8.2-6, 2014-GR-8.8.2-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.2: every beginning rule 1 lists, nested
      *> parentheses that match one to one (rule 3), and ALL
      *> literal as one operand of a binary operation (rule 4
      *> forbids it as both).
      *> A is 1100, B is 1010.
      *> 1 an identifier: A B-XOR B is 0110.
      *> 2 a boolean literal: 0011 B-AND B is 0010.
      *> 3 B-NOT: B-NOT A is 0011.
      *> 4 a left parenthesis: (A B-AND B) B-OR 0001 is 1000 or
      *> 0001: 1001.
      *> 5 nested: (A B-OR B) is 1110, (A B-XOR 1111) is 0011,
      *> their B-AND is 0010 and its B-NOT 1101.
      *> 6 ALL literal: 10 repeated to the length of A is 1010, so
      *> A B-AND it is 1000.
      *> Fails if a form is refused, or if the parentheses do not
      *> decide the order: without them line 5 is 0011 or another
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1100".
       01  B PIC 1(4) VALUE B"1010".
       01  R PIC 1(4).
       01  R-X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A B-XOR B
           PERFORM SHOW-R
           COMPUTE R = B"0011" B-AND B
           PERFORM SHOW-R
           COMPUTE R = B-NOT A
           PERFORM SHOW-R
           COMPUTE R = (A B-AND B) B-OR B"0001"
           PERFORM SHOW-R
           COMPUTE R = B-NOT ((A B-OR B) B-AND (A B-XOR B"1111"))
           PERFORM SHOW-R
           COMPUTE R = A B-AND ALL B"10"
           PERFORM SHOW-R
           STOP RUN.
       SHOW-R.
           MOVE R TO R-X
           DISPLAY R-X.
