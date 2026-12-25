      *>--- conformance-case
      *> id: c13d-vstat-operand-class-object-control
      *> rules: [SR-13.18.62.3-6, 2014-SR-13.18.62.2-6,
      *>     2002-SR-13.16.60.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-operand-class-object: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D490C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 A PIC 9.
           05 X USAGE OBJECT REFERENCE.
       01  R TYPE ST.
       01  M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR
               A OF R.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
