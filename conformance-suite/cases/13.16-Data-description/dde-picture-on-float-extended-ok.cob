      *>--- conformance-case
      *> id: dde-picture-on-float-extended-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-float-extended: the same program
      *> without the PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7APU41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE FLOAT-EXTENDED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
