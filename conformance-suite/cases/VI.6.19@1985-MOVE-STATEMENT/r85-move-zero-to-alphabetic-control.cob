      *>--- conformance-case
      *> id: r85-move-zero-to-alphabetic-control
      *> rules: [1985-GR-VI.6.19.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-zero-to-alphabetic: the figurative
      *> constant is SPACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MZAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(3).
       PROCEDURE DIVISION.
       P1.
           MOVE SPACE TO A.
           DISPLAY "[" G "]".
           STOP RUN.
