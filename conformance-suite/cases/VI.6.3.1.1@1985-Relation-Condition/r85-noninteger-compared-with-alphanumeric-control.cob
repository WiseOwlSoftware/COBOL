      *>--- conformance-case
      *> id: r85-noninteger-compared-with-alphanumeric-control
      *> rules: [1985-SR-VI.6.3.1.1.2-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-noninteger-compared-with-alphanumeric: the
      *> numeric operand is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RNINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9V9 VALUE 1.5.
       01  I PIC 99 VALUE 15.
       01  X PIC XX VALUE "15".
       PROCEDURE DIVISION.
       P1.
           IF I = X DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
