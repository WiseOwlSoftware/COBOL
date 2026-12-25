      *>--- conformance-case
      *> id: c13d-vstat-operand-class-index-control
      *> rules: [SR-13.18.62.3-6, 2014-SR-13.18.62.2-6,
      *>     2002-SR-13.16.60.2-5, SR-13.18.62.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-operand-class-index: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D476C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 X USAGE INDEX.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             A.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
