      *>--- conformance-case
      *> id: r85-relation-of-two-literals-control
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-relation-of-two-literals: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RLITC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF N = 1 DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
