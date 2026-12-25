      *>--- conformance-case
      *> id: dde-picture-on-float-short-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-float-short: the same program
      *> without the PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7APU31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE FLOAT-SHORT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
