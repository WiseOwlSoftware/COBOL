      *>--- conformance-case
      *> id: pb206-bit-group-value-oversize-ok
      *> rules: [SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
      *>    2014-SR-13.18.63.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb206-bit-group-value-oversize: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2AA0BC889.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GI GROUP-USAGE BIT VALUE B"1010".
          05 I1 PIC 1(2).
          05 I2 PIC 1(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
