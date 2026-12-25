      *>--- conformance-case
      *> id: c13d-occurs-key-has-occurs-control
      *> rules: [SR-13.18.38.3-6, 2014-SR-13.18.38.2-6,
      *>     2002-SR-13.16.36.2-6, 1985-SR-VI.5.8.3-11]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-has-occurs: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D407C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY K. 10 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
