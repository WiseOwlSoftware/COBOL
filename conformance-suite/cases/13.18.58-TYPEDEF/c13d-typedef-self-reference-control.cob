      *>--- conformance-case
      *> id: c13d-typedef-self-reference-control
      *> rules: [SR-13.18.58.3-2, 2014-SR-13.18.58.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-typedef-self-reference: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D542C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 A PIC X.
       01  R PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
