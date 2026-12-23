      *>--- conformance-case
      *> id: arithmetic_expression_forms_2023
      *> rules: [SR-8.8.1.1-p1, GR-8.7.1-T2.1, GR-8.7.1-T2.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.1: the permitted forms of an arithmetic
      *> expression, with identifiers, literals, ZERO, unary and binary
      *> operators and parentheses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPRTESTX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(4) VALUE 7.
       01  R        PIC 9(4) VALUE 0.
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = - (A - 10) * 2 + ZERO
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = (A + 3) * (A - ZEROS)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = + A + 5 * ZEROES
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = ((A))
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
