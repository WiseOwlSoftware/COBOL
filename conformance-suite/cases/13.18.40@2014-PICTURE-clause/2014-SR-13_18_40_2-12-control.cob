      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-12-control
      *> rules: [2014-SR-13.18.40.2-12, SR-13.18.40.3-15]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_40_2-12: the significand has one
      *> digit position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R128C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
