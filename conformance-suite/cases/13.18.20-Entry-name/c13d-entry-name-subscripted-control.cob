      *>--- conformance-case
      *> id: c13d-entry-name-subscripted-control
      *> rules: [SR-13.18.20.3-1, 2014-SR-13.18.20.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-entry-name-subscripted: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D552C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X OCCURS 2.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
