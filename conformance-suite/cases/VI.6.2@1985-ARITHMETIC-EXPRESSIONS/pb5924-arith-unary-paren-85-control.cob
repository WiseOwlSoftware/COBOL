      *>--- conformance-case
      *> id: pb5924-arith-unary-paren-85-control
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-arith-unary-paren-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S9(3) VALUE 5.
       01  M PIC S9(3) VALUE 2.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = - (M) + 10.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
