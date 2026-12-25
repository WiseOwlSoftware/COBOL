      *>--- conformance-case
      *> id: c13d-vstat-zero-length-literal-control
      *> rules: [SR-13.18.62.3-2, 2014-SR-13.18.62.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-zero-length-literal: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D488C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  M PIC X VALIDATE-STATUS
<<             "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
