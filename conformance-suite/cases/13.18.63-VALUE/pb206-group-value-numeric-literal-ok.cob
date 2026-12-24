      *>--- conformance-case
      *> id: pb206-group-value-numeric-literal-ok
      *> rules: [SR-13.18.63.3-4, SR-13.18.63.3-13,
      *>    2014-SR-13.18.63.2-12, 2002-SR-13.16.61.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      * The control of pb206-group-value-numeric-literal: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2388D7688.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN VALUE "1234".
          05 N1 PIC X(2).
          05 N2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
