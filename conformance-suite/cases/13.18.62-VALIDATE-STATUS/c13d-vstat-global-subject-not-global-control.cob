      *>--- conformance-case
      *> id: c13d-vstat-global-subject-not-global-control
      *> rules: [SR-13.18.62.3-8, 2014-SR-13.18.62.2-8,
      *>     2002-SR-13.16.60.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-global-subject-not-global: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D478C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R GLOBAL.
           05 A PIC 9.
       01  S PIC 9 GLOBAL.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
<<             B.
       01  B PIC 9.
       PROCEDURE DIVISION.
           VALIDATE R B
           DISPLAY "OK"
           STOP RUN.
