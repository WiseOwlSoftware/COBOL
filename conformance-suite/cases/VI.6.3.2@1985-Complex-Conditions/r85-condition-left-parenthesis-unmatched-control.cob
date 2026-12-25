      *>--- conformance-case
      *> id: r85-condition-left-parenthesis-unmatched-control
      *> rules: [1985-SR-VI.6.3.2.3-p3, 2002-SR-8.8.4.2.3-p2,
      *>    2014-SR-8.8.4.2.3-p2, SR-8.8.4.11.3-p2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of r85-condition-left-parenthesis-unmatched: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CLPUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF ((A = 1) AND (B = 2)) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
