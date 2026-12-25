      *>--- conformance-case
      *> id: dde-picture-on-float-long-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-float-long:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICFLO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
