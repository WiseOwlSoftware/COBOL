      *>--- conformance-case
      *> id: pb519-external-redefines-ok
      *> rules: [2002-SR-13.14.2-5, 2014-SR-13.16.2-5, SR-13.16.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb519-external-redefines:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB519EXR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A
           STOP RUN.
