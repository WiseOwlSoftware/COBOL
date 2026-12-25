      *>--- conformance-case
      *> id: c13d-vstat-operand-not-validated-control
      *> rules: [SR-13.18.62.3-4, 2014-SR-13.18.62.2-4,
      *>     2002-SR-13.16.60.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-operand-not-validated: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D474C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
       01  B PIC 9.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               A.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
