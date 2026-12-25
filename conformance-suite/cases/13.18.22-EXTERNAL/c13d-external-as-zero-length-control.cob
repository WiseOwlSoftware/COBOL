      *>--- conformance-case
      *> id: c13d-external-as-zero-length-control
      *> rules: [SR-13.18.22.3-3, 2014-SR-13.18.22.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-as-zero-length: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D514C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X EXTERNAL AS "C13D514X".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
