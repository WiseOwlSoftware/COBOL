      *>--- conformance-case
      *> id: arithmetic-expression-figurative-space
      *> rules: [SR-8.8.1.1-p1, 2014-SR-8.8.1-p1, 2002-SR-8.8.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: arithmetic_expression_figurative_zero
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1, §2014:8.8.1, §2002:8.8.1: "An arithmetic
      *> expression may be an identifier referencing a numeric data
      *> item, a numeric literal, the figurative constant ZERO (ZEROS,
      *> ZEROES), such identifiers, figurative constants, and literals
      *> separated by arithmetic operators".
      *> ZERO is the only figurative constant the rule names; the
      *> marked line adds SPACE. Fails if every figurative constant is
      *> taken as an operand, SPACE with the value zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPFSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(3).
       01  AX PIC X(3) VALUE "005".
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = 1 + SPACE
           MOVE R TO E
           DISPLAY E
           STOP RUN.
