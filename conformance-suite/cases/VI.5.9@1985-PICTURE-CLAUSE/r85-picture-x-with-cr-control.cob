      *>--- conformance-case
      *> id: r85-picture-x-with-cr-control
      *> rules: [1985-SR-VI.5.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-x-with-cr: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85XCRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE "AB" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
