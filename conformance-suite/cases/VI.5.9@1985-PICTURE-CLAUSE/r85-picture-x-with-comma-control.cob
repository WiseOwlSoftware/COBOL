      *>--- conformance-case
      *> id: r85-picture-x-with-comma-control
      *> rules: [1985-SR-VI.5.9.3-2, 1985-SR-VI.5.9.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-x-with-comma: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85XCOMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC XXBXX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
