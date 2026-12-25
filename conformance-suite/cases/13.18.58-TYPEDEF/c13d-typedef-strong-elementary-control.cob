      *>--- conformance-case
      *> id: c13d-typedef-strong-elementary-control
      *> rules: [SR-13.18.58.3-1, 2014-SR-13.18.58.2-1,
      *>     2002-SR-13.16.56.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-typedef-strong-elementary: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D541C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  T TYPEDEF PIC X.
       01  R TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
