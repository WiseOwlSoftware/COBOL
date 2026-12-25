      *>--- conformance-case
      *> id: dde-picture-on-index-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of dde-picture-on-index:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICIND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
