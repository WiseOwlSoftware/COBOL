      *>--- conformance-case
      *> id: c13d-occurs-depending-on-non-integer-control
      *> rules: [SR-13.18.38.3-17, 2014-SR-13.18.38.2-17,
      *>     2002-SR-13.16.36.2-16, 1985-SR-VI.5.8.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-on-non-integer: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D414C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  X PIC 9V9 VALUE 2.0.
       01  R.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
