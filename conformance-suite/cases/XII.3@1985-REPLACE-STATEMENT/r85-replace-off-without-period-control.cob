      *>--- conformance-case
      *> id: r85-replace-off-without-period-control
      *> rules: [1985-SR-XII.3.3-2, 2002-FMT-7.1.3.1,
      *>    2014-FMT-7.2.3.1, FMT-7.2.4.2]
      *> accept: {from: 85}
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
