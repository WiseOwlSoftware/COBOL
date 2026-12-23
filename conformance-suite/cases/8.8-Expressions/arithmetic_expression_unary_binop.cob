      *>--- conformance-case
      *> id: arithmetic_expression_unary_binop
      *> rules: [SR-8.8.1.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.1 Table 3 does not permit a unary operator
      *> followed by a binary operator. A refusal: the second COMPUTE
      *> writes that pair; the first is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3UNABIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * (- A)
           COMPUTE R = - * A
           STOP RUN.
