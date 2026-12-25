      *>--- conformance-case
      *> id: power_and_unary_operator_with_their_spaces
      *> rules: [SR-8.7.1-p1, 2014-SR-8.7.1-p1, 2002-SR-8.7.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.7.1, §2014:8.7.1, §2002:8.7.1: the arithmetic
      *> operators "shall be preceded by a space and followed by a
      *> space except that no space is required between a left
      *> parenthesis and a unary operator or between a unary operator
      *> and a left parenthesis."
      *> 2 ** 3 is 8, and + 2 is 2. The control of the refusals of
      *> the operator ** and of a unary operator without a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSPC0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 9 VALUE 3.
       01  C PIC 99.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE C = A ** B
           MOVE C TO E
           DISPLAY E
           IF + A = 2 DISPLAY "TWO" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
