      *>--- conformance-case
      *> id: expression_of_one_literal_or_zero
      *> rules: [SR-8.8.1.1-p1, 2014-SR-8.8.1-p1, 2002-SR-8.8.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1: "An arithmetic expression may be an identifier
      *> referencing a numeric data item, a numeric literal, the
      *> figurative constant ZERO (ZEROS, ZEROES)". §2014:8.8.1 and
      *> §2002:8.8.1 have the same sentence.
      *> Here the literal, and each spelling of ZERO, is the whole
      *> expression. R holds 7 before each statement, so a statement that
      *> stores nothing prints 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPRONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 99 VALUE 7.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO R
           COMPUTE R = 42
           MOVE R TO R-E
           DISPLAY "LITERAL=" R-E
           MOVE 7 TO R
           COMPUTE R = ZERO
           MOVE R TO R-E
           DISPLAY "ZERO=" R-E
           MOVE 7 TO R
           COMPUTE R = ZEROS
           MOVE R TO R-E
           DISPLAY "ZEROS=" R-E
           MOVE 7 TO R
           COMPUTE R = ZEROES
           MOVE R TO R-E
           DISPLAY "ZEROES=" R-E
           STOP RUN.
