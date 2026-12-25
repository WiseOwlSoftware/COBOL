      *>--- conformance-case
      *> id: arithmetic_expression_pairs_legal
      *> rules: [SR-8.8.1.1-p1, GR-8.8.1.2-4, 2014-SR-8.8.1.1-4,
      *>    2002-SR-8.8.1.1-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1 Table 3, the permitted pairs next to the refused
      *> ones, with A = 2: binary then ( and unary, binary then unary,
      *> unary then (, ) then binary, ((, )) and a parenthesized unary
      *> under a unary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T3LEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 R PIC +999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A * (- A)
           DISPLAY R
           COMPUTE R = A * - A
           DISPLAY R
           COMPUTE R = - (A + A)
           DISPLAY R
           COMPUTE R = (- A) * (A)
           DISPLAY R
           COMPUTE R = ((A))
           DISPLAY R
           COMPUTE R = A ** + A
           DISPLAY R
           COMPUTE R = (A) * 2
           DISPLAY R
           COMPUTE R = - (- A)
           DISPLAY R
           STOP RUN.
