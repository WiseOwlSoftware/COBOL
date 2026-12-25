      *>--- conformance-case
      *> id: r85-logical-not-before-a-parenthesis-control
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-logical-not-before-a-parenthesis: the
      *> operator stands between spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LNBPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF NOT (A = 9) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
