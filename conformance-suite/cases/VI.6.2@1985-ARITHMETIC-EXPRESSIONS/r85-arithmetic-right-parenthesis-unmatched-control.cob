      *>--- conformance-case
      *> id: r85-arithmetic-right-parenthesis-unmatched-control
      *> rules: [1985-SR-VI.6.2.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-arithmetic-right-parenthesis-unmatched: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85ARPU-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       01  B PIC 99.
       PROCEDURE DIVISION.
       M.
           COMPUTE B = (A + 1).
           DISPLAY "OK".
           STOP RUN.
