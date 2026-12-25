      *>--- conformance-case
      *> id: c13d-typedef-indirect-reference-control
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-typedef-indirect-reference: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D543C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 A TYPE U.
       01  U TYPEDEF.
           05 B PIC X.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
