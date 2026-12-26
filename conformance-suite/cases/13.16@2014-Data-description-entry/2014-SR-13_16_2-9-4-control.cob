      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-4-control
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-9-4: the same program, and the
      *> boolean literal of A is not a zero-length literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9ZEROLENGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A VALUE B"101".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
