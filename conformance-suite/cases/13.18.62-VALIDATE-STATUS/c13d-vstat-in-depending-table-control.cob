      *>--- conformance-case
      *> id: c13d-vstat-in-depending-table-control
      *> rules: [SR-13.18.62.3-3, 2014-SR-13.18.62.2-3,
      *>     2002-SR-13.16.60.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-in-depending-table: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D487C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  R.
           05 T PIC 9 OCCURS 3.
       01  MS.
           05 G OCCURS 3
                  .
              10 M PIC X
                  VALIDATE-STATUS "E" WHEN ERROR FOR T.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
