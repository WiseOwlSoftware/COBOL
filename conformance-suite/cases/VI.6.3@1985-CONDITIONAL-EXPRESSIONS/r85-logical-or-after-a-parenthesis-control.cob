      *>--- conformance-case
      *> id: r85-logical-or-after-a-parenthesis-control
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-logical-or-after-a-parenthesis: the operator
      *> stands between spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LOAPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF (A = 9) OR (B = 2) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
