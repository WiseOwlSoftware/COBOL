      *>--- conformance-case
      *> id: pb487-picture-required-elementary-ok
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8,
      *>    1985-SR-VI.5.3.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb487-picture-required-elementary:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487NP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X(4).
       01 N PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO M
           DISPLAY "OK"
           STOP RUN.
