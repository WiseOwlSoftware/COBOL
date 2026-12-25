      *>--- conformance-case
      *> id: c13d-occurs-capacity-name-defined-control
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-capacity-name-defined: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D423C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC 9.
       01  R.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C2.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
