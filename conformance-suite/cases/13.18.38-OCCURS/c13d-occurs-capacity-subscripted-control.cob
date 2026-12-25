      *>--- conformance-case
      *> id: c13d-occurs-capacity-subscripted-control
      *> rules: [SR-13.18.38.3-31, 2014-SR-13.18.38.2-31]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-capacity-subscripted: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D424C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       01  R.
           05 G OCCURS 2.
               10 T PIC X OCCURS DYNAMIC CAPACITY IN C
                   FROM 2 TO 9.
       PROCEDURE DIVISION.
           MOVE 1 TO N
           DISPLAY "OK"
           STOP RUN.
