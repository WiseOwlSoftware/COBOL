      *>--- conformance-case
      *> id: c13d-occurs-key-first-outside-control
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>     2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-first-outside: the same
      *> program with the violation removed. It compiles and prints
      *> its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D403C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY IS K.
              10 K PIC X.
           05 S PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
