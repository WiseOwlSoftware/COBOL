      *>--- conformance-case
      *> id: c13d-external-name-twice-control
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>     2002-SR-13.16.20.2-2, 1985-SR-X.4.5.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-external-name-twice: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D511C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X EXTERNAL.
       01  B PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
