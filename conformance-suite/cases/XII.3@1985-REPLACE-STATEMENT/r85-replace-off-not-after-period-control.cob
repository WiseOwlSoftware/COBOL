      *>--- conformance-case
      *> id: r85-replace-off-not-after-period-control
      *> rules: [1985-SR-XII.3.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-replace-off-not-after-period: the program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85OFPC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE". REPLACE OFF.
           STOP RUN.
