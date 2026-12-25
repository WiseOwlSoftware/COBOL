      *>--- conformance-case
      *> id: pb206-group-value-national-literal-control
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb206-group-value-national-literal: the literal
      *> is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GE VALUE "AB".
          05 E2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E2
           STOP RUN.
