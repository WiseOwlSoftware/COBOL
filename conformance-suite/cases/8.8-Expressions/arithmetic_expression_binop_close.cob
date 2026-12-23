      *>--- conformance-case
      *> id: arithmetic_expression_binop_close
      *> rules: [SR-8.8.1.1-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.1 Table 3 does not permit binary operator followed
      *> by ). A refusal: the second COMPUTE writes that pair; the
      *> first is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3BINCLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * (- A)
           COMPUTE R = (A + ) * 2
           STOP RUN.
