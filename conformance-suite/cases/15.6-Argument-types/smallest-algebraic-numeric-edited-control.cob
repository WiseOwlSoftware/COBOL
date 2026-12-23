      *>--- conformance-case
      *> id: smallest-algebraic-numeric-edited-control
      *> rules: [RV-15.6-T21.77]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6. The control of smallest-algebraic-numeric-edited.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N11SEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 999.
       01 ED PIC ZZ9.
       01 R PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION SMALLEST-ALGEBRAIC(D) TO R
           DISPLAY "S=" R
           MOVE FUNCTION HIGHEST-ALGEBRAIC(ED) TO R
           DISPLAY "H=" R
           MOVE FUNCTION LOWEST-ALGEBRAIC(ED) TO R
           DISPLAY "L=" R
           STOP RUN.
