      *>--- conformance-case
      *> id: c13d-occurs-key-subscripted-control
      *> rules: [SR-13.18.38.3-5, 2014-SR-13.18.38.2-5,
      *>     2002-SR-13.16.36.2-5, SR-13.18.38.3-2,
      *>     2014-SR-13.18.38.2-2, 1985-SR-VI.5.8.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13d-occurs-key-subscripted: the same program
      *> with the violation removed. It compiles and prints its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D406C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY IS K.
              10 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
