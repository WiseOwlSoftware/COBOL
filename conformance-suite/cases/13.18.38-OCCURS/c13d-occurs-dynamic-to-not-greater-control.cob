      *>--- conformance-case
      *> id: c13d-occurs-dynamic-to-not-greater-control
      *> rules: [SR-13.18.38.3-28, 2014-SR-13.18.38.2-28]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-dynamic-to-not-greater: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D421C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T PIC X OCCURS DYNAMIC FROM 2 TO 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
