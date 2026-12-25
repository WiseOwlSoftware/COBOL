      *>--- conformance-case
      *> id: arithmetic_expression_figurative_zero
      *> rules: [SR-8.8.1.1-p1, 2014-SR-8.8.1-p1, 2002-SR-8.8.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1, §2014:8.8.1, §2002:8.8.1: "An arithmetic
      *> expression may be an identifier referencing a numeric data
      *> item, a numeric literal, the figurative constant ZERO (ZEROS,
      *> ZEROES), such identifiers, figurative constants, and literals
      *> separated by arithmetic operators".
      *> The control of arithmetic-expression-figurative-space and of
      *> arithmetic-expression-alphanumeric-operand: 1 + ZERO is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPFZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(3).
       01  AX PIC X(3) VALUE "005".
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = 1 + ZERO
           MOVE R TO E
           DISPLAY E
           STOP RUN.
