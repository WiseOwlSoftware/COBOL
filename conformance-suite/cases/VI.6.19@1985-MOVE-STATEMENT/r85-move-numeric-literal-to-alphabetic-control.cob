      *>--- conformance-case
      *> id: r85-move-numeric-literal-to-alphabetic-control
      *> rules: [1985-GR-VI.6.19.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-numeric-literal-to-alphabetic: the
      *> literal is nonnumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MLAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       PROCEDURE DIVISION.
       P1.
           MOVE "B" TO A.
           DISPLAY "[" G "]".
           STOP RUN.
