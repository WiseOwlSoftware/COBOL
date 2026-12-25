      *>--- conformance-case
      *> id: c13d-vstat-nesting-differs-control
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-nesting-differs: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D468C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05 R OCCURS 2.
              10 T PIC 9 OCCURS 3.
       01  UG.
           05 U PIC 9 OCCURS 3.
       01  S.
           05 M PIC X OCCURS 3
              VALIDATE-STATUS "E" WHEN ERROR FOR
<<             U.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC UG
           DISPLAY "OK"
           STOP RUN.
