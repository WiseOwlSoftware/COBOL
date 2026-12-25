      *>--- conformance-case
      *> id: picture-one-currency-symbol-alone-control
      *> rules: [2002-SR-13.16.38.2-9, 2014-SR-13.18.40.2-8,
      *>    SR-13.18.40.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of picture-one-currency-symbol-alone: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICONECSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC $$.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
