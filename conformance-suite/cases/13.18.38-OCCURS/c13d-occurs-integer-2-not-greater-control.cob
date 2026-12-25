      *>--- conformance-case
      *> id: c13d-occurs-integer-2-not-greater-control
      *> rules: [SR-13.18.38.3-16, 2014-SR-13.18.38.2-16,
      *>     2002-SR-13.16.36.2-15, 1985-SR-VI.5.8.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-integer-2-not-greater: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D412C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R.
           05 T PIC X OCCURS 2 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
