      *>--- conformance-case
      *> id: r85-replace-off-without-period-control
      *> rules: [1985-SR-XII.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-replace-off-without-period: the program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85OFWC.
       PROCEDURE DIVISION.
       MAIN-P.
           REPLACE OFF. DISPLAY "DONE".
           STOP RUN.
