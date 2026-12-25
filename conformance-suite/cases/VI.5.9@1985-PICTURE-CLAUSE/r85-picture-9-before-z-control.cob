      *>--- conformance-case
      *> id: r85-picture-9-before-z-control
      *> rules: [1985-SR-VI.5.9.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-9-before-z: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P859BEZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC Z99.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
