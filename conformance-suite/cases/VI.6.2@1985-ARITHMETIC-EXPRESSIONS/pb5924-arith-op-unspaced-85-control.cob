      *>--- conformance-case
      *> id: pb5924-arith-op-unspaced-85-control
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-arith-op-unspaced-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924EC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = N + 1.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
