      *>--- conformance-case
      *> id: c13d-occurs-odo-followed-by-sibling-control
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>     2002-SR-13.16.36.2-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-odo-followed-by-sibling: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D419C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
