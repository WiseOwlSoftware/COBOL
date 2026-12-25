      *>--- conformance-case
      *> id: r85-abbreviated-relation-with-parentheses-control
      *> rules: [1985-SR-VI.6.3.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-abbreviated-relation-with-parentheses: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ABPAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 2.
       01  C PIC 9 VALUE 7.
       01  D PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           IF A > B AND < C OR D DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
