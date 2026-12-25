      *>--- conformance-case
      *> id: r85-sign-condition-without-a-variable-control
      *> rules: [1985-GR-VI.6.3.1.5-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-sign-condition-without-a-variable: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SLITC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           IF N IS POSITIVE DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
