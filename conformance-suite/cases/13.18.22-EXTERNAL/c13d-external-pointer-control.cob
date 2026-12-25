      *>--- conformance-case
      *> id: c13d-external-pointer-control
      *> rules: [SR-13.18.22.3-4, 2014-SR-13.18.22.2-4,
      *>     2002-SR-13.16.20.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-pointer: the same program with
      *> the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D515C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
