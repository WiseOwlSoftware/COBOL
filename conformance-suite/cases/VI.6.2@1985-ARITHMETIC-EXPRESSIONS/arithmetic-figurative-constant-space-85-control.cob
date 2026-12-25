      *>--- conformance-case
      *> id: arithmetic-figurative-constant-space-85-control
      *> rules: [1985-SR-VI.6.2.1-p1, 1985-SR-VI.6.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of arithmetic-figurative-constant-space-85: the
      *> figurative constant is ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARFIGK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE B = 1 + ZERO.
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
