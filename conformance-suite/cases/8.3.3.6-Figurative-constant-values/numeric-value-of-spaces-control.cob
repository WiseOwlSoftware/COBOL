      *>--- conformance-case
      *> id: numeric-value-of-spaces-control
      *> rules: [SR-8.3.3.6.3-1, 2014-SR-8.3.1.2.5.2-1,
      *>    2002-SR-8.3.1.2.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of numeric-value-of-spaces: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSPC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE ZEROES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
