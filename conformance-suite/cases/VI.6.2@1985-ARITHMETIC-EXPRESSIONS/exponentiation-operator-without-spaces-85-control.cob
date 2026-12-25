      *>--- conformance-case
      *> id: exponentiation-operator-without-spaces-85-control
      *> rules: [1985-SR-VI.6.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of exponentiation-operator-without-spaces-85: the
      *> operator has its spaces, and 6 ** 2 is 36.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPNSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 6.
       01  R PIC 99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = A ** 2.
           IF R = 36 DISPLAY "SQUARE" ELSE DISPLAY "OTHER".
           STOP RUN.
