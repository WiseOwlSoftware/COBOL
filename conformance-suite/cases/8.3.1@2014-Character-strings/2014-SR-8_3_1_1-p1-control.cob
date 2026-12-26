      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1-p1-control
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-8_3_1_1-p1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSN32K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
