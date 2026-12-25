      *>--- conformance-case
      *> id: c13d-occurs-over-depending-table-control
      *> rules: [SR-13.18.38.3-1, 2014-SR-13.18.38.2-1,
      *>     2002-SR-13.16.36.2-1, 1985-SR-VI.5.8.3-1,
      *>    2002-FMT-13.16.36.1, 1985-FMT-VI.5.8.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-over-depending-table: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D402C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05 G. 10 E PIC X OCCURS 1 TO 3 DEPENDING N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
