      *>--- conformance-case
      *> id: c13d-occurs-key-class-pointer-control
      *> rules: [SR-13.18.38.3-8, 2014-SR-13.18.38.2-8,
      *>     2002-SR-13.16.36.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-class-pointer: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D410C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 T OCCURS 3 ASCENDING KEY IS J.
              10 K USAGE POINTER.
              10 J PIC X.
       01  R TYPE ST.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
