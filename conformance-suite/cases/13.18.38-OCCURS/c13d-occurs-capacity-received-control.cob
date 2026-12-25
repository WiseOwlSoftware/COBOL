      *>--- conformance-case
      *> id: c13d-occurs-capacity-received-control
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-capacity-received: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D425C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
       PROCEDURE DIVISION.
           SET C TO 3
           DISPLAY "OK"
           STOP RUN.
