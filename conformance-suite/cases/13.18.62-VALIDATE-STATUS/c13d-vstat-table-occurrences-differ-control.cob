      *>--- conformance-case
      *> id: c13d-vstat-table-occurrences-differ-control
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of c13d-vstat-table-occurrences-differ: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D484C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 T PIC 9 OCCURS 3.
           05 U PIC 9 OCCURS 2.
       01  MS.
           05 M PIC X OCCURS 2
               VALIDATE-STATUS "E" WHEN ERROR FOR
<<                 U.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
