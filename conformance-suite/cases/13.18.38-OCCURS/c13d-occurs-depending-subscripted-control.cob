      *>--- conformance-case
      *> id: c13d-occurs-depending-subscripted-control
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-depending-subscripted: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D427C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 N PIC 9 OCCURS 2 VALUE 2.
       01  M PIC 9 VALUE 2.
       01  R.
           05 T PIC X OCCURS 1 TO 3 DEPENDING ON M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
