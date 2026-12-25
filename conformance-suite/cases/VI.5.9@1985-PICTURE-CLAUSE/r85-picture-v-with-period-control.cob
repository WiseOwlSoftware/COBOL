      *>--- conformance-case
      *> id: r85-picture-v-with-period-control
      *> rules: [1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-v-with-period: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VPTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 99.9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1.2 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
