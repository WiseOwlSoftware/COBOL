      *>--- conformance-case
      *> id: c13d-external-as-figurative-control
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3,
      *>     2002-SR-13.16.20.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-as-figurative: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D513C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X EXTERNAL AS "C13D513X".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
